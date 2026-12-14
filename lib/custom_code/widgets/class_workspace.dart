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

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/app_state.dart';
import '/custom_code/actions/index.dart' as actions;

typedef _Doc = QueryDocumentSnapshot<Map<String, dynamic>>;

// Used by random assignment and tested independently from Firebase/UI.
List<List<T>> buildClassProjectGroups<T>(
  List<T> students,
  int size, {
  Random? random,
}) {
  if (size < 1 || size > 8) throw RangeError.range(size, 1, 8, 'size');
  final shuffled = List<T>.of(students)..shuffle(random ?? Random.secure());
  return [
    for (var start = 0; start < shuffled.length; start += size)
      shuffled.sublist(start, min(start + size, shuffled.length)),
  ];
}

class ClassWorkspace extends StatefulWidget {
  const ClassWorkspace({super.key, this.width, this.height});
  final double? width;
  final double? height;
  @override
  State<ClassWorkspace> createState() => _ClassWorkspaceState();
}

class _ClassWorkspaceState extends State<ClassWorkspace> {
  final _db = FirebaseFirestore.instance;
  DocumentReference<Map<String, dynamic>>? _class;
  late final String? _uid = FirebaseAuth.instance.currentUser?.uid;
  late final DocumentReference<Map<String, dynamic>>? _me =
      _uid == null ? null : _db.collection('users').doc(_uid);
  late final Future<DocumentSnapshot<Map<String, dynamic>>>? _profile =
      _me?.get();
  bool _busy = false;
  final Set<String> _synced = {};
  FlutterFlowTheme get _theme => FlutterFlowTheme.of(context);
  List<DocumentReference> _refs(dynamic value) =>
      value is List ? value.whereType<DocumentReference>().toList() : [];
  Map<String, dynamic> _names(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : {};
  String _studentName(DocumentReference ref, Map<String, dynamic> names) {
    final name = names[ref.id];
    return name is String && name.trim().isNotEmpty
        ? name.trim()
        : 'Student ${ref.id.substring(0, min(6, ref.id.length))}';
  }

  void _message(String text) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save(Future<void> Function() job) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await job();
    } on FirebaseException catch (e) {
      _message(
        e.code == 'permission-denied'
            ? 'Permission denied. Check class membership and project limits.'
            : 'Could not save. Check your connection and try again.',
      );
    } on FormatException catch (e) {
      _message(e.message);
    } catch (_) {
      _message('Could not complete this action. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<T?> _dialog<T>({
    required String title,
    required Widget content,
    required List<Widget> Function(BuildContext) buttons,
  }) =>
      showDialog<T>(
        context: context,
        builder: (ctx) => _classFormDialog(context,
            title: Text(title), content: content, actions: buttons(ctx)),
      );
  Widget _input(
    TextEditingController c,
    String label, {
    int lines = 1,
    int? limit,
    bool numeric = false,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          maxLines: lines,
          maxLength: limit,
          keyboardType: numeric ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(labelText: label),
        ),
      );
  Widget _button(String title, VoidCallback action,
          {bool outlined = false, IconData? icon}) =>
      outlined
          ? OutlinedButton(onPressed: _busy ? null : action, child: Text(title))
          : FilledButton.icon(
              onPressed: _busy ? null : action,
              icon: Icon(icon ?? Icons.add_rounded, size: 18),
              label: Text(title),
              style: FilledButton.styleFrom(
                backgroundColor: _theme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                textStyle: _theme.titleSmall,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
  Widget _label(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Text(text, style: _theme.titleMedium),
      );
  Widget _empty(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Text(text, style: _theme.bodyMedium),
      );
  Widget _card({
    required String title,
    required String detail,
    required VoidCallback onTap,
    String? caption,
    IconData icon = Icons.chevron_right,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: _theme.secondaryBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                        color: _theme.primary.withOpacity(.12),
                        borderRadius: BorderRadius.circular(10)),
                    child: Icon(
                        icon == Icons.chevron_right
                            ? Icons.folder_outlined
                            : icon,
                        color: _theme.primary,
                        size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: _theme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (caption != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(caption,
                                style: _theme.bodySmall
                                    .copyWith(color: _theme.secondaryText)),
                          ),
                        if (detail.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              detail,
                              style: _theme.bodyMedium
                                  .copyWith(color: _theme.secondaryText),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.chevron_right,
                      color: _theme.secondaryText, size: 20),
                ],
              ),
            ),
          ),
        ),
      );
  Future<void> _openProject(DocumentReference project) async {
    await _save(() async {
      FFAppState().update(() => FFAppState().selectedProjectRef = project);
      await actions.rememberProject(project);
      if (mounted) context.pushNamed('ProjectDashboard');
    });
  }

  Widget _projectCard(_Doc project) {
    final p = project.data();
    return _card(
      title: '${p['name'] ?? 'Project'}',
      detail: '${p['description'] ?? ''}',
      caption: '${_refs(p['member_refs']).length} members',
      onTap: () => _openProject(project.reference),
    );
  }

  Future<void> _createClass() async {
    final name = TextEditingController(),
        description = TextEditingController(),
        course = TextEditingController(),
        term = TextEditingController();
    final ok = await _dialog<bool>(
      title: 'New class',
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _input(name, 'Class name', limit: 120),
            _input(description, 'Description', lines: 3, limit: 4000),
            _input(course, 'Course code', limit: 120),
            _input(term, 'Term', limit: 120),
          ],
        ),
      ),
      buttons: (ctx) => [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Create class'),
        ),
      ],
    );
    final n = name.text.trim(),
        d = description.text.trim(),
        c = course.text.trim(),
        t = term.text.trim();
    for (final controller in [name, description, course, term]) {
      controller.dispose();
    }
    if (ok != true || !mounted) return;
    if (n.isEmpty) {
      _message('Enter a class name.');
      return;
    }
    await _save(() async {
      final ref = _db.collection('classes').doc();
      await ref.set({
        'name': n,
        'description': d,
        'course_code': c,
        'term': t,
        'created_at': FieldValue.serverTimestamp(),
        'join_code': ref.id,
        'status': 'active',
        'instructor_refs': [_me!],
        'student_refs': [],
        'student_names': {},
        'allow_student_project_creation': false,
      });
      if (mounted) setState(() => _class = ref);
    });
  }

  Future<void> _joinClass(String displayName) async {
    final code = TextEditingController();
    final ok = await _dialog<bool>(
      title: 'Join class',
      content: _input(code, 'Class join code', limit: 128),
      buttons: (ctx) => [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Join class'),
        ),
      ],
    );
    final id = code.text.trim();
    code.dispose();
    if (ok != true || !mounted) return;
    if (id.length < 20 || id.contains('/')) {
      _message('Enter a valid class code.');
      return;
    }
    await _save(() async {
      final ref = _db.collection('classes').doc(id);
      await _db.runTransaction((tx) async {
        final doc = await tx.get(ref), c = doc.data();
        if (c == null || c['status'] != 'active' || c['join_code'] != id)
          throw const FormatException('Class not found or no longer active.');
        if (_refs(c['instructor_refs']).contains(_me))
          throw const FormatException('You already teach this class.');
        if (!_refs(c['student_refs']).contains(_me))
          tx.update(ref, {
            'student_refs': FieldValue.arrayUnion([_me!]),
            FieldPath(['student_names', _uid!]): displayName,
          });
      });
      if (mounted) setState(() => _class = ref);
    });
  }

  void _syncName(_Doc doc, String name) {
    if (_names(doc.data()['student_names'])[_uid] == name ||
        !_synced.add('${doc.id}:$name')) return;
    doc.reference.update({
      FieldPath(['student_names', _uid!]): name,
    }).catchError((Object _) {
      _synced.remove('${doc.id}:$name');
    });
  }

  Query<Map<String, dynamic>> _classProjects(
    DocumentReference ref,
    bool teacher,
  ) =>
      _db.collection('projects').where('class_ref', isEqualTo: ref).where(
          teacher ? 'instructor_refs' : 'member_refs',
          arrayContains: _me);
  @override
  Widget build(BuildContext context) => SizedBox(
        width: widget.width,
        height: widget.height,
        child: _me == null
            ? const Center(child: Text('Sign in to view your classes.'))
            : FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: _profile,
                builder: (context, profile) {
                  if (profile.hasError)
                    return const Center(
                      child: Text(
                        'Could not load your account. Reopen this page to retry.',
                      ),
                    );
                  if (!profile.hasData)
                    return const Center(child: CircularProgressIndicator());
                  final data = profile.data!.data() ?? {},
                      teacher = data['role'] == 'Administrator',
                      name = data['display_name'] as String? ?? '';
                  return Column(
                    children: [
                      if (_busy) const LinearProgressIndicator(minHeight: 2),
                      Expanded(
                        child: _class == null
                            ? _home(teacher, name)
                            : _detail(teacher, name),
                      ),
                    ],
                  );
                },
              ),
      );
  Widget _home(bool teacher, String name) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              Text('My Classes', style: _theme.headlineSmall),
              _button(
                teacher ? 'New Class' : 'Join Class',
                () => teacher ? _createClass() : _joinClass(name),
                icon: teacher ? Icons.add_rounded : Icons.group_add_outlined,
              ),
            ],
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _db
                .collection('classes')
                .where(
                  teacher ? 'instructor_refs' : 'student_refs',
                  arrayContains: _me,
                )
                .snapshots(),
            builder: (ctx, s) {
              if (s.hasError)
                return _empty(
                  'Could not load classes. Check your connection and reopen this page.',
                );
              if (!s.hasData)
                return const Center(child: CircularProgressIndicator());
              final docs = s.data!.docs;
              if (docs.isEmpty)
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: _theme.secondaryBackground,
                      borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    Icon(Icons.school_outlined,
                        color: _theme.primary, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(
                            teacher
                                ? 'Create your first class to get started.'
                                : 'Join a class using the code from your instructor.',
                            style: _theme.bodyMedium
                                .copyWith(color: _theme.secondaryText))),
                  ]),
                );
              return Column(
                children: docs.map((doc) {
                  final c = doc.data();
                  if (!teacher) _syncName(doc, name);
                  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _classProjects(doc.reference, teacher).snapshots(),
                    builder: (ctx, projects) => _card(
                      title: '${c['name'] ?? 'Class'}',
                      detail: '${c['description'] ?? ''}',
                      caption:
                          'Class · ${_refs(c['student_refs']).length} students · ${projects.hasData ? projects.data!.docs.length : '—'} ${teacher ? 'projects' : 'of your projects'}',
                      icon: Icons.school_outlined,
                      onTap: () => setState(() => _class = doc.reference),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          if (!teacher) ...[
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text('My Projects', style: _theme.headlineSmall),
                _button(
                  'Create / Join Project',
                  () => _save(() => actions.projectActions(context)),
                  icon: Icons.add_rounded,
                ),
              ],
            ),
            const SizedBox(height: 12),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _db
                  .collection('projects')
                  .where('member_refs', arrayContains: _me)
                  .snapshots(),
              builder: (ctx, s) {
                if (s.hasError) return _empty('Could not load projects.');
                if (!s.hasData)
                  return const Center(child: CircularProgressIndicator());
                final docs = s.data!.docs
                    .where((p) => p.data()['class_ref'] == null)
                    .toList();
                return docs.isEmpty
                    ? _empty('Create or join an independent project.')
                    : Column(children: docs.map(_projectCard).toList());
              },
            ),
          ],
        ],
      );
  Widget _detail(
    bool accountTeacher,
    String displayName,
  ) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _class!.snapshots(),
        builder: (ctx, s) {
          if (s.hasError)
            return Column(
              children: [
                TextButton(
                  onPressed: () => setState(() => _class = null),
                  child: const Text('Back to classes'),
                ),
                _empty('Could not load this class.'),
              ],
            );
          if (!s.hasData)
            return const Center(child: CircularProgressIndicator());
          final c = s.data!.data();
          if (c == null)
            return Column(
              children: [
                TextButton(
                  onPressed: () => setState(() => _class = null),
                  child: const Text('Back to classes'),
                ),
                _empty('Class no longer exists.'),
              ],
            );
          final teacher = _refs(c['instructor_refs']).contains(_me),
              students = _refs(c['student_refs']),
              names = _names(c['student_names']);
          if (!teacher && !students.contains(_me))
            return _empty('You are not enrolled in this class.');
          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _classProjects(_class!, teacher).snapshots(),
            builder: (ctx, projects) {
              final docs = projects.data?.docs ?? <_Doc>[];
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setState(() => _class = null),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('My Classes'),
                    ),
                  ),
                  Text('${c['name'] ?? 'Class'}', style: _theme.headlineSmall),
                  if ('${c['course_code'] ?? ''} ${c['term'] ?? ''}'
                      .trim()
                      .isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${c['course_code'] ?? ''} · ${c['term'] ?? ''}',
                        style: _theme.labelMedium,
                      ),
                    ),
                  if ('${c['description'] ?? ''}'.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child:
                          Text('${c['description']}', style: _theme.bodyMedium),
                    ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 20,
                    runSpacing: 10,
                    children: [
                      Text(
                        '${students.length} students',
                        style: _theme.titleMedium,
                      ),
                      Text(
                        '${docs.length} ${teacher ? 'projects' : 'of your projects'}',
                        style: _theme.titleMedium,
                      ),
                    ],
                  ),
                  if (teacher) ...[
                    const SizedBox(height: 16),
                    SelectableText(
                      'Class code: ${c['join_code'] ?? _class!.id}',
                      style: _theme.bodyMedium,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(
                                text: '${c['join_code'] ?? _class!.id}'),
                          );
                          _message('Class code copied.');
                        },
                        icon: const Icon(Icons.copy, size: 18),
                        label: const Text('Copy class code'),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Allow students to create projects',
                        style: _theme.bodyMedium,
                      ),
                      value: c['allow_student_project_creation'] == true,
                      onChanged: _busy
                          ? null
                          : (v) => _save(
                                () => _class!.update({
                                  'allow_student_project_creation': v,
                                }),
                              ),
                    ),
                  ],
                  _label('Projects'),
                  if (teacher || c['allow_student_project_creation'] == true)
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _button(
                            'Create Project', () => _createProject(c, teacher)),
                        if (teacher)
                          _button(
                            'Random Groups',
                            () => _randomGroups(c),
                            outlined: true,
                          )
                        else
                          _button(
                            'Join Project',
                            () => _joinProject(displayName),
                            outlined: true,
                          ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  if (projects.hasError)
                    _empty(
                      'Could not load class projects. Check your connection and Firestore indexes.',
                    )
                  else if (!projects.hasData)
                    const Center(child: CircularProgressIndicator())
                  else if (docs.isEmpty)
                    _empty(
                      teacher
                          ? 'No projects yet. Create a project or assign random groups.'
                          : 'You have not joined a project in this class yet.',
                    )
                  else
                    ...docs.map(_projectCard),
                  if (teacher) ...[
                    _label('Students'),
                    if (students.isEmpty)
                      _empty('Share the class code so students can join.'),
                    ...students.map(
                      (student) => _card(
                        title: _studentName(student, names),
                        detail:
                            '${docs.where((p) => _refs(p.data()['member_refs']).contains(student)).length} projects',
                        icon: Icons.person_outline,
                        onTap: () => _studentProjects(student, names, docs),
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      );
  Future<void> _studentProjects(
    DocumentReference student,
    Map<String, dynamic> names,
    List<_Doc> projects,
  ) async {
    final mine = projects
        .where((p) => _refs(p.data()['member_refs']).contains(student))
        .toList();
    final chosen = await _dialog<DocumentReference>(
      title: _studentName(student, names),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mine.isEmpty) const Text('No projects in this class yet.'),
            ...mine.map(
              (p) => ListTile(
                title: Text('${p.data()['name'] ?? 'Project'}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.of(context, rootNavigator: true).pop(p.reference),
              ),
            ),
          ],
        ),
      ),
      buttons: (ctx) => [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
      ],
    );
    if (chosen != null && mounted) await _openProject(chosen);
  }

  Map<String, dynamic> _projectData(
    DocumentReference ref,
    String name,
    String description,
    List<DocumentReference> members,
    int capacity,
    Map<String, dynamic> c,
  ) =>
      {
        'name': name,
        'description': description,
        'member_refs': members,
        'created_by_ref': _me,
        'owner_ref': _me,
        'class_ref': _class,
        'instructor_refs': c['instructor_refs'],
        'status': 'active',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
        'due_date': null,
        'join_code': ref.id,
        'max_students': capacity,
        'student_count': members.length,
        'allow_student_task_creation': true,
        'member_names': {},
      };
  Future<void> _createProject(Map<String, dynamic> c, bool teacher) async {
    final name = TextEditingController(),
        description = TextEditingController(),
        capacity = TextEditingController(text: '4');
    final selected = <DocumentReference>{},
        students = _refs(c['student_refs']),
        names = _names(c['student_names']);
    final ok = await _dialog<bool>(
      title: 'New class project',
      content: StatefulBuilder(
        builder: (ctx, refresh) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _input(name, 'Project name', limit: 120),
              _input(description, 'Description', lines: 3, limit: 4000),
              _input(capacity, 'Maximum students (1–8)', numeric: true),
              if (teacher) ...[
                const Text('Select students (optional)'),
                ...students.map(
                  (student) => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_studentName(student, names)),
                    value: selected.contains(student),
                    onChanged: (v) => refresh(() {
                      if (v == true)
                        selected.add(student);
                      else
                        selected.remove(student);
                    }),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      buttons: (ctx) => [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Create project'),
        ),
      ],
    );
    final n = name.text.trim(),
        d = description.text.trim(),
        max = int.tryParse(capacity.text.trim());
    for (final x in [name, description, capacity]) {
      x.dispose();
    }
    if (ok != true || !mounted) return;
    if (n.isEmpty ||
        max == null ||
        max < 1 ||
        max > 8 ||
        selected.length > max) {
      _message(
        'Enter a project name and a limit from 1–8, with no more than that many selected students.',
      );
      return;
    }
    await _save(() async {
      final latest = await _class!.get(), data = latest.data();
      if (data == null) throw const FormatException('Class not found.');
      final ref = _db.collection('projects').doc(),
          members = teacher ? selected.toList() : <DocumentReference>[_me!],
          batch = _db.batch();
      batch.set(ref, _projectData(ref, n, d, members, max, data));
      if (!teacher)
        batch.update(_me!, {
          'project_refs': FieldValue.arrayUnion([ref]),
        });
      await batch.commit();
      _message('Project created.');
    });
  }

  Future<void> _randomGroups(Map<String, dynamic> c) async {
    final name = TextEditingController(text: 'Class Project'),
        size = TextEditingController(text: '4');
    final ok = await _dialog<bool>(
      title: 'Assign random groups',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Creates new projects and assigns every enrolled student once. Existing projects stay as they are.',
          ),
          const SizedBox(height: 16),
          _input(name, 'Project name prefix', limit: 100),
          _input(size, 'Students per group (1–8)', numeric: true),
        ],
      ),
      buttons: (ctx) => [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Create groups'),
        ),
      ],
    );
    final prefix = name.text.trim(), count = int.tryParse(size.text.trim());
    name.dispose();
    size.dispose();
    if (ok != true || !mounted) return;
    if (prefix.isEmpty || count == null || count < 1 || count > 8) {
      _message('Enter a name and group size from 1–8.');
      return;
    }
    await _save(() async {
      final latest = await _class!.get(), data = latest.data();
      if (data == null) throw const FormatException('Class not found.');
      final students = _refs(data['student_refs']);
      if (students.isEmpty)
        throw const FormatException('Students need to join the class first.');
      if ((students.length / count).ceil() > 450)
        throw const FormatException(
          'Please use a larger group size for this class.',
        );
      final batch = _db.batch();
      var group = 0;
      for (final members in buildClassProjectGroups(students, count)) {
        final ref = _db.collection('projects').doc();
        batch.set(
          ref,
          _projectData(
            ref,
            '$prefix · Group ${++group}',
            '',
            members,
            count,
            data,
          ),
        );
      }
      await batch.commit();
      _message('$group group projects created.');
    });
  }

  Future<void> _joinProject(String displayName) async {
    final code = TextEditingController();
    final ok = await _dialog<bool>(
      title: 'Join class project',
      content: _input(code, 'Project join code', limit: 128),
      buttons: (ctx) => [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Join project'),
        ),
      ],
    );
    final id = code.text.trim();
    code.dispose();
    if (ok != true || !mounted) return;
    if (id.length < 20 || id.contains('/')) {
      _message('Enter a valid project code.');
      return;
    }
    // Rules intentionally forbid reading projects before membership. The batch
    // adds only this student; the rules validate class enrollment and capacity.
    await _save(() async {
      final ref = _db.collection('projects').doc(id), batch = _db.batch();
      batch.update(ref, {
        'class_ref': _class,
        'member_refs': FieldValue.arrayUnion([_me!]),
        'student_count': FieldValue.increment(1),
        'updated_at': FieldValue.serverTimestamp(),
        FieldPath(['member_names', _uid!]): displayName,
      });
      batch.update(_me!, {
        'project_refs': FieldValue.arrayUnion([ref]),
      });
      await batch.commit();
      _message('Project joined.');
    });
  }
}

ThemeData _classFormTheme(BuildContext context) {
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

Widget _classFormDialog(BuildContext context,
    {required Widget title, Widget? content, List<Widget>? actions}) {
  return Theme(
      data: _classFormTheme(context),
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
