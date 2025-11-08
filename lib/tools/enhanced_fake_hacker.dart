import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EnhancedFakeHacker extends StatefulWidget {
  const EnhancedFakeHacker({super.key});

  @override
  State<EnhancedFakeHacker> createState() => _EnhancedFakeHackerState();
}

class _EnhancedFakeHackerState extends State<EnhancedFakeHacker> 
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final List<String> _terminalLines = [];
  final Random _random = Random();
  Timer? _typingTimer;
  Timer? _scrollTimer;
  late AnimationController _cursorController;
  
  // Hacker-like commands and outputs
  final List<String> _commands = [
    'decrypt --target=mainframe --algorithm=md5',
    'bypass --firewall --level=maximum',
    'crack --hash=sha256 --wordlist=rockyou.txt',
    'inject --sql --table=users',
    'bruteforce --ssh --port=22',
    'exploit --vulnerability=CVE-2023-1234',
    'deploy --malware=ransomware',
    'scan --network=192.168.1.0/24',
    'phish --target=ceo@company.com',
    'ddos --target=example.com',
  ];
  
  final List<String> _outputs = [
    'Decrypting memes... [██████████] 100%',
    'Accessing fridge files... SUCCESS',
    'Bypassing security... EASY',
    'Hacking the mainframe... ALMOST THERE',
    'Downloading more RAM... 42%',
    'Initializing neural network... DONE',
    'Compiling quantum algorithms...',
    'Injecting JavaScript... JUST KIDDING',
    'Stealing cookies... NOM NOM NOM',
    'Deleting system32... WAIT NO',
    'Activating stealth mode... INVISIBLE',
    'Overclocking CPU... IT BURNS',
    'Reticulating splines...',
    'Asking ChatGPT for help...',
    'Running out of ideas...',
  ];
  
  final List<String> _ips = [
    '192.168.1.', '10.0.0.', '172.16.0.', '203.0.113.', '198.51.100.'
  ];
  
  final List<String> _fileTypes = [
    '.exe', '.dll', '.py', '.js', '.txt', '.log', '.conf', '.bin', '.dat'
  ];
  
  @override
  void initState() {
    super.initState();
    
    // Cursor blink animation
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
    
    // Initial welcome message
    _addTerminalLine('root@hackbox:~# ./start_hack.sh');
    _addTerminalLine('Initializing hacking sequence...');
    _addTerminalLine('Connected to mainframe: ${_randomIp()}');
    
    // Start typing effect
    _startHacking();
    
    // Auto-scroll
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }
  
  String _randomIp() {
    return '${_ips[_random.nextInt(_ips.length)]}${_random.nextInt(255)}';
  }
  
  String _randomFileName() {
    final prefix = ['config', 'data', 'secret', 'backup', 'temp', 'sys', 'log'];
    final names = ['user', 'admin', 'root', 'system', 'daemon', 'www', 'backup'];
    return '${prefix[_random.nextInt(prefix.length)]}_${names[_random.nextInt(names.length)]}${_fileTypes[_random.nextInt(_fileTypes.length)]}';
  }
  
  void _startHacking() {
    _typingTimer = Timer.periodic(Duration(milliseconds: 100 + _random.nextInt(400)), (timer) {
      if (!mounted) return;
      
      // 80% chance to type a command, 20% to show output
      if (_random.nextDouble() > 0.2) {
        _addTerminalLine('root@hackbox:~# ${_commands[_random.nextInt(_commands.length)]}');
      } else {
        _addTerminalLine(_outputs[_random.nextInt(_outputs.length)]);
        
        // Sometimes add a file operation
        if (_random.nextDouble() > 0.7) {
          final fileName = _randomFileName();
          final size = _random.nextInt(1024 * 1024);
          _addTerminalLine('-rw-r--r-- 1 root root ${_formatBytes(size)} ${DateTime.now().toString().substring(0, 10)} $fileName');
        }
      }
      
      // Occasionally add a new connection
      if (_random.nextDouble() > 0.9) {
        _addTerminalLine('New connection from ${_randomIp()}');
      }
    });
  }
  
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  
  void _addTerminalLine(String line) {
    if (!mounted) return;
    
    setState(() {
      _terminalLines.add(line);
      // Keep only the last 200 lines for performance
      if (_terminalLines.length > 200) {
        _terminalLines.removeRange(0, _terminalLines.length - 200);
      }
    });
  }
  
  @override
  void dispose() {
    _typingTimer?.cancel();
    _scrollTimer?.cancel();
    _cursorController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Terminal header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.grey[900],
              child: Row(
                children: [
                  const Icon(Icons.terminal, color: Colors.green, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'root@hackbox: ~',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontFamily: 'RobotoMono',
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      _buildWindowButton(Colors.red),
                      const SizedBox(width: 6),
                      _buildWindowButton(Colors.orange),
                      const SizedBox(width: 6),
                      _buildWindowButton(Colors.green),
                    ],
                  ),
                ],
              ),
            ),
            
            // Terminal content
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                color: Colors.black,
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: _terminalLines.length + 1, // +1 for cursor
                  itemBuilder: (context, index) {
                    if (index < _terminalLines.length) {
                      return SelectableText(
                        _terminalLines[index],
                        style: const TextStyle(
                          color: Color(0xFF33FF33),
                          fontFamily: 'RobotoMono',
                          fontSize: 14,
                          height: 1.3,
                        ),
                      );
                    } else {
                      // Blinking cursor
                      return AnimatedBuilder(
                        animation: _cursorController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _cursorController.value,
                            child: const Text(
                              '█',
                              style: TextStyle(
                                color: Colors.green,
                                fontFamily: 'RobotoMono',
                                fontSize: 16,
                                height: 1.3,
                              ),
                            ),
                          );
                        },
                      );
                    }
                  },
                ),
              ),
            ),
            
            // Fake input area
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.grey[900],
              child: Row(
                children: [
                  Text(
                    'root@hackbox:~# ',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.green,
                      fontFamily: 'RobotoMono',
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      style: const TextStyle(
                        color: Colors.green,
                        fontFamily: 'RobotoMono',
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onSubmitted: (value) {
                        // Add the command to the terminal
                        if (value.isNotEmpty) {
                          _addTerminalLine('root@hackbox:~# $value');
                          // Show a fake response
                          Future.delayed(Duration(milliseconds: 500 + _random.nextInt(1000)), () {
                            _addTerminalLine('Command not found: $value');
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildWindowButton(Color color) {
    return GestureDetector(
      onTap: () {
        // Do nothing - just for show
      },
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
