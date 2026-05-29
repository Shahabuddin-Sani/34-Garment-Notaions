import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../viewmodels/pattern_viewmodel.dart';
import '../../domain/entities/garment_pattern.dart';

class PatternCanvas extends StatefulWidget {
  const PatternCanvas({super.key});

  @override
  State<PatternCanvas> createState() => _PatternCanvasState();
}

class _PatternCanvasState extends State<PatternCanvas> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PatternViewModel>();

    if (viewModel.isGenerating) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF6C5CE7)));
    }

    if (viewModel.svgContent == null) {
      return const Center(child: Text('No schematic data to render', style: TextStyle(color: Colors.white38)));
    }

    return Stack(
      children: [
        // Grid
        CustomPaint(painter: BlueprintGridPainter(), child: Container()),
        
        // Canvas Viewer
        InteractiveViewer(
          boundaryMargin: const EdgeInsets.all(800),
          minScale: 0.05,
          maxScale: 4.0,
          clipBehavior: Clip.none,
          child: Center(
            child: GestureDetector(
              onTapDown: (details) => viewModel.handleTap(details.localPosition, Size.zero),
              child: Container(
                margin: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF6C5CE7).withAlpha(15), blurRadius: 100, spreadRadius: 30),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // The SVG Pattern
                    SvgPicture.string(
                      viewModel.svgContent!,
                      placeholderBuilder: (context) => const CircularProgressIndicator(),
                    ),
                    
                    // The Animated Selection Overlay
                    if (viewModel.currentPattern != null)
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return CustomPaint(
                              painter: SelectionOverlayPainter(
                                pattern: viewModel.currentPattern!,
                                selectedPointIds: viewModel.selectedPointIds,
                                pulseValue: _pulseController.value,
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Symmetry Axis Toggle
        Positioned(
          top: 24, right: 24,
          child: FloatingActionButton.small(
            onPressed: viewModel.toggleSymmetryAxis,
            backgroundColor: viewModel.showSymmetryAxis ? const Color(0xFFE040FB) : const Color(0xFF2D2D30),
            child: Icon(viewModel.showSymmetryAxis ? Icons.unfold_more : Icons.unfold_less, color: Colors.white, size: 18),
          ),
        ),
      ],
    );
  }
}

class SelectionOverlayPainter extends CustomPainter {
  final GarmentPattern pattern;
  final Set<String> selectedPointIds;
  final double pulseValue;

  SelectionOverlayPainter({
    required this.pattern,
    required this.selectedPointIds,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (selectedPointIds.isEmpty) return;

    final glowPaint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: 0.4 * (1.0 - pulseValue))
      ..style = PaintingStyle.fill;

    final solidPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final pointId in selectedPointIds) {
      // Find the point in the pattern
      try {
        final point = pattern.points.firstWhere((p) => p.id == pointId);
        
        final center = Offset(point.x, point.y);
        
        // Draw Pulsing Glow
        canvas.drawCircle(center, 8 + (10 * pulseValue), glowPaint);
        
        // Draw Solid Core
        canvas.drawCircle(center, 5, solidPaint);
        canvas.drawCircle(center, 5, borderPaint);
      } catch (_) {
        // Point not found or ID mapping issue
      }
    }
  }

  @override
  bool shouldRepaint(covariant SelectionOverlayPainter oldDelegate) => true;
}

class BlueprintGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF6C5CE7).withAlpha(15)..strokeWidth = 1;
    final majorPaint = Paint()..color = const Color(0xFF6C5CE7).withAlpha(30)..strokeWidth = 1.5;
    const gridSize = 20.0;
    for (double i = 0; i < size.width; i += gridSize) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), (i % (gridSize * 5) == 0) ? majorPaint : paint);
    }
    for (double i = 0; i < size.height; i += gridSize) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), (i % (gridSize * 5) == 0) ? majorPaint : paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
