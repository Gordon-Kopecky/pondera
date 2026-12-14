import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/uploaded_file.dart';
import '/backend/backend.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import '/backend/schema/structs/index.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/auth/firebase_auth/auth_util.dart';

/// True when the account is at least 3 days old and no real NPS prompt was
/// shown in the last 14 days.
bool? shouldShowNpsPrompt(
  DateTime? createdTime,
  List<NpsResponsesRecord>? history,
) {
  if (createdTime == null) return false;
  final now = DateTime.now();
  if (now.difference(createdTime).inDays < 3) return false;
  for (final r in history ?? []) {
    if (r.source == 'test') continue;
    final t = r.promptedAt;
    if (t != null && now.difference(t).inDays < 14) return false;
  }
  return true;
}
