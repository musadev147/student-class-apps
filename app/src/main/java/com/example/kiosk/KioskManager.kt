package com.example.kiosk

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.os.UserManager
import android.util.Log

class KioskManager(private val context: Context) {

    private val dpm = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
    private val adminComponent = ComponentName(context, KioskDeviceAdminReceiver::class.java)

    /**
     * Helper to check if Device Owner is active.
     */
    fun isDeviceOwner(): Boolean {
        return dpm.isDeviceOwnerApp(context.packageName)
    }

    /**
     * Configures the full set of Kiosk policies once Device Owner is active.
     */
    fun enableKioskMode(learningAppPackage: String) {
        if (!isDeviceOwner()) {
            Log.w("KioskManager", "Cannot enable kiosk: App is not Device Owner.")
            return
        }

        try {
            // 1. Enable Lock Task Mode for this app and the target learning app
            val packages = arrayOf(context.packageName, learningAppPackage)
            dpm.setLockTaskPackages(adminComponent, packages)

            // 2. Prevent App Installation/Uninstallation and Factory Reset
            dpm.addUserRestriction(adminComponent, UserManager.DISALLOW_INSTALL_APPS)
            dpm.addUserRestriction(adminComponent, UserManager.DISALLOW_UNINSTALL_APPS)
            dpm.addUserRestriction(adminComponent, UserManager.DISALLOW_FACTORY_RESET)
            dpm.addUserRestriction(adminComponent, UserManager.DISALLOW_SAFE_BOOT)
            dpm.addUserRestriction(adminComponent, UserManager.DISALLOW_MOUNT_PHYSICAL_MEDIA)
            dpm.addUserRestriction(adminComponent, UserManager.DISALLOW_DEBUGGING_FEATURES)
            dpm.addUserRestriction(adminComponent, UserManager.DISALLOW_MODIFY_ACCOUNTS)

            // 3. Disable keyguard and status bar/notifications
            dpm.setKeyguardDisabled(adminComponent, true)
            dpm.setStatusBarDisabled(adminComponent, true)

            Log.i("KioskManager", "Kiosk mode policies successfully applied")
        } catch (e: Exception) {
            Log.e("KioskManager", "Error applying kiosk policies", e)
        }
    }

    /**
     * Disable restrictions if admin requests to exit kiosk mode.
     */
    fun disableKioskMode() {
        if (!isDeviceOwner()) return
        try {
            dpm.setLockTaskPackages(adminComponent, emptyArray())
            dpm.clearUserRestriction(adminComponent, UserManager.DISALLOW_INSTALL_APPS)
            dpm.clearUserRestriction(adminComponent, UserManager.DISALLOW_UNINSTALL_APPS)
            dpm.clearUserRestriction(adminComponent, UserManager.DISALLOW_FACTORY_RESET)
            dpm.clearUserRestriction(adminComponent, UserManager.DISALLOW_SAFE_BOOT)
            dpm.clearUserRestriction(adminComponent, UserManager.DISALLOW_DEBUGGING_FEATURES)
            dpm.clearUserRestriction(adminComponent, UserManager.DISALLOW_MODIFY_ACCOUNTS)
            dpm.setKeyguardDisabled(adminComponent, false)
            dpm.setStatusBarDisabled(adminComponent, false)
            Log.i("KioskManager", "Kiosk mode policies cleared")
        } catch (e: Exception) {
            Log.e("KioskManager", "Error clearing kiosk policies", e)
        }
    }
}
