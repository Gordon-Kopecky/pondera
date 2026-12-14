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
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:pondera/app_state.dart';
import 'package:pondera/flutter_flow/flutter_flow_theme.dart';

class ContributionReportView extends StatelessWidget {
  const ContributionReportView({super.key, this.width, this.height});
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final projectRef = FFAppState().selectedProjectRef;
    final theme = FlutterFlowTheme.of(context);
    if (projectRef == null)
      return Text('Select a project first.',
          style: TextStyle(color: theme.secondaryText));
    return SizedBox(
        width: width,
        height: height,
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: projectRef
                .collection('contributionReports')
                .orderBy('created_at', descending: true)
                .limit(1)
                .snapshots(),
            builder: (context, reportSnap) => StreamBuilder<DocumentSnapshot>(
                stream: projectRef.snapshots(),
                builder: (context, projectSnap) => StreamBuilder<
                        QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('tasks')
                        .where('project_ref', isEqualTo: projectRef)
                        .snapshots(),
                    builder: (context, taskSnap) {
                      if (reportSnap.hasError ||
                          projectSnap.hasError ||
                          taskSnap.hasError) {
                        return Text('Unable to load the report.',
                            style: TextStyle(color: theme.error));
                      }
                      if (!reportSnap.hasData ||
                          !projectSnap.hasData ||
                          !taskSnap.hasData)
                        return const Center(child: CircularProgressIndicator());
                      if (reportSnap.data!.docs.isEmpty) {
                        return Text(
                            'No report yet. Run Analyze contributions on the project page.',
                            style: TextStyle(color: theme.secondaryText));
                      }
                      final report = reportSnap.data!.docs.first.data();
                      final project =
                          projectSnap.data!.data() as Map<String, dynamic>? ??
                              {};
                      final names = project['member_names'] is Map
                          ? Map<String, dynamic>.from(
                              project['member_names'] as Map)
                          : <String, dynamic>{};
                      String nameOf(String uid) {
                        final raw = names[uid];
                        return raw is String && raw.trim().isNotEmpty
                            ? raw.trim()
                            : 'Former member';
                      }

                      final tasks = taskSnap.data!.docs
                          .where((task) => task.data()['status'] == 'completed')
                          .toList();
                      final classRef = project['class_ref'];
                      if (classRef is! DocumentReference) {
                        return _ReportBody(
                            report: report,
                            tasks: tasks,
                            nameOf: nameOf,
                            canOverride: false);
                      }
                      // Only an administrator listed on this project's class may override weights.
                      return StreamBuilder<DocumentSnapshot>(
                          stream: classRef.snapshots(),
                          builder: (context, classSnap) {
                            final classData =
                                classSnap.data?.data() as Map<String, dynamic>?;
                            final uid = FirebaseAuth.instance.currentUser?.uid;
                            final canOverride = uid != null &&
                                (classData?['instructor_refs']
                                            as List<dynamic>? ??
                                        [])
                                    .whereType<DocumentReference>()
                                    .any((ref) => ref.id == uid);
                            return _ReportBody(
                                report: report,
                                tasks: tasks,
                                nameOf: nameOf,
                                canOverride: canOverride);
                          });
                    }))));
  }
}

class _ReportBody extends StatelessWidget {
  const _ReportBody(
      {required this.report,
      required this.tasks,
      required this.nameOf,
      required this.canOverride});
  final Map<String, dynamic> report;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> tasks;
  final String Function(String uid) nameOf;
  final bool canOverride;

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final needsReview = report['status'] == 'needs_review';
    final created = (report['created_at'] as Timestamp?)?.toDate();
    final confidence = report['confidence'] as String?;
    final flags =
        (report['flags'] as List<dynamic>? ?? []).whereType<String>().toList();
    final imbalanced = (report['imbalance_user_ids'] as List<dynamic>? ?? [])
        .whereType<String>()
        .toSet();
    final shares = report['shares'] is Map
        ? Map<String, dynamic>.from(report['shares'] as Map)
            .entries
            .where((e) => e.value is num)
            .toList()
        : <MapEntry<String, dynamic>>[];
    shares.sort((a, b) => (b.value as num).compareTo(a.value as num));
    final weighted = tasks.toList()
      ..sort((a, b) => _weight(b.data()).compareTo(_weight(a.data())));

    return ListView(padding: EdgeInsets.zero, children: [
      Text(
          [
            if (created != null)
              'Generated ${DateFormat.yMMMd().add_jm().format(created)}',
            if (confidence != null) '$confidence confidence',
          ].join(' · '),
          style: theme.labelMedium.copyWith(color: theme.secondaryText)),
      const SizedBox(height: 16),
      if (needsReview) ...[
        _Card(
            borderColor: theme.warning,
            child: Text(
                'This analysis needs review, so shares were not calculated. Check that the right file is uploaded, '
                'or log any missing work as tasks, then run the analysis again.',
                style: theme.bodyMedium.copyWith(color: theme.primaryText))),
        const SizedBox(height: 24),
      ] else ...[
        _SectionTitle('Contribution Shares'),
        if (report['has_overrides'] == true)
          Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(children: [
                Icon(Icons.admin_panel_settings_outlined,
                    size: 16, color: theme.warning),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(
                        'Includes task weights overridden by an administrator',
                        style:
                            theme.labelMedium.copyWith(color: theme.warning))),
              ])),
        if (shares.isEmpty)
          Text('No shares in this report.',
              style: TextStyle(color: theme.secondaryText)),
        for (final share in shares)
          Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ShareRow(
                  name: nameOf(share.key),
                  percent: (share.value as num).toDouble(),
                  imbalanced: imbalanced.contains(share.key))),
        const SizedBox(height: 16),
      ],
      _SectionTitle('Flags'),
      _Card(
          child: flags.isEmpty
              ? Text('No flags.',
                  style: theme.bodyMedium.copyWith(color: theme.secondaryText))
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (var i = 0; i < flags.length; i++)
                    Padding(
                        padding: EdgeInsets.only(
                            bottom: i == flags.length - 1 ? 0 : 12),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(Icons.flag_outlined,
                                      size: 18, color: theme.warning)),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Text(flags[i],
                                      style: theme.bodyMedium
                                          .copyWith(color: theme.primaryText))),
                            ])),
                ])),
      const SizedBox(height: 16),
      _SectionTitle('Completed Tasks'),
      if (weighted.isEmpty)
        Text('No completed tasks.',
            style: TextStyle(color: theme.secondaryText)),
      for (final task in weighted)
        Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _TaskWeightCard(
                taskId: task.id,
                data: task.data(),
                nameOf: nameOf,
                canOverride: canOverride)),
    ]);
  }
}

double _weight(Map<String, dynamic> task) =>
    ((task['weight_override'] as num?) ?? (task['ai_weight'] as num?) ?? -1)
        .toDouble();

String _number(num value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(1);

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text,
            style: theme.titleMedium.copyWith(
                color: theme.primaryText, fontWeight: FontWeight.w700)));
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.borderColor});
  final Widget child;
  final Color? borderColor;
  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: theme.secondaryBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: borderColor ?? theme.alternate,
                width: borderColor == null ? 1 : 1.5)),
        child: child);
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow(
      {required this.name, required this.percent, required this.imbalanced});
  final String name;
  final double percent;
  final bool imbalanced;
  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    return _Card(
        borderColor: imbalanced ? theme.warning : null,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(name,
                    style: theme.bodyLarge.copyWith(
                        color: theme.primaryText,
                        fontWeight: FontWeight.w600))),
            Text('${_number(percent)}%',
                style: theme.titleMedium.copyWith(
                    color: imbalanced ? theme.warning : theme.primary)),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                  value: (percent / 100).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: theme.alternate,
                  color: imbalanced ? theme.warning : theme.primary)),
          if (imbalanced) ...[
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.warning_amber_rounded, size: 16, color: theme.warning),
              const SizedBox(width: 6),
              Expanded(
                  child: Text('Far from an equal share',
                      style: theme.labelMedium.copyWith(color: theme.warning))),
            ]),
          ],
        ]));
  }
}

class _TaskWeightCard extends StatelessWidget {
  const _TaskWeightCard(
      {required this.taskId,
      required this.data,
      required this.nameOf,
      required this.canOverride});
  final String taskId;
  final Map<String, dynamic> data;
  final String Function(String uid) nameOf;
  final bool canOverride;
  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final override = data['weight_override'] as num?;
    final aiWeight = data['ai_weight'] as num?;
    final weight = override ?? aiWeight;
    final overriddenAt = (data['weight_overridden_at'] as Timestamp?)?.toDate();
    final reasoning = data['weight_reasoning'] as String?;
    final doneBy = (data['completed_by_refs'] as List<dynamic>? ?? [])
        .whereType<DocumentReference>()
        .toList();
    final credited = doneBy.isNotEmpty
        ? doneBy
        : (data['assigned_user_refs'] as List<dynamic>? ?? [])
            .whereType<DocumentReference>()
            .toList();
    return _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(
            child: Text(data['name'] as String? ?? 'Untitled task',
                style: theme.bodyLarge.copyWith(
                    color: theme.primaryText, fontWeight: FontWeight.w600))),
        const SizedBox(width: 12),
        Text(weight == null ? 'Not weighted' : 'Weight ${_number(weight)}',
            style: theme.labelLarge.copyWith(
                color: weight == null
                    ? theme.secondaryText
                    : (override != null ? theme.warning : theme.primary))),
        // Administrators of this project's class only; the function re-checks on the server.
        if (canOverride && aiWeight != null) ...[
          const SizedBox(width: 8),
          // Round, tinted icon button like the app's header actions, in the primary purple.
          IconButton(
            tooltip: override != null ? 'Change override' : 'Override weight',
            icon: Icon(Icons.edit_rounded, size: 18, color: theme.primary),
            style: IconButton.styleFrom(
              backgroundColor: theme.primary.withAlpha(0x24),
              shape: const CircleBorder(),
              fixedSize: const Size(36, 36),
              minimumSize: const Size(36, 36),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => _OverrideDialog(
                    taskId: taskId,
                    taskName: data['name'] as String? ?? 'Untitled task',
                    aiWeight: aiWeight,
                    currentOverride: override)),
          ),
        ],
      ]),
      if (override != null) ...[
        const SizedBox(height: 4),
        Row(children: [
          Icon(Icons.admin_panel_settings_outlined,
              size: 14, color: theme.warning),
          const SizedBox(width: 4),
          Expanded(
              child: Text(
                  [
                    'Overridden by Administrator',
                    if (overriddenAt != null)
                      DateFormat.yMMMd().format(overriddenAt),
                    if (aiWeight != null) 'AI weight ${_number(aiWeight)}',
                  ].join(' · '),
                  style: theme.labelSmall.copyWith(color: theme.warning))),
        ]),
      ],
      if (credited.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text('Completed by ${credited.map((ref) => nameOf(ref.id)).join(', ')}',
            style: theme.labelMedium.copyWith(color: theme.secondaryText)),
      ],
      const SizedBox(height: 8),
      Text(
          reasoning != null && reasoning.trim().isNotEmpty
              ? reasoning
              : 'No reasoning yet. Run the analysis to weigh this task.',
          style: theme.bodyMedium.copyWith(color: theme.secondaryText)),
    ]));
  }
}

class _OverrideDialog extends StatefulWidget {
  const _OverrideDialog(
      {required this.taskId,
      required this.taskName,
      required this.aiWeight,
      required this.currentOverride});
  final String taskId;
  final String taskName;
  final num aiWeight;
  final num?
      currentOverride; // not `override`: that name would hide the @override annotation
  @override
  State<_OverrideDialog> createState() => _OverrideDialogState();
}

class _OverrideDialogState extends State<_OverrideDialog> {
  late final TextEditingController _controller = TextEditingController(
      text: _number(widget.currentOverride ?? widget.aiWeight));
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save(double? weight) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('overrideTaskWeight')
          .call(<String, dynamic>{'taskId': widget.taskId, 'weight': weight});
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(
          content: Text(weight == null
              ? 'AI weight restored. Shares updated.'
              : 'Weight overridden. Shares updated.')));
    } on FirebaseFunctionsException catch (e) {
      if (mounted)
        setState(() {
          _saving = false;
          _error = e.message ?? 'Could not save the weight (${e.code}).';
        });
    } catch (e) {
      if (mounted)
        setState(() {
          _saving = false;
          _error =
              'Could not save the weight. Check your connection and try again.';
        });
    }
  }

  void _submit() {
    final value = double.tryParse(_controller.text.trim());
    if (value == null || value < 0 || value > 100) {
      setState(() => _error = 'Enter a weight from 0 to 100.');
      return;
    }
    _save(value);
  }

  // Same layout as the app's Task details dialog (open_student_task.dart).
  @override
  Widget build(BuildContext context) {
    final overridden = widget.currentOverride != null;
    final warning = FlutterFlowTheme.of(context).warning;
    return Theme(
      data: _ponderaFormTheme(context),
      child: Dialog(
        backgroundColor: _panel,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: _outline)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Expanded(
                        child: Text('OVERRIDE WEIGHT',
                            style: TextStyle(
                                color: _accent,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2))),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ]),
                  Text(widget.taskName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text(
                      "Your weight replaces the AI's in this report, and every student's share is recalculated.",
                      style: TextStyle(color: _muted, height: 1.4)),
                  const SizedBox(height: 20),
                  IntrinsicHeight(
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                        Expanded(
                            child: _WeightTile(
                                label: 'AI weight',
                                value: _number(widget.aiWeight),
                                color: Colors.white)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: _WeightTile(
                          label: overridden ? 'Override' : 'In use',
                          value: _number(
                              widget.currentOverride ?? widget.aiWeight),
                          color: overridden ? warning : _accent,
                          icon: overridden
                              ? Icons.admin_panel_settings_outlined
                              : null,
                        )),
                      ])),
                  const SizedBox(height: 20),
                  const Text('New weight',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _controller,
                    enabled: !_saving,
                    autofocus: true,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onSubmitted: (_) => _submit(),
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: 'e.g. 15',
                      hintStyle: const TextStyle(color: _muted),
                      suffixText: 'of 100',
                      suffixStyle: const TextStyle(color: _muted),
                      helperText:
                          "Each task's share of the final deliverable, from 0 to 100.",
                      helperStyle: const TextStyle(color: _muted, fontSize: 12),
                      helperMaxLines: 2,
                      errorText: _error,
                      errorMaxLines: 3,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14)),
                        onPressed: _saving ? null : _submit,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.check_rounded, size: 18),
                        label: Text(_saving ? 'Saving…' : 'Save override'),
                      )),
                  if (overridden) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: _saving ? null : () => _save(null),
                          icon: const Icon(Icons.restore_rounded, size: 18),
                          label: Text(
                              'Restore AI weight (${_number(widget.aiWeight)})'),
                        )),
                  ],
                ]),
          ),
        ),
      ),
    );
  }
}

class _WeightTile extends StatelessWidget {
  const _WeightTile(
      {required this.label,
      required this.value,
      required this.color,
      this.icon});
  final String label;
  final String value;
  final Color color;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: _field,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _outline)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4)
            ],
            // Wraps rather than cutting off on narrow phones.
            Expanded(
                child: Text(label.toUpperCase(),
                    softWrap: true,
                    style: const TextStyle(
                        color: _muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0))),
          ]),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 24, fontWeight: FontWeight.bold)),
        ]),
      );
}

// The app's dialog palette and form theme, as in the other custom code dialogs.
const _accent = Color(0xFFBB86FC);
const _panel = Color(0xFF1B273B);
const _muted = Color(0xFF9BAAC0);
const _field = Color(0xFF101827);
const _outline = Color(0xFF42516B);

ThemeData _ponderaFormTheme(BuildContext context) {
  final base = Theme.of(context);
  final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _outline));
  return base.copyWith(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
        primary: _accent,
        onPrimary: Color(0xFF171023),
        secondary: _accent,
        surface: _panel,
        onSurface: Color(0xFFEDF0F7),
        error: Color(0xFFFF9C9C)),
    textTheme: base.textTheme.apply(
        bodyColor: const Color(0xFFEDF0F7),
        displayColor: const Color(0xFFEDF0F7)),
    inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _field,
        border: outline,
        enabledBorder: outline,
        disabledBorder: outline,
        focusedBorder: outline.copyWith(
            borderSide: const BorderSide(color: _accent, width: 1.5)),
        errorBorder: outline.copyWith(
            borderSide: const BorderSide(color: Color(0xFFFF9C9C))),
        focusedErrorBorder: outline.copyWith(
            borderSide: const BorderSide(color: Color(0xFFFF9C9C), width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: const TextStyle(color: _muted),
        floatingLabelStyle: const TextStyle(color: _accent)),
    textSelectionTheme: const TextSelectionThemeData(
        cursorColor: _accent,
        selectionColor: Color(0x554E2B7A),
        selectionHandleColor: _accent),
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
            foregroundColor: _accent,
            minimumSize: const Size(80, 44),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)))),
    iconTheme: const IconThemeData(color: _accent),
  );
}
