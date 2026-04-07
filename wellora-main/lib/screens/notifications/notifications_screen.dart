import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../utils/theme.dart';
import '../../widgets/widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _searchCtrl = TextEditingController();
  String _q = '';

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final all   = state.notifications;
    final unread = all.where((n) => !n.read).length;
    final filtered = _q.isEmpty ? all : all.where((n) =>
        n.title.toLowerCase().contains(_q) || n.body.toLowerCase().contains(_q)).toList();

    return SafeArea(
      bottom: false,
      child: Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(children: [
            Expanded(child: Text('Notifications', style: WText.h4(), textAlign: TextAlign.center)),
            if (unread > 0)
              TextButton(
                onPressed: () => _markAll(context, all),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                child: Text('Mark all read', style: WText.small(color: WColors.primary).copyWith(fontWeight: FontWeight.w600)),
              ),
          ]),
        ),

        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _q = v.toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Search notifications…',
              hintStyle: WText.bodyR(color: WColors.n400),
              suffixIcon: _q.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear, size: 18, color: WColors.n500),
                      onPressed: () { _searchCtrl.clear(); setState(() => _q = ''); })
                  : const Icon(Icons.search, color: WColors.n500, size: 20),
              filled: true, fillColor: WColors.n100,
              contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(80), borderSide: const BorderSide(color: WColors.n300)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(80), borderSide: const BorderSide(color: WColors.n300)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(80), borderSide: const BorderSide(color: WColors.primary, width: 1.5)),
            ),
          ),
        ),

        // List
        Expanded(child: filtered.isEmpty
            ? _Empty(hasQuery: _q.isNotEmpty)
            : ListView.separated(
                padding: const EdgeInsets.only(bottom: 120),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const Divider(height: 0, color: WColors.n200),
                itemBuilder: (ctx, i) {
                  final n = filtered[i];
                  return _NotifTile(notif: n, onTap: () => _markRead(ctx, n));
                },
              ),
        ),
      ]),
    );
  }

  void _markRead(BuildContext ctx, AppNotification n) {
    if (!n.read) ctx.read<AppState>().markRead(n.id);
    _showDetail(ctx, n);
  }

  void _showDetail(BuildContext ctx, AppNotification n) {
    showModalBottomSheet(
      context: ctx, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: WColors.n300, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Container(width: 48, height: 48,
              decoration: const BoxDecoration(color: WColors.primaryLight, shape: BoxShape.circle),
              child: const Icon(Icons.notifications_rounded, color: WColors.primary)),
          const SizedBox(height: 12),
          Text(n.title, style: WText.h3()),
          const SizedBox(height: 8),
          Text(n.timeLabel, style: WText.small(color: WColors.n500)),
          const SizedBox(height: 16),
          Text(n.body, style: WText.bodyR()),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Future<void> _markAll(BuildContext ctx, List<AppNotification> all) async {
    final state = ctx.read<AppState>();
    for (final n in all.where((n) => !n.read)) { await state.markRead(n.id); }
  }
}

class _NotifTile extends StatelessWidget {
  final AppNotification notif;
  final VoidCallback onTap;
  const _NotifTile({required this.notif, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Container(width: 8, height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle,
                  color: notif.read ? Colors.transparent : WColors.primary)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(notif.title,
                style: WText.bodyM().copyWith(fontWeight: notif.read ? FontWeight.w400 : FontWeight.w600),
                overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            Text(notif.timeLabel, style: WText.small(color: WColors.n500)),
          ]),
          const SizedBox(height: 4),
          Text(notif.body, style: WText.bodyR(), maxLines: 2, overflow: TextOverflow.ellipsis),
        ])),
      ]),
    ),
  );
}

class _Empty extends StatelessWidget {
  final bool hasQuery;
  const _Empty({required this.hasQuery});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(hasQuery ? Icons.search_off_rounded : Icons.notifications_off_outlined,
        size: 56, color: WColors.n400),
    const SizedBox(height: 12),
    Text(hasQuery ? 'No results found' : 'No notifications yet',
        style: WText.bodyM(color: WColors.n500)),
  ]));
}
