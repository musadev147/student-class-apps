package com.example.kiosk.settings

import androidx.room.Database
import androidx.room.RoomDatabase

@Database(entities = [SettingsEntity::class], version = 1, exportSchema = false)
abstract class KioskDatabase : RoomDatabase() {
    abstract fun settingsDao(): SettingsDao
}
