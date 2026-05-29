import 'package:vector_math/vector_math_64.dart';
import '../garment_pattern.dart';
import '../parametric_components.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ─────────────────────────────────────────────────
// TeeFrontPanel
// ─────────────────────────────────────────────────
class TeeFrontPanel extends Panel {
  TeeFrontPanel(String name, BodyMeasurements body, {
    Vector3? translation3d,
  }) : super(name) {
    const s = 4.5;
    final bust = body.getMeasurement(BodyMeasurements.bust) ?? 96.0;
    final backWidth = body.getMeasurement(BodyMeasurements.backWidth) ?? 38.0;

    // Dimensions
    final W = (bust + 10.0) / 2 * s; // Half circumference + ease
    final L = 70.0 * s; // Length
    final SW = backWidth * s; // Shoulder width
    final NW = 18.0 * s; // Neck width
    final SD = 4.0 * s; // Shoulder drop
    final AD = 22.0 * s; // Armhole depth
    final NDF = 9.0 * s; // Neck drop front

    // Points
    final hemL = Vector2(-W / 2, 0);
    final hemR = Vector2(W / 2, 0);
    final armBottomR = Vector2(W / 2, L - AD);
    final armBottomL = Vector2(-W / 2, L - AD);
    final shoulderOuterR = Vector2(SW / 2, L - SD);
    final shoulderOuterL = Vector2(-SW / 2, L - SD);
    final neckR = Vector2(NW / 2, L);
    final neckL = Vector2(-NW / 2, L);

    // Edges (clockwise from Hem Left)
    edges.append(StraightEdge(start: hemL, end: hemR, label: 'hem'));
    edges.append(StraightEdge(start: hemR, end: armBottomR, label: 'side_r'));
    edges.append(CurveEdge(
      start: armBottomR, end: shoulderOuterR,
      controlPoints: [
        Vector2(W / 2, L - SD - AD * 0.3),
        Vector2(SW / 2 + 2 * s, L - SD - AD * 0.1)
      ],
      label: 'armhole_front_r',
    ));
    edges.append(StraightEdge(start: shoulderOuterR, end: neckR, label: 'shoulder_r'));
    edges.append(CurveEdge(
      start: neckR, end: neckL,
      controlPoints: [
        Vector2(NW / 4, L - NDF * 1.4),
        Vector2(-NW / 4, L - NDF * 1.4)
      ],
      label: 'neck_front',
    ));
    edges.append(StraightEdge(start: neckL, end: shoulderOuterL, label: 'shoulder_l'));
    edges.append(CurveEdge(
      start: shoulderOuterL, end: armBottomL,
      controlPoints: [
        Vector2(-SW / 2 - 2 * s, L - SD - AD * 0.1),
        Vector2(-W / 2, L - SD - AD * 0.3)
      ],
      label: 'armhole_front_l',
    ));
    edges.append(StraightEdge(start: armBottomL, end: hemL, label: 'side_l'));

    if (translation3d != null) translation = translation3d;
  }
}

// ─────────────────────────────────────────────────
// TeeBackPanel
// ─────────────────────────────────────────────────
class TeeBackPanel extends Panel {
  TeeBackPanel(String name, BodyMeasurements body, {
    Vector3? translation3d,
  }) : super(name) {
    const s = 4.5;
    final bust = body.getMeasurement(BodyMeasurements.bust) ?? 96.0;
    final backWidth = body.getMeasurement(BodyMeasurements.backWidth) ?? 38.0;

    // Dimensions
    final W = (bust + 10.0) / 2 * s; 
    final L = 70.0 * s; 
    final SW = backWidth * s; 
    final NW = 18.0 * s; 
    final SD = 4.0 * s; 
    final AD = 22.0 * s; 
    final NDB = 2.5 * s; // Neck drop back

    // Points
    final hemR = Vector2(W / 2, 0);
    final hemL = Vector2(-W / 2, 0);
    final armBottomL = Vector2(-W / 2, L - AD);
    final armBottomR = Vector2(W / 2, L - AD);
    final shoulderOuterL = Vector2(-SW / 2, L - SD);
    final shoulderOuterR = Vector2(SW / 2, L - SD);
    final neckL = Vector2(-NW / 2, L);
    final neckR = Vector2(NW / 2, L);

    // Edges (clockwise from Hem Right)
    edges.append(StraightEdge(start: hemR, end: hemL, label: 'hem'));
    edges.append(StraightEdge(start: hemL, end: armBottomL, label: 'side_l'));
    edges.append(CurveEdge(
      start: armBottomL, end: shoulderOuterL,
      controlPoints: [
        Vector2(-W / 2, L - SD - AD * 0.15),
        Vector2(-SW / 2 - 1 * s, L - SD)
      ],
      label: 'armhole_back_l',
    ));
    edges.append(StraightEdge(start: shoulderOuterL, end: neckL, label: 'shoulder_l'));
    edges.append(CurveEdge(
      start: neckL, end: neckR,
      controlPoints: [
        Vector2(-NW / 4, L - NDB * 1.5),
        Vector2(NW / 4, L - NDB * 1.5)
      ],
      label: 'neck_back',
    ));
    edges.append(StraightEdge(start: neckR, end: shoulderOuterR, label: 'shoulder_r'));
    edges.append(CurveEdge(
      start: shoulderOuterR, end: armBottomR,
      controlPoints: [
        Vector2(SW / 2 + 1 * s, L - SD),
        Vector2(W / 2, L - SD - AD * 0.15)
      ],
      label: 'armhole_back_r',
    ));
    edges.append(StraightEdge(start: armBottomR, end: hemR, label: 'side_r'));

    if (translation3d != null) translation = translation3d;
  }
}

// ─────────────────────────────────────────────────
// TeeSleevePanel
// ─────────────────────────────────────────────────
class TeeSleevePanel extends Panel {
  TeeSleevePanel(String name, BodyMeasurements body, {
    Vector3? translation3d,
  }) : super(name) {
    const s = 4.5;
    final SL = 22.0 * s; // Sleeve length
    final CH = 13.0 * s; // Cap height
    final BW = 38.0 * s; // Bicep width

    final hemL = Vector2(-BW / 2 + 2 * s, 0);
    final hemR = Vector2(BW / 2 - 2 * s, 0);
    final bicepR = Vector2(BW / 2, SL - CH);
    final topC = Vector2(0, SL);
    final bicepL = Vector2(-BW / 2, SL - CH);

    edges.append(StraightEdge(start: hemL, end: hemR, label: 'sleeve_hem'));
    edges.append(StraightEdge(start: hemR, end: bicepR, label: 'sleeve_inseam_r'));
    edges.append(CurveEdge(
      start: bicepR, end: topC,
      controlPoints: [
        Vector2(BW / 3, SL - CH * 0.2),
        Vector2(BW / 8, SL)
      ],
      label: 'cap_back', // assuming right is back for left sleeve, but it's generic
    ));
    edges.append(CurveEdge(
      start: topC, end: bicepL,
      controlPoints: [
        Vector2(-BW / 8, SL),
        Vector2(-BW / 3, SL - CH * 0.2)
      ],
      label: 'cap_front',
    ));
    edges.append(StraightEdge(start: bicepL, end: hemL, label: 'sleeve_inseam_l'));

    if (translation3d != null) translation = translation3d;
  }
}

// ─────────────────────────────────────────────────
// TeePocketPanel
// ─────────────────────────────────────────────────
class TeePocketPanel extends Panel {
  TeePocketPanel(String name, {Vector3? translation3d}) : super(name) {
    const s = 4.5;
    final w = 11.0 * s;
    final h = 13.0 * s;
    final tip = 2.0 * s;

    final p1 = Vector2(w / 2, 0);
    final p2 = Vector2(w, tip);
    final p3 = Vector2(w, h);
    final p4 = Vector2(0, h);
    final p5 = Vector2(0, tip);

    edges.append(StraightEdge(start: p1, end: p2, label: 'bottom_r'));
    edges.append(StraightEdge(start: p2, end: p3, label: 'side_r'));
    edges.append(StraightEdge(start: p3, end: p4, label: 'top'));
    edges.append(StraightEdge(start: p4, end: p5, label: 'side_l'));
    edges.append(StraightEdge(start: p5, end: p1, label: 'bottom_l'));

    if (translation3d != null) translation = translation3d;
  }
}

// ─────────────────────────────────────────────────
// TeeNeckbandPanel
// ─────────────────────────────────────────────────
class TeeNeckbandPanel extends Panel {
  TeeNeckbandPanel(String name, {Vector3? translation3d}) : super(name) {
    const s = 4.5;
    final w = 55.0 * s; // approx neck circumference * 0.9
    final h = 3.0 * s; // folded height * 2? Let's just make it a single flat piece

    final p1 = Vector2(0, 0);
    final p2 = Vector2(w, 0);
    final p3 = Vector2(w, h);
    final p4 = Vector2(0, h);

    edges.append(StraightEdge(start: p1, end: p2, label: 'bottom'));
    edges.append(StraightEdge(start: p2, end: p3, label: 'side_r'));
    edges.append(StraightEdge(start: p3, end: p4, label: 'top'));
    edges.append(StraightEdge(start: p4, end: p1, label: 'side_l'));

    if (translation3d != null) translation = translation3d;
  }
}

// ─────────────────────────────────────────────────
// TeeComponent
// ─────────────────────────────────────────────────
class TeeComponent extends Component {
  TeeComponent(String name, BodyMeasurements body) : super(name) {
    // 1. Front Panel
    final front = TeeFrontPanel('front', body, translation3d: Vector3(300, 100, 0));
    // 2. Back Panel
    final back = TeeBackPanel('back', body, translation3d: Vector3(850, 100, 0));
    // 3. Sleeves
    final sleeveLeft = TeeSleevePanel('sleeveL', body, translation3d: Vector3(100, 200, 0));
    final sleeveRight = TeeSleevePanel('sleeveR', body, translation3d: Vector3(1150, 200, 0));
    // 4. Pocket
    final pocket = TeePocketPanel('pocket', translation3d: Vector3(350, 300, 0));
    // 5. Neckband
    final neckband = TeeNeckbandPanel('neckband', translation3d: Vector3(500, 50, 0));

    subs.addAll([front, back, sleeveLeft, sleeveRight, pocket, neckband]);

    // Stitching Rules
    // Shoulders
    stitchingRules.append(
      Interface(front, front.edges.edges[3]), // shoulder_r
      Interface(back, back.edges.edges[5]), // shoulder_r
    );
    stitchingRules.append(
      Interface(front, front.edges.edges[5]), // shoulder_l
      Interface(back, back.edges.edges[3]), // shoulder_l
    );
    // Side Seams
    stitchingRules.append(
      Interface(front, front.edges.edges[1]), // side_r
      Interface(back, back.edges.edges[7]), // side_r (wait, let's trace carefully)
    );
    stitchingRules.append(
      Interface(front, front.edges.edges[7]), // side_l
      Interface(back, back.edges.edges[1]), // side_l
    );
    // Left Sleeve
    stitchingRules.append(
      Interface(sleeveLeft, sleeveLeft.edges.edges[3]), // cap_front
      Interface(front, front.edges.edges[6]), // armhole_front_l
    );
    stitchingRules.append(
      Interface(sleeveLeft, sleeveLeft.edges.edges[2]), // cap_back
      Interface(back, back.edges.edges[2]), // armhole_back_l
    );
    // Right Sleeve
    stitchingRules.append(
      Interface(sleeveRight, sleeveRight.edges.edges[3]), // cap_front
      Interface(front, front.edges.edges[2]), // armhole_front_r
    );
    stitchingRules.append(
      Interface(sleeveRight, sleeveRight.edges.edges[2]), // cap_back
      Interface(back, back.edges.edges[6]), // armhole_back_r
    );
  }
}

// ─────────────────────────────────────────────────
// Builder
// ─────────────────────────────────────────────────
GarmentPattern buildTeePattern({
  required String type,
  required String name,
  required BodyMeasurements body,
}) {
  final comp = TeeComponent(name, body);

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
    width: 1500,
    height: 800,
  );
}
