package com.example.moneyflow

import android.nfc.NfcAdapter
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
                    "scan" -> scan(result)
                    "cancel" -> {
                        finishScan("CANCELLED", "Pemindaian dibatalkan.")
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun scan(result: MethodChannel.Result) {
        val adapter = NfcAdapter.getDefaultAdapter(this)
        if (adapter == null || !adapter.isEnabled) {
            result.error("UNAVAILABLE", "Aktifkan NFC atau gunakan perangkat yang mendukung NFC.", null)
            return
        }
        if (pending != null) {
            result.error("BUSY", "Pemindaian sedang berjalan.", null)
            return
        }
        pending = result
        val token = ++generation
        try {
            adapter.enableReaderMode(this, { tag ->
                val id = tag.id
                handler.post {
                    if (token != generation || pending == null) return@post
                    if (id != null && id.isNotEmpty()) {
                        val fingerprint = MessageDigest.getInstance("SHA-256")
                            .digest(id).joinToString("") { "%02x".format(it.toInt() and 0xff) }
                        finishScan(value = fingerprint)
                    } else {
                        finishScan("UNKNOWN_TAG", "Tag tidak memiliki identitas yang dapat dibaca.")
                    }
                }
            }, NfcAdapter.FLAG_READER_NFC_A or NfcAdapter.FLAG_READER_NFC_B or
                NfcAdapter.FLAG_READER_NFC_F or NfcAdapter.FLAG_READER_NFC_V or
                NfcAdapter.FLAG_READER_SKIP_NDEF_CHECK, null)
            handler.postDelayed(timeout, 20000)
        } catch (e: Exception) {
            finishScan("SCAN_FAILED", "Pemindaian NFC gagal dimulai.")
        }
    }

    private fun finishScan(code: String? = null, message: String? = null, value: String? = null) {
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
