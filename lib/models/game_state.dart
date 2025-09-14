import 'package:flutter/material.dart';

enum Player { human, ai, none }

enum Difficulty { easy, medium, hard }

class GameState {
  List<List<Player>> board;
  Player currentPlayer;
  Player winner;
  bool isGameOver;
  Difficulty difficulty;
  int humanWins;
  int aiWins;
  int draws;

  GameState({
    required this.board,
    this.currentPlayer = Player.human,
    this.winner = Player.none,
    this.isGameOver = false,
    this.difficulty = Difficulty.medium,
    this.humanWins = 0,
    this.aiWins = 0,
    this.draws = 0,
  });

  GameState copyWith({
    List<List<Player>>? board,
    Player? currentPlayer,
    Player? winner,
    bool? isGameOver,
    Difficulty? difficulty,
    int? humanWins,
    int? aiWins,
    int? draws,
  }) {
    return GameState(
      board: board ?? this.board.map((row) => List<Player>.from(row)).toList(),
      currentPlayer: currentPlayer ?? this.currentPlayer,
      winner: winner ?? this.winner,
      isGameOver: isGameOver ?? this.isGameOver,
      difficulty: difficulty ?? this.difficulty,
      humanWins: humanWins ?? this.humanWins,
      aiWins: aiWins ?? this.aiWins,
      draws: draws ?? this.draws,
    );
  }
}
