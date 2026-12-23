import 'dart:ffi';

import 'package:flutter/material.dart';

import '../data/list_repository.dart';
import '../utils/formatters.dart';
import '../widgets/active_list_card.dart';
import '../widgets/completed_list_tile.dart';
import '../widgets/empty_home.dart';
import '../widgets/today_card.dart';
import '../widgets/tiny_pie_chart.dart';
import '../data/models/list_item.dart';
import 'shopping_screen.dart';
import 'summary_screen.dart';
import '../tokri_material_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.darkModeNotifier,
  });

  final ListRepository repository;
  final ValueNotifier<bool> darkModeNotifier;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const _tabCount = 3;

  late final AnimationController _indicatorController;
  late final Animation<double> _indicatorScale;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _indicatorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _indicatorScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.82, end: 1.14).chain(
          CurveTween(curve: Curves.easeOutCubic),
        ),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.14, end: 1).chain(
          CurveTween(curve: Curves.easeInOut),
        ),
        weight: 45,
      ),
    ]).animate(_indicatorController);
    _indicatorController.value = 1;
  }

  @override
  void dispose() {
    _indicatorController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    _indicatorController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _HomeTab(
            repository: widget.repository,
            darkModeNotifier: widget.darkModeNotifier,
          ),
          _ExpensesTab(repository: widget.repository),
          _AccountTab(
            darkModeNotifier: widget.darkModeNotifier,
          ),
        ],
      ),
      bottomNavigationBar: _buildNavigationBar(context),
    );
  }

  Widget _buildNavigationBar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const destinations = [
      (label: 'Home', icon: Icons.home_outlined, selected: Icons.home),
      (
        label: 'Expenses',
        icon: Icons.credit_card_outlined,
        selected: Icons.credit_card,
      ),
      (
        label: 'Account',
        icon: Icons.person_outline,
        selected: Icons.person,
      ),
    ];

    return SafeArea(
      top: false,
      child: SizedBox(
        height: 82,
        child: LayoutBuilder(
          builder: (context, constraints) {
            const indicatorSize = 54.0;
            final itemWidth = constraints.maxWidth / _tabCount;
            return Stack(
              children: [
                AnimatedPositioned(
                  left: itemWidth * _selectedIndex +
                      (itemWidth - indicatorSize) / 2,
                  top: 5,
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeInOutCubic,
                  child: ScaleTransition(
                    scale: _indicatorScale,
                    child: Container(
                      key: const Key('navigation-indicator'),
                      width: indicatorSize,
                      height: indicatorSize,
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.shadow.withOpacity(0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Row(
                    children: List.generate(destinations.length, (index) {
                      final destination = destinations[index];
                      final isSelected = index == _selectedIndex;
                      return Expanded(
                        child: Semantics(
                          button: true,
                          selected: isSelected,
                          label: destination.label,
                          child: InkWell(
                            onTap: () => _selectTab(index),
                            child: SizedBox.expand(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    isSelected
                                        ? destination.selected
                                        : destination.icon,
                                    size: isSelected ? 28 : 24,
                                    color: isSelected
                                        ? colorScheme.onSecondaryContainer
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    destination.label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: isSelected
                                              ? colorScheme.primary
                                              : colorScheme.onSurfaceVariant,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.repository,
    required this.darkModeNotifier,
  });

  final ListRepository repository;
  final ValueNotifier<bool> darkModeNotifier;

  Future<void> _openCreateList(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CreateListScreen(
          repository: repository,
          onCreated: () {
            Navigator.of(context).pushAndRemoveUntil<void>(
              MaterialPageRoute<void>(
                builder: (_) => HomeScreen(
                  repository: repository,
                  darkModeNotifier: darkModeNotifier,
                ),
              ),
              (route) => false,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tokri'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings coming soon')),
              );
            },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: repository,
        builder: (context, _) {
          final summaries = repository.summaries;
          if (summaries.isEmpty) {
            return EmptyHome(
              onCreateList: () => _openCreateList(context),
            );
          }

          final activeLists =
              summaries.where((summary) => !summary.isCompleted).toList()
                ..sort(
                  (a, b) => b.list.createdAt.compareTo(a.list.createdAt),
                );
          final completedLists =
              summaries.where((summary) => summary.isCompleted).toList()
                ..sort(
                  (a, b) => (b.list.completedAt ?? b.list.createdAt)
                      .compareTo(a.list.completedAt ?? a.list.createdAt),
                );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TodayCard(date: DateTime.now(), spent: repository.spentToday),
              if (activeLists.isNotEmpty) ...[
                const SizedBox(height: 24),
                const _SectionHeading(title: 'ACTIVE LISTS'),
                const SizedBox(height: 10),
                for (final summary in activeLists) ...[
                  ActiveListCard(
                    summary: summary,
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => ShoppingScreen(
                          repository: repository,
                          listId: summary.list.id,
                        ),
                      ),
                    ),
                    onLongPress: () => _showListActions(
                      context,
                      summary.list.id,
                      allowRename: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
              if (completedLists.isNotEmpty) ...[
                const SizedBox(height: 18),
                const _SectionHeading(title: 'COMPLETED'),
                const SizedBox(height: 10),
                for (final summary in completedLists) ...[
                  CompletedListTile(
                    summary: summary,
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => SummaryScreen(
                          repository: repository,
                          listId: summary.list.id,
                        ),
                      ),
                    ),
                    onLongPress: () => _showListActions(
                      context,
                      summary.list.id,
                      allowRename: false,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new-list-button'),
        onPressed: () => _openCreateList(context),
        icon: const Icon(Icons.add),
        label: const Text('New list'),
      ),
    );
  }

  Future<void> _showListActions(
    BuildContext context,
    String listId, {
    required bool allowRename,
  }) async {
    final list = repository.listById(listId);
    if (list == null) return;

    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            if (allowRename)
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Rename'),
                onTap: () => Navigator.pop(sheetContext, 'rename'),
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Delete'),
              onTap: () => Navigator.pop(sheetContext, 'delete'),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted) return;
    if (action == 'rename') {
      final controller = TextEditingController(text: list.name);
      final newName = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Rename list'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'List name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                controller.text.trim(),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      );
      controller.dispose();
      if (newName != null && newName.trim().isNotEmpty) {
        await repository.renameList(listId, newName);
      }
    } else if (action == 'delete') {
      final shouldDelete = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Delete list?'),
          content: Text('Delete "${list.name}" and all its items?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (shouldDelete == true) {
        await repository.deleteList(listId);
      }
    }
  }
}

class _ExpensesTab extends StatelessWidget {
  const _ExpensesTab({required this.repository});

  final ListRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      body: AnimatedBuilder(
        animation: repository,
        builder: (context, _) {
          final boughtItems = repository.allItems
              .where((item) => item.status == ItemStatus.bought)
              .toList()
            ..sort(
              (a, b) => (b.boughtAt ?? DateTime(0))
                  .compareTo(a.boughtAt ?? DateTime(0)),
            );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
  crossAxisAlignment: CrossAxisAlignment.center,
  children: [
    Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Spent this month',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                formatRupees(repository.spentThisMonth),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold),
                
              ),
              const SizedBox(height: 8),
              Text(
                'Expected: ${formatRupees(repository.expectedTotalThisMonth)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                'P&L: ${_formatDifference(repository.expectedTotalThisMonth - repository.spentThisMonth)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    ),
    const SizedBox(width: 12),
    TinyPieChart(
      size: 104,
      values: [
        repository.spentThisMonth,
        repository.savedThisMonth,
        (repository.expectedTotalThisMonth - repository.spentThisMonth)
            .clamp(0, double.infinity)
            .toDouble(),
      ],
    ),
  ],
),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'RECENT PURCHASES',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              if (boughtItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No purchases yet'),
                )
              else
                for (final item in boughtItems)
                  _ExpenseItemTile(
                    item: item,
                    listName: repository.listById(item.listId)?.name ??
                        'Shopping list',
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _ExpenseItemTile extends StatelessWidget {
  const _ExpenseItemTile({
    required this.item,
    required this.listName,
  });

  final ListItem item;
  final String listName;

  @override
  Widget build(BuildContext context) {
    final finalPrice = item.price ?? 0;
    final expectedPrice = item.expectedPrice;
    final previousPrice = item.previousPrice;
    final expectedTotal =
        expectedPrice == null ? null : expectedPrice * item.quantity;
    final previousTotal =
        previousPrice == null ? null : previousPrice * item.quantity;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.shopping_bag_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.quantity} x ${item.name}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    listName,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (expectedPrice != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Current price/piece : ${formatRupees(finalPrice / item.quantity, showDecimals: true)}'
                      '${previousPrice == null ? '' : ' · Previous/piece ${formatRupees(previousPrice, showDecimals: true)}'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      'Expected total : ${formatRupees(expectedTotal!)}'
                      '${previousTotal == null ? '' : ' · Previous total ${formatRupees(previousTotal)}'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      'P&L : ${_formatDifference(expectedTotal - finalPrice)}'
                      '${previousTotal == null ? '' : ' · ${_formatDifference(finalPrice - previousTotal)} vs previous'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatRupees(finalPrice),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDifference(double difference) {
  final sign = difference < 0 ? '-' : '+';
  return '$sign${formatRupees(difference.abs())}';
}

class _AccountTab extends StatelessWidget {
  const _AccountTab({
    required this.darkModeNotifier,
  });

  final ValueNotifier<bool> darkModeNotifier;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ValueListenableBuilder<bool>(
              valueListenable: darkModeNotifier,
              builder: (context, isDarkMode, _) => SwitchListTile(
                key: const Key('dark-mode-switch'),
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark mode'),
                value: isDarkMode,
                onChanged: (value) => darkModeNotifier.value = value,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            letterSpacing: 1.1,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}
