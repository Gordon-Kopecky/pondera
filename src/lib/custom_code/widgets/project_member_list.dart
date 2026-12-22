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
import 'package:pondera/app_state.dart';
import 'package:pondera/flutter_flow/flutter_flow_theme.dart';

const _memberColors = [
  Color(0xFF7C4DFF),
  Color(0xFF00E5FF),
  Color(0xFFFF4081),
  Color(0xFFFFD600)
];

class ProjectMemberList extends StatelessWidget {
  const ProjectMemberList({super.key, this.width, this.height});
  final double? width;
  final double? height;
  @override
  Widget build(BuildContext context) {
    final ref = FFAppState().selectedProjectRef;
    if (ref == null) return const SizedBox.shrink();
    final theme = FlutterFlowTheme.of(context);
    return SizedBox(
        width: width,
        child: StreamBuilder<DocumentSnapshot>(
            stream: ref.snapshots(),
            builder: (context, snapshot) {
              final data = snapshot.data?.data() as Map<String, dynamic>?;
              if (data == null) return const SizedBox.shrink();
              final classRef = data['class_ref'];
              return FutureBuilder<DocumentSnapshot>(
                  future: classRef is DocumentReference ? classRef.get() : null,
                  builder: (context, roster) {
                    final classData =
                        roster.data?.data() as Map<String, dynamic>?;
                    final names = classData?['student_names'] is Map
                        ? Map<String, dynamic>.from(
                            classData!['student_names'] as Map)
                        : <String, dynamic>{};
                    if (data['member_names'] is Map) {
                      for (final entry
                          in (data['member_names'] as Map).entries) {
                        if (entry.value is String &&
                            (entry.value as String).trim().isNotEmpty)
                          names['${entry.key}'] = entry.value;
                      }
                    }
                    final members =
                        (data['member_refs'] as List<dynamic>? ?? [])
                            .whereType<DocumentReference>()
                            .toList();
                    if (members.isEmpty)
                      return Text('No members yet.', style: theme.bodyMedium);
                    return Column(mainAxisSize: MainAxisSize.min, children: [
                      for (var i = 0; i < members.length; i++)
                        Padding(
                            padding: EdgeInsets.only(
                                bottom: i == members.length - 1 ? 0 : 12),
                            child: Builder(builder: (context) {
                              final raw = names[members[i].id];
                              final name =
                                  raw is String && raw.trim().isNotEmpty
                                      ? raw.trim()
                                      : 'Project member';
                              return Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                        width: 40,
                                        height: 40,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                            color: _memberColors[
                                                    i % _memberColors.length]
                                                .withOpacity(.16),
                                            shape: BoxShape.circle),
                                        child: Text(
                                            name.characters.first.toUpperCase(),
                                            style: theme.titleSmall.copyWith(
                                                color: _memberColors[i %
                                                    _memberColors.length]))),
                                    const SizedBox(width: 16),
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                          Text(name,
                                              style: theme.bodyLarge.copyWith(
                                                  color: theme.primaryText,
                                                  height: 1.5,
                                                  fontWeight: FontWeight.w600),
                                              textAlign: TextAlign.start),
                                          const SizedBox(height: 4),
                                          Text('Student',
                                              style: theme.bodySmall.copyWith(
                                                  color: theme.secondaryText,
                                                  height: 1.2),
                                              textAlign: TextAlign.start),
                                        ])),
                                  ]);
                            })),
                    ]);
                  });
            }));
  }
}
