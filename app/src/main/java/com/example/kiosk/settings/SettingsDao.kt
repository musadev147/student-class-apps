package com.example.kiosk.settings

import androidx.room.*

@Dao
interface SettingsDao {
    @Query("SELECT * FROM kiosk_settings WHERE id = 1 LIMIT 1")
    suspend fun getSettings(): SettingsEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertOrUpdateSettings(settings: SettingsEntity)
}
