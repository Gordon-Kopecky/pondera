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

class TasksDoneStat extends StatelessWidget {
  const TasksDoneStat({super.key, this.width, this.height});
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final projectRef = FFAppState().selectedProjectRef;
    final theme = FlutterFlowTheme.of(context);
    final valueStyle = theme.titleMedium.copyWith(
        color: const Color(0xFF00E5FF),
        fontWeight: FontWeight.w700,
        height: 1.4);
    final captionStyle = theme.labelSmall.copyWith(height: 1.2);
    Widget stat(String value, String caption, Color captionColor) => SizedBox(
        width: width,
        height: height,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value, style: valueStyle),
              const SizedBox(height: 4),
              Text(caption, style: captionStyle.copyWith(color: captionColor)),
            ]));
    if (projectRef == null)
      return stat('—', 'No project selected', theme.secondaryText);
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('tasks')
            .where('project_ref', isEqualTo: projectRef)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return stat('—', 'Unable to load tasks', theme.error);
          if (!snapshot.hasData) return stat('…', ' ', theme.secondaryText);
          final tasks = snapshot.data!.docs.map((doc) => doc.data()).toList();
          final done =
              tasks.where((task) => task['status'] == 'completed').toList();
          final weekAgo = DateTime.now().subtract(const Duration(days: 7));
          final thisWeek = done
              .where((task) =>
                  (task['completed_at'] as Timestamp?)
                      ?.toDate()
                      .isAfter(weekAgo) ??
                  false)
              .length;
          return stat(
              '${done.length}/${tasks.length}',
              thisWeek > 0 ? '+$thisWeek this week' : 'None this week',
              thisWeek > 0 ? theme.success : theme.secondaryText);
        });
  }
}
