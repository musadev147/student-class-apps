package com.example.kiosk.admin

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.kiosk.settings.SettingsEntity
import com.example.kiosk.settings.SettingsRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.flow.MutableStateFlow
import kotlinx.flow.StateFlow
import kotlinx.flow.asStateFlow
import kotlinx.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class AdminViewModel @Inject constructor(
    private val repository: SettingsRepository
) : ViewModel() {

    private val _settingsState = MutableStateFlow(SettingsEntity())
    val settingsState: StateFlow<SettingsEntity> = _settingsState.asStateFlow()

    init {
        loadSettings()
    }

    private fun loadSettings() {
        viewModelScope.launch {
            _settingsState.value = repository.getSettings()
        }
    }

    fun updateLearningAppPackage(packageName: String) {
        viewModelScope.launch {
            val updated = _settingsState.value.copy(learningAppPackage = packageName)
            repository.updateSettings(updated)
            _settingsState.value = updated
        }
    }

    fun updatePassword(passwordHash: String) {
        viewModelScope.launch {
            val updated = _settingsState.value.copy(
                adminPasswordHash = passwordHash,
                lastPasswordChangeTimestamp = System.currentTimeMillis()
            )
            repository.updateSettings(updated)
            _settingsState.value = updated
        }
    }

    fun setUpdatePolicy(policy: String) {
        viewModelScope.launch {
            val updated = _settingsState.value.copy(updatePolicy = policy)
            repository.updateSettings(updated)
            _settingsState.value = updated
        }
    }
}
