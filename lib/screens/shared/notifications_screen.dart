import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/notification_model.dart';
import '../../state/app_state.dart';

/// Halaman daftar notifikasi dan pengumuman sekolah.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _iconForCategory(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.attendance:
        return Icons.fact_check_rounded;
      case NotificationCategory.leave:
        return Icons.event_note_rounded;
      case NotificationCategory.announcement:
        return Icons.campaign_rounded;
    }
  }

  Color _colorForCategory(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.attendance:
        return AppTheme.secondary;
      case NotificationCategory.leave:
        return AppTheme.info;
      case NotificationCategory.announcement:
        return AppTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final items = state.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi & Pengumuman'),
        actions: [
          if (state.unreadNotificationCount > 0)
            TextButton(
              onPressed: state.markAllNotificationsRead,
              child: const Text('Tandai Dibaca'),
            ),
        ],
      ),
      body: items.isEmpty
          ? const Center(child: Text('Belum ada notifikasi.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                final color = _colorForCategory(item.category);
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: CircleAvatar(
                      backgroundColor: color.withOpacity(0.14),
                      child: Icon(_iconForCategory(item.category), color: color),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (!item.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(item.body),
                        const SizedBox(height: 6),
                        Text(
                          '${DateFormatter.formatShortDate(item.createdAt)} • ${DateFormatter.formatTime(item.createdAt)} WIB',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.55),
                              ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
