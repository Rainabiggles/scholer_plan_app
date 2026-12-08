import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/storage_service.dart';
import 'welcome_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _currentTabIndex = 0;
  String _userName = 'Student';

  // 1. STATE VARIABLES FOR TASKS (CRUD)
  List<String> notes = [];
  List<String> dates = [];
  String selectedDate = 'No date chosen';

  // 2. TEXT CONTROLLERS
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _editController = TextEditingController();

  // Color constants
  static const primaryCoral = Color(0xFFFF6B61);
  static const accentBlue = Color(0xFF53A2FF);
  static const accentTeal = Color(0xFF2EC4B6);
  static const darkText = Color(0xFF2D3142);

  // =========================================================
  // STORAGE & LIFECYCLE
  // =========================================================
  Future<void> saveToStorage() async {
    await StorageService.saveTaskData(
      notes: notes,
      dates: dates,
      draftNote: _noteController.text,
      draftDate: selectedDate,
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadFromStorage();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _noteController.dispose();
    _editController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      saveToStorage();
    }
  }

  Future<void> loadFromStorage() async {
    final data = await StorageService.loadTaskData();
    final name = await StorageService.getUserName();
    setState(() {
      _userName = name;
      notes = data['notes'] as List<String>;
      dates = data['dates'] as List<String>;
      _noteController.text = data['draftNote'] as String;
      selectedDate = data['draftDate'] as String;
    });
  }

  // =========================================================
  // DATE PICKER
  // =========================================================
  Future<void> pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      setState(() {
        selectedDate = DateFormat('MMM dd, yyyy').format(pickedDate);
      });
      saveToStorage();
    }
  }

  // =========================================================
  // CRUD FUNCTIONS (CREATE, DELETE, UPDATE)
  // =========================================================
  void addTask() {
    if (_noteController.text.trim().isEmpty) return;
    setState(() {
      notes.add(_noteController.text.trim());
      dates.add(selectedDate);
      _noteController.clear();
      selectedDate = 'No date chosen';
    });
    saveToStorage();
  }

  void deleteTask(int index) {
    setState(() {
      notes.removeAt(index);
      dates.removeAt(index);
    });
    saveToStorage();
  }

  void editTask(int index) {
    _editController.text = notes[index];
    String tempEditedDate = dates[index];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Edit Task', style: TextStyle(fontWeight: FontWeight.bold, color: darkText)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _editController,
                    decoration: InputDecoration(
                      labelText: 'Task Name',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Due: $tempEditedDate',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (pickedDate != null) {
                            setDialogState(() {
                              tempEditedDate = DateFormat('MMM dd, yyyy').format(pickedDate);
                            });
                          }
                        },
                        child: const Text('Pick Date', style: TextStyle(color: primaryCoral)),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_editController.text.trim().isNotEmpty) {
                      setState(() {
                        notes[index] = _editController.text.trim();
                        dates[index] = tempEditedDate;
                      });
                      saveToStorage();
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryCoral,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // =========================================================
  // USER INTERFACE (MAIN TABS)
  // =========================================================
  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildTasksDashboardTab(),
      _buildProgressTab(),
      _buildProfileTab(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(child: pages[_currentTabIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTabIndex,
        selectedItemColor: primaryCoral,
        unselectedItemColor: Colors.grey.shade400,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentTabIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Progress'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  // TAB 1: HOME TASKS DASHBOARD (Forms, State, ListView, CRUD)
  Widget _buildTasksDashboardTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Greeting Header
          Row(
            children: [
              CircleAvatar(
                backgroundColor: primaryCoral.withOpacity(0.15),
                child: const Icon(Icons.face_rounded, color: primaryCoral),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello $_userName,',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: darkText),
                    ),
                    Text(
                      'what are you learning today?',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Daily Progress Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 54,
                      height: 54,
                      child: CircularProgressIndicator(
                        value: notes.isEmpty ? 0 : 0.5,
                        strokeWidth: 6,
                        backgroundColor: Colors.grey.shade200,
                        color: primaryCoral,
                      ),
                    ),
                    Text(
                      notes.isEmpty ? '0%' : '50%',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: darkText),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daily Progress',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: darkText),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${notes.length} Active Tasks Planner',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // FORM CARD: Add New Task
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _noteController,
                  onChanged: (val) => saveToStorage(),
                  onSubmitted: (val) => addTask(),
                  decoration: InputDecoration(
                    labelText: 'What do you need to do?',
                    hintText: 'e.g., Complete Math Exercises',
                    prefixIcon: const Icon(Icons.task_alt_rounded, color: primaryCoral),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded, size: 18, color: primaryCoral),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Due: $selectedDate',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: darkText),
                      ),
                    ),
                    TextButton(
                      onPressed: pickDate,
                      child: const Text('Pick Date', style: TextStyle(color: primaryCoral, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: addTask,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Task', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryCoral,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // DYNAMIC LISTVIEW (READ, UPDATE, DELETE)
          Expanded(
            child: notes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.assignment_outlined, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 10),
                        Text(
                          'No tasks yet. Add your first task above!',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          leading: CircleAvatar(
                            backgroundColor: accentBlue.withOpacity(0.15),
                            foregroundColor: accentBlue,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(
                            notes[index],
                            style: const TextStyle(fontWeight: FontWeight.bold, color: darkText),
                          ),
                          subtitle: Text(
                            'Due: ${dates[index]}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_rounded, color: accentBlue),
                                onPressed: () => editTask(index),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_rounded, color: primaryCoral),
                                onPressed: () => deleteTask(index),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // TAB 2: PROGRESS TAB
  Widget _buildProgressTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Streak Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: primaryCoral,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 28),
                    SizedBox(width: 8),
                    Text(
                      '6 day streak!',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  'Keep it going, learn today',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'By subject',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: darkText),
          ),

          const SizedBox(height: 12),

          _buildSubjectProgress('Math', 0.85, accentBlue),
          _buildSubjectProgress('Art', 0.50, accentTeal),
          _buildSubjectProgress('Logic', 0.70, const Color(0xFF907AD6)),
          _buildSubjectProgress('Music', 0.55, const Color(0xFFFFB703)),

          const SizedBox(height: 24),

          const Text(
            'Badges earned',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: darkText),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBadge(Icons.workspace_premium_rounded, Colors.amber),
              _buildBadge(Icons.local_fire_department_rounded, primaryCoral),
              _buildBadge(Icons.star_rounded, accentBlue),
              _buildBadge(Icons.lock_rounded, Colors.grey.shade300),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectProgress(String subject, double progress, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              subject,
              style: const TextStyle(fontWeight: FontWeight.bold, color: darkText),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: Colors.grey.shade200,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${(progress * 100).toInt()}%',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(IconData icon, Color color) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Icon(icon, color: color, size: 28),
    );
  }

  // TAB 3: PROFILE TAB
  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
      child: Column(
        children: [
          // Mascot Profile Header
          CircleAvatar(
            radius: 44,
            backgroundColor: primaryCoral.withOpacity(0.15),
            child: const Icon(Icons.face_rounded, size: 50, color: primaryCoral),
          ),
          const SizedBox(height: 12),
          Text(
            _userName,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: darkText),
          ),
          Text(
            '6 day streak!',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),

          const SizedBox(height: 24),

          // Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatCard('${notes.length}', 'Tasks'),
              _buildStatCard('3', 'Badges'),
              _buildStatCard('6', 'Day streak'),
            ],
          ),

          const SizedBox(height: 24),

          // Logout Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await StorageService.setLoggedIn(false);
                if (mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                    (route) => false,
                  );
                }
              },
              icon: const Icon(Icons.logout_rounded, color: primaryCoral),
              label: const Text('Log out', style: TextStyle(color: primaryCoral, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: primaryCoral, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: darkText),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
