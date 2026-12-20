package com.recep.prayer_times_tv

import android.app.Activity
import android.util.Log
import com.google.mlkit.common.MlKitException
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.codescanner.GmsBarcodeScannerOptions
import com.google.mlkit.vision.codescanner.GmsBarcodeScanning

/**
 * Reads a TV's pairing QR with Google's code scanner, shown over the app (the
 * `scanCode` call). Answers once with "found" and the text, "cancelled" (the user
 * closed it, also with Back) or "unavailable" (no Google Play services, or the scanner is still
 * being downloaded: try again in a few seconds).
 */
object QrScanner {
    /**
     * The failures that mean "no scanner here (yet)". Any other ends the scan quietly like a
     * cancel: Back on the scanner arrives as INTERNAL (13), seen on Play services 26.42.
     */
    private val NO_SCANNER = setOf(
        MlKitException.UNAVAILABLE,
        MlKitException.CODE_SCANNER_UNAVAILABLE,
        MlKitException.CODE_SCANNER_CAMERA_PERMISSION_NOT_GRANTED,
        MlKitException.CODE_SCANNER_APP_NAME_UNAVAILABLE,
        MlKitException.CODE_SCANNER_PIPELINE_INITIALIZATION_ERROR,
        MlKitException.CODE_SCANNER_GOOGLE_PLAY_SERVICES_VERSION_TOO_OLD,
    )

    fun scan(activity: Activity, done: (Map<String, Any?>) -> Unit) {
        val options = GmsBarcodeScannerOptions.Builder()
            .setBarcodeFormats(Barcode.FORMAT_QR_CODE)
            .build()
        try {
            GmsBarcodeScanning.getClient(activity, options).startScan()
                .addOnSuccessListener { done(mapOf("result" to "found", "text" to it.rawValue)) }
                .addOnCanceledListener { done(mapOf("result" to "cancelled")) }
                .addOnFailureListener {
                    val unavailable = (it as? MlKitException)?.errorCode?.let { c -> c in NO_SCANNER } ?: true
                    Log.w("QrScanner", "scan ended", it)
                    done(mapOf("result" to if (unavailable) "unavailable" else "cancelled"))
                }
        } catch (e: Exception) {
            Log.w("QrScanner", "scan failed", e)
            done(mapOf("result" to "unavailable"))
        }
    }
}
