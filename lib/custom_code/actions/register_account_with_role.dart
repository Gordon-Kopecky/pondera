// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '/auth/firebase_auth/firebase_user_provider.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';

bool _registrationInProgress = false;

String? registrationValidationError(String? displayName, String? email,
    String? password, String? confirmPassword, String? role) {
  if (displayName == null || displayName.trim().isEmpty)
    return 'Enter your full name.';
  if (email == null || email.trim().isEmpty) return 'Enter your email.';
  if (role != 'Student' && role != 'Administrator') return 'Choose your role.';
  if (password == null || password.length < 6)
    return 'Use at least 6 characters for your password.';
  if (password != confirmPassword) return 'Passwords do not match.';
  return null;
}

Future<void> registerAccountWithRole(
    BuildContext context,
    String? displayName,
    String? email,
    String? password,
    String? confirmPassword,
    String? role) async {
  void showError(String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  final invalid = registrationValidationError(
      displayName, email, password, confirmPassword, role);
  if (invalid != null) {
    showError(invalid);
    return;
  }
  if (_registrationInProgress) return;
  _registrationInProgress = true;
  final router = GoRouter.of(context);
  User? createdUser;
  bool profileSaved = false;
  try {
    router.prepareAuthEvent();
    // Do not use authManager.createAccountWithEmail here: it creates a
    // role-less profile before returning, and the role lock prevents fixing
    // that document with the subsequent update used by the old signup flow.
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(
            email: email!.trim(), password: password!);
    createdUser = credential.user;
    if (createdUser == null)
      throw StateError('Account creation returned no user.');
    final ref =
        FirebaseFirestore.instance.collection('users').doc(createdUser.uid);
    await ref.set({
      'uid': createdUser.uid,
      'email': createdUser.email ?? email.trim(),
      'display_name': displayName!.trim(),
      'role': role!,
      'created_time': FieldValue.serverTimestamp(),
      'photo_url': createdUser.photoURL ?? '',
      'phone_number': createdUser.phoneNumber ?? '',
      'project_refs': <DocumentReference>[],
    });
    profileSaved = true;
    // Hydrate FlutterFlow's current profile and router before entering a page
    // that reads the account role. The account remains signed in throughout.
    currentUserDocument = await UsersRecord.getDocumentOnce(ref);
    currentUser = PonderaFirebaseUser(createdUser);
    router.appState.updateNotifyOnAuthChange(false);
    router.appState.update(currentUser!);
    router.clearRedirectLocation();
    if (context.mounted) router.goNamed('ProjectBoard');
  } on FirebaseAuthException catch (e) {
    showError(switch (e.code) {
      'email-already-in-use' =>
        'This email already has an account. Please sign in or use a new email.',
      'invalid-email' => 'Enter a valid email address.',
      'weak-password' => 'Choose a stronger password.',
      'network-request-failed' => 'Check your connection and try again.',
      _ => 'Could not create your account. Please try again.',
    });
  } catch (_) {
    if (profileSaved) {
      // A saved account can safely be used by the normal sign-in flow.
      showError(
          'Your account was created, but the page could not open. Please sign in.');
    } else {
      // Roll back only the new auth account from this attempt, so a failed
      // profile write does not silently leave another role-less account.
      if (createdUser != null) {
        try {
          await createdUser.delete();
        } catch (_) {
          await FirebaseAuth.instance.signOut();
        }
      }
      showError(
          'Account setup could not finish. Check your connection and try again.');
    }
  } finally {
    router.appState.updateNotifyOnAuthChange(true);
    _registrationInProgress = false;
  }
}
