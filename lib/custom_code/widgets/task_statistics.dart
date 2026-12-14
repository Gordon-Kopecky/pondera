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
import 'package:pondera/flutter_flow/flutter_flow_theme.dart';
import 'package:pondera/app_state.dart';

class TaskStatistics extends StatelessWidget {
  const TaskStatistics({super.key, this.width, this.height});
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final projectRef = FFAppState().selectedProjectRef;
    Widget card(String label, String value) => Expanded(
            child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          decoration: BoxDecoration(
              color: theme.secondaryBackground,
              borderRadius: BorderRadius.circular(14)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(value, style: theme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 2),
            Text(label,
                style: theme.bodySmall.copyWith(color: theme.secondaryText),
                textAlign: TextAlign.center,
                maxLines: 1),
          ]),
        ));
    return SizedBox(
        width: width,
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: projectRef == null
              ? null
              : FirebaseFirestore.instance
                  .collection('tasks')
                  .where('project_ref', isEqualTo: projectRef)
                  .snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.hasError ? null : snapshot.data?.docs;
            final completed = docs
                ?.where((task) => task.data()['status'] == 'completed')
                .length;
            return Row(children: [
              card('Total', docs == null ? '—' : '${docs.length}'),
              const SizedBox(width: 8),
              card('Completed', completed == null ? '—' : '$completed'),
              const SizedBox(width: 8),
              card(
                  'Remaining',
                  docs == null || completed == null
                      ? '—'
                      : '${docs.length - completed}'),
            ]);
          },
        ));
  }
}
