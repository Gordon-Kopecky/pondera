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
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pondera/app_state.dart';

Future<void> ensureSelectedProject() async {
  final user = FirebaseAuth.instance.currentUser;
  final state = FFAppState();
  if (user == null) {
    state.update(() => state.selectedProjectRef = null);
    return;
  }
  final db = FirebaseFirestore.instance,
      me = db.collection('users').doc(user.uid);
  try {
    final results = await db
        .collection('projects')
        .where('member_refs', arrayContains: me)
        .get();
    final byPath = {
      for (final doc in results.docs) doc.reference.path: doc.reference,
    };
    final profile = await me.get();
    final displayName = profile.data()?['display_name'] as String? ?? '';
    final photoUrl = profile.data()?['photo_url'] as String? ?? '';
    for (final project in results.docs) {
      final names = project.data()['member_names'];
      if (names is! Map || names[user.uid] != displayName) {
        try {
          await project.reference.update({
            FieldPath(['member_names', user.uid]): displayName,
          });
        } catch (_) {
          /* Retry on the next visit. */
        }
      }
      final photos = project.data()['member_photo_urls'];
      if (photos is! Map || photos[user.uid] != photoUrl) {
        try {
          await project.reference.update({
            FieldPath(['member_photo_urls', user.uid]): photoUrl,
          });
        } catch (_) {
          /* Retry on the next visit. */
        }
      }
    }
    final prefs = await SharedPreferences.getInstance();
    final remembered = prefs.getString('pondera.lastProject.${user.uid}');
    DocumentReference? selected =
        byPath[state.selectedProjectRef?.path] ?? byPath[remembered];
    // Instructors observe class projects without becoming student members.
    if (selected == null && profile.data()?['role'] == 'Administrator') {
      final candidates = <String>{
        if (state.selectedProjectRef != null) state.selectedProjectRef!.path,
        if (remembered != null) remembered,
      };
      for (final path in candidates) {
        if (!RegExp(r'^projects/[^/]+$').hasMatch(path)) continue;
        try {
          final candidate = db.doc(path);
          final project = (await candidate.get()).data();
          final classRef = project?['class_ref'];
          if (project != null &&
              classRef is DocumentReference &&
              (project['instructor_refs'] as List<dynamic>? ?? []).contains(
                me,
              )) {
            final classData =
                (await classRef.get()).data() as Map<String, dynamic>?;
            if ((classData?['instructor_refs'] as List<dynamic>? ?? [])
                .contains(me)) {
              selected = candidate;
              break;
            }
          }
        } catch (_) {
          /* Deleted projects and revoked access use the fallback. */
        }
      }
    }
    if (selected == null) {
      final refs = (profile.data()?['project_refs'] as List<dynamic>? ?? [])
          .whereType<DocumentReference>();
      for (final ref in refs) {
        if (byPath.containsKey(ref.path)) selected = byPath[ref.path];
      }
    }
    selected ??= results.docs.isEmpty ? null : results.docs.first.reference;
    state.update(() => state.selectedProjectRef = selected);
  } catch (_) {
    // No project-dependent query should run after selection fails.
    state.update(() => state.selectedProjectRef = null);
  }
}
