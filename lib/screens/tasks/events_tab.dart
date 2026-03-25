import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/task_event_service.dart';
import '../../models/models.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/widgets.dart';

class EventsTab extends StatelessWidget {
  final AppUser user;
  final List<AppUser> relatedUsers;
  const EventsTab({super.key, required this.user, required this.relatedUsers});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CalendarEvent>>(
      stream: context.read<EventService>().getUserEvents(user.uid),
      builder: (ctx, snap) {
        final events = snap.data ?? [];
        return Scaffold(
          backgroundColor: AppTheme.bg,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showEventModal(context, user, relatedUsers),
            icon: const Icon(Icons.add),
            label: const Text('Ajouter'),
            backgroundColor: AppTheme.secondary,
          ),
          body: events.isEmpty
              ? const EmptyState(emoji: '📅', message: 'Aucun événement.\nAppuyez sur + pour commencer.')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                  itemCount: events.length,
                  itemBuilder: (_, i) => EventCard(event: events[i], user: user, relatedUsers: relatedUsers),
                ),
        );
      },
    );
  }
}

class EventCard extends StatelessWidget {
  final CalendarEvent event;
  final AppUser user;
  final List<AppUser> relatedUsers;
  const EventCard({super.key, required this.event, required this.user, required this.relatedUsers});

  @override
  Widget build(BuildContext context) {
    final isCreator = event.creatorId == user.uid;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event, color: AppTheme.secondary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(event.title,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppTheme.textPrimary)),
                ),
                if (isCreator) IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppTheme.textSecondary),
                  onPressed: () => showEventModal(context, user, relatedUsers, event: event),
                  padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                ),
                if (isCreator) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.danger),
                    onPressed: () => _confirmDelete(context),
                    padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                  ),
                ],
              ],
            ),
            if (event.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(event.description, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 13, color: AppTheme.textLight),
                const SizedBox(width: 4),
                Text(
                  DateFormat('dd MMM yyyy • HH:mm', 'fr_FR').format(event.date),
                  style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
                ),
              ],
            ),
            if (event.participantPhotos != null && event.participantPhotos!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  ...event.participantPhotos!.take(3).map((p) => Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: AppAvatar(photoURL: p.photoURL, initials: p.initials, size: 24),
                  )),
                  if (event.participantPhotos!.length > 3)
                    Text('+${event.participantPhotos!.length - 3}',
                        style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Supprimer l'événement"),
        content: const Text('Voulez-vous vraiment supprimer cet événement ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await context.read<EventService>().deleteEvent(event.id!);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}

void showEventModal(BuildContext context, AppUser user, List<AppUser> relatedUsers, {CalendarEvent? event}) {
  final titleCtrl = TextEditingController(text: event?.title ?? '');
  final descCtrl = TextEditingController(text: event?.description ?? '');
  DateTime? eventDate = event?.date;
  List<ParticipantInfo> participants = List.from(
      (event?.participantPhotos ?? []).where((p) => p.uid != user.uid));
  String selectedParticipant = '';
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text(event == null ? 'Nouvel événement' : "Modifier l'événement",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              if (error.isNotEmpty) ...[ErrorBanner(message: error), const SizedBox(height: 12)],
              const Text('Titre *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: "Titre de l'événement")),
              const SizedBox(height: 12),
              const Text('Description', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(hintText: 'Description...')),
              const SizedBox(height: 12),
              const Text('Date *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: eventDate ?? DateTime.now(),
                    firstDate: DateTime.now().subtract(const Duration(days: 30)),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null && ctx.mounted) {
                    final time = await showTimePicker(context: ctx, initialTime: TimeOfDay.now());
                    if (time != null) {
                      setModalState(() => eventDate = DateTime(picked.year, picked.month, picked.day, time.hour, time.minute));
                    }
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.border, width: 2),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                  ),
                  child: Row(children: [
                    const Icon(Icons.calendar_today_outlined, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      eventDate != null ? DateFormat('dd MMM yyyy • HH:mm', 'fr_FR').format(eventDate!) : 'Sélectionner',
                      style: TextStyle(color: eventDate != null ? AppTheme.textPrimary : AppTheme.textLight),
                    ),
                  ]),
                ),
              ),
              if (relatedUsers.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Participants', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(child: DropdownButtonFormField<String>(
                    key: ValueKey(participants.length),
                    initialValue: null,
                    hint: const Text('Ajouter un participant'),
                    decoration: const InputDecoration(),
                    items: relatedUsers
                        .where((u) => !participants.any((p) => p.uid == u.uid))
                        .map((u) => DropdownMenuItem(value: u.uid, child: Text(u.displayName)))
                        .toList(),
                    onChanged: (v) => setModalState(() => selectedParticipant = v ?? ''),
                  )),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (selectedParticipant.isEmpty) return;
                      final u = relatedUsers.firstWhere((u) => u.uid == selectedParticipant);
                      setModalState(() {
                        participants.add(ParticipantInfo(uid: u.uid, displayName: u.displayName, photoURL: u.photoURL));
                        selectedParticipant = '';
                      });
                    },
                    child: const Text('Ajouter'),
                  ),
                ]),
                ...participants.map((p) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: AppAvatar(photoURL: p.photoURL, initials: p.initials, size: 32),
                  title: Text(p.displayName, style: const TextStyle(fontSize: 13)),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, size: 16, color: AppTheme.danger),
                    onPressed: () => setModalState(() => participants.removeWhere((x) => x.uid == p.uid)),
                  ),
                )),
              ],
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler'))),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(
                  onPressed: loading ? null : () async {
                    if (titleCtrl.text.trim().isEmpty || eventDate == null) {
                      setModalState(() => error = 'Veuillez remplir le titre et la date.');
                      return;
                    }
                    setModalState(() => loading = true);
                    try {
                      final creator = ParticipantInfo(uid: user.uid, displayName: user.displayName, photoURL: user.photoURL);
                      final allParticipants = {user.uid, ...participants.map((p) => p.uid)}.toList();
                      final data = CalendarEvent(
                        id: event?.id,
                        title: titleCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        date: eventDate!,
                        creatorId: user.uid,
                        participants: allParticipants,
                        participantPhotos: [creator, ...participants],
                        createdAt: event?.createdAt ?? DateTime.now(),
                      );
                      final svc = ctx.read<EventService>();
                      if (event?.id != null) {
                        await svc.updateEvent(event!.id!, data);
                      } else {
                        await svc.addEvent(data);
                      }
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        showToast(context, event == null ? 'Événement créé ✓' : 'Événement modifié ✓');
                      }
                    } catch (e) {
                      setModalState(() { error = 'Erreur : ${e.toString()}'; loading = false; });
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondary),
                  child: loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                      : Text(event == null ? 'Créer' : 'Sauvegarder'),
                )),
              ]),
            ],
          ),
        ),
      ),
    ),
  );
}
