import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/biometric_service.dart';

enum UserRole { admin, visitor, none }

class AuthController extends GetxController {
  // 🔐 AuthController checks the current user
  FirebaseAuth? get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (e) {
      return null; // Fallback if Firebase config is missing
    }
  }

  final Rx<UserRole> currentRole = UserRole.none.obs;
  final Rx<UserRole?> selectedLoginMode = Rx<UserRole?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Look up the "admin" or "user" role before routing to a dashboard
    _auth?.authStateChanges().listen((User? user) async {
      if (user != null) {
        try {
          final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
          if (doc.exists && doc.data()?['role'] == 'admin') {
            currentRole.value = UserRole.admin;
            _saveUserSession(UserRole.admin);
          } else {
            currentRole.value = UserRole.visitor;
            _saveUserSession(UserRole.visitor);
          }
        } catch (_) {
          currentRole.value = UserRole.visitor; // Safe default
          _saveUserSession(UserRole.visitor);
        }
      }
    });
  }

  Future<void> _saveUserSession(UserRole role) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_role', role == UserRole.admin ? 'admin' : 'visitor');
    } catch (e) {
      debugPrint('SharedPreferences save error: $e');
    }
  }

  void selectLoginMode(UserRole role) {
    selectedLoginMode.value = role;
    errorMessage.value = '';
  }

  void loginAsVisitor() {
    currentRole.value = UserRole.visitor;
    _saveUserSession(UserRole.visitor);
    Get.offAllNamed('/user_dashboard');
  }

  Future<bool> authenticateWithBiometrics(UserRole targetRole) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final bool authenticated = await BiometricService.authenticateWithBiometrics();
      if (authenticated) {
        currentRole.value = targetRole;
        await _saveUserSession(targetRole);
        isLoading.value = false;
        Get.offAllNamed(targetRole == UserRole.admin ? '/admin_dashboard' : '/user_dashboard');
        return true;
      } else {
        errorMessage.value = 'Biometric authentication failed or cancelled.';
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Biometric authentication error: $e';
      isLoading.value = false;
      return false;
    }
  }

  bool _checkFallbackCredentials(String email, String password, UserRole targetRole) {
    final cleanEmail = email.trim().toLowerCase();
    final isDemoAdmin = (cleanEmail == 'admin' || cleanEmail == 'admin@cuiwah.edu.pk' || cleanEmail == 'admin@campus.edu') && password == 'admin123';
    final isDemoUser = (cleanEmail == 'user' || cleanEmail == 'user@cuiwah.edu.pk' || cleanEmail == 'user@campus.edu') && password == 'user123';

    if (targetRole == UserRole.admin) {
      return isDemoAdmin;
    } else {
      return isDemoUser || isDemoAdmin;
    }
  }

  Future<bool> verifyCredentials(String email, String password) async {
    if (selectedLoginMode.value == null) return false;
    
    isLoading.value = true;
    errorMessage.value = '';

    try {
      if (_auth != null) {
        final cred = await _auth!.signInWithEmailAndPassword(email: email, password: password);
        
        // Check assigned role in the database ("admin" vs. "user")
        String assignedRole = 'user';
        try {
          final doc = await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).get();
          if (doc.exists) {
            assignedRole = doc.data()?['role'] ?? 'user';
          }
        } catch (e) {
          debugPrint('Firestore user role read warning: $e');
          if (email.contains('admin')) assignedRole = 'admin';
        }

        final expectedRole = selectedLoginMode.value == UserRole.admin ? 'admin' : 'user';
        
        if (assignedRole != expectedRole) {
          await _auth!.signOut();
          errorMessage.value = 'Role mismatch. Your account is registered as $assignedRole, not $expectedRole.';
          isLoading.value = false;
          return false;
        }

        currentRole.value = selectedLoginMode.value!;
        await _saveUserSession(currentRole.value);
        isLoading.value = false;
        Get.offAllNamed(currentRole.value == UserRole.admin ? '/admin_dashboard' : '/user_dashboard');
        return true;
      } else {
        throw Exception('Firebase not initialized');
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException code: ${e.code}, message: ${e.message}');

      if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
        errorMessage.value = 'Invalid email or password.';
      } else if (e.code == 'network-request-failed' || e.code == 'unreachable-host') {
        final targetRole = selectedLoginMode.value ?? UserRole.visitor;
        if (_checkFallbackCredentials(email, password, targetRole)) {
          currentRole.value = targetRole;
          await _saveUserSession(currentRole.value);
          isLoading.value = false;
          Get.offAllNamed(currentRole.value == UserRole.admin ? '/admin_dashboard' : '/user_dashboard');
          return true;
        } else {
          errorMessage.value = 'Network unreachable. For offline demo, use admin/admin123 or user/user123.';
        }
      } else {
        errorMessage.value = e.message ?? 'Authentication failed (${e.code}).';
      }
      isLoading.value = false;
      return false;
    } catch (e) {
      debugPrint('Unexpected auth exception: $e');
      final targetRole = selectedLoginMode.value ?? UserRole.visitor;
      if (_checkFallbackCredentials(email, password, targetRole)) {
        currentRole.value = targetRole;
        await _saveUserSession(currentRole.value);
        isLoading.value = false;
        Get.offAllNamed(currentRole.value == UserRole.admin ? '/admin_dashboard' : '/user_dashboard');
        return true;
      }
      errorMessage.value = 'Invalid credentials or network error.';
      isLoading.value = false;
      return false;
    }
  }

  Future<bool> signUp(String email, String password, String role) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      if (_auth != null) {
        final cred = await _auth!.createUserWithEmailAndPassword(
          email: email, 
          password: password,
        );

        // Store user role in Firestore
        try {
          await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
            'email': email,
            'role': role, // 'admin' or 'user'
            'createdAt': FieldValue.serverTimestamp(),
          });
        } catch (e) {
          debugPrint('Error saving user role to Firestore: $e');
        }

        currentRole.value = role == 'admin' ? UserRole.admin : UserRole.visitor;
        await _saveUserSession(currentRole.value);
        isLoading.value = false;
        Get.offAllNamed(currentRole.value == UserRole.admin ? '/admin_dashboard' : '/user_dashboard');
        return true;
      } else {
        throw Exception('Firebase not initialized');
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException code: ${e.code}, message: ${e.message}');

      if (e.code == 'email-already-in-use') {
        errorMessage.value = 'This email is already registered. Try signing in.';
      } else if (e.code == 'weak-password') {
        errorMessage.value = 'Password should be at least 6 characters.';
      } else if (e.code == 'invalid-email') {
        errorMessage.value = 'Please enter a valid email address.';
      } else if (e.code == 'network-request-failed') {
        // Fallback for offline demo mode
        currentRole.value = role == 'admin' ? UserRole.admin : UserRole.visitor;
        await _saveUserSession(currentRole.value);
        isLoading.value = false;
        Get.offAllNamed(currentRole.value == UserRole.admin ? '/admin_dashboard' : '/user_dashboard');
        return true;
      } else {
        errorMessage.value = e.message ?? 'Registration failed (${e.code}).';
      }
      isLoading.value = false;
      return false;
    } catch (e) {
      debugPrint('Unexpected signup exception: $e');
      // Fallback for demo without Firebase
      currentRole.value = role == 'admin' ? UserRole.admin : UserRole.visitor;
      await _saveUserSession(currentRole.value);
      isLoading.value = false;
      Get.offAllNamed(currentRole.value == UserRole.admin ? '/admin_dashboard' : '/user_dashboard');
      return true;
    }
  }

  Future<void> logout() async {
    try {
      if (_auth != null) {
        await _auth!.signOut();
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('saved_role');
    } catch (_) {}
    currentRole.value = UserRole.none;
    selectedLoginMode.value = null;
    Get.offAllNamed('/role_selection');
  }
}
