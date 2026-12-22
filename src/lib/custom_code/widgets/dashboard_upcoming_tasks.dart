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
import 'package:pondera/components/checkbox_widget.dart';
import 'package:pondera/custom_code/actions/open_student_task.dart';

class DashboardUpcomingTasks extends StatelessWidget {
  const DashboardUpcomingTasks(
      {super.key, this.width, this.height, this.projectRef});
  final double? width;
  final double? height;
  final DocumentReference? projectRef;

  @override
  Widget build(BuildContext context) {
    if (projectRef == null) return const SizedBox.shrink();
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('tasks')
            .where('project_ref', isEqualTo: projectRef)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Text('Unable to load tasks.');
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final tasks = snapshot.data!.docs
              .where((task) => task.data()['status'] != 'completed')
              .toList();
          tasks.sort((a, b) {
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
          final shown = tasks.take(5).toList();
          if (shown.isEmpty)
            return const Row(children: [
              Icon(Icons.check_circle_outline,
                  color: Color(0xFFA78BFA), size: 20),
              SizedBox(width: 8),
              Expanded(
                  child: Text("You're all caught up!",
                      style: TextStyle(color: Color(0xFF9BAAC0))))
            ]);
          return ListView.separated(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: shown.length,
              separatorBuilder: (_, __) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final task = shown[index], data = task.data();
                final status =
                    data['status'] == 'inprogress' ? 'In Progress' : 'To Do';
                return InkWell(
                    onTap: () => openStudentTask(context, task.reference),
                    child: CheckboxWidget(
                        key: ValueKey(task.id),
                        color: Colors.transparent,
                        disabled: true,
                        hasSubtitle: true,
                        isChecked: false,
                        label: data['name'] as String? ?? '',
                        subtitle: status));
              });
        });
  }
}
