import 'package:flutter/material.dart';

import '../models/banking_models.dart';
import '../state/acleda_controller.dart';
import '../theme/acleda_theme.dart';
import '../widgets/acleda_painters.dart';

class AcledaNotificationsTab extends StatefulWidget {
  const AcledaNotificationsTab({super.key});

  @override
  State<AcledaNotificationsTab> createState() => _AcledaNotificationsTabState();
}

class _AcledaNotificationsTabState extends State<AcledaNotificationsTab> {
  NotificationCategory? _filter;

  IconData _iconFor(NotificationCategory c) {
    switch (c) {
      case NotificationCategory.transaction:
        return Icons.swap_horiz_rounded;
      case NotificationCategory.promotion:
        return Icons.campaign_outlined;
      case NotificationCategory.security:
        return Icons.shield_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final list = _filter == null
        ? app.notifications
        : app.notifications.where((n) => n.category == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(app.isKhmer ? 'ការជូនដំណឹង' : 'Notifications'),
        actions: [
          if (app.unreadNotificationCount > 0)
            TextButton(
              onPressed: app.markAllNotificationsRead,
              child: const Text(
                'Mark all read',
                style: TextStyle(color: AcledaColors.gold),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _filter == null,
                    onSelected: (_) => setState(() => _filter = null),
                  ),
                ),
                for (final c in NotificationCategory.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c.name[0].toUpperCase() + c.name.substring(1)),
                      selected: _filter == c,
                      onSelected: (_) => setState(() => _filter = c),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 114),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final n = list[index];
                return GlassCard(
                  onTap: () => app.markNotificationRead(n.id),
                  padding: const EdgeInsets.all(14),
                  borderColor: !n.isRead ? AcledaColors.gold : null,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        backgroundColor: !n.isRead
                            ? AcledaColors.gold.withValues(alpha: 0.2)
                            : AcledaColors.usdBlue.withValues(alpha: 0.14),
                        child: Icon(
                          _iconFor(n.category),
                          color: !n.isRead ? AcledaColors.gold : AcledaColors.usdBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    n.title,
                                    style: TextStyle(
                                      fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w800,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                ),
                                if (!n.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AcledaColors.gold,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              n.body,
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark ? Colors.white70 : Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              formatShortDateTime(n.date),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark ? Colors.white54 : Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
