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

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pondera/app_state.dart';
import 'package:pondera/flutter_flow/flutter_flow_theme.dart';

const _colors = [
  Color(0xFF7C4DFF),
  Color(0xFF00E5FF),
  Color(0xFFFF4081),
  Color(0xFFFFD600)
];

class CompactEffortDistribution extends StatelessWidget {
  const CompactEffortDistribution({super.key, this.width, this.height});
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final projectRef = FFAppState().selectedProjectRef;
    final theme = FlutterFlowTheme.of(context);
    final caption =
        theme.bodySmall.copyWith(color: theme.secondaryText, height: 1.2);
    Widget message(String text, {bool error = false}) => Center(
        child: Text(text,
            style: error ? caption.copyWith(color: theme.error) : caption,
            maxLines: 3,
            overflow: TextOverflow.ellipsis));
    if (projectRef == null)
      return SizedBox(
          width: width,
          height: height,
          child: message('Select a project to see effort distribution.'));
    return SizedBox(
        width: width,
        height: height,
        child: StreamBuilder<DocumentSnapshot>(
          stream: projectRef.snapshots(),
          builder: (context, projectSnap) =>
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: projectRef
                .collection('contributionReports')
                .orderBy('created_at', descending: true)
                .limit(1)
                .snapshots(),
            builder: (context, reportSnap) {
              if (projectSnap.hasError || reportSnap.hasError)
                return message('Unable to load effort distribution.',
                    error: true);
              if (!projectSnap.hasData || !reportSnap.hasData)
                return message('Loading…');
              if (reportSnap.data!.docs.isEmpty)
                return message(
                    'No analysis yet. Analyze contributions to see each member’s share.');
              final report = reportSnap.data!.docs.first.data();
              if (report['status'] == 'needs_review')
                return message(
                    'The latest analysis needs review before shares can be shown.');
              final project =
                  projectSnap.data!.data() as Map<String, dynamic>? ?? {};
              final names = project['member_names'] is Map
                  ? Map<String, dynamic>.from(project['member_names'] as Map)
                  : <String, dynamic>{};
              final memberIds = (project['member_refs'] as List<dynamic>? ?? [])
                  .whereType<DocumentReference>()
                  .map((ref) => ref.id)
                  .toList();
              final shares = report['shares'] is Map
                  ? Map<String, dynamic>.from(report['shares'] as Map)
                      .entries
                      .where((e) => e.value is num)
                      .toList()
                  : <MapEntry<String, dynamic>>[];
              if (shares.isEmpty)
                return message('The latest analysis has no shares to show.');
              shares.sort((a, b) => (b.value as num).compareTo(a.value as num));
              Color colorOf(String uid) {
                final index = memberIds.indexOf(uid);
                return index < 0
                    ? theme.secondaryText
                    : _colors[index % _colors.length];
              }

              String nameOf(String uid) {
                final raw = names[uid];
                return raw is String && raw.trim().isNotEmpty
                    ? raw.trim().split(' ').first
                    : 'Former member';
              }

              String percent(num value) => value == value.roundToDouble()
                  ? value.toStringAsFixed(0)
                  : value.toStringAsFixed(1);
              return LayoutBuilder(builder: (context, constraints) {
                final diameter =
                    math.min(92.0, math.max(48.0, constraints.maxWidth * .36));
                return Row(children: [
                  SizedBox(
                      width: diameter,
                      height: diameter,
                      child: CustomPaint(
                          painter: _DonutPainter(
                              shares
                                  .map((e) => math.max(
                                      0.0, (e.value as num).toDouble()))
                                  .toList(),
                              shares.map((e) => colorOf(e.key)).toList(),
                              theme.secondaryBackground))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: ListView.separated(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: shares.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 6),
                          itemBuilder: (context, index) {
                            final share = shares[index];
                            return Row(children: [
                              Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                      color: colorOf(share.key),
                                      shape: BoxShape.circle)),
                              const SizedBox(width: 6),
                              Expanded(
                                  child: Text(nameOf(share.key),
                                      style: caption.copyWith(
                                          color: theme.primaryText),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis)),
                              const SizedBox(width: 4),
                              Text('${percent(share.value as num)}%',
                                  style: caption),
                            ]);
                          })),
                ]);
              });
            },
          ),
        ));
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.values, this.colors, this.track);
  final List<double> values;
  final List<Color> colors;
  final Color track;
  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(
        size.center(Offset.zero), rect.width / 2, paint..color = track);
    final total = values.fold<double>(0, (sum, value) => sum + value);
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = 2 * math.pi * values[i] / total;
      canvas.drawArc(rect, start, sweep, false, paint..color = colors[i]);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}
