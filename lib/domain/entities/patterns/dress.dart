/// Dress and Jumpsuit patterns — composite components
/// combining Bodice + Skirt/Pants from the reference meta_garment approach.

import '../garment_pattern.dart';
import '../parametric_components.dart';
import 'bodice.dart';
import 'skirt_paneled.dart';
import 'pants.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ─── Shift Dress (sleeveless bodice + straight skirt) ───────────────
class ShiftDressComponent extends Component {
  ShiftDressComponent(String name, BodyMeasurements body) : super(name) {
    final bodice = BodiceComponent('${name}_bodice', body, withSleeves: false);
    final skirt  = Skirt2Component('${name}_skirt', body, lengthScale: 0.65);
    // Offset skirt below bodice (~220px at scale=5, 40cm bodice)
    for (final sub in skirt.getSubcomponents()) {
      (sub as Panel).translation.y += 320;
    }
    subs.addAll([bodice, skirt]);
    stitchingRules.append(
      Interface(bodice.subs[0], (bodice.subs[0] as Panel).edges.edges[0]),
      Interface(skirt.subs[0],  (skirt.subs[0] as Panel).edges.edges[1]),
    );
  }
}

// ─── A-Line Dress ────────────────────────────────────────────────────
class ALineDressComponent extends Component {
  ALineDressComponent(String name, BodyMeasurements body) : super(name) {
    final bodice = BodiceComponent('${name}_bodice', body, withSleeves: false);
    final skirt  = Skirt2Component('${name}_skirt', body, lengthScale: 0.7, flare: 12.0);
    for (final sub in skirt.getSubcomponents()) {
      (sub as Panel).translation.y += 320;
    }
    subs.addAll([bodice, skirt]);
  }
}

// ─── Midi Dress (fitted bodice + pencil-length skirt) ───────────────
class MidiDressComponent extends Component {
  MidiDressComponent(String name, BodyMeasurements body) : super(name) {
    final bodice = BodiceComponent('${name}_bodice', body, withSleeves: false);
    final skirt  = PencilSkirtComponent('${name}_skirt', body, lengthScale: 0.85);
    for (final sub in skirt.getSubcomponents()) {
      (sub as Panel).translation.y += 320;
    }
    subs.addAll([bodice, skirt]);
  }
}

// ─── Maxi Dress ─────────────────────────────────────────────────────
class MaxiDressComponent extends Component {
  MaxiDressComponent(String name, BodyMeasurements body) : super(name) {
    final bodice = BodiceComponent('${name}_bodice', body, withSleeves: false);
    final skirt  = Skirt2Component('${name}_skirt', body, lengthScale: 1.1, flare: 8.0);
    for (final sub in skirt.getSubcomponents()) {
      (sub as Panel).translation.y += 320;
    }
    subs.addAll([bodice, skirt]);
  }
}

// ─── Jumpsuit (bodice + pants) ───────────────────────────────────────
class JumpsuitComponent extends Component {
  JumpsuitComponent(String name, BodyMeasurements body, {bool withSleeves = true}) : super(name) {
    final bodice = BodiceComponent('${name}_bodice', body, withSleeves: withSleeves, sleeveLength: 0.9);
    final pants  = PantsComponent('${name}_pants', body, lengthScale: 1.0);
    for (final sub in pants.getSubcomponents()) {
      (sub as Panel).translation.y += 330;
    }
    subs.addAll([bodice, pants]);
    stitchingRules.append(
      Interface(bodice.subs[0], (bodice.subs[0] as Panel).edges.edges[0]),
      Interface(pants.subs[0],  (pants.subs[0] as Panel).edges.edges[3]),
    );
  }
}

// ─── Builder ─────────────────────────────────────────────────────────
GarmentPattern buildDressPattern({
  required String type,
  required String name,
  required BodyMeasurements body,
}) {
  Component comp;
  switch (type) {
    case 'aline':    comp = ALineDressComponent(name, body);  break;
    case 'midi':     comp = MidiDressComponent(name, body);   break;
    case 'maxi':     comp = MaxiDressComponent(name, body);   break;
    case 'jumpsuit': comp = JumpsuitComponent(name, body);    break;
    case 'jumpsuit_sleeveless': comp = JumpsuitComponent(name, body, withSleeves: false); break;
    default:         comp = ShiftDressComponent(name, body);
  }
  final b = GarmentPatternBuilder();
  comp.assembleInto(b);
  return GarmentPattern(
    id: _uuid.v4(), name: name, type: type,
    createdAt: DateTime.now(), modifiedAt: DateTime.now(),
    points: b.points, lines: b.lines, curves: b.curves, seams: b.seams,
    width: 1400, height: 1600,
  );
}
