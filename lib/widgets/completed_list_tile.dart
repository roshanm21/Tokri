import 'package:flutter/material.dart';

import '../data/list_repository.dart';
import '../utils/formatters.dart';

class CompletedListTile extends StatelessWidget {
  const CompletedListTile({
    super.key,
    required this.summary,
    required this.onTap,
    required this.onLongPress,
  });

  final ShoppingListSummary summary;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final completedAt = summary.list.completedAt ?? summary.list.createdAt;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        onLongPress: onLongPress,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        title: Text(
          summary.list.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          '${formatShortDate(completedAt)} · ${formatRupees(summary.spentSoFar)}',
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
