package com.recep.prayer_times_tv

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.os.PowerManager

/**
 * The morning alarm of [NightRest]: wake the screen, bring the board back.
 *
 * The CPU is held awake ([HOLD_MS]) while the board's launches run: they are spread over a few
 * seconds ([AutoStart.openBoard]), and with the screen off nothing else kept the TV awake once
 * [onReceive] returned, so the launches waited until someone woke the TV (2026-12-22: the TV
 * did not wake by itself).
 */
class NightWakeReceiver : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        val pending = goAsync()
        try {
            c.getSystemService(PowerManager::class.java)
                ?.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "prayer_tv:wake")
                ?.acquire(HOLD_MS)
        } catch (_: Exception) {}
        NightRest.wakeScreen(c)
        AutoStart.openBoard(c, wake = true)
        Handler(Looper.getMainLooper()).postDelayed({ pending.finish() }, FINISH_MS)
    }

    private companion object {
        /** Longer than the last launch retry and the overlay anchor (AutoStart, ~8.5 s). */
        const val HOLD_MS = 15_000L
        /** A background broadcast may run this long; the wake lock carries on after it. */
        const val FINISH_MS = 9_000L
    }
}
