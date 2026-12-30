package com.recep.prayer_times_tv

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

/**
 * Tiny always-on service whose only job is to hear "screen on" (which cannot
 * be declared in the manifest) and bring the board to the front, and to note
 * "screen off" ([ScreenLog]). No timers, no polling: it sleeps until the
 * system delivers those broadcasts.
 */
class WatchService : Service() {
    private var receiver: BroadcastReceiver? = null

    override fun onCreate() {
        super.onCreate()
        if (!goForeground()) {
            stopSelf()
            return
        }
        val r = object : BroadcastReceiver() {
            override fun onReceive(c: Context, i: Intent) {
                when (i.action) {
                    Intent.ACTION_SCREEN_ON -> {
                        ScreenLog.used()
                        AutoStart.openBoard(c)
                    }
                    Intent.ACTION_SCREEN_OFF -> ScreenLog.screenOff(c)
                    // Some TVs switch themselves off altogether, without "screen off" before it.
                    Intent.ACTION_SHUTDOWN ->
                        if (c.getSystemService(PowerManager::class.java)?.isInteractive == true) ScreenLog.screenOff(c)
                }
            }
        }
        val filter = IntentFilter(Intent.ACTION_SCREEN_ON).apply { 
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_SHUTDOWN)
        }
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(r, filter, Context.RECEIVER_NOT_EXPORTED)
        else registerReceiver(r, filter)
        receiver = r
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!AutoStart.enabled(this)) {
            stopSelf()
            return START_NOT_STICKY
        }
        goForeground() // re-post so a language change shows up
        return START_STICKY
    }

    override fun onDestroy() {
        receiver?.let { try { unregisterReceiver(it) } catch (_: Exception) {} }
        receiver = null
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun goForeground(): Boolean = try {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(CHANNEL, AutoStart.text(this, "watchChannel", "Auto start"), NotificationManager.IMPORTANCE_MIN)
            )
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val n = builder
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle(getString(R.string.app_name))
            .setContentText(AutoStart.text(this, "watchNotice", "Opens the prayer times board when the TV turns on"))
            .setOngoing(true)
            .build()
        if (Build.VERSION.SDK_INT >= 34) startForeground(1, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        else startForeground(1, n)
        true
    } catch (_: Exception) {
        false
    }

    private companion object {
        const val CHANNEL = "watch"
    }
}
