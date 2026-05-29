import '../../domain/entities/garment_pattern.dart';
import '../logging/app_logger.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/patterns/tee.dart';
import '../../domain/entities/patterns/bodice.dart';
import '../../domain/entities/patterns/skirt_paneled.dart';
import '../../domain/entities/patterns/pants.dart';
import '../../domain/entities/patterns/dress.dart';

/// Service for calculating pattern points based on body measurements
class PatternCalculatorService with LoggableMixin {
  final _uuid = const Uuid();
  
  /// Generate pattern based on type and measurements
  GarmentPattern generatePattern({
    required String type,
    required BodyMeasurements bodyMeasurements,
    Map<String, dynamic>? additionalParams,
  }) {
    logInfo('Calculating pattern: $type with measurements: ${bodyMeasurements.name}');
    
    try {
      GarmentPattern pattern;
      
      switch (type) {
        // ── Women's Clothing - Traditional & Semi-Formal ────────
        case 'Sari Blouse':
          pattern = buildBodicePattern(type: 'short', name: 'Sari Blouse', body: bodyMeasurements);
          break;
        case 'Salwar Kameez - Kameez':
          pattern = buildDressPattern(type: 'shift', name: 'Salwar Kameez - Kameez', body: bodyMeasurements);
          break;
        case 'Salwar Kameez - Salwar':
          pattern = buildPantsPattern(type: 'wide', name: 'Salwar Kameez - Salwar', body: bodyMeasurements);
          break;
        // ── Women's Clothing - Modern & Fusion Wear ─────────────
        case 'Kurti / Tunic':
          pattern = buildDressPattern(type: 'shift', name: 'Kurti / Tunic', body: bodyMeasurements);
          break;
        case 'Maxi Dress':
          pattern = buildDressPattern(type: 'maxi', name: 'Maxi Dress', body: bodyMeasurements);
          break;
        case 'Long Skirt':
          pattern = buildSkirtPattern(type: 'simple', name: 'Long Skirt', body: bodyMeasurements, lengthScale: 1.0);
          break;
        case 'Western Top':
          pattern = buildBodicePattern(type: 'short', name: 'Western Top', body: bodyMeasurements);
          break;
        case 'Denim Trousers':
          pattern = buildPantsPattern(type: 'basic', name: 'Denim Trousers', body: bodyMeasurements);
          break;
        // ── Women's Clothing - Modest & Religious Wear ──────────
        case 'Abaya / Burqa':
          pattern = buildDressPattern(type: 'maxi', name: 'Abaya / Burqa', body: bodyMeasurements);
          break;
        case 'Hijab / Shrug':
          pattern = buildBodicePattern(type: 'hoodie', name: 'Hijab / Shrug', body: bodyMeasurements);
          break;
        
        // ── Men's Clothing - Traditional & Festive ──────────────
        case 'Panjabi':
          pattern = buildDressPattern(type: 'shift', name: 'Panjabi', body: bodyMeasurements);
          break;
        case 'Pajama':
          pattern = buildPantsPattern(type: 'basic', name: 'Pajama', body: bodyMeasurements, lengthScale: 1.0);
          break;
        case 'Lungi':
          pattern = buildSkirtPattern(type: 'simple', name: 'Lungi', body: bodyMeasurements, lengthScale: 1.0);
          break;
        case 'Sherwani / Prince Coat':
          pattern = buildBodicePattern(type: 'long', name: 'Sherwani / Prince Coat', body: bodyMeasurements);
          break;
        // ── Men's Clothing - Casual & Formal Western Wear ───────
        case 'Formal Shirt':
          pattern = buildBodicePattern(type: 'long', name: 'Formal Shirt', body: bodyMeasurements);
          break;
        case 'T-Shirt':
          pattern = buildTeePattern(type: 'T-Shirt Basic', name: 'T-Shirt', body: bodyMeasurements);
          break;
        case 'Polo Shirt':
          pattern = buildTeePattern(type: 'T-Shirt Basic', name: 'Polo Shirt', body: bodyMeasurements);
          break;
        case 'Trousers / Chinos':
          pattern = buildPantsPattern(type: 'basic', name: 'Trousers / Chinos', body: bodyMeasurements, lengthScale: 1.0);
          break;
        case 'Jeans':
          pattern = buildPantsPattern(type: 'basic', name: 'Jeans', body: bodyMeasurements);
          break;
          
        // ── Children & Infants (0-2 years) ──────────────────────
        case 'Infant Frock':
          pattern = buildDressPattern(type: 'aline', name: 'Infant Frock', body: bodyMeasurements);
          break;
        case 'Fotua':
          pattern = buildBodicePattern(type: 'sleeveless', name: 'Fotua', body: bodyMeasurements);
          break;
        case 'Romper':
          pattern = buildDressPattern(type: 'jumpsuit_sleeveless', name: 'Romper', body: bodyMeasurements);
          break;
        // ── Young Girls (3-12 years) ────────────────────────────
        case 'Miniature Salwar Kameez':
          pattern = buildDressPattern(type: 'shift', name: 'Miniature Salwar Kameez', body: bodyMeasurements);
          break;
        case 'Lehenga Set':
          pattern = buildSkirtPattern(type: 'circle', name: 'Lehenga Set', body: bodyMeasurements, lengthScale: 0.8);
          break;
        case 'Western Frock':
          pattern = buildDressPattern(type: 'aline', name: 'Western Frock', body: bodyMeasurements);
          break;
        // ── Young Boys (3-12 years) ─────────────────────────────
        case 'Miniature Panjabi-Pajama':
          pattern = buildDressPattern(type: 'shift', name: 'Miniature Panjabi-Pajama', body: bodyMeasurements);
          break;
        case 'Boy Polo Shirt':
          pattern = buildTeePattern(type: 'T-Shirt Basic', name: 'Boy Polo Shirt', body: bodyMeasurements);
          break;
        case 'Boy Shorts':
          pattern = buildPantsPattern(type: 'basic', name: 'Boy Shorts', body: bodyMeasurements, lengthScale: 0.4);
          break;
        case 'Boy Jeans':
          pattern = buildPantsPattern(type: 'basic', name: 'Boy Jeans', body: bodyMeasurements);
          break;

        // ── Women Traditional – Bags ────────────────────────────────
        case 'Potli Bag':
          pattern = _generateRectPanel(type, 280, 220, 'Potli Body');         break;
        case 'Clutch / Evening Bag':
          pattern = _generateRectPanel(type, 260, 140, 'Clutch Panel');       break;
        case 'Embroidered Sling Bag':
          pattern = _generateRectPanel(type, 240, 280, 'Sling Body');         break;
        // ── Women Traditional – Shoes ────────────────────────────────
        case 'Flat Khussa':
          pattern = _generateRectPanel(type, 250, 90, 'Khussa Sole');         break;
        case 'Block Heel Sandal':
          pattern = _generateRectPanel(type, 260, 95, 'Sandal Sole');         break;
        case 'Embroidered Ballerina Flat':
          pattern = _generateRectPanel(type, 250, 85, 'Ballet Sole');         break;

        // ── Women Modern – Bags ──────────────────────────────────────
        case 'Tote Bag':
          pattern = _generateRectPanel(type, 360, 380, 'Tote Panel');         break;
        case 'Structured Handbag':
          pattern = _generateRectPanel(type, 300, 220, 'Handbag Panel');      break;
        case 'Mini Backpack':
          pattern = _generateRectPanel(type, 260, 300, 'Backpack Body');      break;
        case 'Crossbody Bag':
          pattern = _generateRectPanel(type, 220, 180, 'Crossbody Panel');    break;
        // ── Women Modern – Shoes ─────────────────────────────────────
        case 'Sneakers':
          pattern = _generateRectPanel(type, 265, 100, 'Sneaker Sole');       break;
        case 'Mule / Loafer':
          pattern = _generateRectPanel(type, 260, 90, 'Mule Sole');           break;
        case 'Ankle Boot':
          pattern = _generateRectPanel(type, 260, 120, 'Boot Shaft');         break;
        case 'Strappy Sandal':
          pattern = _generateRectPanel(type, 255, 85, 'Sandal Base');         break;

        // ── Women Modest – Bags ──────────────────────────────────────
        case 'Modesty Shoulder Bag':
          pattern = _generateRectPanel(type, 320, 260, 'Shoulder Bag Panel'); break;
        case 'Large Tote':
          pattern = _generateRectPanel(type, 400, 380, 'Large Tote Panel');   break;
        // ── Women Modest – Shoes ─────────────────────────────────────
        case 'Closed-Toe Flat Sandal':
          pattern = _generateRectPanel(type, 255, 88, 'Flat Sandal Sole');    break;
        case 'Modest Slip-On':
          pattern = _generateRectPanel(type, 258, 92, 'Slip-On Sole');        break;

        // ── Men Traditional – Bags ───────────────────────────────────
        case 'Wristlet / Clutch (Men)':
          pattern = _generateRectPanel(type, 200, 130, 'Wristlet Panel');     break;
        case 'Embroidered Potli (Men)':
          pattern = _generateRectPanel(type, 260, 210, 'Potli Body');         break;
        // ── Men Traditional – Shoes ──────────────────────────────────
        case 'Jutti / Khussa':
          pattern = _generateRectPanel(type, 280, 100, 'Jutti Sole');         break;
        case 'Leather Sandal':
          pattern = _generateRectPanel(type, 285, 105, 'Sandal Sole');        break;
        case 'Nagra Shoe':
          pattern = _generateRectPanel(type, 285, 105, 'Nagra Sole');         break;

        // ── Men Western – Bags ───────────────────────────────────────
        case 'Leather Briefcase':
          pattern = _generateRectPanel(type, 400, 300, 'Briefcase Panel');    break;
        case 'Messenger Bag':
          pattern = _generateRectPanel(type, 380, 290, 'Messenger Panel');    break;
        case 'Backpack':
          pattern = _generateRectPanel(type, 300, 420, 'Backpack Body');      break;
        case 'Bi-Fold Wallet':
          pattern = _generateRectPanel(type, 210, 100, 'Wallet Panel');       break;
        // ── Men Western – Shoes ──────────────────────────────────────
        case 'Oxford Shoes':
          pattern = _generateRectPanel(type, 290, 110, 'Oxford Sole');        break;
        case 'Derby / Brogue':
          pattern = _generateRectPanel(type, 290, 110, 'Derby Sole');         break;
        case 'Casual Sneakers':
          pattern = _generateRectPanel(type, 285, 108, 'Sneaker Sole');       break;
        case 'Loafer':
          pattern = _generateRectPanel(type, 280, 105, 'Loafer Sole');        break;

        // ── Infants – Bags ───────────────────────────────────────────
        case 'Diaper Bag':
          pattern = _generateRectPanel(type, 380, 320, 'Diaper Bag Panel');   break;
        case 'Small Carry Pouch':
          pattern = _generateRectPanel(type, 180, 140, 'Pouch Panel');        break;
        // ── Infants – Shoes ──────────────────────────────────────────
        case 'Soft Sole Booties':
          pattern = _generateRectPanel(type, 110, 55, 'Bootie Sole');         break;
        case 'Crochet Sandal':
          pattern = _generateRectPanel(type, 105, 52, 'Sandal Sole');         break;

        // ── Girls – Bags ─────────────────────────────────────────────
        case 'Girls Mini Backpack':
          pattern = _generateRectPanel(type, 220, 270, 'Backpack Body');      break;
        case 'Girls Shoulder Bag':
          pattern = _generateRectPanel(type, 220, 180, 'Shoulder Panel');     break;
        case 'Pencil Pouch':
          pattern = _generateRectPanel(type, 200, 80, 'Pouch Panel');         break;
        // ── Girls – Shoes ────────────────────────────────────────────
        case 'Mary Jane Shoes':
          pattern = _generateRectPanel(type, 190, 72, 'Mary Jane Sole');      break;
        case 'Girls Canvas Sneakers':
          pattern = _generateRectPanel(type, 192, 74, 'Sneaker Sole');        break;
        case 'Ballet Flat':
          pattern = _generateRectPanel(type, 188, 70, 'Ballet Sole');         break;
        case 'Jelly Sandal':
          pattern = _generateRectPanel(type, 185, 68, 'Jelly Sole');          break;

        // ── Boys – Bags ──────────────────────────────────────────────
        case 'Boys School Backpack':
          pattern = _generateRectPanel(type, 280, 360, 'Backpack Body');      break;
        case 'Boys Sling Bag':
          pattern = _generateRectPanel(type, 220, 260, 'Sling Body');         break;
        // ── Boys – Shoes ─────────────────────────────────────────────
        case 'Boys Canvas Sneakers':
          pattern = _generateRectPanel(type, 200, 78, 'Sneaker Sole');        break;
        case 'Velcro Sandals':
          pattern = _generateRectPanel(type, 195, 75, 'Sandal Sole');         break;
        case 'Boys Slip-On':
          pattern = _generateRectPanel(type, 198, 76, 'Slip-On Sole');        break;
        case 'Boys Formal Shoe':
          pattern = _generateRectPanel(type, 202, 78, 'Formal Sole');         break;

        // ── Papercraft & Event Stationery ───────────────────────────
        case 'Light-Up 3D Pop-Up Card':
          pattern = _generateRectPanel(type, 148, 105, 'Card Base');       // A5 card
          break;
        case 'Kinematic Mechanical Card':
          pattern = _generateRectPanel(type, 148, 105, 'Card Shell');
          break;
        case 'Audio-Greeting Card':
          pattern = _generateRectPanel(type, 148, 105, 'Card Jacket');
          break;
        case 'Light-Up Cake Topper':
          pattern = _generateRectPanel(type, 80, 60, 'Topper Face');
          break;
        case 'Custom Name Banner':
          pattern = _generateRectPanel(type, 300, 60, 'Banner Strip');
          break;

        // ── Premium Packaging ────────────────────────────────────────
        case 'Rigid Luxury Gift Box':
          pattern = _generateRectPanel(type, 200, 150, 'Box Panel');
          break;
        case 'Smart Exhibition Display Box':
          pattern = _generateRectPanel(type, 220, 160, 'Display Panel');
          break;
        case 'Living-Hinge Wooden Wrap Box':
          pattern = _generateRectPanel(type, 250, 80, 'Hinge Wrap');
          break;

        // ── Stickers, Decals & Branding ──────────────────────────────
        case 'Die-Cut Vinyl Laptop Decal':
          pattern = _generateRectPanel(type, 120, 80, 'Decal Sheet');
          break;
        case '3D Domed Product Badge':
          pattern = _generateRectPanel(type, 60, 40, 'Badge Base');
          break;
        case 'Backlit Desktop Decal Plate':
          pattern = _generateRectPanel(type, 200, 120, 'Backlit Panel');
          break;

        // ── Office & Corporate Utilities ─────────────────────────────
        case 'Smart Desk Organizer / Caddy':
          pattern = _generateRectPanel(type, 180, 200, 'Organizer Panel');
          break;
        case 'Dual-Layer Acrylic Nameplate':
          pattern = _generateRectPanel(type, 200, 60, 'Nameplate');
          break;
        case 'Living-Hinge Leather Journal':
          pattern = _generateRectPanel(type, 210, 297, 'Journal Cover');  // A4
          break;

        // ── Educational Toys & Smart Gadgets ─────────────────────────
        case 'Interlocking Puzzle Kit':
          pattern = _generateRectPanel(type, 200, 200, 'Puzzle Sheet');
          break;
        case '3D Flat-Pack Model Kit':
          pattern = _generateRectPanel(type, 300, 200, 'Model Sheet');
          break;
        case 'Automated Kinetic Sculpture':
          pattern = _generateRectPanel(type, 150, 150, 'Frame Panel');
          break;
        case 'Smart Lamp / Lithophane':
          pattern = _generateRectPanel(type, 120, 180, 'Lamp Panel');
          break;
        case 'IoT Connected Desk Tracker':
          pattern = _generateRectPanel(type, 100, 80, 'Display Face');
          break;

        default:
          logWarning('Unknown pattern type: $type, using basic bodice');
          pattern = _generateBasicBodiceFront(bodyMeasurements);
      }
      
      return _finalizePattern(pattern);
    } catch (e, stack) {
      logError('Failed to generate pattern: $type', e, stack);
      return _finalizePattern(_generateFallbackPattern(type));
    }
  }

  GarmentPattern _finalizePattern(GarmentPattern pattern) {
    // 1. Ensure all segments have unique edge IDs for selection
    var finalLines = pattern.lines.map((l) => l.edgeId == null ? l.copyWith(edgeId: _uuid.v4()) : l).toList();
    var finalCurves = pattern.curves.map((c) => c.edgeId == null ? c.copyWith(edgeId: _uuid.v4()) : c).toList();

    // 2. Ensure all points have IDs
    var finalPoints = pattern.points.map((p) => p.id.isEmpty ? p.copyWith(id: _uuid.v4()) : p).toList();

    // 3. Universal Symmetry: If metadata has 'mirrorAxis', ensure a SymmetryAxis object exists
    SymmetryAxis? symmetry = pattern.symmetryAxis;
    if (symmetry == null && pattern.metadata.containsKey('mirrorAxis')) {
      final double axisX = pattern.metadata['mirrorAxis'] is num ? (pattern.metadata['mirrorAxis'] as num).toDouble() : 0.0;
      symmetry = SymmetryAxis(
        start: PatternPoint(id: 'sym-start', x: axisX, y: 0),
        end: PatternPoint(id: 'sym-end', x: axisX, y: pattern.height),
        label: pattern.type.contains('Back') ? 'CB' : 'CF',
      );
    }

    return pattern.copyWith(
      lines: finalLines,
      curves: finalCurves,
      points: finalPoints,
      symmetryAxis: symmetry,
    );
  }
  
  GarmentPattern _generateBasicBodiceFront(BodyMeasurements measurements) {
    final bust = measurements.getMeasurement(BodyMeasurements.bust) ?? 90.0;
    final waist = measurements.getMeasurement(BodyMeasurements.waist) ?? 70.0;
    final shoulderWidth = measurements.getMeasurement(BodyMeasurements.shoulderWidth) ?? 12.0;
    final neckCirc = measurements.getMeasurement(BodyMeasurements.neckCircumference) ?? 38.0;
    
    const scale = 5.0;
    logInfo('Generating Basic Bodice Front: Bust=$bust, Waist=$waist');

    final points = <PatternPoint>[];
    final lines = <PatternLine>[];
    final curves = <PatternCurve>[];
    final measurementsList = <PatternMeasurement>[];
    
    const centerX = 150.0;
    const topY = 100.0;
    
    // 1. Calculations
    final neckWidth = (neckCirc / 6 + 0.5) * scale;
    final neckDepth = (neckCirc / 6 + 1.5) * scale;
    const shoulderSlope = 4.0 * scale;
    const bodiceLength = 40.0 * scale;
    final chestWidth = (bust / 4 + 2.0) * scale;
    final waistWidth = (waist / 4 + 3.0) * scale; 

    // 2. Points
    const n1 = PatternPoint(x: centerX, y: topY, label: 'N1'); 
    final n2 = PatternPoint(x: centerX + neckWidth, y: topY, label: 'N2'); 
    final n3 = PatternPoint(x: centerX, y: topY + neckDepth, label: 'N3'); 
    
    final s1 = PatternPoint(x: centerX + shoulderWidth * scale, y: topY + shoulderSlope, label: 'S1'); 
    
    const b1 = PatternPoint(x: centerX, y: topY + 22 * scale, label: 'B1'); 
    final b2 = PatternPoint(x: centerX + chestWidth, y: topY + 22 * scale, label: 'B2'); 
    
    const w1 = PatternPoint(x: centerX, y: topY + bodiceLength, label: 'W1'); 
    final w2 = PatternPoint(x: centerX + waistWidth, y: topY + bodiceLength, label: 'W2'); 

    points.addAll([n1, n2, n3, s1, b1, b2, w1, w2]);

    // 3. Curves
    curves.add(PatternCurve(
      start: n3,
      end: n2,
      control1: PatternPoint(x: centerX + neckWidth * 0.1, y: topY + neckDepth),
      control2: PatternPoint(x: centerX + neckWidth, y: topY + neckDepth * 0.1),
    ));

    curves.add(PatternCurve(
      start: s1,
      end: b2,
      control1: PatternPoint(x: s1.x, y: (s1.y + b2.y) / 2 + 10),
      control2: PatternPoint(x: (s1.x + b2.x) / 2, y: b2.y),
    ));

    // 4. Lines
    lines.add(PatternLine(start: n1, end: n3, type: 'solid')); 
    lines.add(PatternLine(start: n2, end: s1, types: const ['cut', 'stitch'])); 
    lines.add(PatternLine(start: b2, end: w2, types: const ['cut', 'stitch'])); 
    lines.add(PatternLine(start: w1, end: w2, types: const ['cut', 'stitch'])); 
    lines.add(PatternLine(start: n3, end: w1, types: const ['fold'])); 

    lines.add(PatternLine(start: b1, end: b2, type: 'construction'));

    measurementsList.add(PatternMeasurement(
      label: 'Bust Arc',
      value: bust / 4 + 2.0,
      position: PatternPoint(x: centerX + 10, y: b1.y - 10),
    ));

    return GarmentPattern(
      id: _uuid.v4(),
      name: 'Basic Bodice Front',
      type: 'Basic Bodice Front',
      createdAt: DateTime.now(),
      modifiedAt: DateTime.now(),
      points: points,
      lines: lines,
      curves: curves,
      measurements: measurementsList,
      symmetryAxis: SymmetryAxis(
        start: PatternPoint(x: centerX, y: 0),
        end: PatternPoint(x: centerX, y: 1000),
        label: 'CF',
      ),
      width: 800,
      height: 1000,
    );
  }

  /// Generic rectangular panel used for non-clothing product types.
  /// [wMm] and [hMm] are real-world millimetres; they are scaled ×5 to canvas units.
  GarmentPattern _generateRectPanel(
    String type,
    double wMm,
    double hMm,
    String label,
  ) {
    const scale = 5.0;
    const originX = 100.0;
    const originY = 100.0;
    final w = wMm * scale;
    final h = hMm * scale;

    final tl = PatternPoint(x: originX,     y: originY,     label: '${label}_TL');
    final tr = PatternPoint(x: originX + w, y: originY,     label: '${label}_TR');
    final br = PatternPoint(x: originX + w, y: originY + h, label: '${label}_BR');
    final bl = PatternPoint(x: originX,     y: originY + h, label: '${label}_BL');
    // Centre annotation cross-hair
    final cx = PatternPoint(x: originX + w / 2, y: originY + h / 2, label: label);

    final lines = [
      PatternLine(start: tl, end: tr, type: 'solid'),
      PatternLine(start: tr, end: br, type: 'solid'),
      PatternLine(start: br, end: bl, type: 'solid'),
      PatternLine(start: bl, end: tl, type: 'solid'),
      // Cross-hair construction lines
      PatternLine(start: PatternPoint(x: cx.x - 8, y: cx.y), end: PatternPoint(x: cx.x + 8, y: cx.y), type: 'construction'),
      PatternLine(start: PatternPoint(x: cx.x, y: cx.y - 8), end: PatternPoint(x: cx.x, y: cx.y + 8), type: 'construction'),
    ];

    final measurements = [
      PatternMeasurement(label: 'W ${wMm.toStringAsFixed(0)} mm', value: wMm,
          position: PatternPoint(x: originX + w / 2, y: originY - 20)),
      PatternMeasurement(label: 'H ${hMm.toStringAsFixed(0)} mm', value: hMm,
          position: PatternPoint(x: originX + w + 20, y: originY + h / 2)),
    ];

    return GarmentPattern(
      id: _uuid.v4(),
      name: label,
      type: type,
      createdAt: DateTime.now(),
      modifiedAt: DateTime.now(),
      points: [tl, tr, br, bl, cx],
      lines: lines,
      curves: const [],
      measurements: measurements,
      width: (w + 200).clamp(400, 2000),
      height: (h + 200).clamp(400, 2000),
    );
  }

  GarmentPattern _generateFallbackPattern(String type) {
    return GarmentPattern(
      id: _uuid.v4(),
      name: 'Fallback: $type',
      type: type,
      createdAt: DateTime.now(),
      modifiedAt: DateTime.now(),
      points: const [
        PatternPoint(x: 0, y: 0, label: 'p1'),
        PatternPoint(x: 100, y: 0, label: 'p2'),
        PatternPoint(x: 100, y: 100, label: 'p3'),
        PatternPoint(x: 0, y: 100, label: 'p4'),
      ],
      lines: [
        PatternLine(start: const PatternPoint(x: 0, y: 0, label: 'p1'), end: const PatternPoint(x: 100, y: 0, label: 'p2'), edgeId: 'f1'),
        PatternLine(start: const PatternPoint(x: 100, y: 0, label: 'p2'), end: const PatternPoint(x: 100, y: 100, label: 'p3'), edgeId: 'f2'),
        PatternLine(start: const PatternPoint(x: 100, y: 100, label: 'p3'), end: const PatternPoint(x: 0, y: 100, label: 'p4'), edgeId: 'f3'),
        PatternLine(start: const PatternPoint(x: 0, y: 100, label: 'p4'), end: const PatternPoint(x: 0, y: 0, label: 'p1'), edgeId: 'f4'),
      ],
      curves: const [],
    );
  }
}
