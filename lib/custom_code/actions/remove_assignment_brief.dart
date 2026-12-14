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
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:pondera/app_state.dart';

/// Clears the selected project's assignment_brief_* fields and, when allowed,
/// deletes the stored file.
Future<void> removeAssignmentBrief(BuildContext context) async {
  void notify(String message) {
    if (context.mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
  }

  final projectRef = FFAppState().selectedProjectRef;
  if (projectRef == null) {
    notify('Select a project first.');
    return;
  }
  try {
    final snapshot =
        await projectRef.get(const GetOptions(source: Source.server));
    final url =
        (snapshot.data() as Map<String, dynamic>?)?['assignment_brief_url'];
    await projectRef.update({
      'assignment_brief_url': FieldValue.delete(),
      'assignment_brief_mime_type': FieldValue.delete(),
      'assignment_brief_name': FieldValue.delete(),
      'assignment_brief_uploaded_at': FieldValue.delete(),
      'assignment_brief_uploaded_by_ref': FieldValue.delete(),
    });
    // Best effort: Storage rules only let the original uploader delete the file.
    if (url is String && url.isNotEmpty) {
      try {
        await FirebaseStorage.instance.refFromURL(url).delete();
      } catch (_) {}
    }
    notify('Assignment file removed.');
  } on FirebaseException catch (e) {
    debugPrint(
        'removeAssignmentBrief failed: ${e.plugin} ${e.code} ${e.message}');
    notify('Could not remove the assignment file (${e.code}).');
  }
}
