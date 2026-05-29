import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vm;
import 'package:provider/provider.dart';
import '../../domain/entities/mannequin_mesh.dart';
import '../viewmodels/pattern_viewmodel.dart';

// ─── Garment Zone descriptor ─────────────────────────────────────────────
// Each zone represents a body region covered by the garment.
// yMin / yMax are in *body-space cm* (mannequin spans -85cm to +85cm).
class _GarmentZone {
  final String label;
  final double yMin;
  final double yMax;
  final Color color;
  final double radiusMul; // multiply body radius at this zone
  const _GarmentZone(this.label, this.yMin, this.yMax, this.color, {this.radiusMul = 1.08});
}

// ─── Garment zone lookup by type string ─────────────────────────────────
List<_GarmentZone> _zonesForGarment(String garmentType) {
  final t = garmentType.toLowerCase();

  if (t.contains('t-shirt') || t.contains('hoodie') || t.contains('asymmetric top')) {
    return [
      const _GarmentZone('TORSO', -10, 55, Color(0xFF00CEC9)),
      if (t.contains('t-shirt') || t.contains('hoodie'))
        const _GarmentZone('SLEEVE L', 20, 55, Color(0xFF6C5CE7), radiusMul: 1.12),
    ];
  }
  if (t.contains('bodice fitted')) {
    return [const _GarmentZone('BODICE', -5, 60, Color(0xFF6C5CE7))];
  }
  if (t.contains('skirt') || t.startsWith('skirt')) {
    final bottom = t.contains('mini') ? 20.0 : t.contains('midi') ? -30.0 : t.contains('maxi') ? -65.0 : -10.0;
    return [_GarmentZone('SKIRT', bottom, 5, const Color(0xFFE84393))];
  }
  if (t.contains('pants') || t.contains('shorts')) {
    final bottom = t.contains('shorts') ? 20.0 : -70.0;
    return [
      _GarmentZone('LEG L', bottom, 8, const Color(0xFF00B894)),
    ];
  }
  if (t.contains('dress')) {
    final bottom = t.contains('mini') ? 15.0 : t.contains('midi') ? -25.0 : t.contains('maxi') ? -65.0 : 0.0;
    return [
      const _GarmentZone('BODICE', 5, 60, Color(0xFF6C5CE7)),
      _GarmentZone('SKIRT', bottom, 5, const Color(0xFFE84393)),
    ];
  }
  if (t.contains('jumpsuit')) {
    return [
      const _GarmentZone('BODICE', 5, 60, Color(0xFF6C5CE7)),
      const _GarmentZone('PANTS', -70, 5, Color(0xFF00B894)),
    ];
  }
  if (t.contains('sleeve')) {
    return [const _GarmentZone('SLEEVE', 20, 55, Color(0xFFE17055), radiusMul: 1.18)];
  }
  if (t.contains('collar')) {
    return [const _GarmentZone('COLLAR', 55, 72, Color(0xFFFDCB6E))];
  }
  // Default: highlight nothing
  return [];
}

// ─── Widget ────────────────────────────────────────────────────────────
class MannequinViewport extends StatefulWidget {
  final MannequinMesh mesh;
  const MannequinViewport({super.key, required this.mesh});

  @override
  State<MannequinViewport> createState() => _MannequinViewportState();
}

class _MannequinViewportState extends State<MannequinViewport>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  }

  @override
  void dispose() { _shimmer.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PatternViewModel>();
    final zones = _zonesForGarment(vm.selectedGarmentType);

    return Stack(children: [
      // Blueprint grid
      CustomPaint(painter: _GridPainter(), child: const SizedBox.expand()),

      // 3D gesture layer
      GestureDetector(
        onPanUpdate: (d) => context.read<PatternViewModel>().updateViewportRotation(d.delta.dx, d.delta.dy),
        onScaleUpdate: (d) {
          final delta = d.scale > 1.0 ? 1.025 : 0.975;
          context.read<PatternViewModel>().updateViewportScale(delta);
        },
        child: AnimatedBuilder(
          animation: _shimmer,
          builder: (_, __) => CustomPaint(
            painter: _MannequinPainter(
              mesh: widget.mesh,
              rotY: vm.viewportRotY,
              rotX: vm.viewportRotX,
              scale: vm.viewportScale,
              shimmerT: _shimmer.value,
              zones: zones,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),

      // Garment zone legend
      if (zones.isNotEmpty)
        Positioned(top: 12, left: 12, child: _buildLegend(zones, vm.selectedGarmentType)),

      // Stats HUD
      Positioned(bottom: 12, left: 12, child: _buildHud(vm)),

      // Camera controls
      Positioned(top: 12, right: 12, child: _buildControls()),
    ]);
  }

  Widget _buildLegend(List<_GarmentZone> zones, String garmentType) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF12121A).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            const Icon(Icons.checkroom_rounded, size: 12, color: Color(0xFF6C5CE7)),
            const SizedBox(width: 6),
            Text(
              garmentType.toUpperCase(),
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900,
                  color: Colors.white70, letterSpacing: 1.2),
            ),
          ]),
          const SizedBox(height: 8),
          ...zones.map((z) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 10, height: 10,
                decoration: BoxDecoration(color: z.color.withValues(alpha: 0.8), shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(z.label, style: const TextStyle(fontSize: 9, color: Colors.white60, letterSpacing: 0.8)),
            ]),
          )),
        ],
      ),
    );
  }

  Widget _buildHud(PatternViewModel vm) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF12121A).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _hud('V:${widget.mesh.vertices.length}'),
        const SizedBox(width: 10),
        _hud('T:${widget.mesh.indices.length ~/ 3}'),
        const SizedBox(width: 10),
        _hud('${(vm.viewportScale * 100).toStringAsFixed(0)}%'),
        const SizedBox(width: 10),
        _hud('Y:${(vm.viewportRotY * 180 / math.pi).toStringAsFixed(0)}°'),
      ]),
    );
  }

  Widget _hud(String t) => Text(t, style: const TextStyle(
    fontSize: 9, color: Color(0xFF00CEC9), fontFamily: 'monospace',
    fontWeight: FontWeight.bold, letterSpacing: 1));

  Widget _buildControls() {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      _ctrlBtn(Icons.rotate_left,  () => context.read<PatternViewModel>().updateViewportRotation(-37.5, 0)),
      _ctrlBtn(Icons.rotate_right, () => context.read<PatternViewModel>().updateViewportRotation( 37.5, 0)),
      _ctrlBtn(Icons.north,        () => context.read<PatternViewModel>().updateViewportRotation(0, -37.5)),
      _ctrlBtn(Icons.south,        () => context.read<PatternViewModel>().updateViewportRotation(0,  37.5)),
      _ctrlBtn(Icons.add,          () => context.read<PatternViewModel>().updateViewportScale(1.2)),
      _ctrlBtn(Icons.remove,       () => context.read<PatternViewModel>().updateViewportScale(1/1.2)),
      _ctrlBtn(Icons.restart_alt,  () => context.read<PatternViewModel>().resetViewport()),
    ]);
  }

  Widget _ctrlBtn(IconData icon, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Material(
      color: const Color(0xFF1E1E28),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white10),
          ),
          child: Icon(icon, size: 14, color: const Color(0xFF6C5CE7)),
        ),
      ),
    ),
  );
}

// ─── 3D Painter ──────────────────────────────────────────────────────────
class _MannequinPainter extends CustomPainter {
  final MannequinMesh mesh;
  final double rotY, rotX, scale, shimmerT;
  final List<_GarmentZone> zones;

  const _MannequinPainter({
    required this.mesh,
    required this.rotY,
    required this.rotX,
    required this.scale,
    required this.shimmerT,
    required this.zones,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (mesh.vertices.isEmpty || mesh.indices.isEmpty) {
      _drawNoMesh(canvas, size);
      return;
    }

    final cx = size.width / 2;
    final cy = size.height / 2;
    const focalLen = 700.0;

    final sinY = math.sin(rotY), cosY = math.cos(rotY);
    final sinX = math.sin(rotX), cosX = math.cos(rotX);

    vm.Vector3 rotate(vm.Vector3 v) {
      final x1 =  v.x * cosY + v.z * sinY;
      final z1 = -v.x * sinY + v.z * cosY;
      final y2 =  v.y * cosX - z1 * sinX;
      final z2 =  v.y * sinX + z1 * cosX;
      return vm.Vector3(x1, y2, z2);
    }

    final pxScale = scale * (size.shortestSide / 240);

    Offset project(vm.Vector3 r) {
      final d = focalLen / (focalLen + r.z * pxScale * 0.4);
      return Offset(cx + r.x * pxScale * d, cy - r.y * pxScale * d);
    }

    final vLen = mesh.vertices.length;
    final rotated  = List<vm.Vector3>.generate(vLen, (i) => rotate(mesh.vertices[i]));
    final projected = List<Offset>.generate(vLen, (i) => project(rotated[i]));

    // Collect triangles
    final triCount = mesh.indices.length ~/ 3;
    final tris = List<_Tri>.generate(triCount, (i) {
      final a = mesh.indices[i * 3];
      final b = mesh.indices[i * 3 + 1];
      final c = mesh.indices[i * 3 + 2];
      final depth = (rotated[a].z + rotated[b].z + rotated[c].z) / 3;
      final yWorld = (mesh.vertices[a].y + mesh.vertices[b].y + mesh.vertices[c].y) / 3;
      return _Tri(a, b, c, depth, yWorld);
    });

    // Sort by depth (painter's algorithm)
    tris.sort((a, b) => a.depth.compareTo(b.depth));

    final bodyFill = Paint()..style = PaintingStyle.fill;
    final bodyEdge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.3
      ..color = Colors.white.withValues(alpha: 0.05);

    final lightDir = vm.Vector3(0.5, 1.0, 0.8)..normalize();

    for (final tri in tris) {
      final p0 = projected[tri.a];
      final p1 = projected[tri.b];
      final p2 = projected[tri.c];

      // Back-face cull
      final cross = (p1.dx - p0.dx) * (p2.dy - p0.dy) -
                    (p1.dy - p0.dy) * (p2.dx - p0.dx);
      if (cross > 0) continue;

      // Lighting
      final n = mesh.normals != null
          ? rotate(mesh.normals![tri.a])
          : _faceNormal(rotated[tri.a], rotated[tri.b], rotated[tri.c]);
      final diffuse = n.dot(lightDir).clamp(0.0, 1.0);
      final rim = math.max(0.0, -n.dot(vm.Vector3(0.8, 0, 0.3))) * 0.25;
      final shimmer = math.sin(tri.depth * 0.04 + shimmerT * math.pi * 2) * 0.03;
      final brightness = (0.20 + diffuse * 0.55 + rim + shimmer).clamp(0.0, 1.0);

      // Check if this triangle falls inside a garment zone
      Color? zoneColor;
      for (final zone in zones) {
        if (tri.yWorld >= zone.yMin && tri.yWorld <= zone.yMax) {
          zoneColor = zone.color;
          break;
        }
      }

      if (zoneColor != null) {
        // Garment layer: colored, slightly expanded
        final zR = (zoneColor.r * 255 * (0.3 + brightness * 0.7)).round().clamp(0, 255);
        final zG = (zoneColor.g * 255 * (0.3 + brightness * 0.7)).round().clamp(0, 255);
        final zB = (zoneColor.b * 255 * (0.3 + brightness * 0.7)).round().clamp(0, 255);
        bodyFill.color = Color.fromARGB(220, zR, zG, zB);
      } else {
        // Bare mannequin: muted purple-grey
        final r = (38  + brightness * 80).round().clamp(0, 255);
        final g = (35  + brightness * 65).round().clamp(0, 255);
        final b = (58  + brightness * 85).round().clamp(0, 255);
        bodyFill.color = Color.fromARGB(200, r, g, b);
      }

      final path = Path()
        ..moveTo(p0.dx, p0.dy)
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..close();

      canvas.drawPath(path, bodyFill);
      canvas.drawPath(path, bodyEdge);
    }

    // Draw garment zone boundary lines (silhouette outline)
    _drawZoneBoundaries(canvas, size, project, rotate);
  }

  /// Compute face normal from 3 rotated vertices
  vm.Vector3 _faceNormal(vm.Vector3 a, vm.Vector3 b, vm.Vector3 c) {
    final ab = b - a;
    final ac = c - a;
    return ab.cross(ac)..normalize();
  }

  /// Draw subtle outlines at zone transitions
  void _drawZoneBoundaries(
    Canvas canvas, Size size,
    Offset Function(vm.Vector3) project,
    vm.Vector3 Function(vm.Vector3) rotate,
  ) {
    if (zones.isEmpty) return;
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (final zone in zones) {
      outlinePaint.color = zone.color.withValues(alpha: 0.6);
      // Draw a horizontal ring at the zone's top and bottom Y
      _drawYRing(canvas, project, rotate, zone.yMax, outlinePaint);
      _drawYRing(canvas, project, rotate, zone.yMin, outlinePaint);
    }
  }

  void _drawYRing(
    Canvas canvas,
    Offset Function(vm.Vector3) project,
    vm.Vector3 Function(vm.Vector3) rotate,
    double worldY,
    Paint paint,
  ) {
    const segs = 24;
    // Approximate body radius at this Y level (using ellipse approximation)
    const baseRadius = 15.0;
    final pts = <Offset>[];
    for (int s = 0; s <= segs; s++) {
      final angle = 2 * math.pi * s / segs;
      final xR = baseRadius * math.cos(angle);
      final zR = baseRadius * 0.65 * math.sin(angle);
      final rotV = rotate(vm.Vector3(xR, worldY, zR));
      pts.add(project(rotV));
    }
    if (pts.isEmpty) return;
    final p = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (int i = 1; i < pts.length; i++) p.lineTo(pts[i].dx, pts[i].dy);
    canvas.drawPath(p, paint);
  }

  void _drawNoMesh(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white12..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 60, p);
    final tp = TextPainter(
      text: const TextSpan(text: 'Generate pattern\nto load mannequin',
          style: TextStyle(color: Colors.white30, fontSize: 12)),
      textDirection: TextDirection.ltr, textAlign: TextAlign.center,
    )..layout(maxWidth: 200);
    tp.paint(canvas, Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));
  }

  @override
  bool shouldRepaint(_MannequinPainter o) =>
      o.rotY != rotY || o.rotX != rotX || o.scale != scale ||
      o.shimmerT != shimmerT || o.zones != zones;
}

class _Tri {
  final int a, b, c;
  final double depth;
  final double yWorld;
  const _Tri(this.a, this.b, this.c, this.depth, this.yWorld);
}

// ─── Blueprint Grid ───────────────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()..color = const Color(0xFF6C5CE7).withValues(alpha: 0.05)..strokeWidth = 1;
    final p2 = Paint()..color = const Color(0xFF6C5CE7).withValues(alpha: 0.12)..strokeWidth = 1.5;
    const g = 32.0;
    for (double x = 0; x < size.width; x += g) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), (x % (g * 5) == 0) ? p2 : p1);
    }
    for (double y = 0; y < size.height; y += g) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), (y % (g * 5) == 0) ? p2 : p1);
    }
    // Center cross
    final cx = Paint()..color = const Color(0xFF6C5CE7).withValues(alpha: 0.15)..strokeWidth = 1;
    canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), cx);
    canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), cx);
  }
  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}
