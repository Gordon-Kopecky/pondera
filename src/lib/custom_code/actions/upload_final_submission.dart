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
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pondera/app_state.dart';

const _submissionTypes = {
  'pdf': 'application/pdf',
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg'
};
// Matches MAX_FILE_BYTES in the analyzeContributions Cloud Function.
const _maxSubmissionBytes = 18 * 1024 * 1024;

Future<void> uploadFinalSubmission(BuildContext context) async {
  final projectRef = FFAppState().selectedProjectRef;
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (projectRef == null || uid == null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Select a project first.')));
    return;
  }
  final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _submissionTypes.keys.toList(),
      withData: true);
  final file = picked?.files.single;
  if (!context.mounted || file == null) return;
  final extension = (file.extension ?? file.name.split('.').last).toLowerCase();
  final mimeType = _submissionTypes[extension];
  final bytes = file.bytes;
  if (mimeType == null || bytes == null) {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a PDF, PNG or JPG file.')));
    return;
  }
  if (bytes.length > _maxSubmissionBytes) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('That file is over 18 MB. Choose a smaller file.')));
    return;
  }
  final safeName = file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  try {
    final storageRef = FirebaseStorage.instance.ref(
        'users/$uid/submissions/${projectRef.id}/${DateTime.now().millisecondsSinceEpoch}_$safeName');
    await storageRef.putData(bytes, SettableMetadata(contentType: mimeType));
    final url = await storageRef.getDownloadURL();
    await projectRef.update({
      'final_submission_url': url,
      'final_submission_mime_type': mimeType,
      'final_submission_name': file.name,
      'final_submission_uploaded_at': FieldValue.serverTimestamp(),
      'final_submission_uploaded_by_ref':
          FirebaseFirestore.instance.collection('users').doc(uid),
    });
    // Read back from the server so the page's next read has the resolved upload time.
    await projectRef.get(const GetOptions(source: Source.server));
    if (context.mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Submission uploaded.')));
  } on FirebaseException catch (e) {
    debugPrint(
        'uploadFinalSubmission failed: ${e.plugin} ${e.code} ${e.message}');
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not upload submission (${e.code}).')));
  }
}
