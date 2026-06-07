package com.example.kiosk.settings

import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class SettingsRepository @Inject constructor(private val settingsDao: SettingsDao) {

    suspend fun getSettings(): SettingsEntity {
        return settingsDao.getSettings() ?: SettingsEntity().also {
            settingsDao.insertOrUpdateSettings(it)
        }
    }

    suspend fun updateSettings(settings: SettingsEntity) {
        settingsDao.insertOrUpdateSettings(settings)
    }
}
