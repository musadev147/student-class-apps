# Enterprise Android Kiosk Mode Setup & Provisioning Guide

This guide describes how to compile the kiosk application and provision an Android device into **Device Owner** mode to enable full Lock Task constraints.

## Compilation Requirements

1. **JDK 17**
2. **Android SDK Platform 35**
3. **Gradle 8.2.2**

## Provisioning via ADB (Recommended for Development)

1. **Factory Reset** target device so it is on the initial setup screen (Welcome screen).
2. Go through setup steps but do **NOT** add any Google Accounts, screen locks, or security configurations. Stop immediately once you reach the home launcher.
3. Enable **Developer Options** and turn on **USB Debugging**.
4. Connect the device via USB to your workstation.
5. Install the compiled Kiosk application:
   ```bash
   adb install -r app/build/outputs/apk/debug/app-debug.apk
   ```
6. Set the Kiosk application as the **Device Owner** by running:
   ```bash
   adb shell dpm set-device-owner com.example.kiosk/.KioskDeviceAdminReceiver
   ```
7. Re-open or reboot the app. It will now automatically enforce all system constraints and lock the device into Kiosk mode.

## Enterprise Provisioning (Production)

For factory-scale deployment, configure the **Android Enterprise QR Code** or **Zero-Touch Provisioning** portal with the following JSON payload parameters:

```json
{
  "android.app.extra.PROVISIONING_DEVICE_ADMIN_COMPONENT_NAME": "com.example.kiosk/.KioskDeviceAdminReceiver",
  "android.app.extra.PROVISIONING_DEVICE_ADMIN_PACKAGE_DOWNLOAD_LOCATION": "https://your-domain.com/kiosk.apk",
  "android.app.extra.PROVISIONING_DEVICE_ADMIN_PACKAGE_CHECKSUM": "YOUR_APK_SHA256_CHECKSUM_BASE64"
}
```
At the welcome setup screen, tap the screen 6 times rapidly to launch the QR scanner, scan your provisioning QR, and the device will set up owner privileges automatically.
