import 'package:vector_math/vector_math_64.dart';
import 'garment_pattern.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

abstract class Edge {
  Vector2 start;
  Vector2 end;
  String label;
  int geometricId = 0;

  Edge({required this.start, required this.end, this.label = ''});

  double get length;
  
  Vector2 get midpoint => (start + end) * 0.5;

  Edge reverse();

  void translate(Vector2 delta) {
    start += delta;
    end += delta;
  }

  // Returns list of items to add to GarmentPattern
  List<dynamic> assembly(String edgeIdPrefix);
}

class StraightEdge extends Edge {
  StraightEdge({required super.start, required super.end, super.label});

  @override
  double get length => start.distanceTo(end);

  @override
  Edge reverse() {
    final temp = start;
    start = end;
    end = temp;
    return this;
  }

  @override
  List<dynamic> assembly(String edgeIdPrefix) {
    final id = '$edgeIdPrefix-edge-$geometricId';
    return [
      PatternPoint(x: start.x, y: start.y),
      PatternPoint(x: end.x, y: end.y),
      PatternLine(
        edgeId: id,
        start: PatternPoint(x: start.x, y: start.y),
        end: PatternPoint(x: end.x, y: end.y),
        type: 'cut',
        types: ['cut'],
      )
    ];
  }
}

class CurveEdge extends Edge {
  List<Vector2> controlPoints;

  CurveEdge({
    required super.start,
    required super.end,
    required this.controlPoints,
    super.label,
  });

  @override
  double get length {
    // Basic approximation for now
    double dist = 0;
    Vector2 prev = start;
    for (var cp in controlPoints) {
      dist += prev.distanceTo(cp);
      prev = cp;
    }
    dist += prev.distanceTo(end);
    return dist;
  }

  @override
  Edge reverse() {
    final temp = start;
    start = end;
    end = temp;
    controlPoints = controlPoints.reversed.toList();
    return this;
  }

  @override
  void translate(Vector2 delta) {
    super.translate(delta);
    for (int i = 0; i < controlPoints.length; i++) {
      controlPoints[i] += delta;
    }
  }

  @override
  List<dynamic> assembly(String edgeIdPrefix) {
    final id = '$edgeIdPrefix-edge-$geometricId';
    final points = [
      PatternPoint(x: start.x, y: start.y),
      PatternPoint(x: end.x, y: end.y)
    ];
    for (var cp in controlPoints) {
      points.add(PatternPoint(x: cp.x, y: cp.y));
    }

    final control1 = controlPoints.isNotEmpty ? controlPoints[0] : start;
    final control2 = controlPoints.length > 1 ? controlPoints[1] : null;

    final curve = PatternCurve(
      edgeId: id,
      start: PatternPoint(x: start.x, y: start.y),
      control1: PatternPoint(x: control1.x, y: control1.y),
      control2: control2 != null ? PatternPoint(x: control2.x, y: control2.y) : null,
      end: PatternPoint(x: end.x, y: end.y),
      types: ['cut'],
    );

    return [...points, curve];
  }
}

class EdgeSequence {
  List<Edge> edges = [];

  EdgeSequence([List<Edge>? initial]) {
    if (initial != null) {
      edges.addAll(initial);
    }
  }

  void append(Edge edge) {
    edges.add(edge);
  }

  void reverse() {
    edges = edges.reversed.map((e) => e.reverse()).toList();
  }

  double get length => edges.fold(0.0, (sum, e) => sum + e.length);

  List<Vector2> get verts {
    List<Vector2> vs = [];
    if (edges.isEmpty) return vs;
    vs.add(edges.first.start);
    for (var e in edges) {
      if (e.start != vs.last) {
        vs.add(e.start);
      }
      vs.add(e.end);
    }
    if (vs.isNotEmpty && vs.first == vs.last) {
      vs.removeLast();
    }
    return vs;
  }
}

class Interface {
  final BaseComponent component;
  final Edge edge;
  Interface(this.component, this.edge);
}

class Stitches {
  List<GarmentSeam> rules = [];

  void append(Interface i1, Interface i2) {
    // In actual implementation, we'd ensure edge IDs are assigned correctly
    rules.add(GarmentSeam(
      sourceEdgeId: '${i1.component.name}-edge-${i1.edge.geometricId}',
      targetEdgeId: '${i2.component.name}-edge-${i2.edge.geometricId}',
      seamAllowance: 1.5,
      stitchType: 'plain'
    ));
  }
}

abstract class BaseComponent {
  String name;
  bool verbose;
  Map<String, Interface> interfaces = {};
  Stitches stitchingRules = Stitches();

  BaseComponent(this.name, {this.verbose = false});

  Vector3 pivot3D() => Vector3.zero();
  
  BaseComponent translateBy(Vector3 delta);
  
  void assembleInto(GarmentPatternBuilder builder);
}

class Panel extends BaseComponent {
  String label;
  Vector3 translation = Vector3.zero();
  // Simplified rotation using Euler angles for now
  Vector3 rotationEuler = Vector3.zero(); 
  EdgeSequence edges = EdgeSequence();

  Panel(super.name, {this.label = '', super.verbose});

  @override
  Vector3 pivot3D() => translation.clone();

  @override
  BaseComponent translateBy(Vector3 delta) {
    translation += delta;
    return this;
  }

  void setPivot(Vector2 point2d, {bool replicatePlacement = false}) {
    if (replicatePlacement) {
      // update translation logic here
    }
    for (var v in edges.verts) {
      v.x -= point2d.x;
      v.y -= point2d.y;
    }
  }

  @override
  void assembleInto(GarmentPatternBuilder builder) {
    for (int i = 0; i < edges.edges.length; i++) {
      edges.edges[i].geometricId = i;
      final parts = edges.edges[i].assembly(name);
      for (var part in parts) {
        if (part is PatternPoint) {
          // Translate point based on panel translation (in 2D space for now)
          builder.points.add(PatternPoint(
            id: part.id,
            x: part.x + translation.x,
            y: part.y + translation.y,
            label: part.label
          ));
        } else if (part is PatternLine) {
          builder.lines.add(part.copyWith(
            start: PatternPoint(x: part.start.x + translation.x, y: part.start.y + translation.y),
            end: PatternPoint(x: part.end.x + translation.x, y: part.end.y + translation.y),
          ));
        } else if (part is PatternCurve) {
          builder.curves.add(part.copyWith(
            start: PatternPoint(x: part.start.x + translation.x, y: part.start.y + translation.y),
            end: PatternPoint(x: part.end.x + translation.x, y: part.end.y + translation.y),
            control1: PatternPoint(x: part.control1.x + translation.x, y: part.control1.y + translation.y),
            control2: part.control2 != null ? PatternPoint(x: part.control2!.x + translation.x, y: part.control2!.y + translation.y) : null,
          ));
        }
      }
    }
    builder.seams.addAll(stitchingRules.rules);
  }
}

class Component extends BaseComponent {
  List<BaseComponent> subs = [];

  Component(super.name, {super.verbose});

  @override
  BaseComponent translateBy(Vector3 delta) {
    for (var sub in getSubcomponents()) {
      sub.translateBy(delta);
    }
    return this;
  }

  List<BaseComponent> getSubcomponents() {
    return subs;
  }

  @override
  void assembleInto(GarmentPatternBuilder builder) {
    for (var sub in getSubcomponents()) {
      sub.assembleInto(builder);
    }
    builder.seams.addAll(stitchingRules.rules);
  }

  GarmentPattern buildPattern({required String type, required String name}) {
    final builder = GarmentPatternBuilder();
    assembleInto(builder);
    
    // Deduplicate points
    final uniquePoints = <PatternPoint>{};
    uniquePoints.addAll(builder.points);
    
    return GarmentPattern(
      id: uuid.v4(),
      name: name,
      type: type,
      createdAt: DateTime.now(),
      modifiedAt: DateTime.now(),
      points: uniquePoints.toList(),
      lines: builder.lines,
      curves: builder.curves,
      seams: builder.seams,
    );
  }
}

class GarmentPatternBuilder {
  List<PatternPoint> points = [];
  List<PatternLine> lines = [];
  List<PatternCurve> curves = [];
  List<GarmentSeam> seams = [];
}
