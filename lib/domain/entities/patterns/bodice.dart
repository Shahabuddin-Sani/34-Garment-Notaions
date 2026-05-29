import 'dart:math' as math;
import 'package:vector_math/vector_math_64.dart';
import '../garment_pattern.dart';
import '../parametric_components.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class BodiceFrontPanel extends Panel {
  BodiceFrontPanel(String name, BodyMeasurements body, {Vector3? translation3d}) : super(name) {
    const s = 5.0;
    final bust  = body.getMeasurement(BodyMeasurements.bust)  ?? 92.0;
    final waist = body.getMeasurement(BodyMeasurements.waist) ?? 72.0;
    final neck  = body.getMeasurement(BodyMeasurements.neckCircumference) ?? 38.0;
    final shW   = body.getMeasurement(BodyMeasurements.shoulderWidth) ?? 14.5;
    final backW = body.getMeasurement(BodyMeasurements.backWidth) ?? 36.0;

    final frontFrac  = (bust - backW) / 2 / bust;
    final panelWidth = frontFrac * bust;
    final waistQ     = (waist - waist * 0.48) / 2;
    final shTan      = math.tan(20.0 * math.pi / 180.0);
    final shoulderIncl = shTan * panelWidth;
    const length     = 40.0;

    final pw = panelWidth * s;
    final wq = waistQ * s;
    final si = shoulderIncl * s;
    final len = length * s;
    final nw = (neck / 6 + 1.0) * s;
    final nd = (neck / 6 + 2.0) * s;

    final vBot1 = Vector2(0, 0);
    final vBot2 = Vector2(wq, 0);
    final vBust = Vector2(pw, len * 0.55);
    final vSh   = Vector2(shW * s - nw, len + si);
    final vNeck = Vector2(nw, len + si + nd * 0.3);
    final vCFTop= Vector2(0, len + si + nd);

    edges.append(StraightEdge(start: vBot1, end: vBot2, label: 'waist'));
    edges.append(CurveEdge(start: vBot2, end: vBust, controlPoints: [Vector2(pw * 0.6, len * 0.2)], label: 'side'));
    edges.append(StraightEdge(start: vBust, end: vSh, label: 'armhole'));
    edges.append(StraightEdge(start: vSh, end: vNeck, label: 'shoulder'));
    edges.append(CurveEdge(start: vNeck, end: vCFTop, controlPoints: [Vector2(nw * 0.3, len + si + nd * 0.8)], label: 'neckline'));
    edges.append(StraightEdge(start: vCFTop, end: vBot1, label: 'CF'));

    if (translation3d != null) translation = translation3d;
  }
}

class BodiceBackPanel extends Panel {
  BodiceBackPanel(String name, BodyMeasurements body, {Vector3? translation3d}) : super(name) {
    const s = 5.0;
    final backW = body.getMeasurement(BodyMeasurements.backWidth) ?? 36.0;
    final waist = body.getMeasurement(BodyMeasurements.waist) ?? 72.0;
    final neck  = body.getMeasurement(BodyMeasurements.neckCircumference) ?? 38.0;
    final shW   = body.getMeasurement(BodyMeasurements.shoulderWidth) ?? 14.5;

    final panelWidth = backW / 2;
    final waistQ     = waist * 0.48 / 2;
    final shTan      = math.tan(20.0 * math.pi / 180.0);
    final shoulderIncl = shTan * panelWidth;
    const length     = 40.0;

    final pw  = panelWidth * s;
    final wq  = waistQ * s;
    final si  = shoulderIncl * s;
    final len = length * s;
    final nw  = (neck / 6 + 0.5) * s;
    final nd  = 1.5 * s;

    final vBot1 = Vector2(0, 0);
    final vBot2 = Vector2(wq, 0);
    final vBust = Vector2(pw, len * 0.55);
    final vSh   = Vector2(shW * s - nw, len + si);
    final vNeck = Vector2(nw, len + si + nd * 0.5);
    final vCBTop= Vector2(0, len + si + nd);

    edges.append(StraightEdge(start: vBot1, end: vBot2, label: 'waist'));
    edges.append(CurveEdge(start: vBot2, end: vBust, controlPoints: [Vector2(pw * 0.6, len * 0.25)], label: 'side'));
    edges.append(StraightEdge(start: vBust, end: vSh, label: 'armhole'));
    edges.append(StraightEdge(start: vSh, end: vNeck, label: 'shoulder'));
    edges.append(CurveEdge(start: vNeck, end: vCBTop, controlPoints: [Vector2(nw * 0.4, len + si + nd * 0.9)], label: 'back_neck'));
    edges.append(StraightEdge(start: vCBTop, end: vBot1, label: 'CB'));

    if (translation3d != null) translation = translation3d;
  }
}

class SleeveHalfPanel extends Panel {
  SleeveHalfPanel(String name, BodyMeasurements body, {
    required double lengthScale,
    bool isFront = true,
    Vector3? translation3d,
  }) : super(name) {
    const s = 5.0;
    final armLen  = body.getMeasurement(BodyMeasurements.sleeveLength) ?? 62.0;
    final armscye = body.getMeasurement(BodyMeasurements.armscye) ?? 42.0;
    final length  = armLen * lengthScale;
    final openW   = armscye / 4;
    const endW    = 6.5;

    final len = length * s;
    final ow  = openW * s;
    final ew  = endW * s;
    final capH = ow * (isFront ? 0.8 : 1.0);

    final vCapBase  = Vector2(0, 0);
    final vCapTop   = Vector2(ow * 0.3, capH);
    final vBicep    = Vector2(ow, 0);
    final vWristOut = Vector2(ow, len);
    final vWristIn  = Vector2(ow - ew, len);

    edges.append(CurveEdge(start: vCapBase, end: vCapTop, controlPoints: [Vector2(ow * 0.1, capH * 0.3)], label: 'cap_inner'));
    edges.append(CurveEdge(start: vCapTop, end: vBicep, controlPoints: [Vector2(ow * 0.6, capH * 0.6)], label: 'cap_outer'));
    edges.append(StraightEdge(start: vBicep, end: vWristOut, label: 'underarm'));
    edges.append(StraightEdge(start: vWristOut, end: vWristIn, label: 'cuff'));
    edges.append(StraightEdge(start: vWristIn, end: vCapBase, label: 'seam'));

    if (translation3d != null) translation = translation3d;
  }
}

class HoodPanel extends Panel {
  HoodPanel(String name, BodyMeasurements body, {Vector3? translation3d}) : super(name) {
    const s = 5.0;
    final neck  = body.getMeasurement(BodyMeasurements.neckCircumference) ?? 38.0;
    const hoodH = 30.0;
    final hoodW = neck / 4 + 4;
    final hw = hoodW * s;
    final hh = hoodH * s;

    final vBot1 = Vector2(0, 0);
    final vBot2 = Vector2(hw * 0.85, 0);
    final vTop  = Vector2(hw, hh * 0.4);
    final vCrown= Vector2(hw * 0.5, hh);
    final vCF   = Vector2(0, hh * 0.9);

    edges.append(StraightEdge(start: vBot1, end: vBot2, label: 'neck'));
    edges.append(CurveEdge(start: vBot2, end: vTop, controlPoints: [Vector2(hw * 0.95, hh * 0.15)], label: 'face'));
    edges.append(CurveEdge(start: vTop, end: vCrown, controlPoints: [Vector2(hw * 1.05, hh * 0.7)], label: 'crown'));
    edges.append(CurveEdge(start: vCrown, end: vCF, controlPoints: [Vector2(hw * 0.15, hh)], label: 'cf_top'));
    edges.append(StraightEdge(start: vCF, end: vBot1, label: 'CF'));

    if (translation3d != null) translation = translation3d;
  }
}

class BodiceComponent extends Component {
  BodiceComponent(String name, BodyMeasurements body, {
    bool withSleeves = true,
    double sleeveLength = 1.0,
    bool withHood = false,
  }) : super(name) {
    final frontR = BodiceFrontPanel('${name}_front_r', body, translation3d: Vector3(20, 80, 0));
    final backR  = BodiceBackPanel('${name}_back_r',   body, translation3d: Vector3(330, 80, 0));
    subs.addAll([frontR, backR]);

    stitchingRules.append(Interface(frontR, frontR.edges.edges[1]), Interface(backR, backR.edges.edges[1]));
    stitchingRules.append(Interface(frontR, frontR.edges.edges[3]), Interface(backR, backR.edges.edges[3]));

    if (withSleeves) {
      final slF = SleeveHalfPanel('${name}_sl_f', body, lengthScale: sleeveLength, isFront: true,  translation3d: Vector3(640, 80, 0));
      final slB = SleeveHalfPanel('${name}_sl_b', body, lengthScale: sleeveLength, isFront: false, translation3d: Vector3(900, 80, 0));
      subs.addAll([slF, slB]);
      stitchingRules.append(Interface(slF, slF.edges.edges[4]), Interface(slB, slB.edges.edges[4]));
    }

    if (withHood) {
      final hoodR = HoodPanel('${name}_hood_r', body, translation3d: Vector3(20, 520, 0));
      final hoodL = HoodPanel('${name}_hood_l', body, translation3d: Vector3(280, 520, 0));
      subs.addAll([hoodR, hoodL]);
      stitchingRules.append(Interface(hoodR, hoodR.edges.edges[2]), Interface(hoodL, hoodL.edges.edges[2]));
    }
  }
}

GarmentPattern buildBodicePattern({
  required String type,
  required String name,
  required BodyMeasurements body,
}) {
  Component comp;
  switch (type) {
    case 'hoodie':    comp = BodiceComponent(name, body, withHood: true, sleeveLength: 1.0); break;
    case 'sleeveless': comp = BodiceComponent(name, body, withSleeves: false); break;
    case 'short':     comp = BodiceComponent(name, body, withSleeves: true, sleeveLength: 0.45); break;
    default:          comp = BodiceComponent(name, body, withSleeves: true, sleeveLength: 1.0);
  }
  final b = GarmentPatternBuilder();
  comp.assembleInto(b);
  return GarmentPattern(id: _uuid.v4(), name: name, type: type, createdAt: DateTime.now(), modifiedAt: DateTime.now(), points: b.points, lines: b.lines, curves: b.curves, seams: b.seams, width: 1400, height: 1100);
}
