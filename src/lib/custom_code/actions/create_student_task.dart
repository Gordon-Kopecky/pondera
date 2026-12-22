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

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> createStudentTask(
    BuildContext context, DocumentReference? projectRef) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (projectRef == null || uid == null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Select a project first.')));
    return;
  }
  final project = (await projectRef.get()).data() as Map<String, dynamic>?;
  if (!context.mounted || project == null) return;
  final members = (project['member_refs'] as List<dynamic>? ?? [])
      .whereType<DocumentReference>()
      .toList();
  if (!members.any((ref) => ref.id == uid)) {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Instructor project view is read only.')));
    return;
  }
  final classRef = project['class_ref'];
  final roster = classRef is DocumentReference
      ? (await classRef.get()).data() as Map<String, dynamic>?
      : null;
  final names = project['member_names'] is Map
      ? Map<String, dynamic>.from(project['member_names'] as Map)
      : <String, dynamic>{};
  if (roster?['student_names'] is Map) {
    for (final entry in (roster!['student_names'] as Map).entries) {
      if (names[entry.key] is! String ||
          (names[entry.key] as String).trim().isEmpty)
        names['${entry.key}'] = entry.value;
    }
  }
  final labels = <String>[];
  for (var i = 0; i < members.length; i++) {
    final display = names[members[i].id];
    labels.add(display is String && display.trim().isNotEmpty
        ? display.trim()
        : members[i].id == uid
            ? 'You'
            : 'Project member ${i + 1}');
  }
  if (!context.mounted) return;
  final assigned = <String>{};
  DateTime? due;
  final name = TextEditingController();
  final description = TextEditingController();
  final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, refresh) => _ponderaFormDialog(
                context,
                title: const Text('New Task'),
                content: SingleChildScrollView(
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      TextField(
                          controller: name,
                          maxLength: 120,
                          decoration:
                              const InputDecoration(labelText: 'Task name')),
                      TextField(
                          controller: description,
                          maxLength: 4000,
                          maxLines: 3,
                          decoration:
                              const InputDecoration(labelText: 'Description')),
                      const SizedBox(height: 8),
                      ListTile(
                          leading: const Icon(Icons.calendar_today_outlined,
                              size: 20),
                          title: Text(due == null
                              ? 'No due date'
                              : 'Due ${due!.year}-${due!.month}-${due!.day}'),
                          onTap: () async {
                            final picked = await showDatePicker(
                                context: dialogContext,
                                initialDate: due ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                                builder: (pickerContext, child) => Theme(
                                    data: _ponderaFormTheme(pickerContext),
                                    child: child!));
                            if (picked != null && dialogContext.mounted)
                              refresh(() => due = picked);
                          }),
                      const SizedBox(height: 12),
                      const Text('Assigned to',
                          style: TextStyle(
                              color: Color(0xFFBB86FC),
                              fontWeight: FontWeight.w600)),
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
                                })),
                    ])),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text('Create'))
                ],
              )));
  final title = name.text.trim(), detail = description.text.trim();
  name.dispose();
  description.dispose();
  if (approved != true || !context.mounted) return;
  if (title.isEmpty) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Enter a task name.')));
    return;
  }
  try {
    await FirebaseFirestore.instance.collection('tasks').add({
      'name': title,
      'description': detail,
      'project_ref': projectRef,
      'assigned_user_refs':
          members.where((r) => assigned.contains(r.path)).toList(),
      'status': 'todo',
      'created_by_ref': FirebaseFirestore.instance.collection('users').doc(uid),
      'created_at': FieldValue.serverTimestamp(),
      'due_date': due == null ? null : Timestamp.fromDate(due!),
      'completed_at': null,
      'ai_weight': null,
      'estimated_hours': null,
      'weight_reasoning': null,
      'weight_override': null,
      'weight_overridden_by_ref': null,
      'weight_overridden_at': null,
      'completed_by_refs': [],
      'proof_attachments': [],
      'proof_submissions': [],
      'submitted_at': null,
    });
  } on FirebaseException catch (e) {
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.code == 'permission-denied'
              ? 'Task creation is not allowed for this project.'
              : 'Could not create task.')));
  }
}

ThemeData _ponderaFormTheme(BuildContext context) {
  const accent = Color(0xFFBB86FC);
  const panel = Color(0xFF1B273B);
  const muted = Color(0xFF9BAAC0);
  final base = Theme.of(context);
  final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF42516B)));
  return base.copyWith(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
        primary: accent,
        onPrimary: Color(0xFF171023),
        secondary: accent,
        surface: panel,
        onSurface: Color(0xFFEDF0F7),
        error: Color(0xFFFF9C9C)),
    textTheme: base.textTheme.apply(
        bodyColor: const Color(0xFFEDF0F7),
        displayColor: const Color(0xFFEDF0F7)),
    inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF101827),
        border: outline,
        enabledBorder: outline,
        focusedBorder: outline.copyWith(
            borderSide: const BorderSide(color: accent, width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: const TextStyle(color: muted),
        floatingLabelStyle: const TextStyle(color: accent),
        counterStyle: const TextStyle(color: muted, fontSize: 11)),
    textSelectionTheme: const TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: Color(0x554E2B7A),
        selectionHandleColor: accent),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFAA4EED),
            foregroundColor: Colors.white,
            minimumSize: const Size(96, 46),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle:
                const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
            foregroundColor: accent,
            minimumSize: const Size(80, 44),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)))),
    checkboxTheme: CheckboxThemeData(
        side: const BorderSide(color: muted),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
    listTileTheme: ListTileThemeData(
        textColor: const Color(0xFFEDF0F7),
        iconColor: accent,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    iconTheme: const IconThemeData(color: accent),
  );
}

Widget _ponderaFormDialog(BuildContext context,
    {required Widget title, Widget? content, List<Widget>? actions}) {
  return Theme(
      data: _ponderaFormTheme(context),
      child: AlertDialog(
          backgroundColor: const Color(0xFF1B273B),
          surfaceTintColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: Color(0xFF42516B))),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          contentPadding: const EdgeInsets.symmetric(horizontal: 24),
          actionsPadding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          actionsOverflowButtonSpacing: 8,
          titleTextStyle: const TextStyle(
              color: Color(0xFFEDF0F7),
              fontSize: 22,
              fontWeight: FontWeight.bold),
          contentTextStyle: const TextStyle(
              color: Color(0xFF9BAAC0), fontSize: 14, height: 1.4),
          title: title,
          content: SizedBox(width: 420, child: content),
          actions: actions));
}
