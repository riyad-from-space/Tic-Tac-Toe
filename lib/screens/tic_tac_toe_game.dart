import 'dart:math';

import 'package:flutter/material.dart';

import '../components/game_board.dart';
import '../components/game_controls.dart';
import '../components/score_card.dart';
import '../models/game_state.dart';

class TicTacToeGame extends StatefulWidget {
  const TicTacToeGame({super.key});
  @override
  State<TicTacToeGame> createState() => _TicTacToeGameState();
}

class _TicTacToeGameState extends State<TicTacToeGame>
    with TickerProviderStateMixin {
  late GameState gameState;
  late AnimationController _pulseController;
  late AnimationController _scaleController;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _initializeGame();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _initializeGame() {
    gameState = GameState(
      board: List.generate(3, (i) => List.generate(3, (j) => Player.none)),
    );
  }

  void _resetGame() {
    setState(() {
      gameState = gameState.copyWith(
        board: List.generate(3, (i) => List.generate(3, (j) => Player.none)),
        currentPlayer: Player.human,
        winner: Player.none,
        isGameOver: false,
      );
    });
  }

  void _makeMove(int row, int col) {
    if (gameState.board[row][col] != Player.none || gameState.isGameOver) {
      return;
    }

    setState(() {
      gameState.board[row][col] = gameState.currentPlayer;
      _checkGameEnd();

      if (!gameState.isGameOver) {
        gameState = gameState.copyWith(
          currentPlayer: gameState.currentPlayer == Player.human
              ? Player.ai
              : Player.human,
        );
      }
    });

    _scaleController.forward().then((_) => _scaleController.reverse());

    // AI move
    if (gameState.currentPlayer == Player.ai && !gameState.isGameOver) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _makeAIMove();
      });
    }
  }

  void _makeAIMove() {
    List<List<int>> availableMoves = [];
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (gameState.board[i][j] == Player.none) {
          availableMoves.add([i, j]);
        }
      }
    }

    if (availableMoves.isEmpty) return;

    List<int> move;
    switch (gameState.difficulty) {
      case Difficulty.easy:
        move = _getRandomMove(availableMoves);
        break;
      case Difficulty.medium:
        move = _getMediumMove(availableMoves);
        break;
      case Difficulty.hard:
        move = _getBestMove();
        break;
    }

    _makeMove(move[0], move[1]);
  }

  List<int> _getRandomMove(List<List<int>> availableMoves) {
    return availableMoves[_random.nextInt(availableMoves.length)];
  }

  List<int> _getMediumMove(List<List<int>> availableMoves) {
    // 70% chance to use best move, 30% random
    if (_random.nextDouble() < 0.7) {
      return _getBestMove();
    } else {
      return _getRandomMove(availableMoves);
    }
  }

  List<int> _getBestMove() {
    int bestScore = -1000;
    List<int> bestMove = [0, 0];

    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (gameState.board[i][j] == Player.none) {
          gameState.board[i][j] = Player.ai;
          int score = _minimax(gameState.board, 0, false);
          gameState.board[i][j] = Player.none;

          if (score > bestScore) {
            bestScore = score;
            bestMove = [i, j];
          }
        }
      }
    }

    return bestMove;
  }

  int _minimax(List<List<Player>> board, int depth, bool isMaximizing) {
    Player result = _checkWinner(board);

    if (result == Player.ai) return 10 - depth;
    if (result == Player.human) return depth - 10;
    if (_isBoardFull(board)) return 0;

    if (isMaximizing) {
      int bestScore = -1000;
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          if (board[i][j] == Player.none) {
            board[i][j] = Player.ai;
            int score = _minimax(board, depth + 1, false);
            board[i][j] = Player.none;
            bestScore = max(score, bestScore);
          }
        }
      }
      return bestScore;
    } else {
      int bestScore = 1000;
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          if (board[i][j] == Player.none) {
            board[i][j] = Player.human;
            int score = _minimax(board, depth + 1, true);
            board[i][j] = Player.none;
            bestScore = min(score, bestScore);
          }
        }
      }
      return bestScore;
    }
  }

  void _checkGameEnd() {
    Player winner = _checkWinner(gameState.board);
    if (winner != Player.none) {
      gameState = gameState.copyWith(winner: winner, isGameOver: true);
      _updateScore(winner);
    } else if (_isBoardFull(gameState.board)) {
      gameState = gameState.copyWith(isGameOver: true);
      _updateScore(Player.none); // Draw
    }
  }

  Player _checkWinner(List<List<Player>> board) {
    // Check rows
    for (int i = 0; i < 3; i++) {
      if (board[i][0] == board[i][1] &&
          board[i][1] == board[i][2] &&
          board[i][0] != Player.none) {
        return board[i][0];
      }
    }

    // Check columns
    for (int j = 0; j < 3; j++) {
      if (board[0][j] == board[1][j] &&
          board[1][j] == board[2][j] &&
          board[0][j] != Player.none) {
        return board[0][j];
      }
    }

    // Check diagonals
    if (board[0][0] == board[1][1] &&
        board[1][1] == board[2][2] &&
        board[0][0] != Player.none) {
      return board[0][0];
    }

    if (board[0][2] == board[1][1] &&
        board[1][1] == board[2][0] &&
        board[0][2] != Player.none) {
      return board[0][2];
    }

    return Player.none;
  }

  bool _isBoardFull(List<List<Player>> board) {
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == Player.none) {
          return false;
        }
      }
    }
    return true;
  }

  void _updateScore(Player winner) {
    setState(() {
      if (winner == Player.human) {
        gameState = gameState.copyWith(humanWins: gameState.humanWins + 1);
      } else if (winner == Player.ai) {
        gameState = gameState.copyWith(aiWins: gameState.aiWins + 1);
      } else {
        gameState = gameState.copyWith(draws: gameState.draws + 1);
      }
    });
  }

  void _changeDifficulty(Difficulty newDifficulty) {
    setState(() {
      gameState = gameState.copyWith(difficulty: newDifficulty);
    });
    _resetGame();
  }

  String _getPlayerSymbol(Player player) {
    switch (player) {
      case Player.human:
        return 'X';
      case Player.ai:
        return 'O';
      case Player.none:
        return '';
    }
  }

  Color _getPlayerColor(Player player) {
    switch (player) {
      case Player.human:
        return Colors.blue;
      case Player.ai:
        return Colors.red;
      case Player.none:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tic-Tac-Toe AI'),
        backgroundColor: Colors.indigo,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.indigo, Colors.purple],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: GameBoard(
                  board: gameState.board,
                  onCellTap: _makeMove,
                  scaleAnimation: _scaleController,
                  getPlayerSymbol: _getPlayerSymbol,
                  getPlayerColor: _getPlayerColor,
                ),
              ),
              GameControls(
                onReset: _resetGame,
                selectedDifficulty: gameState.difficulty,
                onDifficultyChange: _changeDifficulty,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ScoreCard(
                  label: 'You', score: gameState.humanWins, color: Colors.blue),
              ScoreCard(
                  label: 'Draws', score: gameState.draws, color: Colors.grey),
              ScoreCard(
                  label: 'AI', score: gameState.aiWins, color: Colors.red),
            ],
          ),
          const SizedBox(height: 16),
          if (!gameState.isGameOver)
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Opacity(
                  opacity: 0.7 + (_pulseController.value * 0.3),
                  child: Text(
                    gameState.currentPlayer == Player.human
                        ? 'Your Turn'
                        : 'AI Thinking...',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          if (gameState.isGameOver)
            Text(
              gameState.winner == Player.human
                  ? 'You Win! 🎉'
                  : gameState.winner == Player.ai
                      ? 'AI Wins! 🤖'
                      : 'It\'s a Draw! 🤝',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }
}
