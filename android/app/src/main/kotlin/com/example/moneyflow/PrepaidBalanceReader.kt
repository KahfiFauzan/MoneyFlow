package com.example.moneyflow

// Balance-only adaptation of public parser layouts from OSP KUE Reader,
// Copyright 2026 Akmal (@muhakmal) and contributors, Apache-2.0.
// See assets/nfc-reader-license.txt. No authentication, transaction history,
// card number, raw response logging, write, credit, debit or top-up operations.

internal fun interface BalanceChannel {
    fun exchange(command: ByteArray): ByteArray
}

internal data class BalanceRead(val amount: Int?, val stage: String, val status: String? = null)

internal object PrepaidBalanceReader {
    val issuers = setOf("Mandiri e-money", "BCA Flazz", "BRI Brizzi", "BNI TapCash")
    private const val MAX_BALANCE = 2_000_000L

    private fun bytes(vararg values: Int) = ByteArray(values.size) { values[it].toByte() }
    private fun status(reply: ByteArray): String? {
        if (reply.size < 2) return null
        return "%02X%02X".format(reply[reply.size - 2].toInt() and 255, reply.last().toInt() and 255)
    }
    private fun ok(reply: ByteArray, vararg allowed: String) = status(reply) in allowed
    private fun payloadLength(reply: ByteArray) = (reply.size - 2).coerceAtLeast(0)
    private fun fail(stage: String, reply: ByteArray? = null) = BalanceRead(null, stage, reply?.let(::status))
    private fun amount(reply: ByteArray, offset: Int, count: Int, little: Boolean, stage: String): BalanceRead {
        if (payloadLength(reply) < offset + count) return fail(stage + "_LENGTH", reply)
        var value = 0L
        for (i in 0 until count) {
            val shift = if (little) 8 * i else 8 * (count - i - 1)
            value = value or ((reply[offset + i].toLong() and 255L) shl shift)
        }
        return if (value in 0L..MAX_BALANCE) BalanceRead(value.toInt(), stage, status(reply))
            else fail(stage + "_RANGE", reply)
    }
    private fun select(channel: BalanceChannel, aid: ByteArray, le: Boolean = true): ByteArray {
        val command = bytes(0, 0xA4, 4, 0, aid.size) + aid
        return channel.exchange(if (le) command + bytes(0) else command)
    }
    // Only a missing object or wrong command format permits a read-only alternate.
    // Security/access rejections, malformed replies and transport errors stop.
    private fun alternateAllowed(reply: ByteArray) =
        status(reply) in setOf("6A82", "6A83", "6A86", "6D00", "6700")

    fun read(issuer: String, channel: BalanceChannel): BalanceRead = when (issuer) {
        "Mandiri e-money" -> mandiri(channel)
        "BCA Flazz" -> flazz(channel)
        "BRI Brizzi" -> brizzi(channel)
        "BNI TapCash" -> tapcash(channel)
        else -> fail("ISSUER_UNSUPPORTED")
    }

    private fun mandiri(channel: BalanceChannel): BalanceRead {
        val modern = bytes(0xA0, 0, 0, 0, 0x18, 0x30, 0, 1)
        val legacy = bytes(0, 0, 0, 0, 0, 0, 0, 1)
        var selected = select(channel, modern)
        if (ok(selected, "9000", "9100")) {
            val record = channel.exchange(bytes(0, 0xB2, 1, 4, 0))
            if (ok(record, "9000")) return amount(record, 12, 4, false, "MANDIRI_RECORD")
            if (!alternateAllowed(record)) return fail("MANDIRI_RECORD", record)
            val direct = channel.exchange(bytes(0, 0xB5, 0, 0, 10))
            if (!ok(direct, "9000", "9100")) return fail("MANDIRI_BALANCE", direct)
            return amount(direct, 0, 4, true, "MANDIRI_BALANCE")
        }
        if (!alternateAllowed(selected)) return fail("MANDIRI_SELECT", selected)
        selected = select(channel, legacy, le = false)
        if (status(selected) == "6700") selected = select(channel, legacy)
        if (!ok(selected, "9000", "9100")) return fail("MANDIRI_SELECT", selected)
        val direct = channel.exchange(bytes(0, 0xB5, 0, 0, 10))
        if (!ok(direct, "9000", "9100")) return fail("MANDIRI_BALANCE", direct)
        return amount(direct, 0, 4, true, "MANDIRI_BALANCE")
    }

    private fun brizzi(channel: BalanceChannel): BalanceRead {
        val selected = channel.exchange(bytes(0x90, 0x5A, 0, 0, 3, 1, 0, 0, 0))
        if (!ok(selected, "9100", "9000")) return fail("BRIZZI_SELECT", selected)
        val reply = channel.exchange(bytes(0x90, 0x6C, 0, 0, 1, 0, 0))
        if (!ok(reply, "9100")) return fail("BRIZZI_BALANCE", reply)
        if (payloadLength(reply) != 4) return fail("BRIZZI_BALANCE_LENGTH", reply)
        return amount(reply, 0, 4, true, "BRIZZI_BALANCE")
    }

    private fun tapcash(channel: BalanceChannel): BalanceRead {
        val selected = select(channel, bytes(0x11, 0x22, 0x33, 0x44, 0x55, 0x66))
        if (!ok(selected, "9000")) return fail("TAPCASH_SELECT", selected)
        val reply = channel.exchange(bytes(0x90, 0x32, 3, 0, 0))
        if (!ok(reply, "9000")) return fail("TAPCASH_BALANCE", reply)
        return amount(reply, 2, 3, false, "TAPCASH_BALANCE")
    }

    private fun flazz(channel: BalanceChannel): BalanceRead {
        val selected = select(channel, bytes(0xA0, 0, 0, 0, 0x18, 0x0F, 0, 0, 1, 0x80, 1))
        if (!ok(selected, "9000")) return fail("FLAZZ_SELECT", selected)
        val file = channel.exchange(bytes(0, 0xA4, 1, 0, 2, 2, 0))
        if (!ok(file, "9000")) return fail("FLAZZ_FILE", file)
        // The public reader requires a file read before the balance inquiry.
        // Discard its payload: it is never logged, decoded or persisted.
        val ready = channel.exchange(bytes(0, 0xB0, 0x81, 0, 0x8E))
        if (!ok(ready, "9000") || payloadLength(ready) < 4) return fail("FLAZZ_READ", ready)
        val reply = channel.exchange(bytes(0x80, 0x32, 0, 3, 4, 0, 0, 0, 0))
        if (!ok(reply, "9000")) return fail("FLAZZ_BALANCE", reply)
        return amount(reply, 1, 3, false, "FLAZZ_BALANCE")
    }
}
