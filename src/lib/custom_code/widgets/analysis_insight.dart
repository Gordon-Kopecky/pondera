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

class AnalysisInsight extends StatelessWidget {
  const AnalysisInsight({super.key, this.width, this.height});
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final projectRef = FFAppState().selectedProjectRef;
    final theme = FlutterFlowTheme.of(context);
    Widget insight(String text) => SizedBox(
        width: width,
        height: height,
        child: Text(text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.bodySmall
                .copyWith(color: theme.primaryText, height: 1.4)));
    if (projectRef == null) return insight('Select a project to see insights.');
    return StreamBuilder<DocumentSnapshot>(
        stream: projectRef.snapshots(),
        builder: (context, projectSnap) => StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
            stream: projectRef
                .collection('contributionReports')
                .orderBy('created_at', descending: true)
                .limit(1)
                .snapshots(),
            builder: (context, reportSnap) {
              if (projectSnap.hasError || reportSnap.hasError)
                return insight('Unable to load insights.');
              if (!projectSnap.hasData || !reportSnap.hasData)
                return insight('Loading…');
              if (reportSnap.data!.docs.isEmpty)
                return insight(
                    'Run Analyze contributions on the project page to see insights about your group\'s effort.');
              final report = reportSnap.data!.docs.first.data();
              final flags = (report['flags'] as List<dynamic>? ?? [])
                  .whereType<String>()
                  .toList();
              if (report['status'] == 'needs_review') {
                return insight(flags.isEmpty
                    ? 'The latest analysis needs review. Check the submission and run it again.'
                    : 'Needs review: ${flags.first}');
              }
              final project =
                  projectSnap.data!.data() as Map<String, dynamic>? ?? {};
              final names = project['member_names'] is Map
                  ? Map<String, dynamic>.from(project['member_names'] as Map)
                  : <String, dynamic>{};
              final imbalanced =
                  (report['imbalance_user_ids'] as List<dynamic>? ?? [])
                      .whereType<String>()
                      .map((uid) => names[uid] is String &&
                              (names[uid] as String).trim().isNotEmpty
                          ? (names[uid] as String).trim()
                          : 'A former member')
                      .toList();
              if (imbalanced.isNotEmpty) {
                final who = imbalanced.length == 1
                    ? imbalanced.first
                    : '${imbalanced.sublist(0, imbalanced.length - 1).join(', ')} and ${imbalanced.last}';
                return insight(
                    '$who ${imbalanced.length == 1 ? 'has' : 'have'} a share far from an equal split. Open View Evidence to see which tasks drove it.');
              }
              if (flags.isNotEmpty) return insight(flags.first);
              return insight(
                  'Effort looks balanced across the group, and the analysis flagged no issues.');
            }));
  }
}
