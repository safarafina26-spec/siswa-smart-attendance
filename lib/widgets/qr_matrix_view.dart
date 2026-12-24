import 'package:flutter/material.dart';

/// Widget visualisasi QR Code deterministik berbasis string kode sesi.
class QrMatrixView extends StatelessWidget {
  const QrMatrixView({
    super.key,
    required this.data,
    this.size = 170,
  });

  final String data;
  final double size;

  bool _isFinderCell(int row, int col, int gridSize) {
    final topLeft = row < 3 && col < 3;
    final topRight = row < 3 && col >= gridSize - 3;
    final bottomLeft = row >= gridSize - 3 && col < 3;
    return topLeft || topRight || bottomLeft;
  }

  bool _isFilled(int row, int col, int gridSize) {
    if (_isFinderCell(row, col, gridSize)) {
      if ((row == 1 && col == 1) ||
          (row == 1 && col == gridSize - 2) ||
          (row == gridSize - 2 && col == 1)) {
        return true;
      }
      return row == 0 ||
          row == 2 ||
          row == gridSize - 1 ||
          row == gridSize - 3 ||
          col == 0 ||
          col == 2 ||
          col == gridSize - 1 ||
          col == gridSize - 3;
    }
    final hash = data.codeUnits.fold<int>(17, (acc, c) => acc * 31 + c);
    return ((hash + row * 13 + col * 7) % 3) != 1;
  }

  @override
  Widget build(BuildContext context) {
    const gridSize = 9;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: gridSize * gridSize,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridSize,
          crossAxisSpacing: 3,
          mainAxisSpacing: 3,
        ),
        itemBuilder: (context, index) {
          final row = index ~/ gridSize;
          final col = index % gridSize;
          final filled = _isFilled(row, col, gridSize);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: filled ? const Color(0xFF0F172A) : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        },
      ),
    );
  }
}
