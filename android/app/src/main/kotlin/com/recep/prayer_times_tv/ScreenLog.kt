package com.recep.prayer_times_tv

import android.annotation.SuppressLint
import android.content.Context
import android.os.Build
import android.os.SystemClock
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Why a TV's screen went dark (owner 2026-12-24: the PEAQ turns black after a few hours). The
 * last [KEEP] times, each as "12-24 10:48/240/board": when, how many minutes after the TV was last
 * used (a key, a touch, switched on), and what it showed: the app's own rest (`rest`), the
 * `board` or another app (`other`). A TV whose own timer does it shows the same number of
 * minutes every time.
 *
 * [report] goes out with the daily ping, with the TV's model and Android's own timer. Only in
 * the copies that update themselves ([Updater.selfUpdate]): a Google Play copy notes and sends
 * nothing, so what is declared to Play stays true.
 */
object ScreenLog {
    private const val PREFS = "prayer_tv"
    private const val KEY = "screenOffs"
    private const val KEEP = 8
    private const val MINUTE_MS = 60_000L
    /** The board is paused around the moment the screen goes off, sometimes just before it. */
    private const val JUST_LEFT_MS = 5_000L

    private var usedAt = SystemClock.elapsedRealtime()
    private var inFront = false
    private var leftAt = -JUST_LEFT_MS

    /** Somebody used the TV, or it was switched on: its timer begins again. */
    fun used() {
        usedAt = SystemClock.elapsedRealtime()
    }

    fun board(front: Boolean) {
        inFront = front
        if (!front) leftAt = SystemClock.elapsedRealtime()
    }

    /** Written at once ([android.content.SharedPreferences.Editor.commit]): the power may go next. */
    @SuppressLint("ApplySharedPref")
    fun screenOff(c: Context) {
        if (!Updater.selfUpdate(c)) return
        val now = SystemClock.elapsedRealtime()
        val shown = when {
            NightRest.resting(c) -> "rest"
            inFront || now - leftAt < JUST_LEFT_MS -> "board"
            else -> "other"
        }
        val time = SimpleDateFormat("MM-dd HH:mm", Locale.US).format(Date())
        val all = entries(c) + "$time/${(now - usedAt) / MINUTE_MS}/$shown"
        prefs(c).edit().putString(KEY, all.takeLast(KEEP).joinToString(",")).commit()
    }

    fun report(c: Context, timerMs: Long): Map<String, String> {
        if (!Updater.selfUpdate(c) || !AutoStart.isTv(c)) return emptyMap()
        return mapOf(
            "model" to "${Build.MANUFACTURER} ${Build.MODEL}",
            "sleep" to "${timerMs / MINUTE_MS}",
            "off" to entries(c).joinToString(","),
        )
    }

    private fun entries(c: Context): List<String> =
        prefs(c).getString(KEY, null)?.split(",").orEmpty()

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
}
