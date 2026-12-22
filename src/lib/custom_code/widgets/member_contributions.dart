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

class MemberContributions extends StatelessWidget {
  const MemberContributions({super.key, this.width, this.height});
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final projectRef = FFAppState().selectedProjectRef;
    final theme = FlutterFlowTheme.of(context);
    final caption = theme.labelSmall.copyWith(color: theme.secondaryText);
    if (projectRef == null)
      return Text('Select a project to see its members.', style: caption);
    return SizedBox(
        width: width,
        height: height,
        child: StreamBuilder<DocumentSnapshot>(
            stream: projectRef.snapshots(),
            builder: (context, projectSnap) => StreamBuilder<
                    QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('tasks')
                    .where('project_ref', isEqualTo: projectRef)
                    .snapshots(),
                builder: (context, taskSnap) {
                  if (projectSnap.hasError || taskSnap.hasError)
                    return Text('Unable to load members.',
                        style: caption.copyWith(color: theme.error));
                  if (!projectSnap.hasData || !taskSnap.hasData)
                    return const Center(child: CircularProgressIndicator());
                  final project =
                      projectSnap.data!.data() as Map<String, dynamic>? ?? {};
                  final names = project['member_names'] is Map
                      ? Map<String, dynamic>.from(
                          project['member_names'] as Map)
                      : <String, dynamic>{};
                  final photos = project['member_photo_urls'] is Map
                      ? Map<String, dynamic>.from(
                          project['member_photo_urls'] as Map)
                      : <String, dynamic>{};
                  final members =
                      (project['member_refs'] as List<dynamic>? ?? [])
                          .whereType<DocumentReference>()
                          .toList();
                  if (members.isEmpty)
                    return Text('No members yet.', style: caption);
                  // Same credit rule as the analysis: completers, falling back to assignees for older tasks.
                  final doneByMember = <String, List<String>>{};
                  for (final doc in taskSnap.data!.docs) {
                    final task = doc.data();
                    if (task['status'] != 'completed') continue;
                    final completers =
                        (task['completed_by_refs'] as List<dynamic>? ?? [])
                            .whereType<DocumentReference>()
                            .toList();
                    final credited = completers.isNotEmpty
                        ? completers
                        : (task['assigned_user_refs'] as List<dynamic>? ?? [])
                            .whereType<DocumentReference>()
                            .toList();
                    for (final ref in credited) {
                      doneByMember
                          .putIfAbsent(ref.id, () => [])
                          .add(task['name'] as String? ?? 'Untitled task');
                    }
                  }
                  String summary(List<String> tasks) {
                    if (tasks.isEmpty) return 'No tasks completed yet';
                    final shown = tasks.take(3).join(', ');
                    final more =
                        tasks.length > 3 ? ' +${tasks.length - 3} more' : '';
                    return '${tasks.length} ${tasks.length == 1 ? 'task' : 'tasks'} completed: $shown$more';
                  }

                  return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < members.length; i++)
                          Padding(
                              padding: EdgeInsets.only(
                                  bottom: i == members.length - 1 ? 0 : 16),
                              child: _MemberRow(
                                key: ValueKey(members[i].id),
                                accent: _memberColors[i % _memberColors.length],
                                photoUrl: photos[members[i].id] is String
                                    ? (photos[members[i].id] as String).trim()
                                    : '',
                                name: names[members[i].id] is String &&
                                        (names[members[i].id] as String)
                                            .trim()
                                            .isNotEmpty
                                    ? (names[members[i].id] as String).trim()
                                    : 'Project member',
                                detail: summary(
                                    doneByMember[members[i].id] ?? const []),
                              )),
                      ]);
                })));
  }
}

// Matches the MemberStat component, with the member's photo in the circle when they have one.
class _MemberRow extends StatelessWidget {
  const _MemberRow(
      {super.key,
      required this.accent,
      required this.photoUrl,
      required this.name,
      required this.detail});
  final Color accent;
  final String photoUrl;
  final String name;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final dot = Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(color: accent, shape: BoxShape.circle));
    return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
            color: theme.secondaryBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.alternate)),
        child: Row(children: [
          photoUrl.isEmpty
              ? dot
              : ClipOval(
                  child: Image.network(photoUrl,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => dot,
                      loadingBuilder: (_, child, progress) =>
                          progress == null ? child : dot)),
          const SizedBox(width: 16),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                Text(name,
                    style: theme.bodyLarge.copyWith(
                        color: theme.primaryText,
                        fontWeight: FontWeight.w700,
                        height: 1.5)),
                const SizedBox(height: 4),
                Text(detail,
                    style: theme.labelSmall
                        .copyWith(color: theme.secondaryText, height: 1.2)),
              ])),
        ]));
  }
}
