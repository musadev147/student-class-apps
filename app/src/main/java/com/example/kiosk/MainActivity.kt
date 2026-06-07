package com.example.kiosk

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.GestureDetector
import android.view.MotionEvent
import android.view.WindowManager
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.viewModels
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.input.pointer.pointerInput
import com.example.kiosk.admin.AdminDashboardActivity
import com.example.kiosk.admin.AdminViewModel
import com.example.kiosk.service.MonitoringService
import com.example.kiosk.ui.theme.KioskTheme
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class MainActivity : ComponentActivity() {

    private val viewModel: AdminViewModel by viewModels()
    private lateinit var kioskManager: KioskManager

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        kioskManager = KioskManager(this)

        // Prevent screenshots and recording on the kiosk background
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )

        setContent {
            KioskTheme {
                Surface(
                    modifier = Modifier.fillMaxSize(),
                    color = MaterialTheme.colorScheme.background
                ) {
                    val settings by viewModel.settingsState.collectAsState()

                    // Enable kiosk constraints & Launch learning application
                    LaunchedEffect(settings.learningAppPackage) {
                        kioskManager.enableKioskMode(settings.learningAppPackage)
                        launchLearningApp(settings.learningAppPackage)
                        startMonitoringService(settings.learningAppPackage)
                    }

                    // Hidden multi-tap gesture detection area (e.g. 5 taps opens admin)
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .pointerInput(Unit) {
                                detectTapGestures(
                                    onTap = {
                                        // Simple tap, can be expanded to multi-tap tracker
                                    },
                                    onDoubleTap = {
                                        // Open admin panel on double tap
                                        openAdminDashboard()
                                    }
                                )
                            },
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = "Learning Launcher Active\nDouble Tap to Open Admin Menu",
                            style = MaterialTheme.typography.bodyLarge
                        )
                    }
                }
            }
        }
    }

    private fun launchLearningApp(packageName: String) {
        val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
        if (launchIntent != null) {
            startActivity(launchIntent)
        } else {
            Toast.makeText(this, "Target application $packageName not installed", Toast.LENGTH_LONG).show()
        }
    }

    private fun startMonitoringService(packageName: String) {
        val serviceIntent = Intent(this, MonitoringService::class.java).apply {
            putExtra("TARGET_PACKAGE", packageName)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(serviceIntent)
        } else {
            startService(serviceIntent)
        }
    }

    private fun openAdminDashboard() {
        val intent = Intent(this, AdminDashboardActivity::class.java)
        startActivity(intent)
    }

    override fun onResume() {
        super.onResume()
        // If app comes back to foreground, re-verify Lock Task Mode is locked
        if (kioskManager.isDeviceOwner()) {
            startLockTask()
        }
    }
}
