package com.example.kiosk.admin

import java.security.MessageDigest

object PasswordManager {

    /**
     * Requirements:
     * - Minimum 8 characters
     * - Uppercase letter
     * - Lowercase letter
     * - Number
     * - Special character
     */
    fun validatePasswordStrength(password: String): Boolean {
        if (password.length < 8) return false
        val hasUpper = password.any { it.isUpperCase() }
        val hasLower = password.any { it.isLowerCase() }
        val hasDigit = password.any { it.isDigit() }
        val hasSpecial = password.any { !it.isLetterOrDigit() }
        return hasUpper && hasLower && hasDigit && hasSpecial
    }

    /**
     * Hashes password to SHA-256 string for secure storage.
     */
    fun hashPassword(password: String): String {
        val bytes = MessageDigest.getInstance("SHA-256").digest(password.toByteArray())
        return bytes.joinToString("") { "%02x".format(it) }
    }

    /**
     * Checks if password matches stored hash.
     */
    fun verifyPassword(password: String, storedHash: String): Boolean {
        return hashPassword(password) == storedHash
    }
}
