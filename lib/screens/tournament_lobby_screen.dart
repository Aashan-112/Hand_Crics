import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/animated_background.dart';
import '../config/theme.dart';

class TournamentLobbyScreen extends StatefulWidget {
  final String tournamentId;
  final bool isHost;

  const TournamentLobbyScreen({
    super.key,
    required this.tournamentId,
    required this.isHost,
  });

  @override
  State<TournamentLobbyScreen> createState() => _TournamentLobbyScreenState();
}

class _TournamentLobbyScreenState extends State<TournamentLobbyScreen> {
  Map<String, dynamic> tournament = {};
  List<Map<String, dynamic>> participants = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeTournament();
  }

  void _initializeTournament() {
    // Simulate tournament data loading
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        tournament = {
          'id': widget.tournamentId,
          'name': 'Championship Tournament',
          'type': 'Knockout',
          'maxPlayers': 16,
          'currentPlayers': 1,
          'entry': 'Free',
          'prize': '🏆 Champion Badge',
          'status': 'Waiting for players',
          'host': widget.isHost ? 'You' : 'TournamentMaster',
          'startsIn': '5 min',
        };

        participants = [
          {
            'name': widget.isHost ? 'You' : 'Player1',
            'avatar': '🏏',
            'isHost': widget.isHost,
            'isReady': false,
            'rank': 'Rookie',
            'joinedAt': DateTime.now(),
          }
        ];
        
        _isLoading = false;
        
        // Simulate other players joining
        _simulatePlayersJoining();
      });
    });
  }

  void _simulatePlayersJoining() {
    final botNames = [
      'CricketMaster', 'HandPro', 'QuickStrike', 'BallBlaster',
      'SpeedRunner', 'ChampionX', 'PowerHitter', 'AcePlayer'
    ];
    final avatars = ['🤖', '⚡', '🔥', '💎', '🌟', '👑', '🎯', '🚀'];
    final ranks = ['Rookie', 'Pro', 'Expert', 'Master', 'Champion'];

    // Add players gradually
    for (int i = 0; i < 5; i++) {
      Future.delayed(Duration(seconds: 2 + i * 2), () {
        if (mounted && participants.length < tournament['maxPlayers']) {
          setState(() {
            participants.add({
              'name': botNames[i % botNames.length],
              'avatar': avatars[i % avatars.length],
              'isHost': false,
              'isReady': i % 3 == 0, // Some players ready, some not
              'rank': ranks[i % ranks.length],
              'joinedAt': DateTime.now(),
            });
            tournament['currentPlayers'] = participants.length;
          });
        }
      });
    }
  }

  void _toggleReady() {
    setState(() {
      final currentPlayerIndex = participants.indexWhere(
        (p) => p['name'] == 'You' || (widget.isHost && p['isHost']),
      );
      if (currentPlayerIndex != -1) {
        participants[currentPlayerIndex]['isReady'] = 
            !participants[currentPlayerIndex]['isReady'];
      }
    });
  }

  void _startTournament() {
    if (participants.length < 4) {
      _showErrorDialog('Need More Players', 
          'You need at least 4 players to start the tournament.');
      return;
    }

    final readyCount = participants.where((p) => p['isReady']).length;
    if (readyCount < participants.length * 0.75) {
      _showErrorDialog('Players Not Ready', 
          'At least 75% of players must be ready to start.');
      return;
    }

    // Navigate to tournament bracket or first match
    context.go('/tournament/bracket?id=${widget.tournamentId}');
  }

  void _leaveTournament() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Leave Tournament?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          widget.isHost 
              ? 'As the host, leaving will cancel the tournament for all players.'
              : 'Are you sure you want to leave this tournament?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Stay', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              widget.isHost ? 'Cancel Tournament' : 'Leave',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryBlue),
        ),
      );
    }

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
                            onPressed: _leaveTournament,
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
                                  'Tournament Lobby',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  tournament['name'] ?? 'Tournament',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (widget.isHost)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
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
                      const SizedBox(height: 16),
                      
                      // Tournament Info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ID: ${tournament['id']}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  '${tournament['type']} • ${tournament['entry']}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${participants.length}/${tournament['maxPlayers']}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  'Players',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Participants List
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Participants',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),

                        ...participants.asMap().entries.map((entry) {
                          final index = entry.key;
                          final participant = entry.value;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.white.withOpacity(0.1),
                              border: Border.all(
                                color: participant['isReady']
                                    ? AppTheme.successColor.withOpacity(0.5)
                                    : Colors.white.withOpacity(0.2),
                                width: participant['isReady'] ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: participant['isHost']
                                        ? AppTheme.primaryGradient
                                        : AppTheme.accentGradient,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: Center(
                                    child: Text(
                                      participant['avatar'],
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
                                            participant['name'],
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          if (participant['isHost']) ...[
                                            const SizedBox(width: 8),
                                            const Text(
                                              '👑',
                                              style: TextStyle(fontSize: 16),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppTheme.primaryBlue.withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(
                                                  color: AppTheme.primaryBlue.withOpacity(0.5)),
                                            ),
                                            child: Text(
                                              participant['rank'],
                                              style: const TextStyle(
                                                color: AppTheme.primaryBlue,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            participant['isReady'] ? 'Ready!' : 'Getting ready...',
                                            style: TextStyle(
                                              color: participant['isReady']
                                                  ? AppTheme.successColor
                                                  : Colors.white.withOpacity(0.7),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: participant['isReady']
                                        ? AppTheme.successColor
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(
                            delay: Duration(milliseconds: index * 100),
                            duration: const Duration(milliseconds: 300),
                          ).slideX(
                            begin: 0.3,
                            duration: const Duration(milliseconds: 300),
                          );
                        }),

                        // Empty Slots
                        ...List.generate(
                          tournament['maxPlayers'] - participants.length,
                          (index) => Container(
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
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Action Buttons
                        if (participants.isNotEmpty) ...[
                          ElevatedButton(
                            onPressed: _toggleReady,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: participants.firstWhere(
                                (p) => p['name'] == 'You' || (widget.isHost && p['isHost']),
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
                              participants.firstWhere(
                                (p) => p['name'] == 'You' || (widget.isHost && p['isHost']),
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
                              onPressed: _startTournament,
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
                                    'Start Tournament',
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

                        const SizedBox(height: 100),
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