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
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:pondera/app_state.dart';
import 'package:pondera/flutter_flow/flutter_flow_theme.dart';
import 'custom_animated_pie_chart.dart';

const _memberColors = [
  Color(0xFF7C4DFF),
  Color(0xFF00E5FF),
  Color(0xFFFF4081),
  Color(0xFFFFD600)
];

class EffortDistribution extends StatelessWidget {
  const EffortDistribution({super.key, this.width, this.height});
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final projectRef = context.watch<FFAppState>().selectedProjectRef;
    if (projectRef == null) return const SizedBox.shrink();
    return _ProjectEffort(
        key: ValueKey(projectRef.path),
        projectRef: projectRef,
        width: width,
        height: height);
  }
}

class _ProjectEffort extends StatefulWidget {
  const _ProjectEffort(
      {super.key, required this.projectRef, this.width, this.height});
  final DocumentReference projectRef;
  final double? width;
  final double? height;

  @override
  State<_ProjectEffort> createState() => _ProjectEffortState();
}

class _ProjectEffortState extends State<_ProjectEffort> {
  late final _projectStream = widget.projectRef.snapshots();
  late final _reportStream = widget.projectRef
      .collection('contributionReports')
      .orderBy('created_at', descending: true)
      .limit(1)
      .snapshots();
  List<String>? _scheduledImages;

  // Keep the App State photo list in exactly the same order as positive shares.
  void _syncImages(List<String> images) {
    if (listEquals(images, _scheduledImages)) return;
    _scheduledImages = List<String>.of(images);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          FFAppState().selectedProjectRef != widget.projectRef ||
          !listEquals(images, _scheduledImages)) return;
      final state = FFAppState();
      if (!listEquals(state.contributionImages, images)) {
        state.update(() => state.contributionImages = List<String>.of(images));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final caption =
        theme.labelSmall.copyWith(color: theme.secondaryText, height: 1.2);
    Widget empty(String message) {
      _syncImages(const []);
      return Text(message, style: caption);
    }

    return SizedBox(
        width: widget.width,
        height: widget.height,
        child: StreamBuilder<DocumentSnapshot>(
            stream: _projectStream,
            builder: (context, projectSnap) => StreamBuilder<
                    QuerySnapshot<Map<String, dynamic>>>(
                stream: _reportStream,
                builder: (context, reportSnap) {
                  if (projectSnap.hasError || reportSnap.hasError) {
                    _syncImages(const []);
                    return Text('Unable to load the effort distribution.',
                        style: caption.copyWith(color: theme.error));
                  }
                  if (!projectSnap.hasData || !reportSnap.hasData) {
                    _syncImages(const []);
                    return Text('Loading…', style: caption);
                  }
                  if (!projectSnap.data!.exists ||
                      reportSnap.data!.docs.isEmpty) {
                    return empty(
                        'No contributions yet. Run Analyze contributions on the project page to see each member\'s share.');
                  }
                  final report = reportSnap.data!.docs.first.data();
                  if (report['status'] == 'needs_review') {
                    return empty(
                        'The latest analysis needs review, so no shares were calculated. Check the submission and run the analysis again.');
                  }
                  final shares = report['shares'] is Map
                      ? Map<String, dynamic>.from(report['shares'] as Map)
                          .entries
                          .where((entry) =>
                              entry.value is num &&
                              (entry.value as num).isFinite &&
                              (entry.value as num) > 0)
                          .toList()
                      : <MapEntry<String, dynamic>>[];
                  if (shares.isEmpty)
                    return empty(
                        'No contributions yet. The chart will appear when an analysis has positive contribution shares.');
                  shares.sort((a, b) {
                    final byShare = (b.value as num).compareTo(a.value as num);
                    return byShare == 0 ? a.key.compareTo(b.key) : byShare;
                  });
                  final project =
                      projectSnap.data!.data() as Map<String, dynamic>? ?? {};
                  final names = project['member_names'] is Map
                      ? Map<String, dynamic>.from(
                          project['member_names'] as Map)
                      : <String, dynamic>{};
                  final photos = project['member_photo_urls'] is Map
                      ? Map<String, dynamic>.from(
                          project['member_photo_urls'] as Map)
                      : <String, dynamic>{};
                  final memberIds =
                      (project['member_refs'] as List<dynamic>? ?? [])
                          .whereType<DocumentReference>()
                          .map((ref) => ref.id)
                          .toList();
                  final labels = shares.map((share) {
                    final name = names[share.key];
                    return name is String && name.trim().isNotEmpty
                        ? name.trim()
                        : 'Former member';
                  }).toList();
                  final images = shares
                      .map((share) => photos[share.key] is String
                          ? (photos[share.key] as String).trim()
                          : '')
                      .toList();
                  final colors = shares.map((share) {
                    final index = memberIds.indexOf(share.key);
                    return index < 0
                        ? theme.secondaryText
                        : _memberColors[index % _memberColors.length];
                  }).toList();
                  final values = shares
                      .map((share) => (share.value as num).toDouble())
                      .toList();
                  final largest = values.first;
                  final total = values.fold<double>(
                      0, (sum, value) => sum + value / largest);
                  _syncImages(images);
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomAnimatedPieChart(
                            key: ValueKey(widget.projectRef.path),
                            width: double.infinity,
                            height: 280,
                            data: values,
                            images: listEquals(
                                    FFAppState().contributionImages, images)
                                ? FFAppState().contributionImages
                                : images,
                            labels: labels,
                            colors: colors,
                            centerText: 'Effort'),
                        const SizedBox(height: 12),
                        LayoutBuilder(builder: (context, constraints) {
                          final columns =
                              labels.length >= 3 && constraints.maxWidth >= 540
                                  ? 3
                                  : labels.length >= 2 &&
                                          constraints.maxWidth >= 180
                                      ? 2
                                      : 1;
                          const gap = 16.0;
                          final itemWidth =
                              (constraints.maxWidth - gap * (columns - 1)) /
                                  columns;
                          return Wrap(spacing: gap, runSpacing: 12, children: [
                            for (var i = 0; i < shares.length; i++)
                              SizedBox(
                                  width: itemWidth,
                                  child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                            padding:
                                                const EdgeInsets.only(top: 4),
                                            child: Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                    color: colors[i],
                                                    shape: BoxShape.circle))),
                                        const SizedBox(width: 8),
                                        Expanded(
                                            child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                              Text(labels[i],
                                                  style: theme.labelMedium
                                                      .copyWith(
                                                          color: theme
                                                              .primaryText)),
                                              const SizedBox(height: 4),
                                              Text(
                                                  '${((values[i] / largest) / total * 100).toStringAsFixed(1)}%',
                                                  style: caption),
                                            ])),
                                      ])),
                          ]);
                        }),
                      ]);
                })));
  }
}
