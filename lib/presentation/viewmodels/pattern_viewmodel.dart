import 'dart:math' as math;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../../domain/entities/garment_pattern.dart';
import '../../logic/calculator/pattern_calculator_service.dart'; 
import '../../logic/svg/svg_generator_service.dart'; 
import '../../domain/entities/mannequin_mesh.dart';
import '../../domain/entities/mannequin_generator.dart';
import '../../constants/app_constants.dart';
import '../../logic/logging/app_logger.dart';

class PatternViewModel extends ChangeNotifier with LoggableMixin {
  final PatternCalculatorService _calculator = PatternCalculatorService(); 
  final SvgGeneratorService _svgGenerator = SvgGeneratorService(); 

  GarmentPattern? _currentPattern;
  MannequinMesh? _mannequinMesh;
  String _selectedGarmentType = AppConstants.garmentTypes.first;
  BodyMeasurements _measurements = const BodyMeasurements(
    name: 'Standard Adult',
    measurements: {
      BodyMeasurements.bust: 92.0,
      BodyMeasurements.waist: 72.0,
      BodyMeasurements.hip: 98.0,
      BodyMeasurements.shoulderWidth: 13.0,
      BodyMeasurements.backWidth: 36.0,
      BodyMeasurements.sleeveLength: 60.0,
      BodyMeasurements.armscye: 45.0,
      BodyMeasurements.neckCircumference: 38.0,
    },
  );

  bool _isGenerating = false;
  bool _isExporting = false;
  String? _svgContent;
  double _globalSeamAllowance = 1.5;
  final Set<String> _visibleLineTypes = {'solid', 'stitch', 'cut', 'fold', 'dashed', 'construction'};
  final Set<String> _selectedEdgeIds = {};
  final Set<String> _selectedPointIds = {};
  bool _showSymmetryAxis = true;
  bool _show3D = false;
  String _layerViewMode = 'all'; // 'all' or specific type like 'cut', 'stitch'
  
  // 3D Viewport state
  double _viewportRotY = 0.3;
  double _viewportRotX = -0.1;
  double _viewportScale = 1.0;

  // Getters
  GarmentPattern? get currentPattern => _currentPattern;
  MannequinMesh? get mannequinMesh => _mannequinMesh;
  String get selectedGarmentType => _selectedGarmentType;
  BodyMeasurements get measurements => _measurements;
  bool get isGenerating => _isGenerating;
  bool get isExporting => _isExporting;
  String? get svgContent => _svgContent;
  double get globalSeamAllowance => _globalSeamAllowance;
  Set<String> get visibleLineTypes => _visibleLineTypes;
  Set<String> get selectedEdgeIds => _selectedEdgeIds;
  Set<String> get selectedPointIds => _selectedPointIds;
  bool get showSymmetryAxis => _showSymmetryAxis;
  bool get show3D => _show3D;
  String get layerViewMode => _layerViewMode;
  double get viewportRotY => _viewportRotY;
  double get viewportRotX => _viewportRotX;
  double get viewportScale => _viewportScale;

  /// Returns the current topology types of the FIRST selected edge.
  /// Used by the inspector UI to reflect live state. Returns empty list if nothing selected.
  List<String> get selectedEdgeTypes {
    if (_selectedEdgeIds.isEmpty || _currentPattern == null) return [];
    final firstId = _selectedEdgeIds.first;
    for (final l in _currentPattern!.lines) {
      if (l.edgeId == firstId) return List<String>.from(l.types);
    }
    for (final c in _currentPattern!.curves) {
      if (c.edgeId == firstId) return List<String>.from(c.types);
    }
    return [];
  }

  void toggleSymmetryAxis() {
    _showSymmetryAxis = !_showSymmetryAxis;
    _updateSvg();
    notifyListeners();
  }

  void toggle3D() {
    _show3D = !_show3D;
    notifyListeners();
  }

  void setLayerViewMode(String mode) {
    if (_layerViewMode != mode) {
      _layerViewMode = mode;
      _updateSvg();
      notifyListeners();
    }
  }

  void updateViewportRotation(double dx, double dy) {
    _viewportRotY += dx * 0.008;
    _viewportRotX -= dy * 0.008;
    _viewportRotX = _viewportRotX.clamp(-1.2, 1.2);
    notifyListeners();
  }

  void updateViewportScale(double scaleDelta) {
    _viewportScale = (_viewportScale * scaleDelta).clamp(0.3, 3.5);
    notifyListeners();
  }

  void resetViewport() {
    _viewportRotY = 0.3;
    _viewportRotX = -0.1;
    _viewportScale = 1.0;
    notifyListeners();
  }

  void setSelectedGarmentType(String type) {
    if (_selectedGarmentType != type) {
      _selectedGarmentType = type;
      generatePattern();
    }
  }

  void updateMeasurement(String key, double value) {
    final newMeasurements = Map<String, double>.from(_measurements.measurements);
    newMeasurements[key] = value;
    _measurements = _measurements.copyWith(measurements: newMeasurements);
    generatePattern();
  }

  void updateSeamAllowance(double value) {
    if (_globalSeamAllowance != value) {
      _globalSeamAllowance = value;
      generatePattern();
    }
  }

  void toggleLineTypeVisibility(String type) {
    if (_visibleLineTypes.contains(type)) {
      _visibleLineTypes.remove(type);
    } else {
      _visibleLineTypes.add(type);
    }
    _updateSvg();
    notifyListeners();
  }

  void selectEdge(String id, {bool multi = false}) {
    if (!multi) _selectedEdgeIds.clear();
    if (_selectedEdgeIds.contains(id)) {
      _selectedEdgeIds.remove(id);
    } else {
      _selectedEdgeIds.add(id);
    }
    _updateSvg();
    notifyListeners();
  }


  void updateSelectedEdgesType(List<String> types) {
    if (_currentPattern == null) return;
    
    final newLines = List<PatternLine>.from(_currentPattern!.lines);
    final newCurves = List<PatternCurve>.from(_currentPattern!.curves);

    for (int i = 0; i < newLines.length; i++) {
      if (newLines[i].edgeId != null && _selectedEdgeIds.contains(newLines[i].edgeId)) {
        newLines[i] = newLines[i].copyWith(types: types);
      }
    }

    for (int i = 0; i < newCurves.length; i++) {
      if (newCurves[i].edgeId != null && _selectedEdgeIds.contains(newCurves[i].edgeId)) {
        newCurves[i] = newCurves[i].copyWith(types: types);
      }
    }

    _currentPattern = _currentPattern!.copyWith(lines: newLines, curves: newCurves);
    _updateSvg();
    notifyListeners();
  }

  void handleTap(Offset localPosition, Size canvasSize) {
    if (_currentPattern == null) return;

    final tapThreshold = 12.0;
    
    // 1. High Priority: Points (Nodes)
    String? closestPointId;
    double minPointDist = tapThreshold;

    for (var point in _currentPattern!.points) {
      final dist = (Offset(point.x, point.y) - localPosition).distance;
      if (dist < minPointDist) {
        minPointDist = dist;
        closestPointId = point.id;
      }
    }

    if (closestPointId != null) {
      _selectedPointIds.clear();
      _selectedPointIds.add(closestPointId);
      _selectedEdgeIds.clear(); // Clear edge selection if point is hit
      _updateSvg();
      notifyListeners();
      return;
    }

    // 2. Fallback: Edges (Lines/Curves)
    double minDistance = tapThreshold;
    String? closestEdgeId;

    for (var line in _currentPattern!.lines) {
      if (line.edgeId == null) continue;
      double dist = _distanceToLine(localPosition, line.start, line.end);
      if (dist < minDistance) {
        minDistance = dist;
        closestEdgeId = line.edgeId;
      }
    }

    for (var curve in _currentPattern!.curves) {
       if (curve.edgeId == null) continue;
       double d1 = (Offset(curve.start.x, curve.start.y) - localPosition).distance;
       double d2 = (Offset(curve.end.x, curve.end.y) - localPosition).distance;
       double d3 = (Offset(curve.control1.x, curve.control1.y) - localPosition).distance;
       double dist = [d1, d2, d3].reduce(math.min);
       
       if (dist < minDistance) {
         minDistance = dist;
         closestEdgeId = curve.edgeId;
       }
    }

    if (closestEdgeId != null) {
      _selectedPointIds.clear();
      selectEdge(closestEdgeId);
    } else {
      clearSelection();
    }
  }

  void clearSelection() {
    _selectedEdgeIds.clear();
    _selectedPointIds.clear();
    _updateSvg();
    notifyListeners();
  }

  double _distanceToLine(Offset p, PatternPoint a, PatternPoint b) {
    double x1 = a.x; double y1 = a.y;
    double x2 = b.x; double y2 = b.y;
    double px = p.dx; double py = p.dy;

    double doubleArea = ((y2 - y1) * px - (x2 - x1) * py + x2 * y1 - y2 * x1).abs();
    double lineLength = math.sqrt(math.pow(y2 - y1, 2) + math.pow(x2 - x1, 2));
    return doubleArea / lineLength;
  }

  Future<void> generatePattern() async {
    _isGenerating = true;
    notifyListeners();

    try {
      if (_selectedGarmentType.startsWith('Assembly:')) {
        // _currentPattern = _assembler.assemble(
        //   _selectedGarmentType,
        //   _measurements,
        // );
      } else {
        _currentPattern = _calculator.generatePattern(
          type: _selectedGarmentType,
          bodyMeasurements: _measurements,
        );
      }
      
      if (_currentPattern != null) {
        final lower = _selectedGarmentType.toLowerCase();
        bool isChild = lower.contains('infant') || lower.contains('boy') || lower.contains('girl') || lower.contains('miniature') || lower.contains('romper') || lower.contains('fotua') || lower.contains('lehenga');
        bool isMale = lower.contains('men') || lower.contains('panjabi') || lower.contains('pajama') || lower.contains('lungi') || lower.contains('sherwani') || lower.contains('formal shirt') || lower.contains('polo') || lower.contains('trousers') || lower.contains('jeans') || lower.contains('t-shirt');

        // Load the reference model first only for adult female, if it fails, fallback to parametric
        if (!isChild && !isMale) {
          try {
            final objData = await rootBundle.loadString('assets/bodies/f_smpl_average_A40.obj');
            _mannequinMesh = MannequinGenerator.parseObj(objData);
          } catch (e) {
            logError('Could not load standard OBJ model, falling back to generator: \$e', StackTrace.current);
            _mannequinMesh = MannequinGenerator.generate(_measurements, _selectedGarmentType);
          }
        } else {
          _mannequinMesh = MannequinGenerator.generate(_measurements, _selectedGarmentType);
        }
        _updateSvg();
      }
      
      logInfo('Pattern updated: $_selectedGarmentType');
    } catch (e, stack) {
      logError('Failed to update pattern', e, stack);
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  Future<bool> exportSvg() async {
    if (_svgContent == null || _currentPattern == null) return false;

    _isExporting = true;
    notifyListeners();

    try {
      final fileName = '${_currentPattern!.name.replaceAll(' ', '_').toLowerCase()}.svg';
      
      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Pattern SVG',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['svg'],
      );

      if (outputFile != null) {
        final file = File(outputFile);
        await file.writeAsString(_svgContent!);
        logInfo('SVG exported to: $outputFile');
        return true;
      }
      return false;
    } catch (e, stack) {
      logError('Failed to export SVG', e, stack);
      return false;
    } finally {
      _isExporting = false;
      notifyListeners();
    }
  }

  void resetMeasurements() {
    _measurements = const BodyMeasurements(
      name: 'Standard Adult',
      measurements: {
        BodyMeasurements.bust: 92.0,
        BodyMeasurements.waist: 72.0,
        BodyMeasurements.hip: 98.0,
        BodyMeasurements.shoulderWidth: 13.0,
        BodyMeasurements.backWidth: 36.0,
        BodyMeasurements.sleeveLength: 60.0,
        BodyMeasurements.armscye: 45.0,
        BodyMeasurements.neckCircumference: 38.0,
      },
    );
    generatePattern();
  }

  void _updateSvg() {
    if (_currentPattern != null) {
      _svgContent = _svgGenerator.generateSvg(
        _currentPattern!,
        visibleLineTypes: _visibleLineTypes,
        selectedEdgeIds: _selectedEdgeIds,
        selectedPointIds: _selectedPointIds,
        showSymmetryAxis: _showSymmetryAxis,
        layerViewMode: _layerViewMode,
      );
    }
  }
}
