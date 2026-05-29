import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/garment_pattern.dart';
import '../viewmodels/pattern_viewmodel.dart';

/// ─── 2D Flat Pattern Pieces Panel ─────────────────────────────────────
/// Inspired by CLO3D / Marvelous Designer 2D pattern window.
/// Shows each pattern piece as an individual labelled card.
class PatternPiecesPanel extends StatelessWidget {
  const PatternPiecesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PatternViewModel>();
    final pattern = vm.currentPattern;

    return Container(
      color: const Color(0xFF12121A),
      child: Column(children: [
        _buildHeader(vm),
        Expanded(child: pattern == null
            ? _buildEmpty()
            : _buildPieces(context, pattern, vm)),
      ]),
    );
  }

  Widget _buildHeader(PatternViewModel vm) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A24),
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(children: [
        const Icon(Icons.grid_view_rounded, size: 14, color: Color(0xFF00CEC9)),
        const SizedBox(width: 8),
        const Text('2D PATTERN PIECES', style: TextStyle(
          fontSize: 10, fontWeight: FontWeight.w900,
          color: Color(0xFF00CEC9), letterSpacing: 1.4,
        )),
        const Spacer(),
        if (vm.currentPattern != null) ...[
          _tag('${_countPieces(vm.currentPattern!)} PIECES'),
          const SizedBox(width: 8),
          _tag(vm.selectedGarmentType),
        ],
      ]),
    );
  }

  Widget _tag(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: const Color(0xFF6C5CE7).withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: const Color(0xFF6C5CE7).withValues(alpha: 0.3)),
    ),
    child: Text(text, style: const TextStyle(fontSize: 9, color: Color(0xFF6C5CE7), fontWeight: FontWeight.bold, letterSpacing: 1)),
  );

  Widget _buildEmpty() => const Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.cut_outlined, size: 40, color: Colors.white12),
      SizedBox(height: 12),
      Text('Generate a pattern to see pieces', style: TextStyle(color: Colors.white24, fontSize: 12)),
    ]),
  );

  Widget _buildPieces(BuildContext context, GarmentPattern pattern, PatternViewModel vm) {
    final pieces = _extractPieces(pattern, vm.selectedGarmentType);
    return CustomPaint(
      painter: _GridPainter(),
      child: pieces.isEmpty
          ? _buildSinglePiece(pattern)
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: pieces.map((p) => _PieceCard(piece: p)).toList(),
              ),
            ),
    );
  }

  Widget _buildSinglePiece(GarmentPattern pattern) {
    return Center(child: _PieceCard(piece: _PatternPiece(
      name: pattern.name,
      lines: pattern.lines,
      curves: pattern.curves,
      isMirrored: pattern.metadata.containsKey('mirrorAxis'),
      pieceLetter: 'A',
      color: const Color(0xFF00CEC9),
    )));
  }

  /// Decompose a GarmentPattern into named sub-pieces.
  /// Heuristic: group by Y-range clusters or use named seams.
  List<_PatternPiece> _extractPieces(GarmentPattern pattern, String garmentType) {
    final type = garmentType.toLowerCase();
    final isMirrored = pattern.metadata.containsKey('mirrorAxis');
    final allLines = pattern.lines;
    final allCurves = pattern.curves;
    
    if (allLines.isEmpty && allCurves.isEmpty) return [];

    // For composite garments, try to split by Y-range groupings
    if (type.contains('dress') || type.contains('jumpsuit')) {
      return _splitDressPieces(pattern);
    } else if (type.contains('pants') || type.contains('shorts')) {
      return _splitPantsPieces(pattern);
    } else if (type.contains('t-shirt') || type.contains('bodice') || type.contains('hoodie')) {
      return _splitBodyPieces(pattern, isMirrored);
    }

    // Default: show as single piece  
    return [
      _PatternPiece(
        name: _pieceName(garmentType, 0),
        lines: allLines,
        curves: allCurves,
        isMirrored: isMirrored,
        pieceLetter: 'A',
        color: _pieceColor(0),
      ),
    ];
  }

  List<_PatternPiece> _splitBodyPieces(GarmentPattern pattern, bool isMirrored) {
    // Bodice = Front + Back + (optional Sleeve)
    final all = pattern.lines;
    final allCurves = pattern.curves;
    // Rough split: left half vs right half of the canvas
    double midX = 0;
    if (all.isNotEmpty) {
      final allX = all.expand((l) => [l.start.x, l.end.x]);
      final minX = allX.reduce(math.min);
      final maxX = allX.reduce(math.max);
      midX = (minX + maxX) / 2;
    }
    
    final frontLines = all.where((l) => l.start.x <= midX + 50).toList();
    final backLines = all.where((l) => l.start.x > midX - 50).toList();
    final frontCurves = allCurves.where((c) => c.start.x <= midX + 50).toList();
    final backCurves = allCurves.where((c) => c.start.x > midX - 50).toList();

    return [
      _PatternPiece(name: 'FRONT BODY', lines: frontLines, curves: frontCurves, isMirrored: isMirrored, pieceLetter: 'F', color: const Color(0xFF00CEC9)),
      _PatternPiece(name: 'BACK BODY', lines: backLines, curves: backCurves, isMirrored: isMirrored, pieceLetter: 'B', color: const Color(0xFF6C5CE7)),
    ];
  }

  List<_PatternPiece> _splitPantsPieces(GarmentPattern pattern) {
    // Pants: Front panel + Back panel (both ×2 for left/right leg)
    final all = pattern.lines;
    final allCurves = pattern.curves;
    double midX = 0;
    if (all.isNotEmpty) {
      final allX = all.expand((l) => [l.start.x, l.end.x]);
      midX = (allX.reduce(math.min) + allX.reduce(math.max)) / 2;
    }
    final front = all.where((l) => l.start.x <= midX + 20).toList();
    final back  = all.where((l) => l.start.x > midX - 20).toList();
    final frontC = allCurves.where((c) => c.start.x <= midX + 20).toList();
    final backC  = allCurves.where((c) => c.start.x > midX - 20).toList();

    return [
      _PatternPiece(name: 'FRONT PANT', lines: front, curves: frontC, isMirrored: true, pieceLetter: 'F', color: const Color(0xFF00B894)),
      _PatternPiece(name: 'BACK PANT', lines: back, curves: backC, isMirrored: true, pieceLetter: 'B', color: const Color(0xFF0984E3)),
    ];
  }

  List<_PatternPiece> _splitDressPieces(GarmentPattern pattern) {
    final all = pattern.lines;
    final allCurves = pattern.curves;
    if (all.isEmpty) return [];

    final allY = all.expand((l) => [l.start.y, l.end.y]);
    final minY = allY.reduce(math.min);
    final maxY = allY.reduce(math.max);
    final split = minY + (maxY - minY) * 0.48;

    final topLines  = all.where((l) => l.start.y <= split || l.end.y <= split).toList();
    final botLines  = all.where((l) => l.start.y > split && l.end.y > split).toList();
    final topCurves = allCurves.where((c) => c.start.y <= split || c.end.y <= split).toList();
    final botCurves = allCurves.where((c) => c.start.y > split && c.end.y > split).toList();

    return [
      _PatternPiece(name: 'BODICE', lines: topLines, curves: topCurves, isMirrored: true, pieceLetter: 'T', color: const Color(0xFF6C5CE7)),
      _PatternPiece(name: 'SKIRT', lines: botLines, curves: botCurves, isMirrored: true, pieceLetter: 'S', color: const Color(0xFFE84393)),
    ];
  }

  int _countPieces(GarmentPattern p) {
    if (p.metadata.containsKey('mirrorAxis')) return 2;
    return 1;
  }

  String _pieceName(String type, int index) {
    final names = {
      'skirt': ['FRONT SKIRT', 'BACK SKIRT'],
      'pants': ['FRONT PANT', 'BACK PANT'],
      'bodice': ['FRONT BODY', 'BACK BODY'],
      'sleeve': ['SLEEVE'],
    };
    for (final entry in names.entries) {
      if (type.toLowerCase().contains(entry.key) && index < entry.value.length) {
        return entry.value[index];
      }
    }
    return type.toUpperCase();
  }

  Color _pieceColor(int i) {
    const colors = [Color(0xFF00CEC9), Color(0xFF6C5CE7), Color(0xFFE84393), Color(0xFF00B894), Color(0xFFE17055)];
    return colors[i % colors.length];
  }
}

// ─── Pattern Piece Data Model ────────────────────────────────────────────
class _PatternPiece {
  final String name;
  final List<PatternLine> lines;
  final List<PatternCurve> curves;
  final bool isMirrored;
  final String pieceLetter;
  final Color color;

  const _PatternPiece({
    required this.name,
    required this.lines,
    required this.curves,
    required this.isMirrored,
    required this.pieceLetter,
    required this.color,
  });
}

// ─── Individual Piece Card ────────────────────────────────────────────────
class _PieceCard extends StatelessWidget {
  final _PatternPiece piece;
  const _PieceCard({required this.piece});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 14, bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: piece.color.withValues(alpha: 0.35)),
        boxShadow: [BoxShadow(color: piece.color.withValues(alpha: 0.08), blurRadius: 12)],
      ),
      child: Column(children: [
        // Header bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: piece.color.withValues(alpha: 0.12),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
          ),
          child: Row(children: [
            Container(
              width: 22, height: 22,
              decoration: BoxDecoration(color: piece.color, shape: BoxShape.circle),
              child: Center(child: Text(piece.pieceLetter,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white))),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(piece.name,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: piece.color, letterSpacing: 1))),
            if (piece.isMirrored)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7675).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: const Color(0xFFFF7675).withValues(alpha: 0.5)),
                ),
                child: const Text('×2', style: TextStyle(fontSize: 9, color: Color(0xFFFF7675), fontWeight: FontWeight.bold)),
              ),
          ]),
        ),
        // Mini canvas
        Padding(
          padding: const EdgeInsets.all(10),
          child: AspectRatio(
            aspectRatio: 0.75,
            child: CustomPaint(
              painter: _PieceOutlinePainter(
                lines: piece.lines,
                curves: piece.curves,
                color: piece.color,
                isMirrored: piece.isMirrored,
              ),
            ),
          ),
        ),
        // Footer stats
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Colors.white10)),
          ),
          child: Row(children: [
            _stat('SEAMS', '${piece.lines.length}', piece.color),
            const SizedBox(width: 12),
            _stat('CURVES', '${piece.curves.length}', piece.color),
            const Spacer(),
            if (piece.isMirrored)
              const Icon(Icons.flip, size: 12, color: Colors.white30),
          ]),
        ),
      ]),
    );
  }

  Widget _stat(String label, String val, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 7, color: Colors.white30, letterSpacing: 0.8)),
      Text(val, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
    ],
  );
}

// ─── Piece Outline Painter ────────────────────────────────────────────────
class _PieceOutlinePainter extends CustomPainter {
  final List<PatternLine> lines;
  final List<PatternCurve> curves;
  final Color color;
  final bool isMirrored;

  const _PieceOutlinePainter({
    required this.lines,
    required this.curves,
    required this.color,
    required this.isMirrored,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (lines.isEmpty && curves.isEmpty) {
      _drawPlaceholder(canvas, size);
      return;
    }

    // Compute bounding box
    double minX = double.infinity, minY = double.infinity;
    double maxX = -double.infinity, maxY = -double.infinity;

    for (final l in lines) {
      for (final pt in [l.start, l.end]) {
        if (pt.x < minX) minX = pt.x;
        if (pt.x > maxX) maxX = pt.x;
        if (pt.y < minY) minY = pt.y;
        if (pt.y > maxY) maxY = pt.y;
      }
    }
    for (final c in curves) {
      for (final pt in [c.start, c.end, c.control1]) {
        if (pt.x < minX) minX = pt.x;
        if (pt.x > maxX) maxX = pt.x;
        if (pt.y < minY) minY = pt.y;
        if (pt.y > maxY) maxY = pt.y;
      }
    }

    if (!minX.isFinite) { _drawPlaceholder(canvas, size); return; }

    final padFrac = 0.1;
    final padX = (maxX - minX) * padFrac;
    final padY = (maxY - minY) * padFrac;
    final bW = (maxX - minX) + padX * 2;
    final bH = (maxY - minY) + padY * 2;
    if (bW < 1 || bH < 1) { _drawPlaceholder(canvas, size); return; }

    final scale = math.min(size.width / bW, size.height / bH);
    final offX = (size.width  - bW * scale) / 2;
    final offY = (size.height - bH * scale) / 2;

    Offset map(double x, double y) => Offset(
      offX + (x - minX + padX) * scale,
      offY + (y - minY + padY) * scale,
    );

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: 0.08);
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = color.withValues(alpha: 0.85)
      ..strokeCap = StrokeCap.round;
    final dashedPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = color.withValues(alpha: 0.35);
    final grainPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.2);

    // Build outline path for fill
    final fillPath = Path();
    bool firstPoint = true;
    for (final l in lines) {
      final s = map(l.start.x, l.start.y);
      final e = map(l.end.x, l.end.y);
      if (firstPoint) { fillPath.moveTo(s.dx, s.dy); firstPoint = false; }
      fillPath.lineTo(e.dx, e.dy);
    }
    for (final c in curves) {
      final s = map(c.start.x, c.start.y);
      final ctrl1 = map(c.control1.x, c.control1.y);
      final e = map(c.end.x, c.end.y);
      if (firstPoint) { fillPath.moveTo(s.dx, s.dy); firstPoint = false; }
      if (c.control2 != null) {
        final ctrl2 = map(c.control2!.x, c.control2!.y);
        fillPath.cubicTo(ctrl1.dx, ctrl1.dy, ctrl2.dx, ctrl2.dy, e.dx, e.dy);
      } else {
        fillPath.quadraticBezierTo(ctrl1.dx, ctrl1.dy, e.dx, e.dy);
      }
    }
    fillPath.close();
    canvas.drawPath(fillPath, fillPaint);

    // Draw seam allowance dashes (offset path) - simplified
    canvas.drawPath(fillPath, dashedPaint);

    // Draw actual lines
    for (final l in lines) {
      final s = map(l.start.x, l.start.y);
      final e = map(l.end.x, l.end.y);
      canvas.drawLine(s, e, strokePaint);
    }

    // Draw curves
    for (final c in curves) {
      final path = Path()..moveTo(map(c.start.x, c.start.y).dx, map(c.start.x, c.start.y).dy);
      final ctrl1 = map(c.control1.x, c.control1.y);
      final e = map(c.end.x, c.end.y);
      if (c.control2 != null) {
        final ctrl2 = map(c.control2!.x, c.control2!.y);
        path.cubicTo(ctrl1.dx, ctrl1.dy, ctrl2.dx, ctrl2.dy, e.dx, e.dy);
      } else {
        path.quadraticBezierTo(ctrl1.dx, ctrl1.dy, e.dx, e.dy);
      }
      canvas.drawPath(path, strokePaint);
    }

    // Draw grainline (vertical center arrow)
    if (isMirrored) {
      final cx = size.width / 2;
      final grainTop    = Offset(cx, size.height * 0.2);
      final grainBottom = Offset(cx, size.height * 0.8);
      canvas.drawLine(grainTop, grainBottom, grainPaint);
      // Arrow heads
      const ah = 7.0;
      canvas.drawLine(grainTop, Offset(cx - ah * 0.4, grainTop.dy + ah), grainPaint);
      canvas.drawLine(grainTop, Offset(cx + ah * 0.4, grainTop.dy + ah), grainPaint);
      canvas.drawLine(grainBottom, Offset(cx - ah * 0.4, grainBottom.dy - ah), grainPaint);
      canvas.drawLine(grainBottom, Offset(cx + ah * 0.4, grainBottom.dy - ah), grainPaint);

      // Mirror fold indicator on left
      final foldPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFFF7675).withValues(alpha: 0.5);
      _drawDashedLine(canvas, Offset(offX + padX * scale, 0),
          Offset(offX + padX * scale, size.height), foldPaint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashLen = 5.0, gapLen = 3.0;
    final dx = end.dx - start.dx, dy = end.dy - start.dy;
    final total = math.sqrt(dx * dx + dy * dy);
    final nx = dx / total, ny = dy / total;
    double d = 0;
    bool drawing = true;
    while (d < total) {
      final segLen = drawing ? dashLen : gapLen;
      final end2 = math.min(d + segLen, total);
      if (drawing) {
        canvas.drawLine(
          Offset(start.dx + nx * d,    start.dy + ny * d),
          Offset(start.dx + nx * end2, start.dy + ny * end2),
          paint,
        );
      }
      d += segLen;
      drawing = !drawing;
    }
  }

  void _drawPlaceholder(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white10..style = PaintingStyle.stroke..strokeWidth = 1;
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(16, 16, size.width - 32, size.height - 32),
      const Radius.circular(8),
    ), p);
    const textStyle = TextStyle(color: Colors.white24, fontSize: 11);
    final tp = TextPainter(
      text: const TextSpan(text: 'NO DATA', style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));
  }

  @override
  bool shouldRepaint(covariant _PieceOutlinePainter o) =>
      o.lines != lines || o.curves != curves;
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF6C5CE7).withValues(alpha: 0.04)..strokeWidth = 1;
    const g = 24.0;
    for (double x = 0; x < size.width; x += g) canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    for (double y = 0; y < size.height; y += g) canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
  }
  @override bool shouldRepaint(covariant CustomPainter o) => false;
}
