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
import 'package:firebase_storage/firebase_storage.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pondera/app_state.dart';
import 'package:pondera/flutter_flow/flutter_flow_theme.dart';

const _myBubble = Color(0xFF6200EE);
const _onMyBubble = Color(0xFFFFFFFF);
const _nameTint = Color(0xFF03DAC6);
const _groupWindow = Duration(minutes: 15);
const _avatarSize = 28.0;

/// The team chat history: consecutive messages from one sender within 15
/// minutes form a group, with the sender's name once at the top, and their
/// photo and the time once at the bottom. Long-press a message to reply to it,
/// or to delete one of your own.
class TeamChatMessages extends StatefulWidget {
  const TeamChatMessages({super.key, this.width, this.height});
  final double? width;
  final double? height;

  @override
  State<TeamChatMessages> createState() => _TeamChatMessagesState();
}

class _TeamChatMessagesState extends State<TeamChatMessages> {
  DocumentReference? _projectRef;
  Stream<DocumentSnapshot>? _projectStream;
  Stream<QuerySnapshot<Map<String, dynamic>>>? _messageStream;

  void _listen(DocumentReference? projectRef) {
    if (projectRef?.path == _projectRef?.path && _messageStream != null) return;
    _projectRef = projectRef;
    _projectStream = projectRef?.snapshots();
    _messageStream = projectRef == null
        ? null
        : FirebaseFirestore.instance
            .collection('project_messages')
            .where('project_ref', isEqualTo: projectRef)
            .snapshots();
  }

  Timestamp? _markedRead;

  // Saves the newest message seen as this chat's read mark, for the unread
  // counts on the Chats page. Only moves forward, so it writes once per new message.
  void _markRead(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final project = _projectRef;
    if (uid == null || project == null) return;
    Timestamp? newest;
    for (final doc in docs.reversed) {
      final sent = doc.data()['sent_at'];
      if (sent is Timestamp) {
        newest = sent;
        break;
      }
    }
    if (newest == null ||
        (_markedRead != null && newest.compareTo(_markedRead!) <= 0)) return;
    _markedRead = newest;
    FirebaseFirestore.instance.collection('users').doc(uid).update({
      FieldPath(['chat_last_read', project.id]): newest
    }).catchError(
        (Object error) => debugPrint('TeamChatMessages read mark: $error'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final caption = theme.labelSmall.copyWith(color: theme.secondaryText);
    final open = FFAppState().chatProjectRef ?? FFAppState().selectedProjectRef;
    if (open?.path != _projectRef?.path) _markedRead = null;
    _listen(open);
    if (_projectRef == null) {
      return Center(
          child: Text(
              'No chat is open. Tap the back arrow and choose a chat from your list.',
              style: caption,
              textAlign: TextAlign.center));
    }
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: StreamBuilder<DocumentSnapshot>(
        stream: _projectStream,
        builder: (context, projectSnap) =>
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _messageStream,
          builder: (context, snap) {
            if (snap.hasError) {
              debugPrint('TeamChatMessages load: ${snap.error}');
              final code = snap.error is FirebaseException
                  ? ' (${(snap.error as FirebaseException).code})'
                  : '';
              return Center(
                child: Text(
                    'Unable to load messages$code. Go back and open the chat again.',
                    style: caption.copyWith(color: theme.error),
                    textAlign: TextAlign.center),
              );
            }
            if (!snap.hasData)
              return const Center(child: CircularProgressIndicator());
            final project =
                projectSnap.data?.data() as Map<String, dynamic>? ?? {};
            final photos = project['member_photo_urls'] is Map
                ? Map<String, dynamic>.from(project['member_photo_urls'] as Map)
                : <String, dynamic>{};
            final uid = FirebaseAuth.instance.currentUser?.uid;
            final me = uid == null
                ? null
                : FirebaseFirestore.instance.collection('users').doc(uid);
            bool listed(String field) =>
                me != null &&
                (project[field] as List<dynamic>? ?? [])
                    .whereType<DocumentReference>()
                    .any((r) => r.path == me.path);
            final isMember = listed('member_refs');
            // Class instructors can read the chat but not reply or delete.
            final isInstructor =
                project['class_ref'] != null && listed('instructor_refs');
            if (!projectSnap.hasData)
              return const Center(child: CircularProgressIndicator());
            if (!isMember && !isInstructor) {
              return Center(
                  child: Text('Only project members can see this chat.',
                      style: caption));
            }
            // Sorted here rather than in the query, so it needs no composite index.
            final docs = [...snap.data!.docs]
              ..sort((a, b) => _sentAt(a.data()).compareTo(_sentAt(b.data())));
            _markRead(docs);
            if (docs.isEmpty) {
              return Center(
                  child: Text('No messages yet. Say hello to your team.',
                      style: caption));
            }
            final byId = {for (final d in docs) d.id: d};
            // Newest at the bottom; reverse keeps the list pinned to the latest message.
            return ListView.builder(
              reverse: true,
              padding: EdgeInsets.zero,
              itemCount: docs.length,
              itemBuilder: (context, r) {
                final i = docs.length - 1 - r;
                final doc = docs[i];
                final first =
                    i == 0 || !_sameGroup(docs[i - 1].data(), doc.data());
                final last = i == docs.length - 1 ||
                    !_sameGroup(doc.data(), docs[i + 1].data());
                final data = doc.data();
                final sender = data['sender_ref'] as DocumentReference?;
                return _MessageRow(
                  key: ValueKey(doc.id),
                  doc: doc,
                  isMe: me != null && sender?.path == me.path,
                  canInteract: isMember,
                  first: first,
                  last: last,
                  photoUrl: _photoFor(sender, data, photos),
                  replyTo: _replyPreview(data['reply_to_ref'], byId),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

bool _sameGroup(Map<String, dynamic> a, Map<String, dynamic> b) {
  final senderA = a['sender_ref'] as DocumentReference?,
      senderB = b['sender_ref'] as DocumentReference?;
  if (senderA == null || senderB == null || senderA.path != senderB.path)
    return false;
  return _sentAt(b).difference(_sentAt(a)).abs() <= _groupWindow;
}

// A message the server hasn't timestamped yet is the one just sent.
DateTime _sentAt(Map<String, dynamic> data) {
  final value = data['sent_at'];
  return value is Timestamp ? value.toDate() : DateTime.now();
}

String _photoFor(DocumentReference? sender, Map<String, dynamic> data,
    Map<String, dynamic> photos) {
  final live = sender == null ? null : photos[sender.id];
  if (live is String && live.trim().isNotEmpty) return live.trim();
  final saved = data['sender_photo_url'];
  return saved is String ? saved.trim() : '';
}

String _senderName(Map<String, dynamic> data) {
  final name = data['sender_name'];
  return name is String && name.trim().isNotEmpty ? name.trim() : 'Team member';
}

/// One-line summary of a message, for reply quotes and the composer's reply bar.
String messageSnippet(Map<String, dynamic> data) {
  if (data['deleted'] == true) return 'Message deleted';
  final text = (data['text'] as String? ?? '').trim();
  if (text.isNotEmpty) return text;
  if ((data['attachment_url'] as String? ?? '').isNotEmpty) {
    if (data['attachment_is_image'] == true) return 'Photo';
    final name = (data['attachment_name'] as String? ?? '').trim();
    return name.isEmpty ? 'Attachment' : name;
  }
  return 'Message';
}

class _ReplyPreview {
  const _ReplyPreview(this.name, this.text, this.unavailable);
  final String name;
  final String text;
  final bool unavailable;
}

_ReplyPreview? _replyPreview(dynamic ref,
    Map<String, QueryDocumentSnapshot<Map<String, dynamic>>> byId) {
  if (ref is! DocumentReference) return null;
  final original = byId[ref.id];
  if (original == null)
    return const _ReplyPreview('', 'Original message unavailable', true);
  final data = original.data();
  if (data['deleted'] == true)
    return const _ReplyPreview('', 'Original message deleted', true);
  return _ReplyPreview(_senderName(data), messageSnippet(data), false);
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({
    super.key,
    required this.doc,
    required this.isMe,
    required this.canInteract,
    required this.first,
    required this.last,
    required this.photoUrl,
    required this.replyTo,
  });
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final bool isMe;
  final bool canInteract;
  final bool first;
  final bool last;
  final String photoUrl;
  final _ReplyPreview? replyTo;

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final data = doc.data();
    final deleted = data['deleted'] == true;
    final name = _senderName(data);
    final avatar = SizedBox(
      width: _avatarSize,
      child: last ? _Avatar(photoUrl: photoUrl, name: name) : null,
    );
    final bubble = Flexible(
      child: GestureDetector(
        onLongPress:
            canInteract && !deleted ? () => _showActions(context, data) : null,
        child: _Bubble(
            data: data, isMe: isMe, first: first, last: last, replyTo: replyTo),
      ),
    );
    // Name and time line up with the bubbles, past the avatar column.
    const inset = _avatarSize + 8 + 4;
    return Padding(
      padding: EdgeInsets.only(top: first ? 16 : 2),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (first && !isMe)
            Padding(
              padding: const EdgeInsets.only(left: inset, bottom: 4),
              child: Text(name,
                  style:
                      theme.labelSmall.copyWith(color: _nameTint, height: 1.2)),
            ),
          Row(
            mainAxisAlignment:
                isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: isMe
                ? [bubble, const SizedBox(width: 8), avatar]
                : [avatar, const SizedBox(width: 8), bubble],
          ),
          if (last)
            Padding(
              padding: EdgeInsets.only(
                  top: 4, left: isMe ? 0 : inset, right: isMe ? inset : 0),
              child: Text(
                DateFormat('MMM d, y • h:mm a').format(_sentAt(data)),
                style: theme.labelSmall
                    .copyWith(color: theme.secondaryText, height: 1.2),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showActions(
      BuildContext context, Map<String, dynamic> data) async {
    final theme = FlutterFlowTheme.of(context);
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: theme.secondaryBackground,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 8),
          ListTile(
            leading: Icon(Icons.reply_rounded, color: theme.primaryText),
            title: Text('Reply',
                style: theme.bodyMedium.copyWith(color: theme.primaryText)),
            onTap: () => Navigator.pop(sheet, 'reply'),
          ),
          if (isMe)
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: theme.error),
              title: Text('Delete message',
                  style: theme.bodyMedium.copyWith(color: theme.error)),
              onTap: () => Navigator.pop(sheet, 'delete'),
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
    if (!context.mounted) return;
    if (choice == 'reply') {
      final state = FFAppState();
      state.update(() {
        state.chatReplyToRef = doc.reference;
        state.chatReplyToName = isMe ? 'yourself' : _senderName(data);
        state.chatReplyToText = messageSnippet(data);
      });
    } else if (choice == 'delete') {
      await _confirmDelete(context, data);
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, Map<String, dynamic> data) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Delete message?'),
        content: const Text(
            'Everyone in the chat will see "Message deleted" in its place. This can\'t be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final attachmentUrl = data['attachment_url'] as String? ?? '';
    try {
      await doc.reference.update({
        'deleted': true,
        'deleted_at': FieldValue.serverTimestamp(),
        'text': '',
        'attachment_url': '',
        'attachment_name': '',
        'attachment_is_image': false,
      });
    } catch (error) {
      debugPrint('TeamChatMessages delete: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Could not delete the message. Check your connection and try again.')),
        );
      }
      return;
    }
    final state = FFAppState();
    if (state.chatReplyToRef?.path == doc.reference.path) {
      state.update(() {
        state.chatReplyToRef = null;
        state.chatReplyToName = '';
        state.chatReplyToText = '';
      });
    }
    if (attachmentUrl.isNotEmpty) {
      try {
        await FirebaseStorage.instance.refFromURL(attachmentUrl).delete();
      } catch (error) {
        debugPrint('TeamChatMessages attachment cleanup: $error');
      }
    }
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(
      {required this.data,
      required this.isMe,
      required this.first,
      required this.last,
      required this.replyTo});
  final Map<String, dynamic> data;
  final bool isMe;
  final bool first;
  final bool last;
  final _ReplyPreview? replyTo;

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final deleted = data['deleted'] == true;
    final text = (data['text'] as String? ?? '').trim();
    final url = data['attachment_url'] as String? ?? '';
    final isImage = data['attachment_is_image'] == true;
    final fg = isMe ? _onMyBubble : theme.primaryText;
    // Messages in a group sit flush on the sender's side; the outer corners stay round.
    const big = Radius.circular(18), small = Radius.circular(4);
    final radius = BorderRadius.only(
      topLeft: !isMe && !first ? small : big,
      topRight: isMe && !first ? small : big,
      bottomLeft: !isMe && !last ? small : big,
      bottomRight: isMe && !last ? small : big,
    );

    if (deleted) {
      return Container(
        constraints: const BoxConstraints(maxWidth: 300),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
            borderRadius: radius, border: Border.all(color: theme.alternate)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.block_rounded, size: 14, color: theme.secondaryText),
          const SizedBox(width: 6),
          Text('Message deleted',
              style: theme.bodyMedium.copyWith(
                  color: theme.secondaryText, fontStyle: FontStyle.italic)),
        ]),
      );
    }

    final quote = replyTo == null
        ? null
        : Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
            decoration: BoxDecoration(
              color:
                  (isMe ? Colors.white : theme.primaryText).withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border(
                  left: BorderSide(
                      color: isMe ? _onMyBubble : _nameTint, width: 3)),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!replyTo!.unavailable)
                    Text(replyTo!.name,
                        style: theme.labelSmall.copyWith(
                            color: isMe ? _onMyBubble : _nameTint,
                            fontWeight: FontWeight.w600)),
                  Text(
                    replyTo!.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.labelSmall.copyWith(
                      color: fg.withOpacity(0.8),
                      fontStyle: replyTo!.unavailable
                          ? FontStyle.italic
                          : FontStyle.normal,
                    ),
                  ),
                ]),
          );

    Widget? attachment;
    if (url.isNotEmpty) {
      attachment = isImage
          ? GestureDetector(
              onTap: () => _open(url),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(url,
                    width: 220,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _fileChip(context, 'Photo', fg)),
              ),
            )
          : _fileChip(
              context,
              (data['attachment_name'] as String? ?? '').trim().isEmpty
                  ? 'Open attachment'
                  : data['attachment_name'] as String,
              fg);
    }

    // An image on its own (no text, no quote) shows without a bubble around it.
    if (attachment != null && isImage && text.isEmpty && quote == null)
      return attachment;

    return Container(
      constraints: const BoxConstraints(maxWidth: 300),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? _myBubble : theme.secondaryBackground,
        borderRadius: radius,
        border: isMe ? null : Border.all(color: theme.alternate),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (quote != null) quote,
            if (attachment != null) attachment,
            if (attachment != null && text.isNotEmpty)
              const SizedBox(height: 8),
            if (text.isNotEmpty)
              Text(text,
                  style: theme.bodyMedium.copyWith(color: fg, height: 1.5)),
          ]),
    );
  }

  Widget _fileChip(BuildContext context, String label, Color fg) {
    final theme = FlutterFlowTheme.of(context);
    return InkWell(
      onTap: () => _open(data['attachment_url'] as String? ?? ''),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.insert_drive_file_outlined, size: 20, color: fg),
        const SizedBox(width: 8),
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.bodyMedium.copyWith(
                  color: fg,
                  decoration: TextDecoration.underline,
                  decorationColor: fg)),
        ),
      ]),
    );
  }
}

Future<void> _open(String url) async {
  final uri = Uri.tryParse(url);
  if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.photoUrl, required this.name});
  final String photoUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final initial = Container(
      width: _avatarSize,
      height: _avatarSize,
      alignment: Alignment.center,
      decoration:
          const BoxDecoration(color: Color(0xFF312E81), shape: BoxShape.circle),
      child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(),
          style: theme.labelSmall
              .copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
    );
    if (photoUrl.isEmpty) return initial;
    return ClipOval(
      child: Image.network(photoUrl,
          width: _avatarSize,
          height: _avatarSize,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => initial,
          loadingBuilder: (_, child, progress) =>
              progress == null ? child : initial),
    );
  }
}
