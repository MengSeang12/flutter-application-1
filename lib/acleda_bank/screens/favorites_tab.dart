import 'package:flutter/material.dart';

import '../models/banking_models.dart';
import '../state/acleda_controller.dart';
import '../theme/acleda_theme.dart';
import '../widgets/acleda_painters.dart';
import 'banking_actions_screens.dart';

class AcledaFavoritesTab extends StatefulWidget {
  const AcledaFavoritesTab({super.key});

  @override
  State<AcledaFavoritesTab> createState() => _AcledaFavoritesTabState();
}

class _AcledaFavoritesTabState extends State<AcledaFavoritesTab> {
  String _query = '';

  Future<void> _addFavoriteDialog() async {
    final nameCtrl = TextEditingController();
    final accCtrl = TextEditingController();
    final bankCtrl = TextEditingController(text: 'ACLEDA Bank');
    var currency = CurrencyCode.usd;

    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Favorite'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Recipient Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bankCtrl,
                decoration: const InputDecoration(labelText: 'Bank / Biller'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: accCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Account Number'),
              ),
              const SizedBox(height: 10),
              SegmentedButton<CurrencyCode>(
                segments: const [
                  ButtonSegment(value: CurrencyCode.usd, label: Text('USD')),
                  ButtonSegment(value: CurrencyCode.khr, label: Text('KHR')),
                ],
                selected: {currency},
                onSelectionChanged: (s) => setDialogState(() => currency = s.first),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (save == true && nameCtrl.text.trim().isNotEmpty && accCtrl.text.trim().isNotEmpty && mounted) {
      AcledaScope.read(context).addFavorite(
        FavoriteRecipient(
          id: 'fav_${DateTime.now().millisecondsSinceEpoch}',
          name: nameCtrl.text.trim(),
          bankName: bankCtrl.text.trim().isEmpty ? 'ACLEDA Bank' : bankCtrl.text.trim(),
          accountNumber: accCtrl.text.trim(),
          currency: currency,
        ),
      );
    }
    nameCtrl.dispose();
    accCtrl.dispose();
    bankCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = app.favorites.where((f) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return f.name.toLowerCase().contains(q) ||
          f.bankName.toLowerCase().contains(q) ||
          f.accountNumber.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(app.isKhmer ? 'បញ្ជីចំណូលចិត្ត' : 'Favorites'),
        actions: [
          IconButton(
            tooltip: 'Add favorite',
            onPressed: _addFavoriteDialog,
            icon: const Icon(Icons.person_add_alt_1_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search saved recipients or billers...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('No saved favorites found.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 114),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final fav = items[index];
                      return GlassCard(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => TransfersScreen(
                              initialRecipientName: fav.name,
                              initialRecipientAccount: fav.accountNumber,
                              initialCurrency: fav.currency,
                            ),
                          ),
                        ),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AcledaColors.gold.withValues(alpha: 0.2),
                              child: Text(
                                fav.initials,
                                style: const TextStyle(
                                  color: AcledaColors.gold,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    fav.name,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                  ),
                                  Text(
                                    '${fav.bankName} • ${fav.accountNumber}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? Colors.white60 : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              onPressed: () => app.removeFavorite(fav.id),
                              icon: const Icon(Icons.delete_outline_rounded, size: 20),
                            ),
                            const Icon(Icons.chevron_right_rounded),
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
