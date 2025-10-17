import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _matrixController;
  late AnimationController _glowController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _glowAnimation;
  bool _isPressed = false;
  bool _isDarkMode = true;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..forward();

    _matrixController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();

    _glowController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
            .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _glowAnimation = Tween<double>(begin: 0.9, end: 1.2).animate(
        CurvedAnimation(parent: _glowController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    _matrixController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Widget buildInfoCard(IconData icon, String title, String value) {
    Matrix4 rotation = Matrix4.identity();
    if (_isDarkMode) {
      rotation = rotation
        ..setEntry(3, 2, 0.001)
        ..rotateY(-0.02 * (Random().nextDouble() - 0.5))
        ..rotateX(0.01 * (Random().nextDouble() - 0.5));
    }
      
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Transform(
          alignment: FractionalOffset.center,
          transform: rotation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(_isDarkMode ? 0.08 : 0.3),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _isDarkMode
                    ? Colors.cyanAccent.withOpacity(0.4)
                    : Colors.blueAccent.withOpacity(0.4),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: _isDarkMode
                      ? Colors.cyanAccent.withOpacity(0.25)
                      : Colors.blueAccent.withOpacity(0.25),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(icon, color: _isDarkMode ? Colors.white : Colors.black87, size: 24),
                const SizedBox(width: 18),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        color: _isDarkMode ? Colors.white70 : Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      value,
                      style: GoogleFonts.poppins(
                        color: _isDarkMode ? Colors.white : Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Icon(Icons.arrow_forward_ios, color: _isDarkMode ? Colors.white54 : Colors.grey.shade500, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildAnimatedButton() {
    return GestureDetector( 
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        SystemChannels.platform.invokeMethod('HapticFeedback.vibrate'); 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Fitur Edit Profile belum aktif 😅',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: Colors.deepPurpleAccent.shade200,
            duration: const Duration(seconds: 2),
          ),
        );
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_isPressed ? 0.95 : 1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          gradient: LinearGradient(
            colors: _isDarkMode
                ? [const Color(0xFF6A11CB), const Color(0xFF2575FC)]
                : [Colors.blueAccent.shade100, Colors.cyanAccent.shade100],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: _isDarkMode
                  ? Colors.blueAccent.withOpacity(0.6)
                  : Colors.blueAccent.withOpacity(0.3),
              blurRadius: 18,
              spreadRadius: 2,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
        child: Text(
          'Edit Profile',
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget buildMatrixBackground() {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final matrix = List.generate(
        45,
        (i) => AnimatedBuilder(
              animation: _matrixController,
              builder: (_, __) {
                return Positioned(
                  top: (i * 30 + _matrixController.value * height * 1.2) % height,
                  left: Random().nextDouble() * width,
                  child: Text(
                    Random().nextBool() ? '1' : '0',
                    style: TextStyle(
                      color: _isDarkMode 
                        ? Colors.greenAccent.withOpacity(0.4) 
                        : Colors.cyan.shade900.withOpacity(0.4), 
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                );
              },
            ));
    return Stack(children: matrix);
  }
  
  Widget buildNeonSeparator() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 35),
        height: 2,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          gradient: LinearGradient(
            colors: _isDarkMode
                ? [
                    Colors.transparent,
                    Colors.cyanAccent.withOpacity(0.6),
                    Colors.transparent,
                  ]
                : [
                    Colors.transparent,
                    Colors.blueAccent.withOpacity(0.5),
                    Colors.transparent,
                  ],
          ),
          boxShadow: [
            BoxShadow(
              color: _isDarkMode
                  ? Colors.cyanAccent.withOpacity(0.4)
                  : Colors.blueAccent.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appBarIconColor = _isDarkMode ? Colors.white : Colors.black87;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: AppBar(
                // PERBAIKAN: Background Color disesuaikan
                backgroundColor: _isDarkMode
                    ? Colors.transparent.withOpacity(0.1) // Tetap gelap
                    : Colors.white.withOpacity(0.4), // Lebih buram di mode terang
                elevation: 0,
                actions: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      return RotationTransition(
                        turns: animation,
                        child: child,
                      );
                    },
                    child: IconButton(
                      key: ValueKey<bool>(_isDarkMode), 
                      icon: Icon(
                        _isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                        color: appBarIconColor,
                      ),
                      onPressed: () {
                        SystemChannels.platform.invokeMethod('HapticFeedback.vibrate');
                        setState(() {
                          _isDarkMode = !_isDarkMode;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
              ),
            ),
          ),
        ),
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isDarkMode
                  ? [
                      const Color(0xFF0F0C29),
                      const Color(0xFF302B63),
                      const Color(0xFF24243E)
                    ]
                  : [Colors.blue.shade100, Colors.white, Colors.cyan.shade50],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            children: [
              buildMatrixBackground(),
              FadeTransition(
                opacity: _fadeAnimation,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 80),
                      Container( 
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _isDarkMode
                                ? Colors.cyanAccent.withOpacity(0.7)
                                : Colors.blueAccent.withOpacity(0.7),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _isDarkMode
                                  ? Colors.cyanAccent.withOpacity(0.8)
                                  : Colors.blueAccent.withOpacity(0.4),
                              blurRadius: 30,
                              spreadRadius: 4,
                            )
                          ],
                        ),
                        child: const CircleAvatar(
                          radius: 65,
                          backgroundImage:
                              AssetImage('assets/images/profile.jpg'),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Teknik Informatika',
                        style: GoogleFonts.poppins(
                          color: _isDarkMode ? Colors.white : Colors.black87,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'Fakultas Vokasi',
                        style: GoogleFonts.poppins(
                          color: _isDarkMode ? Colors.white70 : Colors.grey.shade600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 30),
                      
                      buildInfoCard(Icons.person, 'Nama', 'Beprian Tulus Rejeki Sihotang'),
                      buildNeonSeparator(),
                      buildInfoCard(Icons.confirmation_number, 'NIM', '241712065'),
                      buildNeonSeparator(),
                      buildInfoCard(Icons.group, 'Kom', 'B1'),
                      buildNeonSeparator(),
                      buildInfoCard(Icons.email, 'Email', 'tulusbeprian25@gmail.com'),
                      
                      const SizedBox(height: 40),
                      buildAnimatedButton(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}