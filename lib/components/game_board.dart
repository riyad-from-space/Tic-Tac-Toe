import 'package:flutter/material.dart';

import '../models/game_state.dart';
import 'game_cell.dart';

class GameBoard extends StatelessWidget {
  final List<List<Player>> board;
  final void Function(int, int) onCellTap;
  final Animation<double> scaleAnimation;
  final String Function(Player) getPlayerSymbol;
  final Color Function(Player) getPlayerColor;

  const GameBoard({
    super.key,
    required this.board,
    required this.onCellTap,
    required this.scaleAnimation,
    required this.getPlayerSymbol,
    required this.getPlayerColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: AspectRatio(
          aspectRatio: 1,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: 9,
            itemBuilder: (context, index) {
              int row = index ~/ 3;
              int col = index % 3;
              return GameCell(
                player: board[row][col],
                onTap: () => onCellTap(row, col),
                scaleAnimation: scaleAnimation,
                getPlayerSymbol: getPlayerSymbol,
                getPlayerColor: getPlayerColor,
              );
            },
          ),
        ),
      ),
    );
  }
}
