import 'package:flutter/material.dart';
import 'dart:math';
import 'achievement_provider.dart';

enum GamePhase { selecting, revealing, result, finished }

enum GameDifficulty { easy, normal, expert }

class Player {
  final String name;
  int score;
  int? selectedNumber;
  
  Player({
    required this.name,
    this.score = 0,
    this.selectedNumber,
  });
}

class GameProvider with ChangeNotifier {
  GamePhase _gamePhase = GamePhase.selecting;
  Player? _player1;
  Player? _player2;
  int _targetScore = 25;
  int _streak = 0;
  bool _isFoul = false;
  int? _lastRuns;
  AchievementProvider? _achievementProvider;
  int _roundsPlayed = 0;
  int _foulsInGame = 0;
  bool _hadComeback = false;
  int _maxLead = 0;
  int _currentBatter = 1; // 1 = Player1 (YOU), 2 = Computer
  GameDifficulty _difficulty = GameDifficulty.normal;
  final List<int> _humanHistory = <int>[]; // recent human choices (0-5)
  static const int _historyWindow = 12;
  
  // Getters
  GamePhase get gamePhase => _gamePhase;
  Player? get player1 => _player1;
  Player? get player2 => _player2;
  int get targetScore => _targetScore;
  int get streak => _streak;
  bool get isFoul => _isFoul;
  int? get lastRuns => _lastRuns;
  int get roundsPlayed => _roundsPlayed;
  int get foulsInGame => _foulsInGame;
  bool get isPlayer1Batting => _currentBatter == 1;
  GameDifficulty get difficulty => _difficulty;
  
  void setAchievementProvider(AchievementProvider achievementProvider) {
    _achievementProvider = achievementProvider;
  }
  
  void initializeGame(String player1Name, String player2Name, {int target = 25, GameDifficulty difficulty = GameDifficulty.normal}) {
    print('GameProvider: initializeGame called with player1="$player1Name", player2="$player2Name", target=$target');
    _player1 = Player(name: player1Name);
    _player2 = Player(name: player2Name);
    _targetScore = target;
    _gamePhase = GamePhase.selecting;
    _streak = 0;
    _roundsPlayed = 0;
    _foulsInGame = 0;
    _hadComeback = false;
    _maxLead = 0;
    _currentBatter = 1;
    _difficulty = difficulty;
    print('GameProvider: Game initialized successfully');
    print('GameProvider: Player1: ${_player1?.name}, Player2: ${_player2?.name}');
    print('GameProvider: Game phase: $_gamePhase');
    // Game tracking will happen when game actually completes
    notifyListeners();
  }
  
  void selectNumber(int number, {bool isComputer = false}) {
    print('GameProvider: selectNumber called with number=$number, isComputer=$isComputer');
    print('GameProvider: Current game phase = $_gamePhase');
    print('GameProvider: Player1 null? ${_player1 == null}, Player2 null? ${_player2 == null}');
    
    if (_player1 == null || _player2 == null || _gamePhase != GamePhase.selecting) {
      print('GameProvider: selectNumber rejected - invalid state');
      return;
    }
    
    if (isComputer) {
      // This is a computer player selection (not used in single-player flow)
      print('GameProvider: Setting player2 (computer) selection to $number');
      _player2!.selectedNumber = number;
    } else {
      // Human selects
      print('GameProvider: Setting player1 selection to $number');
      _player1!.selectedNumber = number;
      _recordHumanChoice(number);
      // Compute computer selection instantly
      final computerChoice = _computeComputerChoice(number);
      _player2!.selectedNumber = computerChoice;
    }
    
    print('GameProvider: Changing phase to revealing');
    _gamePhase = GamePhase.revealing;
    // Fully instant: calculate result immediately
    calculateResult();
  }
  
  Duration _aiThinkDuration() {
    final rand = Random();
    switch (_difficulty) {
      case GameDifficulty.easy:
        return Duration(milliseconds: 60 + rand.nextInt(60)); // ~60-120ms
      case GameDifficulty.normal:
        return Duration(milliseconds: 90 + rand.nextInt(90)); // ~90-180ms
      case GameDifficulty.expert:
        return Duration(milliseconds: 120 + rand.nextInt(120)); // ~120-240ms
    }
  }

  int _computeComputerChoice(int player1Choice) {
    // player1Choice is the human's selection this round
    final rand = Random();
    final humanBatting = _currentBatter == 1;
    final int humanScore = _player1?.score ?? 0;
    final int compScore = _player2?.score ?? 0;
    final int humanToTarget = (_targetScore - humanScore).clamp(0, _targetScore);
    final int compToTarget = (_targetScore - compScore).clamp(0, _targetScore);
    final bool computerTrailing = compScore < humanScore;

    // Helper: pick a small number not equal to player's to reduce runs
    int _pickDefensiveSmall(int avoid) {
      for (final n in [0, 1, 2, 3, 4, 5]) {
        if (n != avoid) return n;
      }
      return 0;
    }

    // Helper: best batting choice to reach/close target while avoiding OUT
    int _pickAggressiveBat(int avoid, int need) {
      // If we can win this ball, try to do so
      final int exact = (need - player1Choice).clamp(0, 5);
      if (exact != avoid && exact >= 0 && exact <= 5 && (player1Choice + exact) >= need) {
        return exact;
      }
      // Otherwise prefer highest safe
      for (final n in [5, 4, 3, 2, 1, 0]) {
        if (n != avoid) return n;
      }
      return 0;
    }

    switch (_difficulty) {
      case GameDifficulty.easy:
        // Pure random 0-5
        return rand.nextInt(6);
      case GameDifficulty.normal:
        if (humanBatting) {
          // Computer bowling: try to OUT the human sometimes, more if trailing or human near target
          double matchProb = 0.35;
          if (computerTrailing) matchProb += 0.15;
          if (humanToTarget <= 8) matchProb += 0.10;
          if (matchProb > 0.90) matchProb = 0.90;
          if (rand.nextDouble() < matchProb) return player1Choice;
          // Otherwise bowl defensively (small numbers) to reduce human runs
          final options = [0, 1, 2, 3, 4, 5]..remove(player1Choice);
          // Bias towards smaller numbers
          options.sort();
          return options.first;
        } else {
          // Computer batting: avoid OUT and push runs, with a bit of randomness
          if (rand.nextDouble() < 0.2) {
            // small randomness
            final r = rand.nextInt(6);
            return r == player1Choice ? (r + 1) % 6 : r;
          }
          return _pickAggressiveBat(player1Choice, compToTarget);
        }
      case GameDifficulty.expert:
        if (humanBatting) {
          // Computer bowling: strong tendency to match to OUT the human, even stronger if trailing or human is close
          double matchProb = 0.7;
          if (computerTrailing) matchProb += 0.2;
          if (humanToTarget <= 10) matchProb += 0.1;
          if (matchProb > 0.98) matchProb = 0.98;
          if (rand.nextDouble() < matchProb) return player1Choice;
          // Otherwise pick smallest non-matching to reduce runs
          return _pickDefensiveSmall(player1Choice);
        } else {
          // Computer batting: maximize runs while avoiding OUT, slight chance to be less predictable
          if (rand.nextDouble() < 0.08) {
            final r = rand.nextInt(6);
            return r == player1Choice ? (r + 1) % 6 : r;
          }
          return _pickAggressiveBat(player1Choice, compToTarget);
        }
    }
  }
  void _recordHumanChoice(int n) {
    _humanHistory.add(n);
    if (_humanHistory.length > _historyWindow) {
      _humanHistory.removeAt(0);
    }
  }
  
  void autoComputerTurn() {
    // Trigger an automatic computer-only turn when computer is batting
    if (_player1 == null || _player2 == null) return;
    if (_gamePhase != GamePhase.selecting) return;
    if (_currentBatter != 2) return; // only when computer is batting

    // Fully instant: pick both numbers and resolve immediately
    final rand = Random();
    final humanBowler = rand.nextInt(6);
    _player1!.selectedNumber = humanBowler;
    final compBat = _computeComputerChoice(humanBowler);
    _player2!.selectedNumber = compBat;
    _gamePhase = GamePhase.revealing;
    calculateResult();
  }

  void calculateResult() {
    if (_player1 == null || _player2 == null) return;
    if (_player1!.selectedNumber == null || _player2!.selectedNumber == null) return;
    
    final p1Choice = _player1!.selectedNumber!;
    final p2Choice = _player2!.selectedNumber!;
    final bool humanWasBatting = _currentBatter == 1;
    
    _roundsPlayed++;
    
    if (p1Choice == p2Choice) {
      _isFoul = true;
      _lastRuns = null;
      if (humanWasBatting) {
        _streak = 0;
      }
      _foulsInGame++;
      
      // Track foul for achievements (only for human batting)
      if (humanWasBatting) {
        _achievementProvider?.updateGameStats(
          isFoul: true,
          streak: _streak,
        );
      }
    } else {
      _isFoul = false;
      _lastRuns = p1Choice + p2Choice;
      if (humanWasBatting) {
        _player1!.score += _lastRuns!;
        _streak++;
        // Track runs and streak for achievements
        _achievementProvider?.updateGameStats(
          runsScored: _lastRuns,
          streak: _streak,
        );
      } else {
        _player2!.score += _lastRuns!;
      }
      
      // Check for comeback (track if human later overtakes a large computer lead)
      if (_player2!.score > _player1!.score) {
        final lead = _player2!.score - _player1!.score;
        if (lead > _maxLead) {
          _maxLead = lead;
        }
      }
      
      if (_maxLead >= 15 && _player1!.score > _player2!.score) {
        _hadComeback = true;
      }
    }
    
    _gamePhase = GamePhase.result;
    notifyListeners();

    // Auto-advance to the next round or finish after a short delay
    Future.delayed(const Duration(milliseconds: 1500), () {
      // Only proceed if we're still in the result phase
      if (_gamePhase == GamePhase.result && _player1 != null && _player2 != null) {
        nextRound(); // Will transition to finished if target reached
      }
    });
  }
  
  void nextRound() {
    if (_player1 == null || _player2 == null) return;
    
    if (_player1!.score >= _targetScore || _player2!.score >= _targetScore) {
      _gamePhase = GamePhase.finished;
      
      // Track game completion for achievements
      final isWin = _player1!.score >= _targetScore;
      final isPerfectGame = _foulsInGame == 0;
      
      _achievementProvider?.updateGameStats(
        gameCompleted: true,
        gameWon: isWin,
        isPerfectGame: isPerfectGame,
        roundsPlayed: _roundsPlayed,
        isComeback: _hadComeback,
      );
    } else {
      _player1!.selectedNumber = null;
      _player2!.selectedNumber = null;
      _isFoul = false;
      _lastRuns = null;
      // Alternate turns every ball
      _currentBatter = _currentBatter == 1 ? 2 : 1;
      _gamePhase = GamePhase.selecting;
    }
    notifyListeners();
  }
  
  void resetGame() {
    if (_player1 == null || _player2 == null) return;
    
    _player1!.score = 0;
    _player1!.selectedNumber = null;
    _player2!.score = 0;
    _player2!.selectedNumber = null;
    _gamePhase = GamePhase.selecting;
    _streak = 0;
    _isFoul = false;
    _lastRuns = null;
    _roundsPlayed = 0;
    _foulsInGame = 0;
    _hadComeback = false;
    _maxLead = 0;
    notifyListeners();
  }
}
