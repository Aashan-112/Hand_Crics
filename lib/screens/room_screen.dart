import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/animated_background.dart';
import '../config/theme.dart';

class RoomScreen extends StatefulWidget {
  final String roomId;
  final String playerName;
  final bool isHost;

  const RoomScreen({
    super.key,
    required this.roomId,
    required this.playerName,
    required this.isHost,
  });

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  List<Map<String, dynamic>> players = [];
  bool _isWaitingForPlayers = true;
  
  @override
  void initState() {
    super.initState();
    _initializeRoom();
  }
  
  void _initializeRoom() {
    // Add current player
    players.add({
      'name': widget.playerName,
      'isHost': widget.isHost,
      'isReady': false,
      'avatar': '🏏',
    });
    
    // Simulate other players joining
    if (widget.isHost) {
      _simulatePlayersJoining();
    }
  }
  
  void _simulatePlayersJoining() {
    final botNames = ['CricketBot', 'SpeedRunner', 'HandMaster', 'QuickStrike'];
    final avatars = ['🤖', '⚡', '✋', '💨'];
    
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          players.add({
            'name': botNames[0],
            'isHost': false,
            'isReady': true,
            'avatar': avatars[0],
          });
        });
      }
    });
    
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          players.add({
            'name': botNames[1],
            'isHost': false,
            'isReady': false,
            'avatar': avatars[1],
          });
        });
      }
    });
  }
  
  void _toggleReady() {
    setState(() {
      final playerIndex = players.indexWhere((p) => p['name'] == widget.playerName);
      if (playerIndex != -1) {
        players[playerIndex]['isReady'] = !players[playerIndex]['isReady'];
      }
    });
  }
  
  void _startGame() {
    if (players.length < 2) {
      _showErrorDialog('Need More Players', 'You need at least 2 players to start the game.');
      return;
    }
    
    final allReady = players.every((p) => p['isReady'] || p['name'] == widget.playerName);
    if (!allReady) {
      _showErrorDialog('Players Not Ready', 'All players must be ready before starting the game.');
      return;
    }
    
    context.go('/game/multiplayer?player=${widget.playerName}&room=${widget.roomId}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(),
          SafeArea(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => context.pop(),
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              padding: const EdgeInsets.all(12),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Multiplayer Room',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  widget.roomId,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (widget.isHost)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'HOST',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Players List
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Players (${players.length}/4)',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        ...players.asMap().entries.map((entry) {
                          final index = entry.key;
                          final player = entry.value;
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.white.withOpacity(0.1),
                              border: Border.all(
                                color: player['isReady'] 
                                    ? AppTheme.successColor.withOpacity(0.5)
                                    : Colors.white.withOpacity(0.2),
                                width: player['isReady'] ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: player['isHost'] 
                                        ? AppTheme.primaryGradient
                                        : AppTheme.accentGradient,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: Center(
                                    child: Text(
                                      player['avatar'],
                                      style: const TextStyle(fontSize: 24),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            player['name'],
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          if (player['isHost']) ...[
                                            const SizedBox(width: 8),
                                            const Text(
                                              '👑',
                                              style: TextStyle(fontSize: 16),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        player['isReady'] ? 'Ready to play!' : 'Getting ready...',
                                        style: TextStyle(
                                          color: player['isReady'] 
                                              ? AppTheme.successColor
                                              : Colors.white.withOpacity(0.7),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: player['isReady'] 
                                        ? AppTheme.successColor
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(
                            delay: Duration(milliseconds: index * 200),
                            duration: const Duration(milliseconds: 400),
                          ).slideX(
                            begin: 0.3,
                            duration: const Duration(milliseconds: 400),
                          );
                        }).toList(),
                        
                        // Empty slots
                        ...List.generate(4 - players.length, (index) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.white.withOpacity(0.05),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.1),
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withOpacity(0.1),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.2),
                                      style: BorderStyle.solid,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.person_add,
                                    color: Colors.white54,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  'Waiting for player...',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white.withOpacity(0.5),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        
                        const SizedBox(height: 24),
                        
                        // Action Buttons
                        if (players.isNotEmpty) ...[
                          ElevatedButton(
                            onPressed: _toggleReady,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: players.firstWhere(
                                (p) => p['name'] == widget.playerName,
                                orElse: () => {'isReady': false},
                              )['isReady'] 
                                  ? Colors.orange 
                                  : AppTheme.successColor,
                              minimumSize: const Size(double.infinity, 60),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              players.firstWhere(
                                (p) => p['name'] == widget.playerName,
                                orElse: () => {'isReady': false},
                              )['isReady'] 
                                  ? 'Not Ready'
                                  : 'Ready!',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          
                          if (widget.isHost) ...[
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _startGame,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryBlue,
                                minimumSize: const Size(double.infinity, 60),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.play_arrow, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text(
                                    'Start Game',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                        
                        const SizedBox(height: 100), // Extra space for bottom
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.red.withOpacity(0.3), width: 2),
                  ),
                  child: const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Got it!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
