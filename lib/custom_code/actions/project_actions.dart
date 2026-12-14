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
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pondera/app_state.dart';

Future<void> projectActions(BuildContext context) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;
  final operation = await showDialog<String>(
      context: context,
      builder: (ctx) => _ponderaFormDialog(
            context,
            title: const Text('Projects'),
            content: const Text('Create a project or join one with a code.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, 'join'),
                  child: const Text('Join project')),
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, 'create'),
                  child: const Text('Create project'))
            ],
          ));
  if (!context.mounted || operation == null) return;
  final title = TextEditingController();
  final description = TextEditingController();
  final capacity = TextEditingController(text: '4');
  final join = operation == 'join';
  final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => _ponderaFormDialog(
            context,
            title: Text(join ? 'Join project' : 'New project'),
            content: SingleChildScrollView(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  TextField(
                      controller: title,
                      maxLength: join ? 64 : 120,
                      decoration: InputDecoration(
                          labelText: join ? 'Join code' : 'Project name')),
                  if (!join)
                    TextField(
                        controller: description,
                        maxLines: 3,
                        maxLength: 4000,
                        decoration:
                            const InputDecoration(labelText: 'Description')),
                  if (!join) const SizedBox(height: 12),
                  if (!join)
                    TextField(
                        controller: capacity,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'Maximum students (1–8)')),
                ])),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel')),
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(join ? 'Join' : 'Create'))
            ],
          ));
  final name = title.text.trim(),
      detail = description.text.trim(),
      max = int.tryParse(capacity.text.trim());
  title.dispose();
  description.dispose();
  capacity.dispose();
  if (!context.mounted || ok != true) return;
  if (name.isEmpty ||
      (join && (name.length < 20 || name.contains('/'))) ||
      (!join && (max == null || max < 1 || max > 8))) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Check the project name, code, and student limit.')));
    return;
  }
  try {
    final db = FirebaseFirestore.instance, me = db.collection('users').doc(uid);
    final profile = await me.get();
    final memberName = profile.data()?['display_name'] as String? ?? '';
    final project = join
        ? db.collection('projects').doc(name)
        : db.collection('projects').doc();
    final batch = db.batch();
    if (join) {
      batch.update(project, {
        'member_refs': FieldValue.arrayUnion([me]),
        'student_count': FieldValue.increment(1),
        'updated_at': FieldValue.serverTimestamp(),
        FieldPath(['member_names', uid]): memberName
      });
    } else {
      batch.set(project, {
        'name': name,
        'description': detail,
        'member_refs': [me],
        'created_by_ref': me,
        'owner_ref': me,
        'class_ref': null,
        'instructor_refs': [],
        'status': 'active',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
        'due_date': null,
        'join_code': project.id,
        'max_students': max,
        'student_count': 1,
        'allow_student_task_creation': true,
        'member_names': {uid: memberName}
      });
    }
    batch.update(me, {
      'project_refs': FieldValue.arrayUnion([project])
    });
    await batch.commit();
    FFAppState().update(() => FFAppState().selectedProjectRef = project);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pondera.lastProject.$uid', project.path);
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(join ? 'Project joined.' : 'Project created.')));
  } on FirebaseException catch (_) {
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Could not save. Check the project code, membership, and student limit.')));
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
