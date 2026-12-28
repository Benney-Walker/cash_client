package com.bynexlabs.cash_client

import android.annotation.SuppressLint
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

private const val DEVICE_CHANNEL = "com.bynexlabs.cash_client/device"

// The company backend accepts device names of up to 255 characters.
private const val MAX_DEVICE_NAME_LENGTH = 255

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "androidId" -> sendAndroidId(result)
                    "deviceName" -> sendDeviceName(result)
                    else -> result.notImplemented()
                }
            }
    }

    // The phone's own device ID, sent at collector sign-in and refresh: the backend registers
    // one phone per collector (owner decision 2026-11-23, D36). ANDROID_ID needs no permission;
    // on Android 8+ it's fixed per signing key, user and phone, so it survives reinstalling the
    // app but differs on another phone.
    private fun sendAndroidId(result: MethodChannel.Result) {
        @SuppressLint("HardwareIds")
        val id = Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID)
        if (id.isNullOrBlank()) {
            result.error("unavailable", "No device ID on this phone", null)
        } else {
            result.success(id)
        }
    }

    // The maker and model, e.g. "samsung SM-A155F", sent when the phone is set up and shown to
    // Bynex Labs staff in the credit union's device list (Ben, 23 Dec 2026). Fixed for the phone,
    // unlike the name its owner can change in Settings.
    private fun sendDeviceName(result: MethodChannel.Result) {
        val name = "${Build.MANUFACTURER} ${Build.MODEL}".trim()
        if (name.isBlank()) {
            result.error("unavailable", "No maker or model on this phone", null)
        } else {
            result.success(name.take(MAX_DEVICE_NAME_LENGTH))
        }
    }
}
