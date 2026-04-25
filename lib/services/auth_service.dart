import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Admin Login
  Future<Map<String, dynamic>> adminLogin({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Verify user is admin
      final adminDoc = await _db.collection('admins').doc(userCredential.user!.uid).get();

      if (!adminDoc.exists) {
        await _auth.signOut();
        return {
          'success': false,
          'message': 'You do not have admin access',
        };
      }

      return {
        'success': true,
        'user': userCredential.user,
        'message': 'Login successful',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': e.message ?? 'Authentication error',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }

  /// Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Get admin data
  Future<Map<String, dynamic>?> getAdminData(String uid) async {
    try {
      final doc = await _db.collection('admins').doc(uid).get();
      return doc.data();
    } catch (e) {
      print('Error fetching admin data: $e');
      return null;
    }
  }

  /// Check if user is admin
  Future<bool> isAdmin(String uid) async {
    try {
      final doc = await _db.collection('admins').doc(uid).get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  /// Farmer Registration
  Future<Map<String, dynamic>> farmerRegister({
    required String email,
    required String password,
    required String name,
    required String district,
    required String profileImageUrl,
    String? bio,
  }) async {
    try {
      // Create user in Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = userCredential.user!.uid;

      // Create farmer profile in Firestore
      await _db.collection('users').doc(uid).set({
        'uid': uid,
        'email': email.trim(),
        'name': name.trim(),
        'role': 'farmer',
        'district': district,
        'bio': bio ?? '',
        'profileImageUrl': profileImageUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });

      return {
        'success': true,
        'user': userCredential.user,
        'message': 'Registration successful',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': e.message ?? 'Registration error',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }

  /// Farmer Login
  Future<Map<String, dynamic>> farmerLogin({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Verify user is a farmer
      final farmerDoc = await _db.collection('users').doc(userCredential.user!.uid).get();

      if (!farmerDoc.exists) {
        await _auth.signOut();
        return {
          'success': false,
          'message': 'User account not found',
        };
      }

      if (farmerDoc.data()?['role'] != 'farmer') {
        await _auth.signOut();
        return {
          'success': false,
          'message': 'You do not have farmer access',
        };
      }

      return {
        'success': true,
        'user': userCredential.user,
        'message': 'Login successful',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': e.message ?? 'Authentication error',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }

  /// Buyer Registration
  Future<Map<String, dynamic>> buyerRegister({
    required String email,
    required String password,
    required String name,
    required String district,
    required String profileImageUrl,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = userCredential.user!.uid;

      await _db.collection('users').doc(uid).set({
        'uid': uid,
        'email': email.trim(),
        'name': name.trim(),
        'role': 'buyer',
        'district': district,
        'profileImageUrl': profileImageUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });

      return {
        'success': true,
        'user': userCredential.user,
        'message': 'Registration successful',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': e.message ?? 'Registration error',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }

  /// Buyer Login
  Future<Map<String, dynamic>> buyerLogin({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final buyerDoc = await _db.collection('users').doc(userCredential.user!.uid).get();

      if (!buyerDoc.exists) {
        await _auth.signOut();
        return {
          'success': false,
          'message': 'User account not found',
        };
      }

      if (buyerDoc.data()?['role'] != 'buyer') {
        await _auth.signOut();
        return {
          'success': false,
          'message': 'You do not have buyer access',
        };
      }

      return {
        'success': true,
        'user': userCredential.user,
        'message': 'Login successful',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': e.message ?? 'Authentication error',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }
}
