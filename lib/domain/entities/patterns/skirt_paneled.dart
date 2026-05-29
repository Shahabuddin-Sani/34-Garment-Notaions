/// Dart port of .reference/assets/garment_programs/skirt_paneled.py
/// Implements Skirt2 (simple 2-panel) and FittedSkirt (pencil skirt)
/// following PyGarment parametric conventions.

import 'dart:math' as math;
import 'package:vector_math/vector_math_64.dart';
import '../garment_pattern.dart';
import '../parametric_components.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ─────────────────────────────────────────────────
// SkirtPanel  (mirrors SkirtPanel in skirt_paneled.py)
// ─────────────────────────────────────────────────
class SkirtFlatPanel extends Panel {
  SkirtFlatPanel(
    String name, {
    required double waistLength,   // cm  (quarter waist or half, depending on caller)
    required double length,        // cm  (hip-to-hem)
    double flare = 0.0,            // cm  extra at each side seam at hem
    Vector3? translation3d,
  }) : super(name) {
    final topWidth = waistLength;
    final lowWidth = topWidth + 2 * flare;
    final xShiftTop = (lowWidth - topWidth) / 2;

    // Scale to pixel space (1 cm = 5 px)
    const s = 5.0;
    final tw = topWidth * s;
    final lw = lowWidth * s;
    final xShift = xShiftTop * s;
    final h = length * s;

    // Vertex loop: bottom-left → top-left → top-right → bottom-right
    final v0 = Vector2(0, 0);           // bottom-left
    final v1 = Vector2(xShift, h);      // top-left
    final v2 = Vector2(xShift + tw, h); // top-right
    final v3 = Vector2(lw, 0);          // bottom-right

    edges.append(StraightEdge(start: v0, end: v1, label: 'side_right'));
    edges.append(StraightEdge(start: v1, end: v2, label: 'waist'));
    edges.append(StraightEdge(start: v2, end: v3, label: 'side_left'));
    edges.append(StraightEdge(start: v3, end: v0, label: 'bottom'));

    if (translation3d != null) translation = translation3d;
  }
}

// ─────────────────────────────────────────────────
// FittedSkirtPanel  (simplified pencil-skirt panel)
// ─────────────────────────────────────────────────
class FittedSkirtPanel extends Panel {
  FittedSkirtPanel(
    String name, {
    required double waistWidth,    // cm quarter measurement
    required double hipWidth,      // cm quarter measurement
    required double hipDepth,      // cm waist-to-hip
    required double length,        // cm hip-to-hem
    Vector3? translation3d,
  }) : super(name) {
    const s = 5.0;
    final ww = waistWidth * s;
    final hw = hipWidth * s;
    final hd = hipDepth * s;
    final len = length * s;

    // hw_shift: side seam angle at waist-to-hip transition
    final hwShift = math.min(hw - ww, hw * 0.15);
    final panelH = hd + len;

    // Vertices
    final vBotLeft  = Vector2(0, 0);                       // bottom-left hem
    final vBotRight = Vector2(hw, 0);                      // bottom-right hem
    final vHipLeft  = Vector2(0, len);                     // hip left
    final vHipRight = Vector2(hw, len);                    // hip right
    final vWaistL   = Vector2(hwShift, panelH);            // waist left
    final vWaistR   = Vector2(hw - hwShift, panelH);       // waist right

    // Side seam with subtle curve at hip
    final cpLeft  = Vector2(-hw * 0.05, len * 0.5);
    final cpRight = Vector2(hw * 1.05, len * 0.5);

    // Bottom
    edges.append(StraightEdge(start: vBotLeft, end: vBotRight, label: 'bottom'));
    // Right side seam (straight)
    edges.append(StraightEdge(start: vBotRight, end: vHipRight, label: 'side_right_lower'));
    // Hip to waist right (curved)
    edges.append(CurveEdge(
        start: vHipRight, end: vWaistR,
        controlPoints: [cpRight], label: 'side_right_upper'));
    // Waist
    edges.append(StraightEdge(start: vWaistR, end: vWaistL, label: 'waist'));
    // Hip to waist left (curved)
    edges.append(CurveEdge(
        start: vWaistL, end: vHipLeft,
        controlPoints: [cpLeft], label: 'side_left_upper'));
    // Left side seam
    edges.append(StraightEdge(start: vHipLeft, end: vBotLeft, label: 'side_left_lower'));

    if (translation3d != null) translation = translation3d;
  }
}

// ─────────────────────────────────────────────────
// Skirt2Component  (mirrors Skirt2)
// ─────────────────────────────────────────────────
class Skirt2Component extends Component {
  Skirt2Component(String name, BodyMeasurements body, {
    double lengthScale = 0.7,   // fraction of ~leg length (default 70cm)
    double flare = 5.0,         // cm flare per side at hem
  }) : super(name) {
    final waist = body.getMeasurement(BodyMeasurements.waist) ?? 72.0;
    final hip   = body.getMeasurement(BodyMeasurements.hip)   ?? 98.0;

    // Front = waist minus back proportion
    const backRatio = 0.48; // back panel ~48% of waist
    final frontWaist = waist * (1 - backRatio) / 2; // quarter of front
    final backWaist  = waist * backRatio / 2;
    final hipQ       = hip / 4;
    const hipDepth   = 20.0; // cm standard
    final length     = lengthScale * 70.0;  // ~leg length ~70cm

    final frontPanel = SkirtFlatPanel(
      '${name}_front',
      waistLength: frontWaist + (hipQ - frontWaist) * 0.3,
      length: length + hipDepth,
      flare: flare,
      translation3d: Vector3(20, 100, 0),
    );

    final backPanel = SkirtFlatPanel(
      '${name}_back',
      waistLength: backWaist + (hipQ - backWaist) * 0.3,
      length: length + hipDepth,
      flare: flare,
      translation3d: Vector3(320, 100, 0),
    );

    subs.add(frontPanel);
    subs.add(backPanel);

    // Stitch side seams
    stitchingRules.append(
      Interface(frontPanel, frontPanel.edges.edges[0]),
      Interface(backPanel, backPanel.edges.edges[0]),
    );
    stitchingRules.append(
      Interface(frontPanel, frontPanel.edges.edges[2]),
      Interface(backPanel, backPanel.edges.edges[2]),
    );
  }
}

// ─────────────────────────────────────────────────
// PencilSkirtComponent  (mirrors PencilSkirt)
// ─────────────────────────────────────────────────
class PencilSkirtComponent extends Component {
  PencilSkirtComponent(String name, BodyMeasurements body, {
    double lengthScale = 0.65,
  }) : super(name) {
    final waist = body.getMeasurement(BodyMeasurements.waist) ?? 72.0;
    final hip   = body.getMeasurement(BodyMeasurements.hip)   ?? 98.0;
    const hipDepth = 20.0;
    final length = lengthScale * 70.0;

    final frontPanel = FittedSkirtPanel(
      '${name}_front',
      waistWidth: (waist - waist * 0.48) / 2,
      hipWidth: (hip - hip * 0.45) / 2,
      hipDepth: hipDepth,
      length: length,
      translation3d: Vector3(20, 50, 0),
    );

    final backPanel = FittedSkirtPanel(
      '${name}_back',
      waistWidth: waist * 0.48 / 2,
      hipWidth: hip * 0.45 / 2,
      hipDepth: hipDepth,
      length: length,
      translation3d: Vector3(330, 50, 0),
    );

    subs.add(frontPanel);
    subs.add(backPanel);

    // Side seam stitches
    stitchingRules.append(
      Interface(frontPanel, frontPanel.edges.edges[1]),
      Interface(backPanel, backPanel.edges.edges[5]),
    );
    stitchingRules.append(
      Interface(frontPanel, frontPanel.edges.edges[5]),
      Interface(backPanel, backPanel.edges.edges[1]),
    );
  }
}

// ─────────────────────────────────────────────────
// CircleSkirtComponent (quarter panel, 4× symmetric)
// ─────────────────────────────────────────────────
class CircleSkirtPanel extends Panel {
  CircleSkirtPanel(String name, {
    required double waistRadius,  // cm
    required double hemRadius,    // cm
    Vector3? translation3d,
  }) : super(name) {
    const s = 4.0; // slightly smaller scale for the large circle
    final r = waistRadius * s;
    final R = hemRadius * s;
    const k = 0.5522847498; // bezier constant for 90° arc

    // Quarter arc points
    final wStart = Vector2(r, 0);
    final wEnd   = Vector2(0, r);
    final hStart = Vector2(R, 0);
    final hEnd   = Vector2(0, R);

    // Waist arc
    edges.append(CurveEdge(
      start: wStart, end: wEnd,
      controlPoints: [Vector2(r, r * k), Vector2(r * k, r)],
      label: 'waist',
    ));
    // Left straight (center back seam)
    edges.append(StraightEdge(start: wEnd, end: hEnd, label: 'side_left'));
    // Hem arc (reversed)
    edges.append(CurveEdge(
      start: hEnd, end: hStart,
      controlPoints: [Vector2(R * k, R), Vector2(R, R * k)],
      label: 'hem',
    ));
    // Right straight (center front seam)
    edges.append(StraightEdge(start: hStart, end: wStart, label: 'side_right'));

    if (translation3d != null) translation = translation3d;
  }
}

class CircleSkirtComponent extends Component {
  CircleSkirtComponent(String name, BodyMeasurements body, {
    double lengthCm = 60.0,
  }) : super(name) {
    final waist = body.getMeasurement(BodyMeasurements.waist) ?? 72.0;
    // Full circle: 2πr = waist  =>  r = waist/(2π)
    final r = waist / (2 * math.pi);
    final R = r + lengthCm;

    // 4 quarter panels placed side-by-side
    for (int i = 0; i < 4; i++) {
      final panel = CircleSkirtPanel(
        '${name}_q${i + 1}',
        waistRadius: r,
        hemRadius: R,
        translation3d: Vector3(20.0 + i * 280, 50, 0),
      );
      subs.add(panel);
    }

    // Stitch adjacent panels (side seams)
    for (int i = 0; i < 3; i++) {
      final a = subs[i] as Panel;
      final b = subs[i + 1] as Panel;
      stitchingRules.append(
        Interface(a, a.edges.edges[0]),
        Interface(b, b.edges.edges[3]),
      );
    }
  }
}

/// Top-level builder helper
GarmentPattern buildSkirtPattern({
  required String type,
  required String name,
  required BodyMeasurements body,
  double lengthScale = 0.7,
}) {
  Component comp;
  switch (type) {
    case 'pencil':
      comp = PencilSkirtComponent(name, body, lengthScale: lengthScale);
    case 'circle':
      comp = CircleSkirtComponent(name, body, lengthCm: lengthScale * 70.0);
    default:
      comp = Skirt2Component(name, body, lengthScale: lengthScale);
  }

  final builder = GarmentPatternBuilder();
  comp.assembleInto(builder);

  return GarmentPattern(
    id: _uuid.v4(),
    name: name,
    type: type,
    createdAt: DateTime.now(),
    modifiedAt: DateTime.now(),
    points: builder.points,
    lines: builder.lines,
    curves: builder.curves,
    seams: builder.seams,
    width: 1200,
    height: 900,
  );
}
