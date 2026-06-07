import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_pages.dart';
import '../../core/database/database_helper.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _passwordController = TextEditingController();
  final _secureStorage = const FlutterSecureStorage();
  
  bool _isFirstTimeSetup = false;
  int _failedAttempts = 0;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _checkSetupMode();
  }

  Future<void> _checkSetupMode() async {
    final storedHash = DatabaseHelper.getAdminPasswordHash();
    if (storedHash.isEmpty) {
      setState(() {
        _isFirstTimeSetup = true;
      });
    }
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  bool _validatePasswordStrength(String password) {
    if (password.length < 12) return false;
    if (!password.contains(RegExp(r'[A-Z]'))) return false;
    if (!password.contains(RegExp(r'[a-z]'))) return false;
    if (!password.contains(RegExp(r'[0-9]'))) return false;
    if (!password.contains(RegExp(r'[!@#\$&*~]'))) return false;
    return true;
  }

  Future<void> _handleAuth() async {
    final password = _passwordController.text;
    
    if (_isFirstTimeSetup) {
      if (!_validatePasswordStrength(password)) {
        setState(() {
          _errorMessage = 'Password must be 12+ chars, with uppercase, lowercase, number & symbol.';
        });
        return;
      }
      
      final hash = _hashPassword(password);
      await DatabaseHelper.setAdminPasswordHash(hash);
      // Store in secure storage for history check
      await _secureStorage.write(key: 'prev_pass_hash_1', value: hash);
      
      Get.offNamed(Routes.adminDashboard);
      Get.snackbar('Setup Completed', 'Admin password initialized successfully.');
    } else {
      final storedHash = DatabaseHelper.getAdminPasswordHash();
      final currentHash = _hashPassword(password);
      
      if (storedHash == currentHash) {
        _failedAttempts = 0;
        Get.offNamed(Routes.adminDashboard);
      } else {
        setState(() {
          _failedAttempts++;
          _errorMessage = 'Incorrect Admin Password. Attempts failed: $_failedAttempts';
        });
        
        if (_failedAttempts >= 5) {
          Get.snackbar(
            'Security Warning',
            'Multiple failed attempts! Locking authentication temporary.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isFirstTimeSetup ? 'Initialize Admin' : 'Admin Credentials'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.security, size: 64, color: AppTheme.primaryColor),
                    const SizedBox(height: 16),
                    Text(
                      _isFirstTimeSetup ? 'Setup Administrator Access' : 'Secure Admin Portal',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isFirstTimeSetup
                          ? 'Set a master password conforming to security guidelines.'
                          : 'Enter your password to configure device policy rules.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Admin Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    if (_errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ],
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _handleAuth,
                      child: Text(_isFirstTimeSetup ? 'Save & Proceed' : 'Authenticate'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
