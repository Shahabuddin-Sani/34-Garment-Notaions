import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/pattern_viewmodel.dart';
import '../../constants/app_constants.dart';
import '../../domain/entities/garment_pattern.dart';
import '../widgets/mannequin_viewport.dart';
import '../widgets/pattern_pieces_panel.dart';
import '../widgets/pattern_canvas.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C10),
      body: Column(children: [
        _TopBar(),
        Expanded(child: Row(children: [
          _Sidebar(),
          Expanded(child: _MainViewport()),
        ])),
        _StatusBar(),
      ]),
    );
  }
}

// ─── Top Bar ──────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PatternViewModel>();
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: Color(0xFF14141C),
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        const Icon(Icons.architecture, color: Color(0xFF6C5CE7), size: 20),
        const SizedBox(width: 10),
        const Text('GARMENT CAD STUDIO',
          style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white,
              letterSpacing: 2, fontSize: 13)),
        const SizedBox(width: 4),
        const Text('v1.0',
          style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 1)),
        const Spacer(),
        // View mode toggle
        _viewBtn(context, false, Icons.grid_4x4, '2D PATTERN', vm),
        const SizedBox(width: 4),
        _viewBtn(context, true, Icons.view_in_ar, '3D DRAPE', vm),
        const SizedBox(width: 16),
        // Export
        _topBtn(context, Icons.download_rounded, 'EXPORT SVG',
            vm.isExporting ? null : () => vm.exportSvg()),
        const SizedBox(width: 8),
        _topBtn(context, Icons.refresh_rounded, 'RESET', vm.resetMeasurements),
      ]),
    );
  }

  Widget _viewBtn(BuildContext ctx, bool is3D, IconData icon, String label, PatternViewModel vm) {
    final active = vm.show3D == is3D;
    return GestureDetector(
      onTap: () { if (!active) vm.toggle3D(); },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF6C5CE7).withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: active ? const Color(0xFF6C5CE7) : Colors.white12),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 13, color: active ? const Color(0xFF6C5CE7) : Colors.white38),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(
              fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1,
              color: active ? const Color(0xFF6C5CE7) : Colors.white38)),
        ]),
      ),
    );
  }

  Widget _topBtn(BuildContext ctx, IconData icon, String label, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E28),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 13, color: onTap == null ? Colors.white24 : Colors.white60),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(
              fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1,
              color: onTap == null ? Colors.white24 : Colors.white60)),
        ]),
      ),
    );
  }
}

// ─── Main dual-viewport area ──────────────────────────────────────────────
class _MainViewport extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PatternViewModel>();

    return Column(children: [
      // ── TOP: 3D Mannequin with draped garment ──
      Expanded(
        flex: 6,
        child: Container(
          margin: const EdgeInsets.fromLTRB(0, 8, 8, 4),
          decoration: BoxDecoration(
            color: const Color(0xFF0E0E16),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white10),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(children: [
              // Always show 3D mannequin when mesh is available
              if (vm.mannequinMesh != null)
                MannequinViewport(mesh: vm.mannequinMesh!)
              else
                _MannequinPlaceholder(isGenerating: vm.isGenerating),

              // Viewport label
              Positioned(top: 8, left: 0, right: 0,
                child: Center(child: _ViewportLabel('3D GARMENT VIEWPORT'))),

              // Show 2D overlay on top if show3D is false
              if (!vm.show3D && vm.svgContent != null)
                const Positioned.fill(child: PatternCanvas()),
            ]),
          ),
        ),
      ),

      // ── BOTTOM: 2D flat pattern pieces ──
      Expanded(
        flex: 4,
        child: Container(
          margin: const EdgeInsets.fromLTRB(0, 4, 8, 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0E0E16),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white10),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(children: [
              const PatternPiecesPanel(),
              Positioned(top: 40, left: 0, right: 0,
                child: Center(child: Container())),
            ]),
          ),
        ),
      ),
    ]);
  }
}

class _MannequinPlaceholder extends StatelessWidget {
  final bool isGenerating;
  const _MannequinPlaceholder({required this.isGenerating});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0E0E16),
      child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (isGenerating)
          const CircularProgressIndicator(color: Color(0xFF6C5CE7), strokeWidth: 2)
        else
          const Icon(Icons.view_in_ar_outlined, size: 48, color: Colors.white12),
        const SizedBox(height: 16),
        Text(
          isGenerating ? 'Loading mannequin…' : 'Select a garment to load mannequin',
          style: const TextStyle(color: Colors.white30, fontSize: 13),
        ),
      ])),
    );
  }
}

class _ViewportLabel extends StatelessWidget {
  final String label;
  const _ViewportLabel(this.label);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFF14141C).withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: Colors.white10),
    ),
    child: Text(label,
      style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold,
          color: Colors.white38, letterSpacing: 1.5)),
  );
}

// ─── Left Sidebar ─────────────────────────────────────────────────────────
class _Sidebar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PatternViewModel>();
    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: Color(0xFF14141C),
        border: Border(right: BorderSide(color: Colors.white10)),
      ),
      child: Column(children: [
        _SidebarSection(
          title: 'GARMENT',
          icon: Icons.checkroom_rounded,
          color: const Color(0xFF6C5CE7),
          child: _GarmentPicker(vm: vm),
        ),
        _SidebarSection(
          title: 'MEASUREMENTS',
          icon: Icons.straighten_rounded,
          color: const Color(0xFF00CEC9),
          child: _MeasurementSliders(vm: vm),
        ),
        _SidebarSection(
          title: 'TOPOLOGY LAYERS',
          icon: Icons.layers_rounded,
          color: const Color(0xFFE84393),
          child: _LayerToggles(vm: vm),
        ),
        const Spacer(),
        _SeamSection(vm: vm),
      ]),
    );
  }
}

class _SidebarSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;
  const _SidebarSection({required this.title, required this.icon, required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 6),
          Text(title, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900,
              color: color, letterSpacing: 1.4)),
        ]),
      ),
      child,
      const Divider(color: Colors.white10, height: 1),
    ]);
  }
}

class _GarmentPicker extends StatelessWidget {
  final PatternViewModel vm;
  const _GarmentPicker({required this.vm});

  // Per-segment visual identity ─────────────────────────────────────
  static const Map<String, _SegmentStyle> _segmentStyles = {
    "Women's Clothing":                 _SegmentStyle(Icons.woman_rounded,              Color(0xFFE84393)),
    "Men's Clothing":                   _SegmentStyle(Icons.man_rounded,                Color(0xFF0984E3)),
    "Children's Clothing":              _SegmentStyle(Icons.child_care_rounded,          Color(0xFFFDCB6E)),
    'Papercraft & Event Stationery':    _SegmentStyle(Icons.auto_awesome_rounded,        Color(0xFFFF7675)),
    'Premium Packaging':                _SegmentStyle(Icons.inventory_2_rounded,         Color(0xFF00CEC9)),
    'Stickers, Decals & Branding':      _SegmentStyle(Icons.local_offer_rounded,         Color(0xFF00B894)),
    'Office & Corporate Utilities':     _SegmentStyle(Icons.business_center_rounded,     Color(0xFF6C5CE7)),
    'Educational Toys & Smart Gadgets': _SegmentStyle(Icons.science_rounded,             Color(0xFFE17055)),
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: GestureDetector(
        onTap: () => _showSelectionDialog(context, vm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E28),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  vm.selectedGarmentType,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.arrow_drop_down, color: Colors.white54, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showSelectionDialog(BuildContext context, PatternViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF14141C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Colors.white10),
        ),
        child: SizedBox(
          width: 440,
          height: 640,
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.white10)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.category_rounded, color: Color(0xFF6C5CE7), size: 18),
                    const SizedBox(width: 8),
                    const Text('SELECT PRODUCT TYPE',
                        style: TextStyle(color: Colors.white, fontSize: 12,
                            fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white54, size: 18),
                      onPressed: () => Navigator.pop(ctx),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              // ── 3-level tree ─────────────────────────────────────
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  children: AppConstants.productCategories.entries.map((segEntry) {
                    final style = _segmentStyles[segEntry.key] ??
                        const _SegmentStyle(Icons.folder_rounded, Color(0xFF00CEC9));
                    return Theme(
                      data: Theme.of(ctx).copyWith(
                        dividerColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        leading: Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                            color: style.color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(style.icon, color: style.color, size: 16),
                        ),
                        title: Text(segEntry.key,
                            style: TextStyle(
                                color: style.color,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.4)),
                        iconColor: style.color,
                        collapsedIconColor: Colors.white38,
                        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                        // ── Sub-group level ──────────────────────
                        children: segEntry.value.entries.map((subEntry) {
                          return Theme(
                            data: Theme.of(ctx).copyWith(
                              dividerColor: Colors.transparent,
                            ),
                            child: ExpansionTile(
                              title: Text(subEntry.key,
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 11)),
                              iconColor: Colors.white70,
                              collapsedIconColor: Colors.white38,
                              tilePadding: const EdgeInsets.only(left: 52, right: 12),
                              // ── Item level ───────────────────────
                              children: subEntry.value.map((item) {
                                final isSelected = vm.selectedGarmentType == item;
                                return ListTile(
                                  contentPadding:
                                      const EdgeInsets.only(left: 72, right: 16),
                                  dense: true,
                                  leading: isSelected
                                      ? Icon(Icons.check_circle_rounded,
                                          color: style.color, size: 14)
                                      : Icon(Icons.radio_button_unchecked,
                                          color: Colors.white24, size: 14),
                                  title: Text(item,
                                      style: TextStyle(
                                          color: isSelected
                                              ? style.color
                                              : Colors.white54,
                                          fontSize: 11,
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.normal)),
                                  onTap: () {
                                    vm.setSelectedGarmentType(item);
                                    Navigator.pop(ctx);
                                  },
                                );
                              }).toList(),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Immutable style token for a product segment row.
class _SegmentStyle {
  final IconData icon;
  final Color color;
  const _SegmentStyle(this.icon, this.color);
}

class _MeasurementSliders extends StatelessWidget {
  final PatternViewModel vm;
  const _MeasurementSliders({required this.vm});

  List<Map<String, dynamic>> _sliders() {
    final t = vm.selectedGarmentType.toLowerCase();
    if (t.contains('pants') || t.contains('skirt')) {
      return [
        {'key': BodyMeasurements.waist, 'label': 'Waist', 'min': 50.0, 'max': 120.0, 'unit': 'cm'},
        {'key': BodyMeasurements.hip,   'label': 'Hip',   'min': 70.0, 'max': 150.0, 'unit': 'cm'},
      ];
    } else if (t.contains('sleeve')) {
      return [
        {'key': BodyMeasurements.sleeveLength, 'label': 'Length', 'min': 30.0, 'max': 80.0, 'unit': 'cm'},
        {'key': BodyMeasurements.armscye,      'label': 'Armscye', 'min': 30.0, 'max': 55.0, 'unit': 'cm'},
      ];
    }
    return [
      {'key': BodyMeasurements.bust,         'label': 'Bust',     'min': 70.0, 'max': 140.0, 'unit': 'cm'},
      {'key': BodyMeasurements.waist,        'label': 'Waist',    'min': 50.0, 'max': 120.0, 'unit': 'cm'},
      {'key': BodyMeasurements.hip,          'label': 'Hip',      'min': 70.0, 'max': 140.0, 'unit': 'cm'},
      {'key': BodyMeasurements.shoulderWidth,'label': 'Shoulder', 'min': 10.0, 'max': 25.0, 'unit': 'cm'},
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(children: _sliders().map((s) {
        final val = vm.measurements.getMeasurement(s['key']) ?? (s['min'] + s['max']) / 2;
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(s['label'], style: const TextStyle(fontSize: 11, color: Colors.white60)),
              Text('${val.toStringAsFixed(1)} ${s['unit']}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF00CEC9), fontWeight: FontWeight.bold)),
            ]),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              ),
              child: Slider(
                value: val, min: s['min'], max: s['max'],
                activeColor: const Color(0xFF00CEC9),
                inactiveColor: Colors.white12,
                onChanged: (v) => vm.updateMeasurement(s['key'], v),
              ),
            ),
          ]),
        );
      }).toList()),
    );
  }
}

class _LayerToggles extends StatelessWidget {
  final PatternViewModel vm;
  const _LayerToggles({required this.vm});

  static const _types = [
    {'key': 'cut',          'label': 'CUT LINE',    'color': Color(0xFF00CEC9)},
    {'key': 'stitch',       'label': 'STITCH',      'color': Color(0xFFE91E63)},
    {'key': 'fold',         'label': 'FOLD',        'color': Color(0xFFFF9800)},
    {'key': 'construction', 'label': 'GUIDE',       'color': Color(0xFF9E9E9E)},
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Wrap(spacing: 6, runSpacing: 6, children: _types.map((t) {
        final active = vm.visibleLineTypes.contains(t['key']);
        final color = t['color'] as Color;
        return GestureDetector(
          onTap: () => vm.toggleLineTypeVisibility(t['key'] as String),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: active ? color.withValues(alpha: 0.18) : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: active ? color.withValues(alpha: 0.6) : Colors.white12),
            ),
            child: Text(t['label'] as String,
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold,
                  color: active ? color : Colors.white30, letterSpacing: 0.8)),
          ),
        );
      }).toList()),
    );
  }
}

class _SeamSection extends StatelessWidget {
  final PatternViewModel vm;
  const _SeamSection({required this.vm});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('SEAM ALLOWANCE', style: TextStyle(
              fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white38, letterSpacing: 1)),
          Text('${vm.globalSeamAllowance.toStringAsFixed(1)} cm',
            style: const TextStyle(fontSize: 11, color: Color(0xFF6C5CE7), fontWeight: FontWeight.bold)),
        ]),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(trackHeight: 2,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6)),
          child: Slider(
            value: vm.globalSeamAllowance, min: 0, max: 5,
            activeColor: const Color(0xFF6C5CE7),
            inactiveColor: Colors.white12,
            onChanged: vm.updateSeamAllowance,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity, height: 40,
          child: ElevatedButton.icon(
            onPressed: vm.isExporting ? null : () => vm.exportSvg(),
            icon: const Icon(Icons.download_rounded, size: 14),
            label: const Text('EXPORT SVG', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C5CE7),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.white12,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      ]),
    );
  }
}

// ─── Status Bar ────────────────────────────────────────────────────────────
class _StatusBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PatternViewModel>();
    final pattern = vm.currentPattern;
    return Container(
      height: 26,
      decoration: const BoxDecoration(
        color: Color(0xFF14141C),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        _dot(vm.isGenerating ? Colors.orange : const Color(0xFF00B894)),
        const SizedBox(width: 6),
        Text(
          vm.isGenerating
            ? 'Generating…'
            : pattern != null
              ? '${pattern.name}  ·  ${pattern.points.length} nodes  ·  ${pattern.lines.length + pattern.curves.length} edges  ·  ${pattern.seams.length} seams'
              : 'Ready – select a garment and adjust measurements',
          style: const TextStyle(fontSize: 10, color: Colors.white38, letterSpacing: 0.5),
        ),
        const Spacer(),
        const Text('ANTIGRAVITY PATTERN CAD  ©2025',
          style: TextStyle(fontSize: 9, color: Colors.white24, letterSpacing: 1)),
      ]),
    );
  }

  Widget _dot(Color c) => Container(width: 7, height: 7, decoration: BoxDecoration(color: c, shape: BoxShape.circle));
}
