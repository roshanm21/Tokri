import 'dart:ui';

import 'package:flutter/cupertino.dart';

class TokriHomepage extends StatefulWidget {
  const TokriHomepage({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<TokriHomepage> createState() => _TokriHomepageState();
}

class _TokriHomepageState extends State<TokriHomepage> {
  final CupertinoTabController _tabController =
      CupertinoTabController(initialIndex: 1);
  final List<_Task> _tasks = <_Task>[];

  void _openAddItemSheet() {
    showCupertinoModalPopup<void>(
      context: context,
      barrierColor: const Color(0x80000000),
      builder: (context) => _AddStoreItemSheet(
        isDarkMode: widget.isDarkMode,
        onSave: (name, description, quantity, price) {
          setState(() {
            _tasks.add(
              _Task(
                name: name,
                description: description,
                quantity: quantity,
                price: price,
              ),
            );
          });
        },
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      controller: _tabController,
      tabBar: CupertinoTabBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.square_list, key: Key('tokri-tab-icon')),
            activeIcon: _SelectedTabIcon(icon: CupertinoIcons.square_list),
            label: 'Tokri',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.house, key: Key('home-tab-icon')),
            activeIcon: _SelectedTabIcon(icon: CupertinoIcons.house),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              CupertinoIcons.creditcard,
              key: Key('expenses-tab-icon'),
            ),
            activeIcon: _SelectedTabIcon(icon: CupertinoIcons.creditcard),
            label: 'Expenses',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              CupertinoIcons.person_crop_circle,
              key: Key('account-tab-icon'),
            ),
            activeIcon:
                _SelectedTabIcon(icon: CupertinoIcons.person_crop_circle),
            label: 'Account',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        switch (index) {
          case 0:
            return CupertinoTabView(
              builder: (_) => _buildTasksPage(),
            );
          case 1:
            return CupertinoTabView(
              builder: (_) => _buildHomePage(),
            );
          case 2:
            return CupertinoTabView(
              builder: (_) => _buildExpensesPage(),
            );
          default:
            return CupertinoTabView(
              builder: (tabContext) => _buildAccountPage(tabContext),
            );
        }
      },
    );
  }

  Widget _buildHomePage() {
    final completedTasks = _tasks.where((task) => task.isCompleted).length;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: const CupertinoNavigationBar(
        padding: EdgeInsetsDirectional.fromSTEB(24, 10, 24, 10),
        middle: Text('Home'),
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                CupertinoIcons.house,
                size: 48,
                color: CupertinoColors.activeBlue,
              ),
              const SizedBox(height: 16),
              const Text(
                'Welcome to Tokri',
                style: TextStyle(
                  color: CupertinoColors.label,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_tasks.length} tasks · $completedTasks completed',
                style: const TextStyle(
                  color: CupertinoColors.secondaryLabel,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountPage(BuildContext tabContext) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: const CupertinoNavigationBar(
        padding: EdgeInsetsDirectional.fromSTEB(24, 10, 24, 10),
        middle: Text('Account'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _accountSetting(
              icon: CupertinoIcons.person,
              title: 'Account',
              subtitle: 'Manage your account',
            ),
            const SizedBox(height: 12),
            _accountSetting(
              icon: CupertinoIcons.gear,
              title: 'Settings',
              subtitle: 'App preferences',
              key: const Key('settings-item'),
              onTap: () {
                Navigator.of(tabContext).push(
                  CupertinoPageRoute<void>(
                    builder: (_) => _buildSettingsPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsPage() {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: const CupertinoNavigationBar(
        padding: EdgeInsetsDirectional.fromSTEB(24, 10, 24, 10),
        middle: Text('Settings'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: CupertinoColors.secondarySystemGroupedBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Dark mode',
                          style: TextStyle(
                            color: CupertinoColors.label,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.isDarkMode ? 'On' : 'Off',
                          style: const TextStyle(
                            color: CupertinoColors.secondaryLabel,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CupertinoSwitch(
                    key: const Key('dark-mode-switch'),
                    value: widget.isDarkMode,
                    onChanged: widget.onDarkModeChanged,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpensesPage() {
    return const CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        padding: EdgeInsetsDirectional.fromSTEB(24, 10, 24, 10),
        middle: Text('Expense Tracker'),
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.creditcard,
                size: 48,
                color: CupertinoColors.activeBlue,
              ),
              SizedBox(height: 16),
              Text(
                'Expense tracking',
                style: TextStyle(
                  color: CupertinoColors.label,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Track and review your expenses here.',
                style: TextStyle(
                  color: CupertinoColors.secondaryLabel,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _accountSetting({
    Key? key,
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    final card = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: CupertinoColors.activeBlue),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: CupertinoColors.label,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: CupertinoColors.secondaryLabel,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (onTap == null) {
      return card;
    }

    return CupertinoButton(
      key: key,
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: card,
    );
  }

  Widget _buildTasksPage() {
    final activeTasks =
        _tasks.where((task) => !task.isCompleted && !task.isNotFound).toList();
    final completedTasks = _tasks
        .where(
          (task) => task.isCompleted && !task.isNotFound && !task.isBrought,
        )
        .toList();
    final broughtTasks = _tasks.where((task) => task.isBrought).toList();
    final notFoundTasks = _tasks.where((task) => task.isNotFound).toList();
    final completedCount = completedTasks.length + broughtTasks.length;
    final hasNoItems = activeTasks.isEmpty &&
        completedTasks.isEmpty &&
        broughtTasks.isEmpty &&
        notFoundTasks.isEmpty;
    final listItems = <Widget>[];

    if (hasNoItems) {
      listItems.add(
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Center(
            child: Text(
              'No items yet',
              style: TextStyle(
                color: CupertinoColors.secondaryLabel,
                fontSize: 17,
              ),
            ),
          ),
        ),
      );
    }

    listItems.addAll(activeTasks.map(_buildTaskCard));
    if (completedTasks.isNotEmpty) {
      listItems.add(_buildSectionHeading('Completed', const Color(0xFF378A52)));
      listItems.addAll(completedTasks.map(_buildTaskCard));
    }
    if (broughtTasks.isNotEmpty) {
      listItems.add(_buildSectionHeading('Brought', const Color(0xFF378A52)));
      listItems.addAll(broughtTasks.map(_buildTaskCard));
    }
    if (notFoundTasks.isNotEmpty) {
      listItems.add(_buildSectionHeading('Not found', const Color(0xFF72727A)));
      listItems.addAll(notFoundTasks.map(_buildTaskCard));
    }
    listItems.add(_buildAddTaskCard());

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: const CupertinoNavigationBar(
        padding: EdgeInsetsDirectional.fromSTEB(24, 10, 24, 10),
        middle: Text('Tokri'),
      ),
      child: SafeArea(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.isDarkMode
                  ? const [
                      Color(0xFF17171D),
                      Color(0xFF20202B),
                      Color(0xFF201B28),
                    ]
                  : const [
                      Color(0xFFF3F4FA),
                      Color(0xFFEAF2FF),
                      Color(0xFFF4EDFA),
                    ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$completedCount of ${_tasks.length} completed',
                  style: CupertinoTheme.of(context)
                      .textTheme
                      .navTitleTextStyle
                      .copyWith(fontSize: 17),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(children: listItems),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeading(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10, left: 4),
      child: Text(
        title,
        style: TextStyle(
          color: title == 'Not found' && widget.isDarkMode
              ? CupertinoColors.secondaryLabel
              : color,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildTaskCard(_Task task) {
    final isChecked = task.isCompleted || task.isBrought;
    final isMuted = isChecked || task.isNotFound;
    final statusKey =
        '${task.isCompleted}-${task.isNotFound}-${task.isBrought}';

    return KeyedSubtree(
      key: ObjectKey(task),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) {
            return SizeTransition(
              sizeFactor: animation,
              axisAlignment: -1,
              child: FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
            );
          },
          child: KeyedSubtree(
            key: ValueKey(statusKey),
            child: Dismissible(
              key: ObjectKey(task),
              direction: DismissDirection.endToStart,
              onDismissed: (_) {
                setState(() {
                  if (task.isNotFound) {
                    _tasks.remove(task);
                  } else {
                    task.isNotFound = true;
                    task.isCompleted = false;
                    task.isBrought = false;
                  }
                });
              },
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 18),
                decoration: BoxDecoration(
                  color: task.isNotFound
                      ? CupertinoColors.systemRed
                      : CupertinoColors.systemOrange,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(
                      task.isNotFound
                          ? CupertinoIcons.delete
                          : CupertinoIcons.question_circle,
                      color: CupertinoColors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      task.isNotFound ? 'Delete' : 'Not found',
                      style: const TextStyle(
                        color: CupertinoColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 18),
                  ],
                ),
              ),
              child: CustomPaint(
                foregroundPainter: isMuted
                    ? _DashedBorderPainter(
                        color: isChecked
                            ? const Color(0xFF56A76C)
                            : widget.isDarkMode
                                ? const Color(0xFFB0B0B8)
                                : const Color(0xFF9A9AA0),
                        radius: 16,
                      )
                    : null,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isChecked
                            ? widget.isDarkMode
                                ? const Color(0xC0344A3A)
                                : const Color(0xCFE5F1E7)
                            : task.isNotFound
                                ? widget.isDarkMode
                                    ? const Color(0xC038383D)
                                    : const Color(0xCFE8E8EB)
                                : (widget.isDarkMode
                                    ? const Color(0x664A4A54)
                                    : CupertinoColors.white.withOpacity(0.38)),
                        border: isMuted
                            ? null
                            : Border.all(
                                color: CupertinoColors.white.withOpacity(0.78),
                              ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 18,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 320),
                                    child: Text(
                                      task.name,
                                      key: ValueKey(
                                        '${task.isCompleted}-${task.isBrought}',
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isMuted
                                            ? widget.isDarkMode
                                                ? const Color(0xFFB8B8BE)
                                                : const Color(0xFF68686D)
                                            : widget.isDarkMode
                                                ? const Color(0xFFF2F2F7)
                                                : const Color(0xFF1C1C1E),
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        decoration: isChecked
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                  ),
                                  if (task.description.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      task.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: CupertinoColors.secondaryLabel,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        'Qty: ${task.quantity}',
                                        style: const TextStyle(
                                          color: CupertinoColors.secondaryLabel,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (task.price != null) ...[
                                        const SizedBox(width: 14),
                                        Text(
                                          'Price: ${task.price!.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            color:
                                                CupertinoColors.secondaryLabel,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          CupertinoButton(
                            key: ValueKey('complete-${task.name}'),
                            padding: const EdgeInsets.all(14),
                            onPressed: () {
                              setState(() {
                                if (task.isNotFound) {
                                  task.isNotFound = false;
                                  task.isBrought = true;
                                  task.isCompleted = true;
                                } else if (task.isBrought) {
                                  task.isBrought = false;
                                  task.isCompleted = false;
                                } else {
                                  task.isCompleted = !task.isCompleted;
                                }
                              });
                            },
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: isChecked
                                    ? const Color(0xFF56A76C)
                                    : widget.isDarkMode
                                        ? const Color(0xFF393941)
                                        : CupertinoColors.white
                                            .withOpacity(0.55),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isChecked
                                      ? const Color(0xFF56A76C)
                                      : CupertinoColors.systemGrey,
                                  width: 2,
                                ),
                              ),
                              child: isChecked
                                  ? const Icon(
                                      CupertinoIcons.check_mark,
                                      color: CupertinoColors.white,
                                      size: 20,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddTaskCard() {
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: CupertinoColors.systemGrey.withOpacity(0.7),
        radius: 16,
      ),
      child: CupertinoButton(
        key: const Key('open-add-item-button'),
        onPressed: _openAddItemSheet,
        padding: EdgeInsets.zero,
        child: const SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.add_circled_solid,
                  color: Color(0xFF6857E8),
                  size: 22,
                ),
                SizedBox(width: 8),
                Text(
                  'Write a list',
                  style: TextStyle(
                    color: Color(0xFF6857E8),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedTabIcon extends StatelessWidget {
  const _SelectedTabIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.75, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          color: Color(0xFF6857E8),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          color: CupertinoColors.white,
          size: 20,
        ),
      ),
    );
  }
}

class _Task {
  _Task({
    required this.name,
    required this.description,
    required this.quantity,
    required this.price,
  });

  final String name;
  final String description;
  final String quantity;
  final double? price;
  bool isCompleted = false;
  bool isNotFound = false;
  bool isBrought = false;
}

class _AddStoreItemSheet extends StatefulWidget {
  const _AddStoreItemSheet({
    required this.isDarkMode,
    required this.onSave,
  });

  final bool isDarkMode;
  final void Function(
    String name,
    String description,
    String quantity,
    double? price,
  ) onSave;

  @override
  State<_AddStoreItemSheet> createState() => _AddStoreItemSheetState();
}

class _AddStoreItemSheetState extends State<_AddStoreItemSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _quantityController =
      TextEditingController(text: '1');
  final TextEditingController _priceController = TextEditingController();

  bool get _isFormValid {
    final quantityMatch = RegExp(
      r'^(\d+(?:[.,]\d+)?)\s*[a-zA-Z]*$',
    ).firstMatch(_quantityController.text.trim());
    final quantityAmount = quantityMatch == null
        ? null
        : double.tryParse(quantityMatch.group(1)!.replaceAll(',', '.'));
    final priceText = _priceController.text.trim();
    final price = double.tryParse(priceText);
    return _nameController.text.trim().isNotEmpty &&
        quantityAmount != null &&
        quantityAmount > 0 &&
        (priceText.isEmpty || (price != null && price >= 0));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _saveItem() {
    if (!_isFormValid) {
      return;
    }

    widget.onSave(
      _nameController.text.trim(),
      _descriptionController.text.trim(),
      _quantityController.text.trim(),
      _priceController.text.trim().isEmpty
          ? null
          : double.parse(_priceController.text.trim()),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: CupertinoPopupSurface(
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1D1D6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Write a list',
                  style: TextStyle(
                    color: widget.isDarkMode
                        ? const Color(0xFFF2F2F7)
                        : const Color(0xFF1C1C1E),
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Add the details to your shopping list.',
                  style: TextStyle(
                    color: widget.isDarkMode
                        ? const Color(0xFFB8B8BE)
                        : const Color(0xFF6B6B70),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 20),
                _buildField(
                  label: 'Item name',
                  key: const Key('store-item-name-input'),
                  controller: _nameController,
                  placeholder: 'e.g. Apples',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                _buildField(
                  label: 'Description',
                  key: const Key('store-item-description-input'),
                  controller: _descriptionController,
                  placeholder: 'Add a note (optional)',
                  minLines: 2,
                  maxLines: 2,
                  textAlignVertical: TextAlignVertical.top,
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildField(
                        label: 'Quantity',
                        key: const Key('store-item-quantity-input'),
                        controller: _quantityController,
                        placeholder: 'e.g. 1kg',
                        keyboardType: TextInputType.text,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildField(
                        label: 'Price',
                        key: const Key('store-item-price-input'),
                        controller: _priceController,
                        placeholder: 'Optional',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: CupertinoButton(
                    key: const Key('save-store-item-button'),
                    color: const Color(0xFF6857E8),
                    disabledColor: const Color(0xFFB8AFE8),
                    onPressed: _isFormValid ? _saveItem : null,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: const Text(
                      'Add item',
                      style: TextStyle(
                        color: CupertinoColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required Key key,
    required TextEditingController controller,
    String? placeholder,
    TextInputType? keyboardType,
    int? minLines,
    int maxLines = 1,
    TextAlignVertical? textAlignVertical,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: CupertinoColors.label,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        CupertinoTextField(
          key: key,
          controller: controller,
          placeholder: placeholder,
          keyboardType: keyboardType,
          minLines: minLines,
          maxLines: maxLines,
          textAlignVertical: textAlignVertical,
          onChanged: onChanged,
          style: const TextStyle(
            color: CupertinoColors.label,
            fontSize: 17,
          ),
          placeholderStyle: const TextStyle(
            color: CupertinoColors.placeholderText,
            fontSize: 16,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: widget.isDarkMode
                ? const Color(0xFF2C2C2E)
                : const Color(0xFFF2F2F7),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          Radius.circular(radius),
        ),
      );

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 6).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) {
    return color != oldDelegate.color || radius != oldDelegate.radius;
  }
}
