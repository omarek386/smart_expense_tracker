import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<UserEntity?> login(String email, String password) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser != null) {
        // Fetch user profile from Firestore
        final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
        final name = doc.data()?['name'] as String? ?? 
            firebaseUser.displayName ?? 
            firebaseUser.email?.split('@')[0] ?? 
            "User";

        return UserEntity(
          email: firebaseUser.email ?? email,
          passwordHash: "", // Managed remotely by Firebase Auth
          name: name,
        );
      }
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? "Authentication failed");
    } catch (e) {
      throw Exception("An unexpected error occurred during login");
    }
    return null;
  }

  @override
  Future<bool> register(String email, String password, String name) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser != null) {
        // Save display name to Firebase Auth profile
        await firebaseUser.updateDisplayName(name.trim());

        // Create Firestore user record
        await _firestore.collection('users').doc(firebaseUser.uid).set({
          'email': firebaseUser.email,
          'name': name.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });

        return true;
      }
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? "Registration failed");
    } catch (e) {
      throw Exception("An unexpected error occurred during registration");
    }
    return false;
  }

  @override
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) return null;

    try {
      // Attempt to load from cache/firestore
      final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      final name = doc.data()?['name'] as String? ?? 
          firebaseUser.displayName ?? 
          firebaseUser.email?.split('@')[0] ?? 
          "User";

      return UserEntity(
        email: firebaseUser.email ?? "",
        passwordHash: "",
        name: name,
      );
    } catch (_) {
      // Offline fallback: Use display name or email prefix
      return UserEntity(
        email: firebaseUser.email ?? "",
        passwordHash: "",
        name: firebaseUser.displayName ?? 
            firebaseUser.email?.split('@')[0] ?? 
            "User",
      );
    }
  }
}
