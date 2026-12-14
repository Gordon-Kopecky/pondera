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

const _briefTypes = {
  'pdf': 'application/pdf',
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg'
};
const _maxBriefBytes = 18 * 1024 * 1024;

/// Uploads or replaces the selected project's assignment brief or rubric file
/// (PDF, PNG or JPG) and sets the project's assignment_brief_* fields.
Future<void> uploadAssignmentBrief(BuildContext context) async {
  void notify(String message) {
    if (context.mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
  }

  final projectRef = FFAppState().selectedProjectRef;
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (projectRef == null || uid == null) {
    notify('Select a project first.');
    return;
  }
  final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _briefTypes.keys.toList(),
      withData: true);
  final file = picked?.files.single;
  if (!context.mounted || file == null) return;
  final extension = (file.extension ?? file.name.split('.').last).toLowerCase();
  final mimeType = _briefTypes[extension];
  final bytes = file.bytes;
  if (mimeType == null || bytes == null || bytes.isEmpty) {
    notify('Choose a PDF, PNG or JPG file.');
    return;
  }
  if (bytes.length > _maxBriefBytes) {
    notify('That file is over 18 MB. Choose a smaller file.');
    return;
  }
  final safeName = file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  Reference? uploaded;
  try {
    final previous =
        await projectRef.get(const GetOptions(source: Source.server));
    final previousUrl =
        (previous.data() as Map<String, dynamic>?)?['assignment_brief_url'];

    uploaded = FirebaseStorage.instance.ref(
        'users/$uid/assignment_briefs/${projectRef.id}/${DateTime.now().millisecondsSinceEpoch}_$safeName');
    await uploaded.putData(bytes, SettableMetadata(contentType: mimeType));
    final url = await uploaded.getDownloadURL();
    await projectRef.update({
      'assignment_brief_url': url,
      'assignment_brief_mime_type': mimeType,
      'assignment_brief_name': file.name,
      'assignment_brief_uploaded_at': FieldValue.serverTimestamp(),
      'assignment_brief_uploaded_by_ref':
          FirebaseFirestore.instance.collection('users').doc(uid),
    });
    uploaded = null;
    // Read back from the server so the page's next read has the resolved upload time.
    await projectRef.get(const GetOptions(source: Source.server));
    await _deleteOldFile(previousUrl);
    notify('Assignment file uploaded.');
  } on FirebaseException catch (e) {
    debugPrint(
        'uploadAssignmentBrief failed: ${e.plugin} ${e.code} ${e.message}');
    // The project was not updated: don't leave the new file orphaned in Storage.
    if (uploaded != null) {
      try {
        await uploaded.delete();
      } catch (_) {}
    }
    notify('Could not upload the assignment file (${e.code}).');
  }
}

/// Best effort: Storage rules only let the original uploader delete their file.
Future<void> _deleteOldFile(Object? url) async {
  if (url is! String || url.isEmpty) return;
  try {
    await FirebaseStorage.instance.refFromURL(url).delete();
  } catch (_) {}
}
