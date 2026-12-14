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

/// Projected share of assigned work per student, from one of the selected project's
/// weightEstimates documents (projected_shares: {userId: percent}); the latest one when
/// estimateId is empty. Names come from the project's member_names. Students in
/// imbalance_user_ids are highlighted. Reloads when estimateId changes (after a re-run).
class EstimateProjectedShares extends StatefulWidget {
  const EstimateProjectedShares(
      {super.key, this.width, this.height, this.estimateId});
  final double? width;
  final double? height;
  final String? estimateId;

  @override
  State<EstimateProjectedShares> createState() =>
      _EstimateProjectedSharesState();
}

class _EstimateProjectedSharesState extends State<EstimateProjectedShares> {
  Future<List<Map<String, dynamic>>>? _load;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant EstimateProjectedShares oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.estimateId != widget.estimateId) setState(_reload);
  }

  void _reload() {
    final projectRef = FFAppState().selectedProjectRef;
    _load = projectRef == null ? null : _fetch(projectRef, widget.estimateId);
  }

  Future<List<Map<String, dynamic>>> _fetch(
      DocumentReference projectRef, String? estimateId) async {
    final estimates = projectRef.collection('weightEstimates');
    final results = await Future.wait<Object>([
      estimateId != null && estimateId.isNotEmpty
          ? estimates.doc(estimateId).get()
          : estimates.orderBy('created_at', descending: true).limit(1).get(),
      projectRef.get(),
    ]);
    final first = results[0];
    final Map<String, dynamic> estimate;
    if (first is QuerySnapshot) {
      estimate = first.docs.isEmpty
          ? <String, dynamic>{}
          : first.docs.first.data() as Map<String, dynamic>;
    } else {
      estimate = (first as DocumentSnapshot).data() as Map<String, dynamic>? ??
          <String, dynamic>{};
    }
    final project = results[1] as DocumentSnapshot;
    return [
      estimate,
      project.data() as Map<String, dynamic>? ?? <String, dynamic>{}
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    if (_load == null) return const SizedBox.shrink();
    return SizedBox(
      width: widget.width,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _load,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Could not load projected shares.',
                style: theme.bodyMedium.copyWith(color: theme.error));
          }
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                  child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))),
            );
          }
          final estimate = snapshot.data![0];
          final project = snapshot.data![1];
          final rawShares = estimate['projected_shares'];
          final shares = <String, double>{};
          if (rawShares is Map) {
            for (final e in rawShares.entries) {
              if (e.value is num)
                shares['${e.key}'] = (e.value as num).toDouble();
            }
          }
          final imbalance =
              (estimate['imbalance_user_ids'] as List<dynamic>? ?? [])
                  .map((e) => '$e')
                  .toSet();
          final names = project['member_names'] is Map
              ? project['member_names'] as Map
              : const {};
          if (shares.isEmpty) {
            return Text(
                'No tasks are assigned yet, so there are no projected shares.',
                style: theme.bodyMedium.copyWith(color: theme.secondaryText));
          }
          final rows = shares.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows.length; i++)
                Padding(
                  padding:
                      EdgeInsets.only(bottom: i == rows.length - 1 ? 0 : 14),
                  child: _ShareRow(
                    name: _name(names[rows[i].key]),
                    percent: rows[i].value,
                    flagged: imbalance.contains(rows[i].key),
                    theme: theme,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String _name(Object? raw) =>
      raw is String && raw.trim().isNotEmpty ? raw.trim() : 'Project member';
}

class _ShareRow extends StatelessWidget {
  const _ShareRow(
      {required this.name,
      required this.percent,
      required this.flagged,
      required this.theme});
  final String name;
  final double percent;
  final bool flagged;
  final FlutterFlowTheme theme;

  @override
  Widget build(BuildContext context) {
    final accent = flagged ? theme.warning : theme.primary;
    final pct = percent % 1 == 0
        ? percent.toStringAsFixed(0)
        : percent.toStringAsFixed(1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Expanded(
            child: Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.bodyMedium.copyWith(
                    color: theme.primaryText, fontWeight: FontWeight.w600)),
          ),
          if (flagged)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                    color: theme.warning.withOpacity(.16),
                    borderRadius: BorderRadius.circular(999)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.warning_amber_rounded,
                      size: 14, color: theme.warning),
                  const SizedBox(width: 4),
                  Text('Uneven share',
                      style: theme.labelSmall.copyWith(color: theme.warning)),
                ]),
              ),
            ),
          Text('$pct%', style: theme.titleSmall.copyWith(color: accent)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (percent / 100).clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: theme.alternate.withOpacity(.35),
            valueColor: AlwaysStoppedAnimation(accent),
          ),
        ),
      ],
    );
  }
}
