/// Parametric mannequin mesh generator.
/// Produces a stylised female/neutral torso + legs mesh
/// based on BodyMeasurements, matching the reference dataset body model.

import 'dart:math' as math;
import 'package:vector_math/vector_math_64.dart';
import 'mannequin_mesh.dart';
import 'garment_pattern.dart';

class MannequinGenerator {
  /// Generates a complete parametric mannequin from measurements.
  static MannequinMesh generate(BodyMeasurements m, [String garmentType = '']) {
    final bust   = m.getMeasurement(BodyMeasurements.bust)   ?? 92.0;
    final waist  = m.getMeasurement(BodyMeasurements.waist)  ?? 72.0;
    final hip    = m.getMeasurement(BodyMeasurements.hip)    ?? 98.0;

    double totalH = 170.0; // default adult female
    double chestWScale = 1.0;
    double chestDScale = 1.0;
    double hipWScale = 1.0;
    
    final lower = garmentType.toLowerCase();
    bool isChild = lower.contains('infant') || lower.contains('boy') || lower.contains('girl') || lower.contains('miniature') || lower.contains('romper') || lower.contains('fotua') || lower.contains('lehenga');
    bool isMale = lower.contains('men') || lower.contains('panjabi') || lower.contains('pajama') || lower.contains('lungi') || lower.contains('sherwani') || lower.contains('formal shirt') || lower.contains('polo') || lower.contains('trousers') || lower.contains('jeans') || lower.contains('t-shirt');

    if (isChild) {
      totalH = lower.contains('infant') ? 80.0 : 130.0;
      chestWScale = 0.9;
      chestDScale = 0.8;
      hipWScale = 0.85;
    } else if (isMale) {
      totalH = 178.0;
      chestWScale = 1.1; // broader shoulders/chest
      chestDScale = 0.95; // flatter chest
      hipWScale = 0.85; // narrower hips
    }

    // Body is modelled as a stack of ellipse-cross-section rings.
    // Each "slice" is defined by: y-offset, x-radius (front-back), z-radius (side).
    // We use 16 vertical segments, each with 16 angular steps.
    const int sectors = 16;

    // Slice definitions: [y_frac, x_rad_cm, z_rad_cm]
    // y_frac = fraction of totalH from ground up
    final slices = <List<double>>[
      [0.00, 10.0, 9.0],   // ankles
      [0.05, 11.5, 10.5],  // calves
      [0.15, 13.0, 12.0],  // mid-calf
      [0.25, 14.5, 13.5],  // knee
      [0.35, 16.0, 15.0],  // lower thigh
      [0.45, (hip / (2 * math.pi) * 1.2) * hipWScale, (hip / (2 * math.pi)) * hipWScale],   // hip
      [0.52, ((hip + waist) / (4 * math.pi)) * hipWScale, ((hip + waist) / (4 * math.pi) * 0.9) * hipWScale],
      [0.58, waist / (2 * math.pi) * 1.05, waist / (2 * math.pi)], // waist
      [0.65, (waist + bust) / (4 * math.pi), (waist + bust) / (4 * math.pi) * 0.95],
      [0.70, (bust / (2 * math.pi) * 1.1) * chestWScale, (bust / (2 * math.pi)) * chestDScale],  // bust
      [0.76, (bust / (2 * math.pi) * 1.05) * chestWScale, (bust / (2 * math.pi) * 0.9) * chestDScale],
      [0.80, ((bust * 0.85) / (2 * math.pi)) * chestWScale, ((bust * 0.85) / (2 * math.pi) * 0.88) * chestDScale], // chest
      [0.84, 8.0, 7.0],   // neck base
      [0.87, 7.0, 6.0],   // lower neck
      [0.90, 6.5, 5.5],   // mid neck
      [0.92, 7.0, 6.0],   // upper neck / chin
      [0.94, 9.0, 9.0],   // head lower
      [0.96, 10.5, 10.5], // head mid
      [0.98, 10.0, 10.0], // head upper
      [1.00, 8.0, 8.0],   // crown
    ];

    final vertices  = <Vector3>[];
    final normals   = <Vector3>[];
    final indices   = <int>[];

    final int ringCount = slices.length;

    for (int r = 0; r < ringCount; r++) {
      final yFrac  = slices[r][0];
      final xRad   = slices[r][1];
      final zRad   = slices[r][2];
      final y      = (yFrac - 0.5) * totalH;  // centre at y=0

      for (int s = 0; s < sectors; s++) {
        final angle = 2.0 * math.pi * s / sectors;
        final x = xRad * math.cos(angle);
        final z = zRad * math.sin(angle);
        vertices.add(Vector3(x, y, z));

        // Approximate outward normal
        final nx = math.cos(angle) / xRad;
        final nz = math.sin(angle) / zRad;
        final nLen = math.sqrt(nx * nx + nz * nz);
        normals.add(Vector3(nx / nLen, 0, nz / nLen));
      }
    }

    // Build quad-strip triangles between adjacent rings
    for (int r = 0; r < ringCount - 1; r++) {
      for (int s = 0; s < sectors; s++) {
        final next = (s + 1) % sectors;
        final tl = r * sectors + s;
        final tr = r * sectors + next;
        final bl = (r + 1) * sectors + s;
        final br = (r + 1) * sectors + next;
        // Two triangles per quad
        indices.addAll([tl, bl, br, tl, br, tr]);
      }
    }

    return MannequinMesh(vertices: vertices, indices: indices, normals: normals);
  }

  /// Parses an OBJ file format string into a MannequinMesh.
  static MannequinMesh parseObj(String objContent) {
    final vertices = <Vector3>[];
    final indices = <int>[];
    
    // OBJ indices are 1-based, we need 0-based
    final lines = objContent.split('\n');
    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      
      final parts = line.split(RegExp(r'\s+'));
      if (parts.isEmpty) continue;
      
      if (parts[0] == 'v' && parts.length >= 4) {
        // Vertex position
        vertices.add(Vector3(
          double.parse(parts[1]),
          double.parse(parts[2]),
          double.parse(parts[3])
        ));
      } else if (parts[0] == 'f' && parts.length >= 4) {
        // Face (assumes triangles)
        // Format can be v, v/vt, v/vt/vn
        for (int i = 1; i <= 3; i++) {
          final vIdxStr = parts[i].split('/')[0];
          final vIdx = int.parse(vIdxStr) - 1;
          indices.add(vIdx);
        }
        
        // If it's a quad or more, triangulate as a fan
        for (int i = 4; i < parts.length; i++) {
          final v1 = int.parse(parts[1].split('/')[0]) - 1;
          final vPrev = int.parse(parts[i - 1].split('/')[0]) - 1;
          final vCurr = int.parse(parts[i].split('/')[0]) - 1;
          indices.addAll([v1, vPrev, vCurr]);
        }
      }
    }

    if (vertices.isNotEmpty) {
      double minY = vertices[0].y;
      double maxY = vertices[0].y;
      for (final v in vertices) {
        if (v.y < minY) minY = v.y;
        if (v.y > maxY) maxY = v.y;
      }
      
      final heightMeters = maxY - minY;
      // If the mesh is ~1.5 - 2.0 tall, it's in meters. Scale to cm.
      final objScale = heightMeters < 5.0 ? 100.0 : 1.0; 
      final midY = (minY + maxY) / 2.0;

      for (int i = 0; i < vertices.length; i++) {
        final v = vertices[i];
        vertices[i] = Vector3(v.x * objScale, (v.y - midY) * objScale, v.z * objScale);
      }
    }

    return MannequinMesh(vertices: vertices, indices: indices, normals: null);
  }
}
