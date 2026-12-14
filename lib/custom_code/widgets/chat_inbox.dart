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
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/app_state.dart';

typedef _Doc = DocumentSnapshot<Map<String, dynamic>>;

const _accents = [
  Color(0xFF7C4DFF),
  Color(0xFF00BFA5),
  Color(0xFFFF4081),
  Color(0xFFFFB300),
  Color(0xFF38BDF8)
];

/// Every project chat the signed-in user can open, each with the number of
/// messages others sent since they last had that chat open. Tap one to open it.
class ChatInbox extends StatefulWidget {
  const ChatInbox({super.key, this.width, this.height});
  final double? width;
  final double? height;

  @override
  State<ChatInbox> createState() => _ChatInboxState();
}

class _ChatInboxState extends State<ChatInbox> {
  final _db = FirebaseFirestore.instance;
  String? _uid;
  Stream<QuerySnapshot<Map<String, dynamic>>>? _memberProjects;
  Stream<DocumentSnapshot<Map<String, dynamic>>>? _profile;
  Stream<DocumentSnapshot<Map<String, dynamic>>>? _selected;
  String? _selectedPath;

  void _listen() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != _uid) {
      _uid = uid;
      final me = uid == null ? null : _db.collection('users').doc(uid);
      _memberProjects = me == null
          ? null
          : _db
              .collection('projects')
              .where('member_refs', arrayContains: me)
              .snapshots();
      _profile = me?.snapshots();
    }
    // Instructors observe class projects without being members: keep the project
    // they have selected in the list too.
    final selected = FFAppState().selectedProjectRef;
    if (selected?.path != _selectedPath) {
      _selectedPath = selected?.path;
      _selected = selected == null ? null : _db.doc(selected.path).snapshots();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final caption = theme.bodyMedium.copyWith(color: theme.secondaryText);
    _listen();
    if (_uid == null)
      return Center(
          child: Text('Sign in to see your team chats.', style: caption));
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _profile,
        builder: (context, profileSnap) =>
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>?>(
          stream: _selected ?? const Stream.empty(),
          builder: (context, selectedSnap) =>
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _memberProjects,
            builder: (context, snap) {
              if (snap.hasError) {
                debugPrint('ChatInbox projects: ${snap.error}');
                final code = snap.error is FirebaseException
                    ? ' (${(snap.error as FirebaseException).code})'
                    : '';
                return Center(
                  child: Text(
                      'Unable to load your chats$code. Check your connection and reopen this tab.',
                      style: caption.copyWith(color: theme.error),
                      textAlign: TextAlign.center),
                );
              }
              if (!snap.hasData)
                return const Center(child: CircularProgressIndicator());
              final projects = <_Doc>[...snap.data!.docs];
              final extra = selectedSnap.data;
              if (extra != null &&
                  extra.exists &&
                  !projects
                      .any((p) => p.reference.path == extra.reference.path)) {
                projects.add(extra);
              }
              projects.sort((a, b) =>
                  _name(a).toLowerCase().compareTo(_name(b).toLowerCase()));
              if (projects.isEmpty) {
                return Center(
                  child: Text(
                      'Join or create a project to start chatting with your team.',
                      style: caption,
                      textAlign: TextAlign.center),
                );
              }
              final reads = profileSnap.data?.data()?['chat_last_read'];
              final lastRead = reads is Map
                  ? Map<String, dynamic>.from(reads)
                  : <String, dynamic>{};
              return ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: projects.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final project = projects[i];
                  final mark = lastRead[project.id];
                  return _ChatRow(
                    key: ValueKey(project.id),
                    project: project,
                    accent: _accents[i % _accents.length],
                    lastRead: mark is Timestamp ? mark : null,
                    myPath: _db.collection('users').doc(_uid).path,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

String _name(_Doc project) {
  final name = project.data()?['name'];
  return name is String && name.trim().isNotEmpty
      ? name.trim()
      : 'Untitled project';
}

String _snippet(Map<String, dynamic> m) {
  if (m['deleted'] == true) return 'Message deleted';
  final text =
      (m['text'] as String? ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
  if (text.isNotEmpty) return text;
  if ((m['attachment_url'] as String? ?? '').isNotEmpty) {
    if (m['attachment_is_image'] == true) return 'Sent a photo';
    final file = (m['attachment_name'] as String? ?? '').trim();
    return file.isEmpty ? 'Sent an attachment' : 'Sent $file';
  }
  return 'Message';
}

// Today: the time; this week: the weekday; older: the date.
String _when(DateTime at) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(at.year, at.month, at.day);
  if (day == today) return DateFormat('h:mm a').format(at);
  if (today.difference(day).inDays == 1) return 'Yesterday';
  if (today.difference(day).inDays < 7) return DateFormat('EEE').format(at);
  return DateFormat(at.year == now.year ? 'MMM d' : 'MMM d, y').format(at);
}

class _ChatRow extends StatefulWidget {
  const _ChatRow(
      {super.key,
      required this.project,
      required this.accent,
      required this.lastRead,
      required this.myPath});
  final _Doc project;
  final Color accent;
  final Timestamp? lastRead;
  final String myPath;

  @override
  State<_ChatRow> createState() => _ChatRowState();
}

class _ChatRowState extends State<_ChatRow> {
  Stream<QuerySnapshot<Map<String, dynamic>>>? _unread;
  Timestamp? _since;
  bool _started = false;

  // The project's messages; those after the read mark are counted below (a
  // chat never opened counts all). Filtered here so the query needs no composite index.
  void _listen() {
    _since = widget.lastRead;
    if (_started) return;
    _started = true;
    _unread = FirebaseFirestore.instance
        .collection('project_messages')
        .where('project_ref', isEqualTo: widget.project.reference)
        .snapshots();
  }

  Future<void> _open() async {
    final state = FFAppState();
    state.update(() {
      state.chatProjectRef = widget.project.reference;
      state.chatReplyToRef = null;
      state.chatReplyToName = '';
      state.chatReplyToText = '';
    });
    if (mounted) context.pushNamed('TeamChat');
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    _listen();
    final name = _name(widget.project);
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _unread,
      builder: (context, snap) {
        final docs = snap.data?.docs ?? const [];
        bool mine(Map<String, dynamic> m) {
          final sender = m['sender_ref'];
          return sender is DocumentReference && sender.path == widget.myPath;
        }

        final unread = docs.where((d) {
          final m = d.data();
          final sent = m['sent_at'];
          final isNew = _since == null ||
              (sent is Timestamp && sent.compareTo(_since!) > 0);
          return isNew && m['deleted'] != true && !mine(m);
        }).length;
        // The newest message; one the server hasn't timestamped yet was just sent.
        Map<String, dynamic>? latest;
        DateTime? latestAt;
        for (final d in docs) {
          final sent = d.data()['sent_at'];
          final at = sent is Timestamp ? sent.toDate() : DateTime.now();
          if (latestAt == null || at.isAfter(latestAt)) {
            latestAt = at;
            latest = d.data();
          }
        }
        if (snap.hasError)
          debugPrint('ChatInbox messages ${widget.project.id}: ${snap.error}');
        final String preview;
        if (snap.hasError) {
          preview = 'Unable to load the latest message';
        } else if (!snap.hasData) {
          preview = '';
        } else if (latest == null) {
          preview = 'No messages yet';
        } else {
          final senderName = (latest['sender_name'] as String? ?? '').trim();
          final who = mine(latest)
              ? 'You'
              : (senderName.isEmpty
                  ? 'Team member'
                  : senderName.split(' ').first);
          preview = '$who: ${_snippet(latest)}';
        }
        final hasUnread = unread > 0;
        return Material(
          color: hasUnread
              ? Color.alphaBlend(
                  theme.primary.withOpacity(0.10), theme.secondaryBackground)
              : theme.secondaryBackground,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _open,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: hasUnread ? theme.primary : theme.alternate),
              ),
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: widget.accent.withOpacity(0.2),
                      shape: BoxShape.circle),
                  child: Text(name.characters.first.toUpperCase(),
                      style: theme.titleSmall.copyWith(
                          color: widget.accent, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.titleSmall.copyWith(
                                color: theme.primaryText,
                                fontWeight: hasUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500)),
                        const SizedBox(height: 4),
                        Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.labelSmall.copyWith(
                            color: snap.hasError
                                ? theme.error
                                : hasUnread
                                    ? theme.primaryText
                                    : theme.secondaryText,
                            fontWeight:
                                hasUnread ? FontWeight.w600 : FontWeight.w400,
                            fontStyle: latest?['deleted'] == true
                                ? FontStyle.italic
                                : FontStyle.normal,
                          ),
                        ),
                      ]),
                ),
                const SizedBox(width: 12),
                Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (latestAt != null)
                        Text(_when(latestAt),
                            style: theme.labelSmall.copyWith(
                                color: hasUnread
                                    ? theme.primary
                                    : theme.secondaryText,
                                fontWeight: hasUnread
                                    ? FontWeight.w700
                                    : FontWeight.w400)),
                      const SizedBox(height: 6),
                      if (hasUnread)
                        Container(
                          constraints: const BoxConstraints(minWidth: 22),
                          height: 22,
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: theme.primary,
                              borderRadius: BorderRadius.circular(11)),
                          child: Text(unread > 99 ? '99+' : '$unread',
                              style: theme.labelSmall.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                        )
                      else
                        Icon(Icons.chevron_right_rounded,
                            color: theme.secondaryText, size: 20),
                    ]),
              ]),
            ),
          ),
        );
      },
    );
  }
}
