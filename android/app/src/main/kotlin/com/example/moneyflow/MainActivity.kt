package com.example.moneyflow

import android.content.Intent
import android.provider.Settings
import android.nfc.TagLostException
import java.io.IOException
import android.nfc.NfcAdapter
import android.nfc.Tag
import android.nfc.tech.IsoDep
import java.util.concurrent.atomic.AtomicBoolean
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var generation = 0L
    private val handler = Handler(Looper.getMainLooper())
    private val timeout = Runnable { finishScan("TIMEOUT", "Waktu pemindaian habis.") }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "moneyflow/nfc")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> {
                        val adapter = NfcAdapter.getDefaultAdapter(this)
                        result.success(when {
                            adapter == null -> "unsupported"
                            !adapter.isEnabled -> "disabled"
                            else -> "available"
                        })
                    }
                    "openSettings" -> {
                        try {
                            startActivity(Intent(Settings.ACTION_NFC_SETTINGS))
                            result.success(null)
                        } catch (_: Exception) {
                            result.error("SETTINGS_UNAVAILABLE", null, null)
                        }
                    }
                    "scan" -> scan(result, false)
                    "readBalance" -> {
                        if (call.argument<String>("issuer") != "Mandiri e-money") {
                            result.error("BALANCE_UNSUPPORTED", null, null)
                        } else scan(result, true)
                    }
                    "cancel" -> {
                        finishScan("CANCELLED", "Pemindaian dibatalkan.")
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun scan(result: MethodChannel.Result, readBalance: Boolean) {
        val adapter = NfcAdapter.getDefaultAdapter(this)
        if (adapter == null) {
            result.error("UNAVAILABLE", "Perangkat tidak mendukung NFC.", null)
            return
        }
        if (!adapter.isEnabled) {
            result.error("NFC_DISABLED", "Aktifkan NFC terlebih dahulu.", null)
            return
        }
        if (pending != null) {
            result.error("BUSY", "Pemindaian sedang berjalan.", null)
            return
        }
        pending = result
        val token = ++generation
        val claimed = AtomicBoolean(false)
        try {
            adapter.enableReaderMode(this, { tag ->
                if (claimed.compareAndSet(false, true)) {
                    val id = tag.id
                    val fingerprint = if (id != null && id.isNotEmpty()) MessageDigest.getInstance("SHA-256")
                        .digest(id).joinToString("") { "%02x".format(it.toInt() and 0xff) } else null
                    // Reader callback runs off the UI thread.
                    var readError: String? = null
                    val balance = try {
                        if (readBalance && fingerprint != null) readMandiriBalance(tag) else null
                    } catch (_: TagLostException) {
                        readError = "TAG_LOST"; null
                    } catch (_: IOException) {
                        readError = "NFC_IO"; null
                    } catch (_: SecurityException) {
                        readError = "TAG_LOST"; null
                    } catch (_: Exception) {
                        readError = "NFC_IO"; null
                    }
                    handler.post {
                        if (token != generation || pending == null) return@post
                        if (fingerprint == null) {
                            finishScan("UNKNOWN_TAG", "Tag tidak memiliki identitas yang dapat dibaca.")
                        } else if (!readBalance) {
                            finishScan(value = fingerprint)
                        } else if (readError != null) {
                            finishScan(readError)
                        } else if (balance != null) {
                            finishScan(value = mapOf("fingerprint" to fingerprint, "issuer" to "Mandiri e-money", "balance" to balance))
                        } else {
                            finishScan("BALANCE_UNSUPPORTED", "Saldo kartu tidak dapat dibaca.")
                        }
                    }
                }
            }, NfcAdapter.FLAG_READER_NFC_A or NfcAdapter.FLAG_READER_NFC_B or
                NfcAdapter.FLAG_READER_NFC_F or NfcAdapter.FLAG_READER_NFC_V or
                NfcAdapter.FLAG_READER_SKIP_NDEF_CHECK, null)
            handler.postDelayed(timeout, 20000)
        } catch (_: SecurityException) {
            finishScan("NFC_PERMISSION", "Akses NFC ditolak.")
        } catch (_: Exception) {
            finishScan("SCAN_FAILED", "Pemindaian NFC gagal dimulai.")
        }
    }

    // Experimental older Mandiri purse layout. Read-only SELECT and balance
    // inquiry from public examples; never authenticate, write, or retry rejection.
    private fun readMandiriBalance(tag: Tag): Int? {
        val card = IsoDep.get(tag) ?: return null
        fun success(bytes: ByteArray): Boolean = bytes.size >= 2 &&
            (bytes[bytes.size - 2].toInt() and 255) == 0x90 &&
            (bytes.last().toInt() and 255) == 0
        return try {
            card.connect()
            card.timeout = 1500
            val selected = card.transceive(byteArrayOf(0, 0xA4.toByte(), 4, 0, 8, 0, 0, 0, 0, 0, 0, 0, 1))
            if (!success(selected)) return null
            val reply = card.transceive(byteArrayOf(0, 0xB5.toByte(), 0, 0, 10))
            if (!success(reply) || reply.size != 12) return null
            var amount = 0L
            for (i in 0..3) amount += (reply[i].toLong() and 255L) shl (8 * i)
            if (amount in 0L..2000000L) amount.toInt() else null
        } finally {
            try { card.close() } catch (_: Exception) {}
        }
    }

    private fun finishScan(code: String? = null, message: String? = null, value: Any? = null) {
        val result = pending ?: return
        pending = null
        generation++
        handler.removeCallbacks(timeout)
        try { NfcAdapter.getDefaultAdapter(this)?.disableReaderMode(this) } catch (_: Exception) {}
        if (code != null) result.error(code, message, null) else result.success(value)
    }

    override fun onPause() {
        finishScan("CANCELLED", "Pemindaian dihentikan.")
        super.onPause()
    }
}
