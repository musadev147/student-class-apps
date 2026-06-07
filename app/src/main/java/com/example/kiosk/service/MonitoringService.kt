package com.example.kiosk.service

import android.app.ActivityManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import androidx.core.app.NotificationCompat
import com.example.kiosk.MainActivity

class MonitoringService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private val checkInterval = 2000L // check every 2 seconds
    private var targetPackage = "com.example.learning" // default fallback

    private val monitorRunnable = object : Runnable {
        override fun run() {
            if (!isAppInForeground(targetPackage)) {
                Log.d("MonitoringService", "Target learning app not in foreground, reopening...")
                val intent = packageManager.getLaunchIntentForPackage(targetPackage)
                if (intent != null) {
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                    startActivity(intent)
                } else {
                    // Fallback to launcher main activity if app isn't installed or accessible
                    val mainIntent = Intent(applicationContext, MainActivity::class.java).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    startActivity(mainIntent)
                }
            }
            handler.postDelayed(this, checkInterval)
        }
    }

    override fun onCreate() {
        super.onCreate()
        startForegroundService()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val packageArg = intent?.getStringExtra("TARGET_PACKAGE")
        if (!packageArg.isNullOrEmpty()) {
            targetPackage = packageArg
        }
        handler.removeCallbacks(monitorRunnable)
        handler.post(monitorRunnable)
        return START_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacks(monitorRunnable)
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun isAppInForeground(packageName: String): Boolean {
        val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            val appTasks = activityManager.appTasks
            for (task in appTasks) {
                val taskInfo = task.taskInfo
                if (taskInfo.baseActivity?.packageName == packageName || taskInfo.topActivity?.packageName == packageName) {
                    return true
                }
            }
        }
        // Fallback for older versions or background checks
        val runningTasks = activityManager.getRunningTasks(1)
        if (runningTasks.isNotEmpty()) {
            val topActivity = runningTasks[0].topActivity
            if (topActivity?.packageName == packageName) {
                return true
            }
        }
        return false
    }

    private fun startForegroundService() {
        val channelId = "KioskMonitorChannel"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "Kiosk Monitoring Service",
                NotificationManager.IMPORTANCE_LOW
            )
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.createNotificationChannel(channel)
        }

        val notification: Notification = NotificationCompat.Builder(this, channelId)
            .setContentTitle("Kiosk Protection Active")
            .setContentText("Monitoring device usage policies.")
            .setSmallIcon(android.R.drawable.ic_secure)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(Notification.CATEGORY_SERVICE)
            .build()

        startForeground(1001, notification)
    }
}
