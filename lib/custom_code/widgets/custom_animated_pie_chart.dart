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
import 'package:fl_chart/fl_chart.dart';
import 'package:pondera/flutter_flow/flutter_flow_theme.dart';

class CustomAnimatedPieChart extends StatefulWidget {
  const CustomAnimatedPieChart({
    super.key,
    this.width,
    this.height,
    this.data = const [],
    this.images = const [],
    this.labels = const [],
    this.colors = const [],
    this.centerText = 'Contributions',
  });

  final double? width;
  final double? height;
  final List<double>? data;
  final List<String>? images;
  final List<String>? labels;
  final List<Color>? colors;
  final String? centerText;

  @override
  State<CustomAnimatedPieChart> createState() => _CustomAnimatedPieChartState();
}

class _CustomAnimatedPieChartState extends State<CustomAnimatedPieChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _animation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant CustomAnimatedPieChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.data ?? const <double>[];
    final current = widget.data ?? const <double>[];
    if (previous.length != current.length ||
        List.generate(current.length, (i) => i)
            .any((i) => previous[i] != current[i])) {
      _touchedIndex = -1;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data ?? const <double>[];
    final indices = List.generate(data.length, (i) => i)
        .where((i) => data[i].isFinite && data[i] > 0)
        .toList();
    if (indices.isEmpty) return const SizedBox.shrink();
    // Normalize before summing, including for very large backend values.
    final largest = indices.map((i) => data[i]).reduce(math.max);
    final total = indices.fold<double>(0, (sum, i) => sum + data[i] / largest);
    final theme = FlutterFlowTheme.of(context);
    final palette = widget.colors?.isNotEmpty == true
        ? widget.colors!
        : [theme.primary, theme.secondary, theme.tertiary, theme.warning];
    final images = widget.images ?? const <String>[];
    final labels = widget.labels ?? const <String>[];
    final centerText = widget.centerText ?? '';
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return SizedBox(
      width: widget.width,
      height: widget.height ?? 280,
      child: LayoutBuilder(builder: (context, constraints) {
        final diameter = math.min(constraints.maxWidth, constraints.maxHeight);
        final outerRadius = math.max(1.0, diameter / 2 - 28);
        final centerRadius = centerText.isEmpty ? 0.0 : outerRadius * 0.38;
        final ringRadius = math.max(1.0, outerRadius - centerRadius);
        return AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              final progress = reduceMotion ? 1.0 : _animation.value;
              return Stack(alignment: Alignment.center, children: [
                PieChart(
                  PieChartData(
                    centerSpaceRadius: centerRadius,
                    sectionsSpace: indices.length == 1 ? 0 : 2,
                    startDegreeOffset: 270,
                    borderData: FlBorderData(show: false),
                    pieTouchData:
                        PieTouchData(touchCallback: (event, response) {
                      final index = event.isInterestedForInteractions
                          ? response?.touchedSection?.touchedSectionIndex ?? -1
                          : -1;
                      if (index != _touchedIndex)
                        setState(() => _touchedIndex = index);
                    }),
                    sections: List.generate(indices.length, (section) {
                      final i = indices[section];
                      final percentage = (data[i] / largest) / total * 100;
                      final selected = section == _touchedIndex;
                      final color = palette[i % palette.length];
                      final label =
                          i < labels.length && labels[i].trim().isNotEmpty
                              ? labels[i].trim()
                              : 'Contributor ${i + 1}';
                      final share = '${percentage.toStringAsFixed(1)}%';
                      return PieChartSectionData(
                        value: data[i] / largest,
                        color: color,
                        radius: math.max(
                            0.1, (ringRadius + (selected ? 6 : 0)) * progress),
                        // Very small slices use the accessible badge and legend.
                        showTitle: percentage >= 7,
                        title: share,
                        titlePositionPercentageOffset: 0.48,
                        titleStyle: theme.labelSmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            shadows: const [
                              Shadow(color: Colors.black87, blurRadius: 3)
                            ]),
                        badgeWidget: Tooltip(
                          message: '$label: $share',
                          child: Semantics(
                              label: '$label: $share',
                              image: true,
                              child: _ProfileBadge(
                                  image:
                                      i < images.length ? images[i].trim() : '',
                                  label: label,
                                  color: color,
                                  selected: selected)),
                        ),
                        badgePositionPercentageOffset: 1,
                      );
                    }),
                  ),
                  duration: Duration.zero,
                ),
                if (centerText.isNotEmpty)
                  IgnorePointer(
                      child: SizedBox(
                    width: centerRadius * 1.65,
                    child: Text(centerText,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.labelSmall
                            .copyWith(color: theme.primaryText)),
                  )),
              ]);
            });
      }),
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  const _ProfileBadge(
      {required this.image,
      required this.label,
      required this.color,
      required this.selected});
  final String image;
  final String label;
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final fallback = ColoredBox(
        color: theme.secondaryBackground,
        child: Center(
            child: Text(label.characters.first.toUpperCase(),
                style: theme.labelMedium.copyWith(color: theme.primaryText))));
    final Widget avatar;
    if (image.isEmpty) {
      avatar = fallback;
    } else if (image.startsWith('assets/')) {
      avatar = Image.asset(image,
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback);
    } else {
      avatar = Image.network(image,
          fit: BoxFit.cover,
          loadingBuilder: (_, child, progress) =>
              progress == null ? child : fallback,
          errorBuilder: (_, __, ___) => fallback);
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: selected ? 46 : 40,
      height: selected ? 46 : 40,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.secondaryBackground,
          border: Border.all(color: color, width: selected ? 3 : 2)),
      child: ClipOval(child: avatar),
    );
  }
}
