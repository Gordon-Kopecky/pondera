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

import 'dart:convert';
import 'package:cloud_functions/cloud_functions.dart';

Future<dynamic> analyzeContributions(String projectId) async {
  try {
    final callable = FirebaseFunctions.instanceFor(region: 'us-central1')
        .httpsCallable('analyzeContributions',
            options:
                HttpsCallableOptions(timeout: const Duration(seconds: 180)));
    final result =
        await callable.call(<String, dynamic>{'projectId': projectId});
    // Round-trip through JSON so nested maps and lists are plain Dart JSON on every platform.
    return jsonDecode(jsonEncode(result.data));
  } on FirebaseFunctionsException catch (e) {
    return {
      'status': 'error',
      'message': e.message ?? 'Contribution analysis failed (${e.code}).'
    };
  } catch (e) {
    return {'status': 'error', 'message': 'Contribution analysis failed: $e'};
  }
}
