import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DeathCountdown extends StatefulWidget {
  const DeathCountdown({super.key});

  @override
  State<DeathCountdown> createState() => _DeathCountdownState();
}

class _DeathCountdownState extends State<DeathCountdown> with SingleTickerProviderStateMixin {
  int? daysLeft;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  final Random _random = Random();
  bool _isCalculating = false;
  final List<String> _epitaphs = [
    'Time is but a shadow...',
    'The hourglass turns...',
    'Mortality whispers...',
    'The reaper awaits...',
    'Sands of time are falling...',
    'The clock is ticking...',
    'Eternity beckons...',
    'Your fate is sealed...',
  ];
  String _currentEpitaph = '';

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeInOut,
      ),
    );
    _currentEpitaph = _epitaphs[_random.nextInt(_epitaphs.length)];
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  Future<void> _calculate() async {
    if (_isCalculating) return;
    
    setState(() {
      _isCalculating = true;
      _currentEpitaph = _epitaphs[_random.nextInt(_epitaphs.length)];
    });

    // Fade out
    await _fadeController.reverse();
    
    // Calculate new days
    setState(() {
      daysLeft = 1 + _random.nextInt(40000); // 1 to 40,000 days (~110 years)
    });

    // Fade in
    await _fadeController.forward();
    
    setState(() {
      _isCalculating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Title
          Text(
            'Mortality Clock',
            style: GoogleFonts.unifrakturMaguntia(
              fontSize: 36,
              color: Colors.white,
              letterSpacing: 1.5,
              shadows: [
                const Shadow(
                  color: Colors.black,
                  blurRadius: 10,
                  offset: Offset(2, 2),
                ),
                Shadow(
                  color: Colors.red.shade900,
                  blurRadius: 15,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Countdown Display
          FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                Text(
                  _currentEpitaph,
                  style: GoogleFonts.cinzel(
                    fontSize: 16,
                    color: Colors.grey[400],
                    fontStyle: FontStyle.italic,
                    letterSpacing: 1.1,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 20),
                
                if (daysLeft != null) ...[
                  Text(
                    _formatNumber(daysLeft!),
                    style: GoogleFonts.oldStandardTt(
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.7),
                          blurRadius: 10,
                          offset: const Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'days remain',
                    style: GoogleFonts.cinzel(
                      fontSize: 18,
                      color: Colors.grey[400],
                      letterSpacing: 1.5,
                    ),
                  ),
                ] else
                  Text(
                    'Your fate is unknown',
                    style: GoogleFonts.cinzel(
                      fontSize: 20,
                      color: Colors.grey[400],
                      letterSpacing: 1.2,
                    ),
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Calculate Button
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isCalculating
                ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
                  )
                : ElevatedButton.icon(
                    onPressed: _calculate,
                    icon: const Icon(Icons.hourglass_bottom, size: 20),
                    label: const Text('RECALCULATE DESTINY'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[900],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2),
                        side: BorderSide(
                          color: Colors.grey[800]!,
                          width: 1.5,
                        ),
                      ),
                      elevation: 0,
                      textStyle: GoogleFonts.rajdhani(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
          ),
          
          const SizedBox(height: 20),
          
          // Disclaimer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              'For entertainment purposes only. Not based on any actual knowledge of your lifespan.',
              style: GoogleFonts.ebGaramond(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
