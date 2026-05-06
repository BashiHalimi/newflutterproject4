import 'package:flutter/material.dart';
import 'dart:html' as html;

void main() {
  runApp(const StudentCourseApp());
}

class StudentCourseApp extends StatelessWidget {
  const StudentCourseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Course App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),
      home: const StudentCourseHomePage(),
    );
  }
}

class StudentCourseHomePage extends StatefulWidget {
  const StudentCourseHomePage({super.key});

  @override
  State<StudentCourseHomePage> createState() => _StudentCourseHomePageState();
}

class _StudentCourseHomePageState extends State<StudentCourseHomePage>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String _greetingMessage = '';
  String? _profileImageUrl;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Premium color palette
  static const Color primaryGreen = Color(0xFF2D6A4F);
  static const Color secondaryBlue = Color(0xFF1B4965);
  static const Color accentLightGreen = Color(0xFF74C69D);
  static const Color accentLightBlue = Color(0xFF62B6CB);
  static const Color accentOrange = Color(0xFFFFB703);
  static const Color surfaceLight = Color(0xFFF8F9FA);
  static const Color backgroundLight = Color(0xFFF0F4F8);

  final List<String> _courses = [
    'Flutter Development',
    'UI/UX Design',
    'Backend with Node.js',
    'Database Management',
    'Mobile App Testing',
    'Cloud Computing',
    'Cybersecurity Basics',
    'Data Science',
  ];

  final List<Map<String, dynamic>> _gridCategories = [
    {'icon': Icons.code, 'label': 'Programming', 'color': primaryGreen},
    {'icon': Icons.design_services, 'label': 'Design', 'color': secondaryBlue},
    {'icon': Icons.storage, 'label': 'Database', 'color': const Color(0xFF00695C)},
    {'icon': Icons.cloud_queue, 'label': 'Cloud', 'color': accentOrange},
    {'icon': Icons.security, 'label': 'Security', 'color': const Color(0xFFC62828)},
    {'icon': Icons.analytics, 'label': 'Analytics', 'color': const Color(0xFF4527A0)},
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // Web-compatible image picker
  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Change Profile Photo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildImagePickerOption(
                      icon: Icons.photo_library,
                      label: 'Gallery',
                      color: secondaryBlue,
                      onTap: () async {
                        Navigator.pop(context);
                        await _pickImageFromGallery();
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildImagePickerOption(
                      icon: Icons.camera_alt,
                      label: 'Camera',
                      color: primaryGreen,
                      onTap: () async {
                        Navigator.pop(context);
                        await _pickImageFromCamera();
                      },
                    ),
                  ),
                ],
              ),
              if (_profileImageUrl != null) ...[
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => _profileImageUrl = null);
                    _showSnackBar('Profile photo removed', icon: Icons.delete);
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Pick image from gallery (Web)
  Future<void> _pickImageFromGallery() async {
    final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
    uploadInput.accept = 'image/*';
    uploadInput.click();

    uploadInput.onChange.listen((e) {
      final files = uploadInput.files;
      if (files != null && files.isNotEmpty) {
        final file = files[0];
        final reader = html.FileReader();

        reader.onLoadEnd.listen((e) {
          setState(() {
            _profileImageUrl = reader.result as String;
          });
          _showSnackBar('Image uploaded successfully!', icon: Icons.check_circle);
        });

        reader.readAsDataUrl(file);
      }
    });
  }

  // Pick image from camera (Web - uses device camera if available)
  Future<void> _pickImageFromCamera() async {
    final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
    uploadInput.accept = 'image/*';
    uploadInput.setAttribute('capture', 'camera');
    uploadInput.click();

    uploadInput.onChange.listen((e) {
      final files = uploadInput.files;
      if (files != null && files.isNotEmpty) {
        final file = files[0];
        final reader = html.FileReader();

        reader.onLoadEnd.listen((e) {
          setState(() {
            _profileImageUrl = reader.result as String;
          });
          _showSnackBar('Photo captured successfully!', icon: Icons.camera_alt);
        });

        reader.readAsDataUrl(file);
      }
    });
  }

  Widget _buildImagePickerOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _showSnackBar(String message, {IconData icon = Icons.info}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: const TextStyle(fontSize: 14))),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: primaryGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildHomeTab() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Hero Welcome Card
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryGreen, secondaryBlue],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: primaryGreen.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        height: 120,
                        width: double.infinity,
                        color: Colors.white.withOpacity(0.15),
                        child: const Center(
                          child: Icon(Icons.school_rounded, size: 60, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(fontSize: 16, color: Colors.white70),
                        children: const [
                          TextSpan(
                            text: '🎓 Welcome to\n',
                            style: TextStyle(fontSize: 14),
                          ),
                          TextSpan(
                            text: 'Student Course App',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 26,
                              color: Colors.white,
                            ),
                          ),
                          TextSpan(
                            text: '\n✨ Your learning journey starts here! ✨',
                            style: TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.trending_up, size: 16, color: Colors.white),
                          SizedBox(width: 8),
                          Text('Track your progress', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Stats Row
            Row(
              children: [
                Expanded(child: _buildStatCard('8', 'Courses', Icons.book, primaryGreen)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('12', 'Hours', Icons.timer, secondaryBlue)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('85%', 'Progress', Icons.analytics, accentOrange)),
              ],
            ),
            const SizedBox(height: 24),
            // Quick Tips Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb, color: accentOrange, size: 24),
                        SizedBox(width: 12),
                        Text(
                          'Quick Tips',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: primaryGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTipItem(Icons.book, 'Browse 8+ premium courses', primaryGreen),
                    const SizedBox(height: 12),
                    _buildTipItem(Icons.person, 'Customize your profile with a photo', secondaryBlue),
                    const SizedBox(height: 12),
                    _buildTipItem(Icons.add_circle, 'Click + to add new course ideas', accentOrange),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.1), Colors.white],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildTipItem(IconData icon, String text, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
      ],
    );
  }

  Widget _buildCoursesTab() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 8),
              ],
            ),
            child: const TabBar(
              tabs: [
                Tab(icon: Icon(Icons.list), text: 'All Courses'),
                Tab(icon: Icon(Icons.grid_on), text: 'Categories'),
              ],
              labelColor: primaryGreen,
              unselectedLabelColor: Colors.grey,
              indicator: BoxDecoration(
                border: Border(bottom: BorderSide(color: primaryGreen, width: 2)),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildCourseList(),
                _buildCategoryGrid(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _courses.length,
      itemBuilder: (context, index) {
        return TweenAnimationBuilder(
          duration: Duration(milliseconds: 300 + (index * 50)),
          tween: Tween<double>(begin: 0, end: 1),
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(20 * (1 - value), 0),
              child: Opacity(opacity: value, child: child),
            );
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, Colors.grey.shade50],
                ),
              ),
              child: ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [primaryGreen, accentLightGreen]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
                title: Text(
                  _courses[index],
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                subtitle: const Text('5 modules • 3 hours', style: TextStyle(fontSize: 12)),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.arrow_forward, size: 18, color: primaryGreen),
                ),
                onTap: () => _showSnackBar('Opening: ${_courses[index]}', icon: Icons.book),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.0,
      ),
      itemCount: _gridCategories.length,
      itemBuilder: (context, index) {
        final category = _gridCategories[index];
        return TweenAnimationBuilder(
          duration: Duration(milliseconds: 300 + (index * 80)),
          tween: Tween<double>(begin: 0, end: 1),
          builder: (context, value, child) {
            return Transform.scale(scale: value, child: child);
          },
          child: Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: InkWell(
              onTap: () => _showSnackBar('Category: ${category['label']}', icon: category['icon']),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      (category['color'] as Color).withOpacity(0.12),
                      Colors.white,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: (category['color'] as Color).withOpacity(0.2)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            (category['color'] as Color).withOpacity(0.3),
                            (category['color'] as Color).withOpacity(0.1),
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(category['icon'], size: 44, color: category['color']),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      category['label'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: category['color'],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('${12 + index * 3} courses', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileTab() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Header with Image Picker
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryGreen.withOpacity(0.1), secondaryBlue.withOpacity(0.05)],
                  ),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: primaryGreen.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: primaryGreen.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 65,
                            backgroundColor: Colors.grey.shade200,
                            backgroundImage: _profileImageUrl != null ? NetworkImage(_profileImageUrl!) : null,
                            child: _profileImageUrl == null
                                ? Icon(Icons.person, size: 65, color: primaryGreen.withOpacity(0.6))
                                : null,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [primaryGreen, accentLightGreen]),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Tap to change photo',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Profile Form Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Personal Information',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryGreen),
                  ),
                  const SizedBox(height: 8),
                  const Text('Update your profile details', style: TextStyle(fontSize: 14, color: Colors.grey)),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _nameController,
                    decoration: _buildInputDecoration('Full Name', Icons.person_outline),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _emailController,
                    decoration: _buildInputDecoration('Email Address', Icons.email_outlined),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: _buildGradientButton(
                          text: 'Show Greeting',
                          icon: Icons.celebration,
                          onPressed: () {
                            final name = _nameController.text.trim();
                            if (name.isEmpty) {
                              setState(() => _greetingMessage = '');
                              _showSnackBar('Please enter your name!', icon: Icons.warning);
                            } else {
                              setState(() => _greetingMessage = 'Hello, $name! Welcome back! 👋');
                              _showSnackBar('Welcome $name!', icon: Icons.celebration);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _nameController.clear();
                            _emailController.clear();
                            setState(() => _greetingMessage = '');
                            _showSnackBar('Form cleared', icon: Icons.clear);
                          },
                          icon: const Icon(Icons.clear, size: 18),
                          label: const Text('Clear'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            side: BorderSide(color: primaryGreen.withOpacity(0.5)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_greetingMessage.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [accentLightGreen.withOpacity(0.2), primaryGreen.withOpacity(0.1)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: primaryGreen.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.celebration, color: primaryGreen),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _greetingMessage,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryGreen),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primaryGreen, width: 2),
      ),
      filled: true,
      fillColor: surfaceLight,
    );
  }

  Widget _buildGradientButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [primaryGreen, secondaryBlue]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 18),
        label: Text(text, style: const TextStyle(fontSize: 14)),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        title: const Text(
          'Student Course App',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: primaryGreen,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: primaryGreen),
            onPressed: () => _showSnackBar('Search courses', icon: Icons.search),
          ),
          IconButton(
            icon: Icon(Icons.notifications, color: primaryGreen),
            onPressed: () => _showSnackBar('No new notifications', icon: Icons.notifications),
          ),
        ],
      ),
      drawer: _buildPremiumDrawer(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, -4)),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: primaryGreen,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          elevation: 8,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Courses'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [primaryGreen, secondaryBlue]),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: primaryGreen.withOpacity(0.4), blurRadius: 12, spreadRadius: 2),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => _showSnackBar('Add new course clicked! 📚', icon: Icons.add),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          child: const Icon(Icons.add),
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeTab(),
          _buildCoursesTab(),
          _buildProfileTab(),
        ],
      ),
    );
  }

  Widget _buildPremiumDrawer() {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, surfaceLight],
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 200,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryGreen, secondaryBlue],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: DrawerHeader(
                margin: EdgeInsets.zero,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.school_rounded, size: 50, color: primaryGreen),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Student Portal',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text('Kabul University', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
            _buildDrawerItem(icon: Icons.dashboard, title: 'Dashboard', onTap: () => _showSnackBar('Opening Dashboard...')),
            _buildDrawerItem(icon: Icons.settings, title: 'Settings', onTap: () => _showSnackBar('Opening Settings...')),
            _buildDrawerItem(icon: Icons.help, title: 'Help', onTap: () => _showSnackBar('Help Center - Contact support')),
            _buildDrawerItem(icon: Icons.rate_review, title: 'Rate Us', onTap: () => _showSnackBar('Thanks for your feedback!')),
            const Spacer(),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Version 2.0.0', style: TextStyle(color: Colors.grey.shade500)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [primaryGreen.withOpacity(0.1), secondaryBlue.withOpacity(0.05)]),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: primaryGreen, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}