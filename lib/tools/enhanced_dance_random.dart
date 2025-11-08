import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

class EnhancedDanceRandom extends StatefulWidget {
  const EnhancedDanceRandom({super.key});

  @override
  State<EnhancedDanceRandom> createState() => _EnhancedDanceRandomState();
}

class _DancingShape {
  final Color color;
  final ShapeType type;
  vector.Vector2 position;
  vector.Vector2 velocity;
  double size;
  double rotation;
  double rotationSpeed;
  double beatScale = 1.0;
  
  _DancingShape({
    required this.color,
    required this.type,
    required this.position,
    required this.velocity,
    required this.size,
    this.rotation = 0,
    this.rotationSpeed = 0,
  });
}

enum ShapeType { circle, square, triangle, star, polygon }

class _EnhancedDanceRandomState extends State<EnhancedDanceRandom> 
    with SingleTickerProviderStateMixin {
  static const int _numShapes = 8;
  static const List<Color> _colors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.purple,
    Colors.orange,
    Colors.pink,
    Colors.teal,
  ];
  
  final Random _random = Random();
  final List<_DancingShape> _shapes = [];
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  bool _isInitialized = false;
  double _tempo = 1.0;
  late AnimationController _beatController;
  
  // Beat patterns (1 = beat, 0 = rest)
  final List<List<int>> _beatPatterns = [
    [1,0,1,0,1,0,1,0], // Basic
    [1,0,0,0,1,0,1,0], // Rock
    [1,0,0,1,0,0,1,1], // Disco
    [1,0,1,0,0,1,0,0], // Swing
    [1,1,0,1,1,0,1,0], // Funky
  ];
  
  // Sound assets (using built-in sounds from audioplayers)
  final List<AssetSource> _sounds = [
    AssetSource('sounds/note1.wav'),
    AssetSource('sounds/note2.wav'),
    AssetSource('sounds/note3.wav'),
    AssetSource('sounds/note4.wav'),
    AssetSource('sounds/note5.wav'),
    AssetSource('sounds/note6.wav'),
    AssetSource('sounds/note7.wav'),
    AssetSource('sounds/note8.wav'),
  ];
  
  int _currentBeat = 0;
  Timer? _beatTimer;
  
  @override
  void initState() {
    super.initState();
    _initAudio();
    _beatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _beatController.reverse();
        }
      });
  }
  
  Future<void> _initAudio() async {
    _audioPlayer = AudioPlayer();
    _isInitialized = true;
    if (mounted) setState(() {});
  }
  
  void _startDance() {
    if (!_isInitialized || _isPlaying) return;
    
    setState(() {
      _isPlaying = true;
      _tempo = 0.5 + _random.nextDouble() * 1.5; // 0.5x to 2.0x speed
      _currentBeat = 0;
      
      // Clear existing shapes
      _shapes.clear();
      
      // Create new dancing shapes
      for (int i = 0; i < _numShapes; i++) {
        _shapes.add(_createRandomShape());
      }
      
      // Start the beat
      _startBeat();
    });
  }
  
  void _startBeat() {
    final beatDuration = (60000 / (120 * _tempo)).round(); // 120 BPM base
    _beatTimer?.cancel();
    _beatTimer = Timer.periodic(Duration(milliseconds: beatDuration), (timer) {
      if (!_isPlaying) {
        timer.cancel();
        return;
      }
      
      _currentBeat = (_currentBeat + 1) % 8;
      
      // Update beat pattern randomly
      if (_currentBeat == 0 && _random.nextDouble() < 0.3) {
        _randomizeBeatPattern();
      }
      
      // Animate beat
      _beatController.forward(from: 0);
      
      // Play sound on beat
      if (_isPlaying && _isInitialized) {
        final pattern = _beatPatterns[_random.nextInt(_beatPatterns.length)];
        if (pattern[_currentBeat] == 1) {
          final soundIndex = _random.nextInt(_sounds.length);
          _audioPlayer.play(_sounds[soundIndex]);
        }
      }
      
      // Update shapes
      _updateShapes();
    });
  }
  
  void _randomizeBeatPattern() {
    // Randomly change some beats in the current patterns
    for (var pattern in _beatPatterns) {
      if (_random.nextDouble() > 0.7) {
        final index = _random.nextInt(pattern.length);
        pattern[index] = pattern[index] == 1 ? 0 : 1;
      }
    }
  }
  
  void _updateShapes() {
    if (!mounted) return;
    
    setState(() {
      for (var shape in _shapes) {
        // Update position
        shape.position += shape.velocity * 10 * _tempo;
        
        // Bounce off walls
        if (shape.position.x < 0 || shape.position.x > 1) {
          shape.velocity.x = -shape.velocity.x;
          shape.position.x = shape.position.x.clamp(0.0, 1.0);
        }
        if (shape.position.y < 0 || shape.position.y > 1) {
          shape.velocity.y = -shape.velocity.y;
          shape.position.y = shape.position.y.clamp(0.0, 1.0);
        }
        
        // Update rotation
        shape.rotation += shape.rotationSpeed * _tempo;
        
        // Randomly change direction
        if (_random.nextDouble() < 0.02) {
          shape.velocity = vector.Vector2(
            (_random.nextDouble() - 0.5) * 0.02,
            (_random.nextDouble() - 0.5) * 0.02,
          )..normalize();
        }
        
        // Randomly change size
        if (_random.nextDouble() < 0.01) {
          shape.size = 20 + _random.nextDouble() * 80;
        }
      }
    });
  }
  
  _DancingShape _createRandomShape() {
    final types = ShapeType.values;
    return _DancingShape(
      color: _colors[_random.nextInt(_colors.length)].withOpacity(0.8),
      type: types[_random.nextInt(types.length)],
      position: vector.Vector2(
        _random.nextDouble(),
        _random.nextDouble(),
      ),
      velocity: vector.Vector2(
        (_random.nextDouble() - 0.5) * 0.02,
        (_random.nextDouble() - 0.5) * 0.02,
      )..normalize(),
      size: 30 + _random.nextDouble() * 70,
      rotation: _random.nextDouble() * 2 * pi,
      rotationSpeed: (_random.nextDouble() - 0.5) * 0.1,
    );
  }
  
  void _onTap() {
    if (!_isPlaying) {
      _startDance();
    } else {
      // Change tempo and shapes on tap
      setState(() {
        _tempo = 0.5 + _random.nextDouble() * 1.5;
        _shapes.clear();
        for (int i = 0; i < _numShapes; i++) {
          _shapes.add(_createRandomShape());
        }
      });
      _startBeat();
    }
  }
  
  @override
  void dispose() {
    _beatTimer?.cancel();
    _beatController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final shortestSide = min(size.width, size.height);
    
    return Scaffold(
      body: GestureDetector(
        onTap: _onTap,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.black87,
                Colors.grey[900]!,
              ],
            ),
          ),
          child: Stack(
            children: [
              // Background grid
              CustomPaint(
                size: size,
                painter: _GridPainter(),
              ),
              
              // Dancing shapes
              AnimatedBuilder(
                animation: _beatController,
                builder: (context, child) {
                  return Stack(
                    children: _shapes.map((shape) {
                      final beatScale = 1.0 + (_beatController.value * 0.2);
                      return Positioned(
                        left: (shape.position.x * size.width) - (shape.size * beatScale / 2),
                        top: (shape.position.y * size.height) - (shape.size * beatScale / 2),
                        child: Transform.rotate(
                          angle: shape.rotation,
                          child: Transform.scale(
                            scale: beatScale,
                            child: _buildShape(shape),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              
              // Tap to dance button
              if (!_isPlaying)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Text(
                      'TAP TO DANCE!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              
              // Tempo indicator
              if (_isPlaying)
                Positioned(
                  top: 40,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Tempo: ${_tempo.toStringAsFixed(1)}x',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              
              // Tap hint
              if (_isPlaying)
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      'Tap to change the beat!',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildShape(_DancingShape shape) {
    switch (shape.type) {
      case ShapeType.circle:
        return Container(
          width: shape.size,
          height: shape.size,
          decoration: BoxDecoration(
            color: shape.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: shape.color.withOpacity(0.5),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
        );
      case ShapeType.square:
        return Container(
          width: shape.size,
          height: shape.size,
          decoration: BoxDecoration(
            color: shape.color,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: shape.color.withOpacity(0.5),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
        );
      case ShapeType.triangle:
        return CustomPaint(
          size: Size(shape.size, shape.size),
          painter: _TrianglePainter(shape.color),
        );
      case ShapeType.star:
        return CustomPaint(
          size: Size(shape.size, shape.size),
          painter: _StarPainter(shape.color),
        );
      case ShapeType.polygon:
        return CustomPaint(
          size: Size(shape.size, shape.size),
          painter: _PolygonPainter(shape.color, sides: 5),
        );
    }
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 1.0;
    
    // Draw vertical lines
    for (double x = 0; x < size.width; x += 30) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    
    // Draw horizontal lines
    for (double y = 0; y < size.height; y += 30) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }
  
  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  
  _TrianglePainter(this.color);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    
    canvas.drawPath(path, paint);
  }
  
  @override
  bool shouldRepaint(_TrianglePainter oldDelegate) => false;
}

class _StarPainter extends CustomPainter {
  final Color color;
  
  _StarPainter(this.color);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    final path = Path();
    final points = 5;
    final outer = size.width / 2;
    final inner = outer * 0.4;
    
    for (int i = 0; i < points * 2; i++) {
      final radius = i % 2 == 0 ? outer : inner;
      final angle = (i * pi / points) - (pi / 2);
      final x = size.width / 2 + cos(angle) * radius;
      final y = size.height / 2 + sin(angle) * radius;
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    
    path.close();
    canvas.drawPath(path, paint);
  }
  
  @override
  bool shouldRepaint(_StarPainter oldDelegate) => false;
}

class _PolygonPainter extends CustomPainter {
  final Color color;
  final int sides;
  
  _PolygonPainter(this.color, {this.sides = 5});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    final path = Path();
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    
    for (int i = 0; i <= sides; i++) {
      final angle = 2 * pi * i / sides - pi / 2;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    
    path.close();
    canvas.drawPath(path, paint);
  }
  
  @override
  bool shouldRepaint(_PolygonPainter oldDelegate) => false;
}
