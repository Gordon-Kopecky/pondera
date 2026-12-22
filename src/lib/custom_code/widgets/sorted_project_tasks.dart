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
import 'package:pondera/custom_code/widgets/task_assignee_names.dart';
import 'package:pondera/custom_code/actions/open_student_task.dart';
import 'package:pondera/custom_code/actions/create_student_task.dart';
import 'package:pondera/flutter_flow/flutter_flow_theme.dart';

class SortedProjectTasks extends StatelessWidget {
  const SortedProjectTasks(
      {super.key, this.width, this.height, this.projectRef, this.reverse});
  final double? width;
  final double? height;
  final DocumentReference? projectRef;
  final bool? reverse;

  @override
  Widget build(BuildContext context) {
    if (projectRef == null) return const SizedBox.shrink();
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('tasks')
            .where('project_ref', isEqualTo: projectRef)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Center(child: Text('Unable to load tasks.'));
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final tasks = snapshot.data!.docs.toList();
          int rank(String? status) => status == 'todo'
              ? 0
              : status == 'inprogress'
                  ? 1
                  : status == 'completed'
                      ? 2
                      : 3;
          tasks.sort((a, b) {
            final difference = rank(a.data()['status'] as String?) -
                rank(b.data()['status'] as String?);
            if (difference != 0)
              return reverse == true ? -difference : difference;
            final aDue = a.data()['due_date'] as Timestamp?;
            final bDue = b.data()['due_date'] as Timestamp?;
            if (aDue != null && bDue == null) return -1;
            if (aDue == null && bDue != null) return 1;
            if (aDue != null && bDue != null) {
              final byDate = aDue.compareTo(bDue);
              if (byDate != 0) return byDate;
            }
            final byName = (a.data()['name'] as String? ?? '')
                .toLowerCase()
                .compareTo((b.data()['name'] as String? ?? '').toLowerCase());
            return byName != 0 ? byName : a.id.compareTo(b.id);
          });
          final theme = FlutterFlowTheme.of(context);
          return ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: tasks.isEmpty ? 1 : tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                if (tasks.isEmpty)
                  return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(children: [
                        Icon(Icons.task_alt, size: 28, color: theme.primary),
                        const SizedBox(height: 8),
                        Text('No tasks yet', style: theme.titleMedium),
                        const SizedBox(height: 4),
                        Text('Create a task to get started.',
                            style: theme.bodyMedium
                                .copyWith(color: theme.secondaryText)),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                            onPressed: () =>
                                createStudentTask(context, projectRef),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('New Task'),
                            style: FilledButton.styleFrom(
                                backgroundColor: theme.primary,
                                foregroundColor: Colors.white)),
                      ]));
                final task = tasks[i], data = task.data();
                final status = data['status'] as String? ?? 'todo';
                final label = status == 'inprogress'
                    ? 'In Progress'
                    : status == 'completed'
                        ? 'Completed'
                        : 'To Do';
                // Set by the estimateTaskWeights Cloud Function: percent of the whole project.
                final weight = data['estimated_weight'];
                final weightText = weight is num
                    ? '${weight % 1 == 0 ? weight.toStringAsFixed(0) : weight.toStringAsFixed(1)}%'
                    : null;
                return Material(
                    color: theme.secondaryBackground,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      key: ValueKey(task.id),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => openStudentTask(context, task.reference),
                      child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                          child: Text(
                                              data['name'] as String? ?? '',
                                              style: theme.titleMedium,
                                              textAlign: TextAlign.start,
                                              softWrap: true)),
                                      const SizedBox(width: 8),
                                      Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 9, vertical: 5),
                                          decoration: BoxDecoration(
                                              color: theme.primary
                                                  .withOpacity(.16),
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                          child: Text(label,
                                              style: theme.bodySmall.copyWith(
                                                  color: theme.primary,
                                                  fontWeight:
                                                      FontWeight.w600))),
                                    ]),
                                const SizedBox(height: 10),
                                SizedBox(
                                    height: 30,
                                    child: TaskAssigneeNames(
                                        taskRef: task.reference,
                                        fallback: 'Project members')),
                                if (weightText != null) ...[
                                  const SizedBox(height: 6),
                                  Row(children: [
                                    Icon(Icons.balance,
                                        size: 16, color: theme.secondaryText),
                                    const SizedBox(width: 6),
                                    Text('Estimated weight: $weightText',
                                        style: theme.bodySmall.copyWith(
                                            color: theme.secondaryText)),
                                  ]),
                                ],
                              ])),
                    ));
              });
        });
  }
}
