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
import 'package:pondera/app_state.dart';

// Returns the latest contribution report's confidence ('high', 'medium', 'low'), or '' when no analysis has run.
Future<String> latestReportConfidence() async {
  final projectRef = FFAppState().selectedProjectRef;
  if (projectRef == null) return '';
  try {
    final snapshot = await projectRef
        .collection('contributionReports')
        .orderBy('created_at', descending: true)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return '';
    final confidence = snapshot.docs.first.data()['confidence'];
    return confidence is String && confidence.isNotEmpty
        ? confidence
        : 'unknown';
  } on FirebaseException catch (_) {
    return '';
  }
}
