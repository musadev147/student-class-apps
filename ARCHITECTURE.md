# Kiosk Architecture

The application operates as a secure launcher that controls the system UI, locks down options, and runs a monitoring system to force users back into the education application.

```mermaid
graph TD
    A[BootReceiver] -->|Starts on System Boot| B(SplashActivity)
    B -->|Timer 4s| C(MainActivity)
    C -->|Binds Device Owner| D[KioskManager]
    D -->|Configures Lock Task Mode| E[DevicePolicyManager]
    C -->|Spawns| F[MonitoringService]
    F -->|Polled Foreground Watcher| G[Target Learning App]
    G -->|User Exits| F
    F -->|Re-launch intent| G
    C -.->|Hidden Gesture/Password| H[AdminDashboardActivity]
    H -->|Modifies Settings| I[(Room Database)]
```
