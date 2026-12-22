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

Future<void> uploadChatAttachment(
    BuildContext context, String? projectId) async {
  void notify(String message) {
    if (context.mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
  }

  final user = FirebaseAuth.instance.currentUser;
  if (projectId == null || projectId.isEmpty || user == null) {
    notify('Select a project and sign in to attach a file.');
    return;
  }
  final projectRef =
      FirebaseFirestore.instance.collection('projects').doc(projectId);
  final senderRef =
      FirebaseFirestore.instance.collection('users').doc(user.uid);
  Reference? uploadedRef;
  bool saved = false;
  try {
    final project =
        await projectRef.get(const GetOptions(source: Source.server));
    final data = project.data() as Map<String, dynamic>?;
    if (!(data?['member_refs'] as List<dynamic>? ?? []).contains(senderRef)) {
      notify('Only project members can send attachments.');
      return;
    }
    const types = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'webp': 'image/webp',
      'pdf': 'application/pdf',
      'txt': 'text/plain',
      'doc': 'application/msword',
      'docx':
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
    };
    final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: types.keys.toList(),
        withData: true);
    final file = picked?.files.single;
    if (!context.mounted || file == null) return;
    final mime =
        types[(file.extension ?? file.name.split('.').last).toLowerCase()];
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty || mime == null) {
      notify('Choose a picture, PDF, Word document or text file.');
      return;
    }
    if (bytes.length > 18 * 1024 * 1024) {
      notify('That file is over 18 MB. Choose a smaller file.');
      return;
    }
    notify('Uploading attachment…');
    final messageRef =
        FirebaseFirestore.instance.collection('project_messages').doc();
    final safeName = file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    uploadedRef = FirebaseStorage.instance.ref(
        'users/${user.uid}/chat/${projectRef.id}/${messageRef.id}/$safeName');
    await uploadedRef.putData(bytes, SettableMetadata(contentType: mime));
    final url = await uploadedRef.getDownloadURL();
    final profile = await senderRef.get();
    final state = FFAppState();
    final replyTo = state.chatReplyToRef;
    await messageRef.set({
      'project_ref': projectRef,
      'sender_ref': senderRef,
      'sender_name':
          profile.data()?['display_name'] ?? user.displayName ?? 'Team member',
      'text': '',
      'sent_at': FieldValue.serverTimestamp(),
      'attachment_url': url,
      'attachment_name': file.name,
      'attachment_is_image': mime.startsWith('image/'),
      // Only replies carry an extra field, so plain messages match what the rules always accepted.
      if (replyTo != null) 'reply_to_ref': replyTo,
    });
    saved = true;
    if (replyTo != null && state.chatReplyToRef?.path == replyTo.path) {
      state.update(() {
        state.chatReplyToRef = null;
        state.chatReplyToName = '';
        state.chatReplyToText = '';
      });
    }
    notify('Attachment sent.');
  } catch (error) {
    if (!saved && uploadedRef != null) {
      try {
        await uploadedRef.delete();
      } catch (_) {}
    }
    notify('Could not send attachment. Check your connection and try again.');
    debugPrint('uploadChatAttachment: $error');
  }
}
