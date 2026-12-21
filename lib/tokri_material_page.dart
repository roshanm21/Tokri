import 'dart:ui';

import 'package:flutter/cupertino.dart';

class TokriHomepage extends StatefulWidget {
  const TokriHomepage({super.key});

  @override
  State<TokriHomepage> createState() => _TokriHomepageState();
}

class _TokriHomepageState extends State<TokriHomepage> {
  final TextEditingController _taskController = TextEditingController();
  final CupertinoTabController _tabController =
      CupertinoTabController(initialIndex: 1);
  final List<_Task> _tasks = <_Task>[];

  void _addTask() {
    final name = _taskController.text.trim();
    if (name.isEmpty) {
      return;
    }

    setState(() {
      _tasks.add(_Task(name));
      _taskController.clear();
    });
  }

  @override
  void dispose() {
    _taskController.dispose();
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
            label: 'Tokri',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.house, key: Key('home-tab-icon')),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              CupertinoIcons.creditcard,
              key: Key('expenses-tab-icon'),
            ),
            label: 'Expenses',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              CupertinoIcons.person_crop_circle,
              key: Key('account-tab-icon'),
            ),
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
              builder: (_) => _buildAccountPage(),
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

  Widget _buildAccountPage() {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Account & Settings'),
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
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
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
  }

  Widget _buildTasksPage() {
    final completedTasks = _tasks.where((task) => task.isCompleted).length;
    final taskItemCount = _tasks.length + (_tasks.isEmpty ? 2 : 1);

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Tokri'),
      ),
      child: SafeArea(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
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
                  '$completedTasks of ${_tasks.length} completed',
                  style: CupertinoTheme.of(context)
                      .textTheme
                      .navTitleTextStyle
                      .copyWith(fontSize: 17),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    itemCount: taskItemCount,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      if (_tasks.isEmpty && index == 0) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text(
                              'No tasks yet',
                              style: TextStyle(
                                color: CupertinoColors.secondaryLabel,
                              ),
                            ),
                          ),
                        );
                      }

                      if (index == taskItemCount - 1) {
                        return _buildAddTaskCard();
                      }

                      final task = _tasks[_tasks.isEmpty ? index - 1 : index];
                      return Dismissible(
                        key: ObjectKey(task),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) {
                          setState(() {
                            _tasks.remove(task);
                          });
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: CupertinoColors.systemRed,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            CupertinoIcons.delete,
                            color: CupertinoColors.white,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(
                              sigmaX: 14,
                              sigmaY: 14,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: CupertinoColors.white.withOpacity(0.38),
                                border: Border.all(
                                  color:
                                      CupertinoColors.white.withOpacity(0.78),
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
                                      child: Text(
                                        task.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: CupertinoColors.label,
                                          fontSize: 16,
                                          decoration: task.isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ),
                                  CupertinoButton(
                                    key: ValueKey('complete-${task.name}'),
                                    padding: const EdgeInsets.all(14),
                                    onPressed: () {
                                      setState(() {
                                        task.isCompleted = !task.isCompleted;
                                      });
                                    },
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: task.isCompleted
                                            ? CupertinoColors.activeGreen
                                            : CupertinoColors.white
                                                .withOpacity(0.55),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: task.isCompleted
                                              ? CupertinoColors.activeGreen
                                              : CupertinoColors.systemGrey,
                                          width: 2,
                                        ),
                                      ),
                                      child: task.isCompleted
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
                      );
                    },
                  ),
                ),
              ],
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
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(
              child: CupertinoTextField(
                key: const Key('task-name-input'),
                controller: _taskController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addTask(),
                placeholder: 'Write a task',
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                decoration: const BoxDecoration(
                  color: Color(0x00000000),
                ),
              ),
            ),
            CupertinoButton(
              key: const Key('add-task-button'),
              onPressed: _addTask,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Task {
  _Task(this.name);

  final String name;
  bool isCompleted = false;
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
