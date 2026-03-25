import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';
import '../../services/contact_request_service.dart';
import '../../models/models.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/widgets.dart';
import '../../shared/widgets/app_scaffold.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  Conversation? _selectedConv;
  List<ContactInfo> _contacts = [];

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final auth = context.read<AuthService>();
    final user = auth.currentUser;
    if (user == null) return;

    final freshUser = await auth.getUserData(user.uid) ?? user;
    final contacts = <ContactInfo>[];
    final invContacts = <ContactInfo>[];

    if (freshUser.role == 'tutor' && freshUser.studentIds != null) {
      for (final uid in freshUser.studentIds!) {
        final s = await auth.getUserData(uid);
        if (s != null) contacts.add(ContactInfo(uid: s.uid, displayName: s.displayName, photoURL: s.photoURL));
      }
    } else if (freshUser.role == 'student' && freshUser.tutorId != null) {
      final t = await auth.getUserData(freshUser.tutorId!);
      if (t != null) contacts.add(ContactInfo(uid: t.uid, displayName: t.displayName, photoURL: t.photoURL));
    }

    if (freshUser.contactIds != null) {
      for (final uid in freshUser.contactIds!) {
        final c = await auth.getUserData(uid);
        if (c != null) {
          final info = ContactInfo(uid: c.uid, displayName: c.displayName, photoURL: c.photoURL);
          invContacts.add(info);
          if (!contacts.any((x) => x.uid == c.uid)) contacts.add(info);
        }
      }
    }

    if (mounted) setState(() { _contacts = contacts; });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    if (user == null) return const SizedBox();

    return AppScaffold(
      title: 'Messagerie',
      selectedIndex: 3,
      actions: [
        IconButton(
          icon: const Icon(Icons.person_add_outlined, color: Colors.white),
          onPressed: () => _showAddContactModal(context, user),
          tooltip: 'Ajouter un contact',
        ),
        IconButton(
          icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
          onPressed: () => _showNewConvModal(context, user),
          tooltip: 'Nouvelle conversation',
        ),
      ],
      body: _selectedConv == null
          ? _ConversationList(
              user: user,
              contacts: _contacts,
              onSelectConv: (conv) => setState(() => _selectedConv = conv),
            )
          : _MessageView(
              user: user,
              conversation: _selectedConv!,
              contacts: _contacts,
              onBack: () => setState(() => _selectedConv = null),
            ),
    );
  }

  void _showNewConvModal(BuildContext context, AppUser user) {
    String selectedUid = '';
    String error = '';
    bool loading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4,
                    decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                const Text('Nouvelle conversation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                if (error.isNotEmpty) ...[ErrorBanner(message: error), const SizedBox(height: 12)],
                if (_contacts.isEmpty)
                  const EmptyState(emoji: '👥', message: 'Aucun contact disponible.\nAjoutez des contacts d\'abord.')
                else ...[
                  DropdownButtonFormField<String>(
                    initialValue: null,
                    hint: const Text('Choisir un contact'),
                    decoration: const InputDecoration(),
                    items: _contacts.map((c) => DropdownMenuItem(value: c.uid, child: Text(c.displayName))).toList(),
                    onChanged: (v) => setModalState(() => selectedUid = v ?? ''),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(width: double.infinity, child: ElevatedButton(
                    onPressed: loading || selectedUid.isEmpty ? null : () async {
                      setModalState(() => loading = true);
                      try {
                        final chatSvc = ctx.read<ChatService>();
                        final contact = _contacts.firstWhere((c) => c.uid == selectedUid);
                        final existing = await chatSvc.findConversationBetween(user.uid, selectedUid);
                        if (existing != null) {
                          if (ctx.mounted) { Navigator.pop(ctx); setState(() => _selectedConv = existing); }
                          return;
                        }
                        final convId = await chatSvc.createConversation(
                          [user.uid, selectedUid],
                          [
                            ParticipantInfo(uid: user.uid, displayName: user.displayName, photoURL: user.photoURL),
                            ParticipantInfo(uid: contact.uid, displayName: contact.displayName, photoURL: contact.photoURL),
                          ],
                        );
                        final newConv = Conversation(
                          id: convId, participants: [user.uid, selectedUid], createdAt: DateTime.now(),
                          participantDetails: [
                            ParticipantInfo(uid: user.uid, displayName: user.displayName, photoURL: user.photoURL),
                            ParticipantInfo(uid: contact.uid, displayName: contact.displayName, photoURL: contact.photoURL),
                          ],
                        );
                        if (ctx.mounted) { Navigator.pop(ctx); setState(() => _selectedConv = newConv); }
                      } catch (_) {
                        setModalState(() { error = 'Erreur lors de la création.'; loading = false; });
                      }
                    },
                    child: const Text('Démarrer la conversation'),
                  )),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddContactModal(BuildContext context, AppUser user) {
    final emailCtrl = TextEditingController();
    String error = '';
    String success = '';
    bool loading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4,
                    decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                const Text('Ajouter un contact', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                const Text("Envoyez une invitation par email à l'utilisateur que vous souhaitez ajouter.",
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                const SizedBox(height: 16),
                if (error.isNotEmpty) ...[ErrorBanner(message: error), const SizedBox(height: 12)],
                if (success.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppTheme.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Row(children: [
                      const Icon(Icons.check_circle, color: AppTheme.accent, size: 18),
                      const SizedBox(width: 8),
                      Text(success, style: const TextStyle(color: AppTheme.accent, fontSize: 13)),
                    ]),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'email@contact.com', prefixIcon: Icon(Icons.email_outlined)),
                ),
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, child: ElevatedButton(
                  onPressed: loading ? null : () async {
                    setModalState(() { error = ''; success = ''; loading = true; });
                    try {
                      final auth = ctx.read<AuthService>();
                      final reqSvc = ctx.read<ContactRequestService>();
                      final target = await auth.findUserByEmail(emailCtrl.text.trim());
                      if (target == null) { setModalState(() { error = 'Aucun utilisateur trouvé.'; loading = false; }); return; }
                      if (target.uid == user.uid) { setModalState(() { error = 'Vous ne pouvez pas vous ajouter vous-même.'; loading = false; }); return; }
                      if (_contacts.any((c) => c.uid == target.uid)) { setModalState(() { error = 'Déjà dans vos contacts.'; loading = false; }); return; }
                      await reqSvc.sendContactRequest(user.uid, user.displayName, target.email);
                      setModalState(() { success = 'Invitation envoyée à ${target.email} !'; emailCtrl.clear(); loading = false; });
                    } catch (e) {
                      setModalState(() { error = "Erreur lors de l'envoi."; loading = false; });
                    }
                  },
                  child: loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                      : const Text("Envoyer l'invitation"),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationList extends StatelessWidget {
  final AppUser user;
  final List<ContactInfo> contacts;
  final Function(Conversation) onSelectConv;

  const _ConversationList({required this.user, required this.contacts, required this.onSelectConv});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Conversation>>(
      stream: context.read<ChatService>().getUserConversations(user.uid),
      builder: (ctx, snap) {
        final convs = snap.data ?? [];
        if (convs.isEmpty) {
          return const EmptyState(
            emoji: '💬',
            message: 'Aucune conversation.\nAppuyez sur l\'icône chat en haut pour démarrer.',
          );
        }
        return ListView.builder(
          itemCount: convs.length,
          itemBuilder: (_, i) {
            final conv = convs[i];
            final partner = _getPartner(conv, user, contacts);
            return ListTile(
              leading: AppAvatar(
                photoURL: partner.photoURL,
                initials: partner.initials,
                size: 44,
              ),
              title: Text(partner.displayName,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              subtitle: conv.lastMessage != null && conv.lastMessage!.isNotEmpty
                  ? Text(conv.lastMessage!, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary))
                  : const Text('Nouvelle conversation',
                      style: TextStyle(fontSize: 12, color: AppTheme.textLight, fontStyle: FontStyle.italic)),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (conv.lastMessageTime != null)
                    Text(_formatConvDate(conv.lastMessageTime!),
                        style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => _confirmDeleteConv(context, conv),
                    child: const Icon(Icons.delete_outline, size: 16, color: AppTheme.textLight),
                  ),
                ],
              ),
              onTap: () => onSelectConv(conv),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            );
          },
        );
      },
    );
  }

  ParticipantInfo _getPartner(Conversation conv, AppUser user, List<ContactInfo> contacts) {
    if (conv.participantDetails != null) {
      final found = conv.participantDetails!.firstWhere(
          (p) => p.uid != user.uid, orElse: () => ParticipantInfo(uid: '', displayName: 'Inconnu'));
      if (found.displayName.isNotEmpty) return found;
    }
    final partnerUid = conv.participants.firstWhere((uid) => uid != user.uid, orElse: () => '');
    final contact = contacts.firstWhere((c) => c.uid == partnerUid,
        orElse: () => ContactInfo(uid: partnerUid, displayName: 'Inconnu'));
    return ParticipantInfo(uid: contact.uid, displayName: contact.displayName, photoURL: contact.photoURL);
  }

  String _formatConvDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return DateFormat('HH:mm').format(date);
    }
    return DateFormat('dd/MM').format(date);
  }

  void _confirmDeleteConv(BuildContext context, Conversation conv) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la conversation'),
        content: const Text('Cette action est irréversible.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await context.read<ChatService>().deleteConversation(conv.id!);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}

class _MessageView extends StatefulWidget {
  final AppUser user;
  final Conversation conversation;
  final List<ContactInfo> contacts;
  final VoidCallback onBack;

  const _MessageView({required this.user, required this.conversation, required this.contacts, required this.onBack});

  @override
  State<_MessageView> createState() => _MessageViewState();
}

class _MessageViewState extends State<_MessageView> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _markRead();
  }

  void _markRead() {
    context.read<ChatService>().markMessagesAsRead(
      widget.conversation.id!,
      widget.user.uid,
    );
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  ParticipantInfo get _partner {
    if (widget.conversation.participantDetails != null) {
      return widget.conversation.participantDetails!
          .firstWhere((p) => p.uid != widget.user.uid,
              orElse: () => ParticipantInfo(uid: '', displayName: 'Inconnu'));
    }
    final uid = widget.conversation.participants.firstWhere((uid) => uid != widget.user.uid, orElse: () => '');
    final c = widget.contacts.firstWhere((c) => c.uid == uid, orElse: () => ContactInfo(uid: uid, displayName: 'Inconnu'));
    return ParticipantInfo(uid: c.uid, displayName: c.displayName, photoURL: c.photoURL);
  }

  Future<void> _send() async {
    final content = _msgCtrl.text.trim();
    if (content.isEmpty) return;
    _msgCtrl.clear();
    await context.read<ChatService>().sendMessage(widget.conversation.id!, widget.user.uid, content);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final partner = _partner;
    return Column(
      children: [
        // Partner header
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              IconButton(icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary), onPressed: widget.onBack),
              AppAvatar(photoURL: partner.photoURL, initials: partner.initials, size: 36),
              const SizedBox(width: 12),
              Text(partner.displayName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            ],
          ),
        ),
        const Divider(height: 1),

        // Messages
        Expanded(
          child: StreamBuilder<List<Message>>(
            stream: context.read<ChatService>().getMessages(widget.conversation.id!),
            builder: (ctx, snap) {
              final messages = snap.data ?? [];
              if (snap.hasData) {
                _scrollToBottom();
                WidgetsBinding.instance.addPostFrameCallback((_) => _markRead());
              }
              if (messages.isEmpty) {
                return const Center(
                  child: Text('Aucun message. Dites bonjour ! 👋',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                );
              }
              return ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (_, i) {
                  final msg = messages[i];
                  final isMe = msg.senderId == widget.user.uid;
                  return _MessageBubble(message: msg, isMe: isMe);
                },
              );
            },
          ),
        ),

        // Input
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
          child: SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Votre message...',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppTheme.border)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppTheme.border)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppTheme.primary)),
                      filled: true,
                      fillColor: AppTheme.bg,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _send,
                  icon: const Icon(Icons.send_rounded),
                  color: AppTheme.primary,
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;

  const _MessageBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 1))],
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(message.content,
                style: TextStyle(color: isMe ? Colors.white : AppTheme.textPrimary, fontSize: 14)),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(DateFormat('HH:mm').format(message.timestamp),
                    style: TextStyle(
                        fontSize: 10,
                        color: isMe ? Colors.white.withValues(alpha: 0.7) : AppTheme.textLight)),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.read ? Icons.done_all : Icons.done,
                    size: 12,
                    color: message.read
                        ? Colors.lightBlueAccent
                        : Colors.white.withValues(alpha: 0.7),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

