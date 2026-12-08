import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import 'home_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final List<Map<String, dynamic>> _categories = [
    {'title': 'Math', 'icon': Icons.smart_toy_rounded, 'color': const Color(0xFF53A2FF), 'selected': true},
    {'title': 'Coding/Logic', 'icon': Icons.lightbulb_rounded, 'color': const Color(0xFF2EC4B6), 'selected': true},
    {'title': 'Art', 'icon': Icons.palette_rounded, 'color': const Color(0xFF907AD6), 'selected': false},
    {'title': 'Music', 'icon': Icons.music_note_rounded, 'color': const Color(0xFFFF5A5F), 'selected': false},
    {'title': 'Science', 'icon': Icons.science_rounded, 'color': const Color(0xFFE63946), 'selected': false},
    {'title': 'Reading', 'icon': Icons.menu_book_rounded, 'color': const Color(0xFFFFB703), 'selected': false},
  ];

  Future<void> _startLearning() async {
    await StorageService.setLoggedIn(true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryCoral = Color(0xFFFF6B61);
    const darkText = Color(0xFF2D3142);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: darkText),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            children: [
              // Header
              const Text(
                'Pick what you love',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select subjects to customize your learning planner',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),

              // Categories Grid
              Expanded(
                child: GridView.builder(
                  itemCount: _categories.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                  ),
                  itemBuilder: (context, index) {
                    final item = _categories[index];
                    final bool isSelected = item['selected'] as bool;
                    final Color cardColor = item['color'] as Color;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _categories[index]['selected'] = !isSelected;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: cardColor.withOpacity(0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : [],
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 3)
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              item['icon'] as IconData,
                              size: 42,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item['title'] as String,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Start Learning Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _startLearning,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryCoral,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Start Learning',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
