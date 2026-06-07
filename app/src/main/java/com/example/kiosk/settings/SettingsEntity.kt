package com.example.kiosk.settings

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "kiosk_settings")
data class SettingsEntity(
    @PrimaryKey val id: Int = 1,
    val learningAppPackage: String = "com.example.learning",
    val adminPasswordHash: String = "", // SHA-256 hashed password
    val lockTaskEnabled: Boolean = true,
    val updatePolicy: String = "AUTOMATIC", // AUTOMATIC, MANUAL, SCHEDULED
    val lastPasswordChangeTimestamp: Long = 0L
)
