package com.example.kiosk.admin

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.viewModels
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import com.example.kiosk.KioskManager
import com.example.kiosk.ui.theme.KioskTheme
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class AdminDashboardActivity : ComponentActivity() {

    private val viewModel: AdminViewModel by viewModels()
    private lateinit var kioskManager: KioskManager

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        kioskManager = KioskManager(this)

        // Disable screenshots and screen recording on this screen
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
                    var isAuthenticated by remember { mutableStateOf(false) }

                    if (!isAuthenticated) {
                        PasswordScreen(
                            storedHash = settings.adminPasswordHash,
                            onAuthenticated = { isAuthenticated = true },
                            onCancel = { finish() }
                        )
                    } else {
                        AdminDashboardContent(
                            kioskManager = kioskManager,
                            learningAppPackage = settings.learningAppPackage,
                            updatePolicy = settings.updatePolicy,
                            onSavePackage = { pkg -> viewModel.updateLearningAppPackage(pkg) },
                            onSaveUpdatePolicy = { policy -> viewModel.setUpdatePolicy(policy) },
                            onExitKiosk = {
                                kioskManager.disableKioskMode()
                                finish()
                            }
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun PasswordScreen(
    storedHash: String,
    onAuthenticated: () -> Unit,
    onCancel: () -> Unit
) {
    var password by remember { mutableStateOf("") }
    var errorText by remember { mutableStateOf("") }
    var showSetupMode by remember { mutableStateOf(storedHash.isEmpty()) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(24.dp),
        verticalArrangement = Arrangement.Center,
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Text(
            text = if (showSetupMode) "Setup Admin Password" else "Enter Admin Password",
            style = MaterialTheme.typography.headlineMedium
        )
        Spacer(modifier = Modifier.height(16.dp))

        OutlinedTextField(
            value = password,
            onValueChange = { password = it },
            label = { Text("Password") },
            visualTransformation = PasswordVisualTransformation(),
            modifier = Modifier.fillMaxWidth()
        )

        if (errorText.isNotEmpty()) {
            Spacer(modifier = Modifier.height(8.dp))
            Text(errorText, color = MaterialTheme.colorScheme.error)
        }

        Spacer(modifier = Modifier.height(24.dp))

        Button(
            onClick = {
                if (showSetupMode) {
                    if (PasswordManager.validatePasswordStrength(password)) {
                        val newHash = PasswordManager.hashPassword(password)
                        onAuthenticated()
                    } else {
                        errorText = "Password must be 8+ chars, with Uppercase, Lowercase, Number & Special Char."
                    }
                } else {
                    if (PasswordManager.verifyPassword(password, storedHash)) {
                        onAuthenticated()
                    } else {
                        errorText = "Invalid password. Access denied."
                    }
                }
            },
            modifier = Modifier.fillMaxWidth()
        ) {
            Text(if (showSetupMode) "Save & Enter" else "Authenticate")
        }

        Spacer(modifier = Modifier.height(8.dp))

        TextButton(onClick = onCancel, modifier = Modifier.fillMaxWidth()) {
            Text("Cancel")
        }
    }
}

@Composable
fun AdminDashboardContent(
    kioskManager: KioskManager,
    learningAppPackage: String,
    updatePolicy: String,
    onSavePackage: (String) -> Unit,
    onSaveUpdatePolicy: (String) -> Unit,
    onExitKiosk: () -> Unit
) {
    val context = LocalContext.current
    var packageText by remember { mutableStateOf(learningAppPackage) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(24.dp)
            .selectableGroup(),
        verticalArrangement = Arrangement.Top,
        horizontalAlignment = Alignment.Start
    ) {
        Text("Admin Configuration Panel", style = MaterialTheme.typography.headlineMedium)
        Spacer(modifier = Modifier.height(24.dp))

        OutlinedTextField(
            value = packageText,
            onValueChange = { packageText = it },
            label = { Text("Target App Package Name") },
            modifier = Modifier.fillMaxWidth()
        )
        Spacer(modifier = Modifier.height(8.dp))

        Button(
            onClick = {
                onSavePackage(packageText)
                kioskManager.enableKioskMode(packageText)
                Toast.makeText(context, "Settings saved!", Toast.LENGTH_SHORT).show()
            },
            modifier = Modifier.fillMaxWidth()
        ) {
            Text("Update App Package")
        }

        Spacer(modifier = Modifier.height(24.dp))
        Text("Update Policy", style = MaterialTheme.typography.titleMedium)

        val options = listOf("AUTOMATIC", "MANUAL", "SCHEDULED")
        options.forEach { option ->
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(48.dp)
                    .selectable(
                        selected = (option == updatePolicy),
                        onClick = { onSaveUpdatePolicy(option) },
                        role = Role.RadioButton
                    ),
                verticalAlignment = Alignment.CenterVertically
            ) {
                RadioButton(
                    selected = (option == updatePolicy),
                    onClick = null
                )
                Text(
                    text = option,
                    modifier = Modifier.padding(start = 16.dp)
                )
            }
        }

        Spacer(modifier = Modifier.height(24.dp))

        // Open Wi-Fi system setup manually
        Button(
            onClick = {
                val intent = Intent(Settings.ACTION_WIFI_SETTINGS).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                context.startActivity(intent)
            },
            modifier = Modifier.fillMaxWidth()
        ) {
            Text("Manage Wi-Fi")
        }

        Spacer(modifier = Modifier.height(8.dp))

        // Manage Brightness Setup
        Button(
            onClick = {
                val intent = Intent(Settings.ACTION_DISPLAY_SETTINGS).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                context.startActivity(intent)
            },
            modifier = Modifier.fillMaxWidth()
        ) {
            Text("Manage Brightness / Display")
        }

        Spacer(modifier = Modifier.height(24.dp))

        Button(
            onClick = onExitKiosk,
            colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.error),
            modifier = Modifier.fillMaxWidth()
        ) {
            Text("De-provision & Exit Kiosk")
        }
    }
}
