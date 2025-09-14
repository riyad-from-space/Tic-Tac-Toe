import 'package:flutter/material.dart';
import '../models/game_state.dart';

class GameCell extends StatelessWidget {
  final Player player;
  final VoidCallback onTap;
  final Animation<double> scaleAnimation;
  final String Function(Player) getPlayerSymbol;
  final Color Function(Player) getPlayerColor;

  const GameCell({
    super.key,
    required this.player,
    required this.onTap,
    required this.scaleAnimation,
    required this.getPlayerSymbol,
    required this.getPlayerColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale:
              player != Player.none ? 1.0 + (scaleAnimation.value * 0.1) : 1.0,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Center(
                child: Text(
                  getPlayerSymbol(player),
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: getPlayerColor(player),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
