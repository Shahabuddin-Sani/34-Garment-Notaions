/// Dart port of .reference/assets/garment_programs/pants.py
/// Implements PantPanel and full Pants (left+right halves) component.

import 'package:vector_math/vector_math_64.dart';
import '../garment_pattern.dart';
import '../parametric_components.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ─────────────────────────────────────────────────
// PantFrontPanel
// ─────────────────────────────────────────────────
class PantFrontPanel extends Panel {
  PantFrontPanel(String name, BodyMeasurements body, {
    required double length,        // cm
    required double hipDepth,      // cm
    double flare = 0.0,
    Vector3? translation3d,
  }) : super(name) {
    const s = 4.5;
    final hip   = body.getMeasurement(BodyMeasurements.hip) ?? 98.0;
    final waist = body.getMeasurement(BodyMeasurements.waist) ?? 72.0;

    // Quarter measurements
    final hipQ   = (hip - hip * 0.45) / 2; // front hip quarter
    final waistQ = (waist - waist * 0.48) / 2;
    final crotchExt = hipQ * 0.25; // crotch extension
    final hipSideShift = hipQ * 0.08; // hip-to-waist taper on side seam

    // Compute pixel dims
    final hq = hipQ * s;
    final wq = waistQ * s;
    final hd = hipDepth * s;
    final len = length * s;
    final ce  = crotchExt * s;
    final hs  = hipSideShift * s;
    final fl  = flare * s;

    // Vertices (from bottom of leg going clockwise)
    // Bottom seam
    final hemInner = Vector2(0, 0);
    final hemOuter = Vector2(hq + ce - fl, 0);

    // Crotch curve points
    final crotchBottom = Vector2(hq + ce, len * 0.1);
    final crotchTop    = Vector2(hq, hd * 0.55 + len);

    // Hip-line
    final hipOuter = Vector2(hq, len);

    // Waist
    final waistOuter = Vector2(hq - hs, hd + len);
    final waistInner = Vector2(hs + wq - hq + hq, hd + len);  // simplified

    // Inner leg seam point
    final innerKnee = Vector2(fl, len * 0.5);

    // Edges (loop: hem → inner leg → crotch → waist → outer hip → hem outer)
    edges.append(StraightEdge(start: hemInner, end: hemOuter, label: 'bottom'));
    edges.append(StraightEdge(start: hemOuter, end: hipOuter, label: 'side_outer'));
    edges.append(CurveEdge(
      start: hipOuter, end: crotchTop,
      controlPoints: [Vector2(hq + hs * 0.5, hd * 0.5 + len)],
      label: 'hip_curve',
    ));
    edges.append(StraightEdge(start: crotchTop, end: waistOuter, label: 'waist_outer'));
    edges.append(StraightEdge(start: waistOuter, end: waistInner, label: 'waist'));
    // Crotch curve (inner)
    edges.append(CurveEdge(
      start: waistInner, end: crotchBottom,
      controlPoints: [
        Vector2(hq * 0.5, hd * 0.8 + len),
        Vector2(hq + ce * 0.8, len * 0.3),
      ],
      label: 'crotch',
    ));
    edges.append(StraightEdge(start: crotchBottom, end: innerKnee, label: 'inseam_upper'));
    edges.append(StraightEdge(start: innerKnee, end: hemInner, label: 'inseam_lower'));

    if (translation3d != null) translation = translation3d;
  }
}

// ─────────────────────────────────────────────────
// PantBackPanel
// ─────────────────────────────────────────────────
class PantBackPanel extends Panel {
  PantBackPanel(String name, BodyMeasurements body, {
    required double length,
    required double hipDepth,
    double flare = 0.0,
    Vector3? translation3d,
  }) : super(name) {
    const s = 4.5;
    final hip   = body.getMeasurement(BodyMeasurements.hip) ?? 98.0;

    final hipQ      = hip * 0.45 / 2;  // back hip quarter (wider than front)
    final crotchExt = hipQ * 0.42;     // back crotch is wider
    final hipShift  = hipQ * 0.10;
    final fl        = flare * s;

    final hq = hipQ * s;
    final hd = hipDepth * s;
    final len = length * s;
    final ce  = crotchExt * s;
    final hs  = hipShift * s;

    final hemInner  = Vector2(0, 0);
    final hemOuter  = Vector2(hq + ce - fl, 0);
    final crotchPt  = Vector2(hq + ce, len * 0.08);
    final crotchTop = Vector2(hq, hd * 0.5 + len);
    final hipOuter  = Vector2(hq, len);
    final waistOuter= Vector2(hq - hs, hd + len);
    final waistInner= Vector2(hs, hd + len);
    final innerKnee = Vector2(fl, len * 0.5);

    edges.append(StraightEdge(start: hemInner, end: hemOuter, label: 'bottom'));
    edges.append(StraightEdge(start: hemOuter, end: hipOuter, label: 'side_outer'));
    edges.append(CurveEdge(
      start: hipOuter, end: crotchTop,
      controlPoints: [Vector2(hq + hs, hd * 0.5 + len)],
      label: 'hip_curve',
    ));
    edges.append(StraightEdge(start: crotchTop, end: waistOuter, label: 'waist_outer'));
    edges.append(StraightEdge(start: waistOuter, end: waistInner, label: 'waist'));
    edges.append(CurveEdge(
      start: waistInner, end: crotchPt,
      controlPoints: [
        Vector2(hq * 0.4, hd * 0.9 + len),
        Vector2(hq + ce * 0.7, len * 0.2),
      ],
      label: 'crotch',
    ));
    edges.append(StraightEdge(start: crotchPt, end: innerKnee, label: 'inseam_upper'));
    edges.append(StraightEdge(start: innerKnee, end: hemInner, label: 'inseam_lower'));

    if (translation3d != null) translation = translation3d;
  }
}

// ─────────────────────────────────────────────────
// PantsComponent  (mirrors Pants: right + left half)
// ─────────────────────────────────────────────────
class PantsComponent extends Component {
  PantsComponent(String name, BodyMeasurements body, {
    double lengthScale = 1.0,  // 1.0 = full length (~75cm)
    double flare = 0.0,
  }) : super(name) {
    const baseLength = 75.0;  // cm inseam
    const hipDepth   = 24.0;  // cm waist-to-hip

    final length = baseLength * lengthScale;

    // Right half
    final frontR = PantFrontPanel(
      '${name}_front_r', body,
      length: length, hipDepth: hipDepth, flare: flare,
      translation3d: Vector3(20, 50, 0),
    );
    final backR = PantBackPanel(
      '${name}_back_r', body,
      length: length, hipDepth: hipDepth, flare: flare,
      translation3d: Vector3(380, 50, 0),
    );

    subs.add(frontR);
    subs.add(backR);

    // Side & inseam stitches (right)
    stitchingRules.append(
      Interface(frontR, frontR.edges.edges[1]),
      Interface(backR,  backR.edges.edges[1]),
    );
    stitchingRules.append(
      Interface(frontR, frontR.edges.edges[7]),
      Interface(backR,  backR.edges.edges[7]),
    );
  }
}

// ─────────────────────────────────────────────────
// Wide-leg variant
// ─────────────────────────────────────────────────
class WideLegPantsComponent extends PantsComponent {
  WideLegPantsComponent(String name, BodyMeasurements body)
      : super(name, body, flare: 12.0);
}

// ─────────────────────────────────────────────────
// Builder
// ─────────────────────────────────────────────────
GarmentPattern buildPantsPattern({
  required String type,
  required String name,
  required BodyMeasurements body,
  double lengthScale = 1.0,
}) {
  Component comp;
  switch (type) {
    case 'wide':
      comp = WideLegPantsComponent(name, body);
    default:
      comp = PantsComponent(name, body, lengthScale: lengthScale);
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
    width: 1400,
    height: 1200,
  );
}
