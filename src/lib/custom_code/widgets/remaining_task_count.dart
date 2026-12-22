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
import 'package:pondera/flutter_flow/flutter_flow_theme.dart';

class RemainingTaskCount extends StatelessWidget {
  const RemainingTaskCount(
      {super.key, this.width, this.height, this.projectRef});
  final double? width;
  final double? height;
  final DocumentReference? projectRef;
  @override
  Widget build(BuildContext context) {
    if (projectRef == null) return const SizedBox.shrink();
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('tasks')
            .where('project_ref', isEqualTo: projectRef)
            .snapshots(),
        builder: (context, snapshot) {
          final value = snapshot.hasError
              ? '—'
              : !snapshot.hasData
                  ? '…'
                  : snapshot.data!.docs
                      .where((task) => task.data()['status'] != 'completed')
                      .length
                      .toString();
          return Text(value, style: FlutterFlowTheme.of(context).titleLarge);
        });
  }
}
