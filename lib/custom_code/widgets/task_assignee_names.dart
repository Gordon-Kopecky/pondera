// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TaskAssigneeNames extends StatelessWidget {
  const TaskAssigneeNames(
      {super.key, this.width, this.height, this.taskRef, this.fallback});
  final double? width;
  final double? height;
  final DocumentReference? taskRef;
  final String? fallback;

  Widget avatar(String? url, String? name) {
    final words = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    final initials = words.isEmpty
        ? ''
        : (words.first.substring(0, 1) +
                (words.length > 1 ? words.last.substring(0, 1) : ''))
            .toUpperCase();
    final placeholder = initials.isEmpty
        ? const Icon(Icons.person, size: 16, color: Color(0xFFCAD4E2))
        : Center(
            child: Text(initials,
                style: const TextStyle(
                    color: Color(0xFFEDF0FF),
                    fontSize: 9,
                    fontWeight: FontWeight.bold)));
    final source = url?.trim() ?? '';
    final uri = Uri.tryParse(source);
    final isWebUrl =
        uri != null && (uri.scheme == 'https' || uri.scheme == 'http');
    return Container(
        width: 28,
        height: 28,
        margin: const EdgeInsets.only(right: 3),
        decoration: BoxDecoration(
            color: const Color(0xFF3B4A63),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF75829A))),
        clipBehavior: Clip.antiAlias,
        child: isWebUrl
            ? Image.network(source,
                fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder)
            : placeholder);
  }

  @override
  Widget build(BuildContext context) {
    if (taskRef == null) return const SizedBox.shrink();
    return StreamBuilder<DocumentSnapshot>(
        stream: taskRef!.snapshots(),
        builder: (context, taskSnapshot) {
          final task = taskSnapshot.data?.data() as Map<String, dynamic>?;
          final projectRef = task?['project_ref'] as DocumentReference?;
          final assigned = (task?['assigned_user_refs'] as List<dynamic>? ?? [])
              .whereType<DocumentReference>()
              .toList();
          if (assigned.isEmpty || projectRef == null)
            return const Text('Unassigned',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Color(0xFF9BAAC0), fontSize: 11));
          return StreamBuilder<DocumentSnapshot>(
              stream: projectRef.snapshots(),
              builder: (context, projectSnapshot) {
                final project =
                    projectSnapshot.data?.data() as Map<String, dynamic>?;
                final photos = project?['member_photo_urls'] is Map
                    ? Map<String, dynamic>.from(
                        project!['member_photo_urls'] as Map)
                    : <String, dynamic>{};
                final names = project?['member_names'] is Map
                    ? Map<String, dynamic>.from(project!['member_names'] as Map)
                    : <String, dynamic>{};
                final shown = assigned.take(2).toList();
                return Row(mainAxisSize: MainAxisSize.min, children: [
                  for (final ref in shown)
                    avatar(
                        photos[ref.id] is String
                            ? photos[ref.id] as String
                            : null,
                        names[ref.id] is String
                            ? names[ref.id] as String
                            : null),
                  if (assigned.length > shown.length)
                    Text('+${assigned.length - shown.length}',
                        style: const TextStyle(
                            color: Color(0xFFCAD4E2), fontSize: 11)),
                ]);
              });
        });
  }
}
