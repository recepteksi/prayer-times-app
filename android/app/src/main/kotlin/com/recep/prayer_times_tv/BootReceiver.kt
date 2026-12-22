package com.recep.prayer_times_tv

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Cold boot or app update (remote updates also reopen the board): open the board and start listening for standby wake-ups. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        // A remote update replaced the app while the board was showing: bring it back.
        val selfUpdated = intent.action == Intent.ACTION_MY_PACKAGE_REPLACED && Updater.takeUpdatingFlag(context)
        if (intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) Updater.deleteDownloads(context)
        if (intent.action != Intent.ACTION_MY_PACKAGE_REPLACED) NightRest.restore(context)
        if (!AutoStart.enabled(context)) return
        AutoStart.startWatcher(context)
        if (intent.action != Intent.ACTION_MY_PACKAGE_REPLACED || selfUpdated) AutoStart.openBoard(context)
    }
}
