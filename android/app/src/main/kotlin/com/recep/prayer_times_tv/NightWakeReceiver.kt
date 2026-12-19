package com.recep.prayer_times_tv

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** The morning alarm of [NightRest]: wake the screen, bring the board back. */
class NightWakeReceiver : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        NightRest.wakeScreen(c)
        AutoStart.openBoard(c, wake = true)
    }
}
