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

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pondera/app_state.dart';

/// The signed-in user's role in the open chat: 'member' (can post),
/// 'observer' (a class instructor who reads only) or 'none'.
Future<String> chatAccess() async {
  final projectRef = FFAppState().chatProjectRef;
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (projectRef == null || uid == null) return 'none';
  final me = FirebaseFirestore.instance.collection('users').doc(uid);
  bool listed(dynamic refs) =>
      refs is List &&
      refs.any((r) => r is DocumentReference && r.path == me.path);
  try {
    final project = (await projectRef.get()).data() as Map<String, dynamic>?;
    if (project == null) return 'none';
    if (listed(project['member_refs'])) return 'member';
    if (project['class_ref'] != null && listed(project['instructor_refs']))
      return 'observer';
  } catch (error) {
    // No read access to the project: nothing to show.
  }
  return 'none';
}
