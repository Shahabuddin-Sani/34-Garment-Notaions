import 'package:equatable/equatable.dart';

/// Body measurement specification for pattern generation
class BodyMeasurements extends Equatable {
  final String name;
  final Map<String, double> measurements;

  // Static identifiers (Keys)
  static const String bust = 'bust';
  static const String waist = 'waist';
  static const String hip = 'hip';
  static const String shoulderWidth = 'shoulderWidth';
  static const String backWidth = 'backWidth';
  static const String armscye = 'armscye';
  static const String sleeveLength = 'sleeveLength';
  static const String neckCircumference = 'neckCircumference';

  const BodyMeasurements({
    required this.name,
    this.measurements = const {
      'bust': 92.0,
      'waist': 72.0,
      'hip': 98.0,
      'shoulderWidth': 14.5,
      'backWidth': 36.0,
      'armscye': 42.0,
      'sleeveLength': 62.0,
      'neckCircumference': 36.0,
    },
  });

  double? getMeasurement(String key) => measurements[key];

  BodyMeasurements copyWith({
    String? name,
    Map<String, double>? measurements,
  }) {
    return BodyMeasurements(
      name: name ?? this.name,
      measurements: measurements ?? this.measurements,
    );
  }

  @override
  List<Object?> get props => [name, measurements];
}

/// Represents a point in 2D space
class PatternPoint extends Equatable {
  final String id;
  final double x;
  final double y;
  final String? label;

  const PatternPoint({
    this.id = '', // Optional in constructor for drafting convenience
    required this.x,
    required this.y,
    this.label,
  });

  PatternPoint copyWith({
    String? id,
    double? x,
    double? y,
    String? label,
  }) {
    return PatternPoint(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      label: label ?? this.label,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'x': x,
    'y': y,
    if (label != null) 'label': label,
  };

  factory PatternPoint.fromJson(Map<String, dynamic> json) => PatternPoint(
    id: json['id'] as String? ?? '',
    x: (json['x'] as num).toDouble(),
    y: (json['y'] as num).toDouble(),
    label: json['label'] as String?,
  );

  @override
  List<Object?> get props => [id, x, y, label];
}

/// Represents a line segment in the pattern
class PatternLine extends Equatable {
  final String? edgeId;
  final PatternPoint start;
  final PatternPoint end;
  final String type; // legacy single type
  final List<String> types; // 'solid', 'dashed', 'construction', 'stitch', 'cut', 'fold'
  final double strokeWidth;

  const PatternLine({
    required this.start,
    required this.end,
    this.edgeId,
    this.type = 'solid',
    this.types = const ['solid'],
    this.strokeWidth = 1.0,
  });

  PatternLine copyWith({
    String? edgeId,
    PatternPoint? start,
    PatternPoint? end,
    String? type,
    List<String>? types,
    double? strokeWidth,
  }) {
    return PatternLine(
      edgeId: edgeId ?? this.edgeId,
      start: start ?? this.start,
      end: end ?? this.end,
      type: type ?? this.type,
      types: types ?? this.types,
      strokeWidth: strokeWidth ?? this.strokeWidth,
    );
  }

  @override
  List<Object?> get props => [edgeId, start, end, type, types, strokeWidth];
}

/// Represents a bezier curve (Quadratic or Cubic)
class PatternCurve extends Equatable {
  final String? edgeId;
  final PatternPoint start;
  final PatternPoint control1;
  final PatternPoint? control2; // Null for quadratic, non-null for cubic
  final PatternPoint end;
  final List<String> types;
  final double strokeWidth;

  const PatternCurve({
    required this.start,
    required this.control1,
    this.control2,
    required this.end,
    this.edgeId,
    this.types = const ['solid'],
    this.strokeWidth = 1.0,
  });

  PatternCurve copyWith({
    String? edgeId,
    PatternPoint? start,
    PatternPoint? control1,
    PatternPoint? control2,
    PatternPoint? end,
    List<String>? types,
    double? strokeWidth,
  }) {
    return PatternCurve(
      edgeId: edgeId ?? this.edgeId,
      start: start ?? this.start,
      control1: control1 ?? this.control1,
      control2: control2 ?? this.control2,
      end: end ?? this.end,
      types: types ?? this.types,
      strokeWidth: strokeWidth ?? this.strokeWidth,
    );
  }

  @override
  List<Object?> get props => [edgeId, start, control1, control2, end, types, strokeWidth];
}

/// A line representing symmetry
class SymmetryAxis extends Equatable {
  final PatternPoint start;
  final PatternPoint end;
  final String label;

  const SymmetryAxis({
    required this.start,
    required this.end,
    this.label = 'CF',
  });

  @override
  List<Object?> get props => [start, end, label];
}

/// Represents a notch along a pattern edge
class PatternNotch extends Equatable {
  final PatternPoint position;
  final double angle; // in radians
  final double length;

  const PatternNotch({
    required this.position,
    required this.angle,
    this.length = 10.0,
  });

  @override
  List<Object?> get props => [position, angle, length];
}

/// A line indicating fabric grain orientation
class Grainline extends Equatable {
  final PatternPoint start;
  final PatternPoint end;
  final String label;

  const Grainline({
    required this.start,
    required this.end,
    this.label = 'GRAINLINE',
  });

  @override
  List<Object?> get props => [start, end, label];
}

/// A measurement annotation on the pattern
class PatternMeasurement extends Equatable {
  final String label;
  final double value;
  final String unit;
  final PatternPoint position;

  const PatternMeasurement({
    required this.label,
    required this.value,
    required this.position,
    this.unit = 'cm',
  });

  @override
  List<Object?> get props => [label, value, position, unit];
}

/// Represents a topological seam linking two edges
class GarmentSeam extends Equatable {
  final String sourceEdgeId;
  final String targetEdgeId;
  final double seamAllowance;
  final String stitchType; // 'plain', 'french', 'overlock'

  const GarmentSeam({
    required this.sourceEdgeId,
    required this.targetEdgeId,
    this.seamAllowance = 1.5,
    this.stitchType = 'plain',
  });

  Map<String, dynamic> toJson() => {
    'sourceEdgeId': sourceEdgeId,
    'targetEdgeId': targetEdgeId,
    'seamAllowance': seamAllowance,
    'stitchType': stitchType,
  };

  @override
  List<Object?> get props => [sourceEdgeId, targetEdgeId, seamAllowance, stitchType];
}

/// Top-level pattern drafting entity
class GarmentPattern extends Equatable {
  final String id;
  final String name;
  final String type;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final List<PatternPoint> points;
  final List<PatternLine> lines;
  final List<PatternCurve> curves;
  final List<GarmentSeam> seams;
  final List<PatternMeasurement> measurements;
  final List<PatternNotch> notches;
  final Grainline? grainline;
  final SymmetryAxis? symmetryAxis;
  final Map<String, dynamic> metadata;
  final double width;
  final double height;
  final double globalSeamAllowance;

  const GarmentPattern({
    required this.id,
    required this.name,
    required this.type,
    required this.createdAt,
    required this.modifiedAt,
    this.points = const [],
    this.lines = const [],
    this.curves = const [],
    this.seams = const [],
    this.measurements = const [],
    this.notches = const [],
    this.grainline,
    this.symmetryAxis,
    this.metadata = const {},
    this.width = 1000,
    this.height = 1000,
    this.globalSeamAllowance = 1.5,
  });

  GarmentPattern copyWith({
    String? id,
    String? name,
    String? type,
    DateTime? createdAt,
    DateTime? modifiedAt,
    List<PatternPoint>? points,
    List<PatternLine>? lines,
    List<PatternCurve>? curves,
    List<GarmentSeam>? seams,
    List<PatternMeasurement>? measurements,
    List<PatternNotch>? notches,
    Grainline? grainline,
    SymmetryAxis? symmetryAxis,
    bool clearSymmetryAxis = false,
    Map<String, dynamic>? metadata,
    double? width,
    double? height,
    double? globalSeamAllowance,
  }) {
    return GarmentPattern(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      points: points ?? this.points,
      lines: lines ?? this.lines,
      curves: curves ?? this.curves,
      seams: seams ?? this.seams,
      measurements: measurements ?? this.measurements,
      notches: notches ?? this.notches,
      grainline: grainline ?? this.grainline,
      symmetryAxis: clearSymmetryAxis ? null : (symmetryAxis ?? this.symmetryAxis),
      metadata: metadata ?? this.metadata,
      width: width ?? this.width,
      height: height ?? this.height,
      globalSeamAllowance: globalSeamAllowance ?? this.globalSeamAllowance,
    );
  }

  @override
  List<Object?> get props => [
    id, name, type, createdAt, modifiedAt, points, lines, curves,
    seams, measurements, notches, grainline, symmetryAxis, metadata,
    width, height, globalSeamAllowance
  ];
}
