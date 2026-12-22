package com.recep.prayer_times_tv

import android.app.Activity
import android.app.admin.DeviceAdminReceiver
import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager

/**
 * Lets the night rest switch the TV's screen off for real (owner 2026-12-21: the rest did not
 * work and the TV got hot). Without it the rest only shows a black screen and waits for the TV's
 * own sleep timer, which most TVs (the PEAQ too) do not have or keep at "never": the backlight
 * stayed on all night.
 *
 * Android lets an ordinary app switch the screen off only as a device administrator with the
 * single "lock the screen" power (res/xml/screen_off_admin.xml). The owner allows it once on the
 * TV ([ask], Android's own "Activate" screen, shown when a rest is chosen in the menu);
 * [release] gives the power back when no rest is chosen, so the app uninstalls normally again.
 * [available] is false in the Google Play build (src/play/AndroidManifest.xml removes this
 * receiver) and on firmware without device administrators.
 */
class ScreenOffAdmin : DeviceAdminReceiver() {
    companion object {
        private fun component(c: Context) = ComponentName(c, ScreenOffAdmin::class.java)

        private fun dpm(c: Context): DevicePolicyManager? =
            c.getSystemService(DevicePolicyManager::class.java)

        fun available(c: Context): Boolean = try {
            c.packageManager.getReceiverInfo(component(c), 0)
            c.packageManager.hasSystemFeature(PackageManager.FEATURE_DEVICE_ADMIN) && dpm(c) != null
        } catch (_: Exception) {
            false
        }

        fun active(c: Context): Boolean = try {
            available(c) && dpm(c)?.isAdminActive(component(c)) == true
        } catch (_: Exception) {
            false
        }

        /** A rest could switch the screen off, but nobody allowed it on this TV yet. */
        fun missing(c: Context): Boolean = available(c) && !active(c)

        /** Android's "Activate device admin app?" screen; nothing when already active or unavailable. */
        fun ask(a: Activity): Boolean {
            if (!available(a) || active(a)) return false
            return try {
                a.startActivity(
                    Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN)
                        .putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, component(a))
                        .putExtra(
                            DevicePolicyManager.EXTRA_ADD_EXPLANATION,
                            AutoStart.text(
                                a,
                                "screenOffExplain",
                                "Lets the night rest switch the screen off and back on at the set time.",
                            ),
                        )
                )
                true
            } catch (_: Exception) {
                false // Firmware without the screen: the rest stays a black screen.
            }
        }

        fun release(c: Context) {
            try {
                if (active(c)) dpm(c)?.removeActiveAdmin(component(c))
            } catch (_: Exception) {}
        }

        /** Switches the screen off now; false when the power was not given. */
        fun screenOff(c: Context): Boolean = try {
            if (active(c)) {
                dpm(c)?.lockNow()
                true
            } else {
                false
            }
        } catch (_: Exception) {
            false
        }
    }
}
