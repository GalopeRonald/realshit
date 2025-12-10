import 'dart:async';
import 'firestore_service.dart';

// --- AUTH SERVICE (Student Strict Check) ---
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  Map<String, dynamic> _currentUser = {};

  // Accessors
  Map<String, dynamic> get currentUser => _currentUser;
  static int get currentQueueNumber => 100; // Handled by UI streams

  static final List<Map<String, dynamic>> auditLogs = [
    {'action': 'Contract Deploy', 'user': 'Deployer', 'time': 'Aug 10, 08:00 AM', 'status': 'Success'},
    {'action': 'Fee Update', 'user': 'Superadmin', 'time': 'Sep 01, 09:30 AM', 'status': 'Success'},
    {'action': 'Emergency Stop', 'user': 'System', 'time': 'Sep 15, 02:15 PM', 'status': 'Failed'},
    {'action': 'Withdraw Funds', 'user': 'Superadmin', 'time': 'Oct 05, 04:00 PM', 'status': 'Success'},
  ];

  // Helper to determine role
  String getRole(String id) {
    if (id.startsWith('999')) return 'admin';
    if (id.startsWith('888')) return 'cashier';
    return 'student';
  }

  // Login (Enforcing passwords for Staff, strict existence check for Students)
  Future<bool> login(String id, String password) async {
    final role = getRole(id);

    // 1. FAST PATH: Admin credentials check
    if (role == 'admin') {
      if (password == 'admin123') {
        _currentUser = {'id': id, 'name': 'Super Admin', 'role': 'admin'};
        return true;
      } else {
        return false;
      }
    }

    // 2. FAST PATH: Cashier credentials check
    if (role == 'cashier') {
      if (password == 'cashier123') {
        _currentUser = {'id': id, 'name': 'Cashier Staff', 'role': 'cashier'};
        return true;
      } else {
        return false;
      }
    }

    // 3. SLOW PATH: Student (Database Check)
    if (role == 'student') {
      try {
        final userData = await FirestoreService().getUser(id);

        // CRITICAL FIX: Only log in if userData is NOT null (ID exists)
        if (userData != null) {
          _currentUser = userData;
          _currentUser['role'] = 'student'; // Ensure role is set
          return true; // Log in if ID is found, regardless of password (as requested previously)
        } else {
          // If userData is null, the ID is wrong/unregistered.
          return false;
        }
      } catch (e) {
        print("Firestore Connection Error: $e");
      }
    }

    return false; // Default fail state
  }

  // Register
  Future<void> register(String id, String name, String email, String pass) async {
    String role = getRole(id);
    await FirestoreService().registerUser(id, name, role, email);
    // Auto-login after register
    _currentUser = {'id': id, 'name': name, 'role': role, 'email': email};
  }

  void logout() {
    _currentUser = {};
  }
}