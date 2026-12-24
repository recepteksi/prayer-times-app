package com.recep.prayer_times_tv

import android.app.Application
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.PowerManager
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowLooper
import org.robolectric.shadows.ShadowSystemClock
import java.time.Duration

/** The PEAQ went black after a few hours and nothing told why (owner, 2026-12-24). */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [28, 30, 34], application = Application::class)
class ScreenLogTest {
    private val app: Application get() = RuntimeEnvironment.getApplication()
    private val power get() = app.getSystemService(PowerManager::class.java)
    private val prefs get() = app.getSharedPreferences("prayer_tv", Context.MODE_PRIVATE)

    @Before
    fun aTelevisionInstalledFromUsb() {
        shadowOf(app.packageManager).setSystemFeature(PackageManager.FEATURE_LEANBACK, true)
        shadowOf(app.packageManager).setSystemFeature(PackageManager.FEATURE_TOUCHSCREEN, false)
        shadowOf(power).turnScreenOn(true)
        ScreenLog.used()
        ScreenLog.board(true)
    }

    private fun hours(n: Long) = ShadowSystemClock.advanceBy(Duration.ofHours(n))

    private fun report() = ScreenLog.report(app, 0)

    /** Every note without its date and time. */
    private fun noted() = report().getValue("off").split(",").filter { it.isNotEmpty() }.map {
        assertTrue(it, Regex("""\d\d-\d\d \d\d:\d\d/\d+/[a-z]+""").matches(it))
        it.substringAfter("/")
    }

    @Test
    fun `the TV's own timer - four hours after the last key, the board in front`() {
        hours(1)
        ScreenLog.used()
        hours(4)
        ScreenLog.screenOff(app)
        assertEquals(listOf("240/board"), noted())
    }

    @Test
    fun `the app's rest and another app are told apart from it`() {
        prefs.edit().putBoolean("resting", true).commit()
        ScreenLog.screenOff(app)
        prefs.edit().putBoolean("resting", false).commit()
        ScreenLog.board(false) // paused by the screen going off
        ScreenLog.screenOff(app)
        ShadowSystemClock.advanceBy(Duration.ofSeconds(6))
        ScreenLog.screenOff(app)
        assertEquals(listOf("0/rest", "0/board", "0/other"), noted())
    }

    @Test
    fun `only the last eight are kept, and they fit the site's 200 letters`() {
        repeat(12) {
            ScreenLog.used()
            hours(it.toLong())
            ScreenLog.screenOff(app)
        }
        assertEquals((4..11).map { "${it * 60}/board" }, noted())
        assertTrue(report().getValue("off").length <= 200)
    }

    @Test
    fun `the TV's model and its own timer go with it`() {
        val r = ScreenLog.report(app, 4 * 3_600_000L)
        assertEquals("240", r["sleep"])
        assertTrue(r.getValue("model").isNotBlank())
        assertEquals("", r["off"])
    }

    @Test
    @Suppress("DEPRECATION")
    fun `a Google Play copy notes nothing and sends nothing`() {
        val play = "com.android.vending"
        app.packageManager.setInstallerPackageName(app.packageName, play)
        if (Build.VERSION.SDK_INT >= 30) {
            shadowOf(app.packageManager).setInstallSourceInfo(app.packageName, play, play)
        }
        ScreenLog.screenOff(app)
        assertEquals(emptyMap<String, String>(), report())
        assertEquals(null, prefs.getString("screenOffs", null))
    }

    @Test
    fun `a phone sends nothing`() {
        shadowOf(app.packageManager).setSystemFeature(PackageManager.FEATURE_LEANBACK, false)
        shadowOf(app.packageManager).setSystemFeature(PackageManager.FEATURE_TOUCHSCREEN, true)
        assertEquals(emptyMap<String, String>(), report())
    }

    @Test
    fun `the watcher hears the screen go off, on again, and the TV shutting down`() {
        val service = Robolectric.buildService(WatchService::class.java).create()
        // Sends "screen on" and "screen off" like the system.
        fun screen(on: Boolean) {
            shadowOf(power).turnScreenOn(on)
            ShadowLooper.idleMainLooper()
        }
        fun shutDown() {
            app.sendBroadcast(Intent(Intent.ACTION_SHUTDOWN))
            ShadowLooper.idleMainLooper()
        }
        hours(4)
        screen(false)
        shutDown() // already dark: noted once
        assertEquals(listOf("240/board"), noted())
        hours(2)
        screen(true) // counts as use
        hours(3)
        shutDown()
        assertEquals(listOf("240/board", "180/board"), noted())
        service.destroy()
    }
}
