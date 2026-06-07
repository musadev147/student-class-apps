package com.example.kiosk

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.kiosk/kiosk_channel"
    private lateinit var kioskManager: KioskManager

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        kioskManager = KioskManager(this)
        
        // Disable screen capture by default on app launch
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isDeviceOwner" -> {
                    result.success(kioskManager.isDeviceOwner())
                }
                "enableKiosk" -> {
                    if (kioskManager.isDeviceOwner()) {
                        kioskManager.enableKioskMode()
                        try {
                            startLockTask()
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("LOCK_TASK_ERROR", "Failed to start lock task", e.message)
                        }
                    } else {
                        result.success(false)
                    }
                }
                "disableKiosk" -> {
                    if (kioskManager.isDeviceOwner()) {
                        kioskManager.disableKioskMode()
                        try {
                            stopLockTask()
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("LOCK_TASK_ERROR", "Failed to stop lock task", e.message)
                        }
                    } else {
                        result.success(false)
                    }
                }
                "rebootDevice" -> {
                    if (kioskManager.isDeviceOwner()) {
                        val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
                        val adminComponent = ComponentName(this, KioskDeviceAdminReceiver::class.java)
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                dpm.reboot(adminComponent)
                                result.success(true)
                            } else {
                                result.error("API_UNSUPPORTED", "Reboot requires Android N+", null)
                            }
                        } catch (e: Exception) {
                            result.error("REBOOT_FAILED", e.message, null)
                        }
                    } else {
                        result.error("NOT_OWNER", "App is not device owner", null)
                    }
                }
                "shutdownDevice" -> {
                    // Shutdown is not directly exposed by DPM without specialized hardware APIs,
                    // but we will attempt to broadcast or inform failure/reboot alternative.
                    result.error("SHUTDOWN_UNSUPPORTED", "Native shutdown is restricted by Android OS. Use Reboot instead.", null)
                }
                "openWifiSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_WIFI_SETTINGS).apply {
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("WIFI_ERROR", e.message, null)
                    }
                }
                "setBrightness" -> {
                    val value = call.argument<Double>("value")
                    if (value != null) {
                        runOnUiThread {
                            val layoutParams = window.attributes
                            layoutParams.screenBrightness = value.toFloat()
                            window.attributes = layoutParams
                            result.success(true)
                        }
                    } else {
                        result.error("INVALID_ARGUMENT", "Brightness value is null", null)
                    }
                }
                "setSecureFlags" -> {
                    val secure = call.argument<Boolean>("secure") ?: true
                    runOnUiThread {
                        if (secure) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(true)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onResume() {
        super.onResume()
        // Force Lock Task mode if Device Owner and enabled
        if (kioskManager.isDeviceOwner()) {
            try {
                startLockTask()
            } catch (e: Exception) {
                // Ignore if not permitted yet
            }
        }
    }
}
