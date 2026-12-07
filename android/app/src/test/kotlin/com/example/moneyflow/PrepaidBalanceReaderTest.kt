package com.example.moneyflow

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class PrepaidBalanceReaderTest {
    private class Fake(vararg rules: Pair<String,String>) : BalanceChannel {
        private val rules = rules.toMap()
        var count = 0
        override fun exchange(command: ByteArray): ByteArray {
            count++
            val key = command.joinToString("") { "%02X".format(it.toInt() and 255) }
            val reply = rules[key] ?: error("Unexpected read command")
            return reply.chunked(2).map { it.toInt(16).toByte() }.toByteArray()
        }
    }
    private val modern = "00A4040008A00000001830000100"
    private val legacy = "00A40400080000000000000001"
    private val brizzi = "905A00000301000000"
    private val tapcash = "00A404000611223344556600"
    private val flazz = "00A404000BA0000000180F000001800100"

    @Test fun mandiriModernRecord() {
        val channel = Fake(modern to "9000", "00B2010400" to ("00".repeat(12) + "0001E8489000"))
        assertEquals(125000, PrepaidBalanceReader.read("Mandiri e-money", channel).amount)
    }
    @Test fun mandiriLegacyShortReplyAndZero() {
        for ((data, value) in listOf("50C300009100" to 50000, "000000009000" to 0)) {
            val channel = Fake(modern to "6A82", legacy to "9100", "00B500000A" to data)
            assertEquals(value, PrepaidBalanceReader.read("Mandiri e-money", channel).amount)
        }
    }
    @Test fun modernFallbackToDirect() {
        val channel = Fake(modern to "9000", "00B2010400" to "6A83", "00B500000A" to "50C300009000")
        assertEquals(50000, PrepaidBalanceReader.read("Mandiri e-money", channel).amount)
    }
    @Test fun securityRejectionStops() {
        val channel = Fake(modern to "6982")
        assertNull(PrepaidBalanceReader.read("Mandiri e-money", channel).amount)
        assertEquals(1, channel.count)
    }
    @Test fun brizziReadsValue() {
        val channel = Fake(brizzi to "9100", "906C0000010000" to "50C300009100")
        assertEquals(50000, PrepaidBalanceReader.read("BRI Brizzi", channel).amount)
    }
    @Test fun tapcashReadsValueWithoutStatusBytes() {
        val channel = Fake(tapcash to "9000", "9032030000" to "000001E2409000")
        assertEquals(123456, PrepaidBalanceReader.read("BNI TapCash", channel).amount)
        val short = Fake(tapcash to "9000", "9032030000" to "0000019000")
        assertNull(PrepaidBalanceReader.read("BNI TapCash", short).amount)
    }
    @Test fun flazzReadOnlyApplet() {
        val channel = Fake(flazz to "9000", "00A40100020200" to "9000",
            "00B081008E" to "000000009000", "803200030400000000" to "0001E2409000")
        assertEquals(123456, PrepaidBalanceReader.read("BCA Flazz", channel).amount)
    }
    @Test fun badStatusAndOutOfRangeAreNotZero() {
        val invalid = Fake(brizzi to "9100", "906C0000010000" to "0000000091AE")
        assertNull(PrepaidBalanceReader.read("BRI Brizzi", invalid).amount)
        val high = Fake(modern to "6A82", legacy to "9000", "00B500000A" to "FFFFFFFF9000")
        assertNull(PrepaidBalanceReader.read("Mandiri e-money", high).amount)
        val truncated = Fake(modern to "9000", "00B2010400" to "9000")
        assertNull(PrepaidBalanceReader.read("Mandiri e-money", truncated).amount)
    }
    @Test fun unknownIssuerNeverSendsCommand() {
        val channel = Fake()
        assertNull(PrepaidBalanceReader.read("Other", channel).amount)
        assertEquals(0, channel.count)
    }
}
