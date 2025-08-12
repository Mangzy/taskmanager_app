import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/task_card.dart';
import '../widgets/stats_card.dart';
import '../providers/task_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load tasks from API when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().loadTasks();
    });
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 1) {
      // Navigate to task detail page for adding new task
      Navigator.pushNamed(context, '/task-detail');
    } else if (index == 2) {
      // Navigate to profile page
      Navigator.pushNamed(context, '/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good morning!',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.normal,
              ),
            ),
            const Text(
              'TaskFlow',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, child) {
          if (taskProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (taskProvider.status == TaskStatus2.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading tasks',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    taskProvider.errorMessage ?? 'Unknown error',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => taskProvider.loadTasks(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: constraints.maxWidth > 600 ? 40 : 16,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats Cards
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWideScreen = constraints.maxWidth > 800;
                        if (isWideScreen) {
                          return Row(
                            children: [
                              Expanded(
                                child: StatsCard(
                                  title: 'Total Tasks',
                                  value: taskProvider.totalTasks.toString(),
                                  icon: Icons.assignment,
                                  color: Colors.blue,
                                  onTap: () => taskProvider.setFilter('All'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: StatsCard(
                                  title: 'Completed',
                                  value: taskProvider.completedTasksCount
                                      .toString(),
                                  icon: Icons.check_circle,
                                  color: Colors.green,
                                  onTap: () =>
                                      taskProvider.setFilter('Completed'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: StatsCard(
                                  title: 'In Progress',
                                  value: taskProvider.inProgressTasksCount
                                      .toString(),
                                  icon: Icons.hourglass_empty,
                                  color: Colors.orange,
                                  onTap: () =>
                                      taskProvider.setFilter('In Progress'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: StatsCard(
                                  title: 'Pending',
                                  value: taskProvider.pendingTasksCount
                                      .toString(),
                                  icon: Icons.schedule,
                                  color: Colors.red,
                                  onTap: () =>
                                      taskProvider.setFilter('Pending'),
                                ),
                              ),
                            ],
                          );
                        } else {
                          return Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: StatsCard(
                                      title: 'Total Tasks',
                                      value: taskProvider.totalTasks.toString(),
                                      icon: Icons.assignment,
                                      color: Colors.blue,
                                      onTap: () =>
                                          taskProvider.setFilter('All'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: StatsCard(
                                      title: 'Completed',
                                      value: taskProvider.completedTasksCount
                                          .toString(),
                                      icon: Icons.check_circle,
                                      color: Colors.green,
                                      onTap: () =>
                                          taskProvider.setFilter('Completed'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: StatsCard(
                                      title: 'In Progress',
                                      value: taskProvider.inProgressTasksCount
                                          .toString(),
                                      icon: Icons.hourglass_empty,
                                      color: Colors.orange,
                                      onTap: () =>
                                          taskProvider.setFilter('In Progress'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: StatsCard(
                                      title: 'Pending',
                                      value: taskProvider.pendingTasksCount
                                          .toString(),
                                      icon: Icons.schedule,
                                      color: Colors.red,
                                      onTap: () =>
                                          taskProvider.setFilter('Pending'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 32),

                    // Filter Chips
                    Row(
                      children: [
                        Text(
                          'Tasks',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Text(
                            taskProvider.selectedFilter,
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Task List
                    if (taskProvider.filteredTasks.isEmpty)
                      Center(
                        child: Column(
                          children: [
                            const SizedBox(height: 40),
                            Icon(
                              Icons.task_alt,
                              size: 80,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No tasks found',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try adjusting your filter or add a new task',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: taskProvider.filteredTasks.length,
                        itemBuilder: (context, index) {
                          final task = taskProvider.filteredTasks[index];
                          return TaskCard(
                            key: ValueKey(
                              task.id,
                            ), // Add key for better rebuild
                            task: task,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/task-detail',
                                arguments: task,
                              );
                            },
                            onStatusChanged: () async {
                              final currentTask = taskProvider.filteredTasks
                                  .firstWhere((t) => t.id == task.id);
                              final success = await taskProvider
                                  .toggleTaskCompletion(currentTask);
                              if (!success) {
                                if (mounted) {
                                  // ignore: use_build_context_synchronously
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Failed to update task status',
                                      ),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                              }
                            },
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onBottomNavTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue.shade600,
        unselectedItemColor: Colors.grey.shade600,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Add Task',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
