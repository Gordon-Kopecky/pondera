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

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> openStudentTask(
  BuildContext context,
  DocumentReference? taskRef,
) async {
  if (taskRef == null) return;
  final snapshot = await taskRef.get();
  final data = snapshot.data() as Map<String, dynamic>?;
  if (!context.mounted || data == null) return;
  final status = data['status'] as String? ?? 'todo';
  final assignedRefs = (data['assigned_user_refs'] as List<dynamic>? ?? [])
      .whereType<DocumentReference>()
      .toList();
  final projectRef = data['project_ref'] as DocumentReference?;
  final projectData =
      (await projectRef?.get())?.data() as Map<String, dynamic>?;
  final memberNames = projectData?['member_names'] is Map
      ? Map<String, dynamic>.from(projectData!['member_names'] as Map)
      : <String, dynamic>{};
  final classRef = projectData?['class_ref'];
  if (classRef is DocumentReference) {
    final roster = (await classRef.get()).data() as Map<String, dynamic>?;
    if (roster?['student_names'] is Map) {
      for (final entry in (roster!['student_names'] as Map).entries) {
        if (memberNames[entry.key] is! String ||
            (memberNames[entry.key] as String).trim().isEmpty)
          memberNames['${entry.key}'] = entry.value;
      }
    }
  }
  final assignedNames = assignedRefs.map((ref) {
    final name = memberNames[ref.id];
    return name is String && name.trim().isNotEmpty
        ? name.trim()
        : 'Project member';
  }).toList();
  if (!context.mounted) return;
  final uid = FirebaseAuth.instance.currentUser?.uid;
  final isMember = (projectData?['member_refs'] as List<dynamic>? ?? [])
      .whereType<DocumentReference>()
      .any((ref) => ref.id == uid);
  final isInstructor = (projectData?['instructor_refs'] as List<dynamic>? ?? [])
      .whereType<DocumentReference>()
      .any((ref) => ref.id == uid);
  if (!isMember && isInstructor) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => _ponderaFormDialog(
        context,
        title: Text(data['name'] as String? ?? 'Task'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data['description'] as String? ?? ''),
              const SizedBox(height: 16),
              Text(
                'Assigned to: ${assignedNames.isEmpty ? 'Unassigned' : assignedNames.join(', ')}',
              ),
              const SizedBox(height: 12),
              Text('Status: $status'),
              const SizedBox(height: 12),
              const Text('Instructor view · read only'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
    return;
  }
  final choice = await showDialog<String>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFF1B273B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFF42516B)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'TASK DETAILS',
                      style: TextStyle(
                        color: Color(0xFFBB86FC),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close, color: Colors.white70),
                  ),
                ],
              ),
              Text(
                data['name'] as String? ?? '',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Description',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                (data['description'] as String?)?.isNotEmpty == true
                    ? data['description'] as String
                    : 'No description',
                style: const TextStyle(color: Color(0xFF9BAAC0)),
              ),
              const SizedBox(height: 18),
              const Text(
                'Assigned to',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                assignedNames.isEmpty ? 'Unassigned' : assignedNames.join(', '),
                style: const TextStyle(color: Color(0xFF9BAAC0)),
              ),
              const SizedBox(height: 18),
              const Text(
                'Status',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF101827),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: ['todo', 'inprogress', 'completed'].contains(status)
                        ? status
                        : 'todo',
                    isExpanded: true,
                    dropdownColor: const Color(0xFF25344D),
                    iconEnabledColor: const Color(0xFFBB86FC),
                    style: const TextStyle(
                      color: Color(0xFFBB86FC),
                      fontSize: 16,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'todo', child: Text('To Do')),
                      DropdownMenuItem(
                        value: 'inprogress',
                        child: Text('In Progress'),
                      ),
                      DropdownMenuItem(
                        value: 'completed',
                        child: Text('Completed'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null && value != status)
                        Navigator.pop(dialogContext, 'status:$value');
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Proof of work',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF42516B)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      color: Color(0xFFBB86FC),
                      size: 32,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No proof uploaded yet',
                      style: TextStyle(color: Color(0xFF9BAAC0)),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Uploads coming later',
                      style: TextStyle(
                        color: Color(0xFF9BAAC0),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFAA4EED),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => Navigator.pop(dialogContext, 'edit'),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit task'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () => Navigator.pop(dialogContext, 'delete'),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete task'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFFF9C9C),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (!context.mounted || choice == null) return;
  try {
    if (choice == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (confirmContext) => _ponderaFormDialog(
          context,
          title: const Text('Delete task?'),
          content: const Text('This task will be permanently deleted.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(confirmContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(confirmContext, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (confirmed == true) await taskRef.delete();
    } else if (choice.startsWith('status:')) {
      final nextStatus = choice.substring(7);
      // Credit goes to the task's assignees, not to whoever marks it complete.
      await taskRef.update({
        'status': nextStatus,
        if (nextStatus == 'completed' && data['completed_at'] == null)
          'completed_at': FieldValue.serverTimestamp(),
        if (nextStatus == 'completed' && assignedRefs.isNotEmpty)
          'completed_by_refs': FieldValue.arrayUnion(assignedRefs),
      });
      if (nextStatus == 'completed' &&
          assignedRefs.isEmpty &&
          context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Task completed. It has no assignees, so no one gets credit for it. Assign it to give credit.',
            ),
          ),
        );
      }
    } else if (choice == 'edit') {
      final project = projectData;
      if (!context.mounted || project == null) return;
      final members = (project['member_refs'] as List<dynamic>? ?? [])
          .whereType<DocumentReference>()
          .toList();
      final labels = <String>[];
      for (var i = 0; i < members.length; i++) {
        final name = memberNames[members[i].id];
        labels.add(
          name is String && name.trim().isNotEmpty
              ? name.trim()
              : 'Project member ${i + 1}',
        );
      }
      if (!context.mounted) return;
      final assigned = (data['assigned_user_refs'] as List<dynamic>? ?? [])
          .whereType<DocumentReference>()
          .map((ref) => ref.path)
          .toSet();
      DateTime? due = (data['due_date'] as Timestamp?)?.toDate();
      final name = TextEditingController(text: data['name'] as String? ?? '');
      final description = TextEditingController(
        text: data['description'] as String? ?? '',
      );
      final save = await showDialog<bool>(
        context: context,
        builder: (editContext) => StatefulBuilder(
          builder: (editContext, refresh) => _ponderaFormDialog(
            context,
            title: const Text('Edit task'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    maxLength: 120,
                    decoration: const InputDecoration(
                      labelText: 'Task name',
                    ),
                  ),
                  TextField(
                    controller: description,
                    maxLength: 4000,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                    ),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                    ),
                    title: Text(
                      due == null
                          ? 'No due date'
                          : 'Due ${due!.year}-${due!.month}-${due!.day}',
                    ),
                    trailing: due == null
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => refresh(() => due = null),
                          ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: editContext,
                        initialDate: due ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                        builder: (pickerContext, child) => Theme(
                          data: _ponderaFormTheme(pickerContext),
                          child: child!,
                        ),
                      );
                      if (picked != null && editContext.mounted)
                        refresh(() => due = picked);
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Assigned to',
                    style: TextStyle(
                      color: Color(0xFFBB86FC),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  for (var i = 0; i < members.length; i++)
                    CheckboxListTile(
                      title: Text(labels[i]),
                      value: assigned.contains(members[i].path),
                      onChanged: (value) => refresh(() {
                        if (value == true) {
                          assigned.add(members[i].path);
                        } else {
                          assigned.remove(members[i].path);
                        }
                      }),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(editContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(editContext, true),
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      );
      final title = name.text.trim(), detail = description.text.trim();
      name.dispose();
      description.dispose();
      if (save == true && title.isNotEmpty)
        await taskRef.update({
          'name': title,
          'description': detail,
          'due_date': due == null ? null : Timestamp.fromDate(due!),
          'assigned_user_refs':
              members.where((ref) => assigned.contains(ref.path)).toList(),
        });
    }
  } on FirebaseException catch (e) {
    debugPrint('openStudentTask update failed: ${e.code} ${e.message}');
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update task (${e.code}).')),
      );
  }
}

ThemeData _ponderaFormTheme(BuildContext context) {
  const accent = Color(0xFFBB86FC);
  const panel = Color(0xFF1B273B);
  const muted = Color(0xFF9BAAC0);
  final base = Theme.of(context);
  final outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Color(0xFF42516B)),
  );
  return base.copyWith(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      onPrimary: Color(0xFF171023),
      secondary: accent,
      surface: panel,
      onSurface: Color(0xFFEDF0F7),
      error: Color(0xFFFF9C9C),
    ),
    textTheme: base.textTheme.apply(
      bodyColor: const Color(0xFFEDF0F7),
      displayColor: const Color(0xFFEDF0F7),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF101827),
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: const TextStyle(color: muted),
      floatingLabelStyle: const TextStyle(color: accent),
      counterStyle: const TextStyle(color: muted, fontSize: 11),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: accent,
      selectionColor: Color(0x554E2B7A),
      selectionHandleColor: accent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFFAA4EED),
        foregroundColor: Colors.white,
        minimumSize: const Size(96, 46),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        minimumSize: const Size(80, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      side: const BorderSide(color: muted),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    listTileTheme: ListTileThemeData(
      textColor: const Color(0xFFEDF0F7),
      iconColor: accent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    iconTheme: const IconThemeData(color: accent),
  );
}

Widget _ponderaFormDialog(
  BuildContext context, {
  required Widget title,
  Widget? content,
  List<Widget>? actions,
}) {
  return Theme(
    data: _ponderaFormTheme(context),
    child: AlertDialog(
      backgroundColor: const Color(0xFF1B273B),
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFF42516B)),
      ),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      actionsPadding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      actionsOverflowButtonSpacing: 8,
      titleTextStyle: const TextStyle(
        color: Color(0xFFEDF0F7),
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
      contentTextStyle: const TextStyle(
        color: Color(0xFF9BAAC0),
        fontSize: 14,
        height: 1.4,
      ),
      title: title,
      content: SizedBox(width: 420, child: content),
      actions: actions,
    ),
  );
}
