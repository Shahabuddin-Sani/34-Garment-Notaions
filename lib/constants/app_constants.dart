import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'Garment Pattern Designer';
  static const String appVersion = '1.0.0';
  
  // Measurement Units
  static const String unitCm = 'cm';
  static const String unitInch = 'inch';
  static const String unitMeter = 'm';
  
  // Default Values
  static const double defaultCanvasWidth = 800.0;
  static const double defaultCanvasHeight = 1000.0;
  static const double defaultStrokeWidth = 2.0;
  static const double defaultFontSize = 12.0;
  
  // Grid Settings
  static const double gridSpacing = 20.0;
  static const double gridStrokeWidth = 0.5;
  static const Color gridColor = Color(0xFFE0E0E0);
  
  // Pattern Colors
  static const Color patternStrokeColor = Color(0xFF000000);
  static const Color patternFillColor = Color(0xFFF5F5F5);
  static const Color highlightColor = Color(0xFF2196F3);
  static const Color measurementLineColor = Color(0xFFFF5722);
  static const Color constructionLineColor = Color(0xFF9E9E9E);
  static const Color stitchLineColor = Color(0xFFE91E63);   // Pink for stitch lines
  static const Color cutLineColor = Color(0xFF00CEC9);      // Cyan for cutting boundaries
  static const Color foldLineColor = Color(0xFFFF9800);     // Orange for fold boundaries
  
  // SVG Export
  static const String svgNamespace = 'http://www.w3.org/2000/svg';
  static const String defaultSvgFileName = 'garment_pattern';
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Product Categories — grouped by segment (Clothing + Manufacturing Products)
  // Structure: { TopGroup -> { SubGroup -> [ items ] } }
  static const Map<String, Map<String, List<String>>> productCategories = {
    // ── Women's Clothing ─────────────────────────────────────────────
    "Women's Clothing": {
      'Traditional & Semi-Formal': [
        'Sari Blouse',
        'Salwar Kameez - Kameez',
        'Salwar Kameez - Salwar',
      ],
      'Traditional – Bags': [
        'Potli Bag',
        'Clutch / Evening Bag',
        'Embroidered Sling Bag',
      ],
      'Traditional – Shoes': [
        'Flat Khussa',
        'Block Heel Sandal',
        'Embroidered Ballerina Flat',
      ],
      'Modern & Fusion Wear': [
        'Kurti / Tunic',
        'Maxi Dress',
        'Long Skirt',
        'Western Top',
        'Denim Trousers',
      ],
      'Modern – Bags': [
        'Tote Bag',
        'Structured Handbag',
        'Mini Backpack',
        'Crossbody Bag',
      ],
      'Modern – Shoes': [
        'Sneakers',
        'Mule / Loafer',
        'Ankle Boot',
        'Strappy Sandal',
      ],
      'Modest & Religious Wear': [
        'Abaya / Burqa',
        'Hijab / Shrug',
      ],
      'Modest – Bags': [
        'Modesty Shoulder Bag',
        'Large Tote',
      ],
      'Modest – Shoes': [
        'Closed-Toe Flat Sandal',
        'Modest Slip-On',
      ],
    },

    // ── Men's Clothing ───────────────────────────────────────────────
    "Men's Clothing": {
      'Traditional & Festive': [
        'Panjabi',
        'Pajama',
        'Lungi',
        'Sherwani / Prince Coat',
      ],
      'Traditional – Bags': [
        'Wristlet / Clutch (Men)',
        'Embroidered Potli (Men)',
      ],
      'Traditional – Shoes': [
        'Jutti / Khussa',
        'Leather Sandal',
        'Nagra Shoe',
      ],
      'Casual & Formal Western Wear': [
        'Formal Shirt',
        'T-Shirt',
        'Polo Shirt',
        'Trousers / Chinos',
        'Jeans',
      ],
      'Western – Bags': [
        'Leather Briefcase',
        'Messenger Bag',
        'Backpack',
        'Bi-Fold Wallet',
      ],
      'Western – Shoes': [
        'Oxford Shoes',
        'Derby / Brogue',
        'Casual Sneakers',
        'Loafer',
      ],
    },

    // ── Children's Clothing ──────────────────────────────────────────
    "Children's Clothing": {
      'Infants (0-2 years)': [
        'Infant Frock',
        'Fotua',
        'Romper',
      ],
      'Infants – Bags': [
        'Diaper Bag',
        'Small Carry Pouch',
      ],
      'Infants – Shoes': [
        'Soft Sole Booties',
        'Crochet Sandal',
      ],
      'Young Girls (3-12 years)': [
        'Miniature Salwar Kameez',
        'Lehenga Set',
        'Western Frock',
      ],
      'Girls – Bags': [
        'Girls Mini Backpack',
        'Girls Shoulder Bag',
        'Pencil Pouch',
      ],
      'Girls – Shoes': [
        'Mary Jane Shoes',
        'Girls Canvas Sneakers',
        'Ballet Flat',
        'Jelly Sandal',
      ],
      'Young Boys (3-12 years)': [
        'Miniature Panjabi-Pajama',
        'Boy Polo Shirt',
        'Boy Shorts',
        'Boy Jeans',
      ],
      'Boys – Bags': [
        'Boys School Backpack',
        'Boys Sling Bag',
      ],
      'Boys – Shoes': [
        'Boys Canvas Sneakers',
        'Velcro Sandals',
        'Boys Slip-On',
        'Boys Formal Shoe',
      ],
    },

    // ── Papercraft, Birthday & Event Stationery ───────────────────────
    'Papercraft & Event Stationery': {
      'Greeting Cards': [
        'Light-Up 3D Pop-Up Card',
        'Kinematic Mechanical Card',
        'Audio-Greeting Card',
      ],
      'Cake & Party Decor': [
        'Light-Up Cake Topper',
        'Custom Name Banner',
      ],
    },

    // ── Premium & Interactive Packaging ───────────────────────────────
    'Premium Packaging': {
      'Gift Boxes': [
        'Rigid Luxury Gift Box',
        'Smart Exhibition Display Box',
        'Living-Hinge Wooden Wrap Box',
      ],
    },

    // ── Custom Stickers, Decals & Branding Plates ─────────────────────
    'Stickers, Decals & Branding': {
      'Vinyl & Decals': [
        'Die-Cut Vinyl Laptop Decal',
        '3D Domed Product Badge',
        'Backlit Desktop Decal Plate',
      ],
    },

    // ── Office & Corporate Desk Utilities ─────────────────────────────
    'Office & Corporate Utilities': {
      'Desk Organizers': [
        'Smart Desk Organizer / Caddy',
        'Dual-Layer Acrylic Nameplate',
        'Living-Hinge Leather Journal',
      ],
    },

    // ── Educational Toys & Smart Gadgets ──────────────────────────────
    'Educational Toys & Smart Gadgets': {
      'Puzzles & Model Kits': [
        'Interlocking Puzzle Kit',
        '3D Flat-Pack Model Kit',
      ],
      'Kinetic & Smart Displays': [
        'Automated Kinetic Sculpture',
        'Smart Lamp / Lithophane',
        'IoT Connected Desk Tracker',
      ],
    },
  };

  // Legacy alias kept for backward compat — returns only clothing items
  static const Map<String, Map<String, List<String>>> garmentCategories = {
    'Women\'s Clothing': {
      'Traditional & Semi-Formal': [
        'Sari Blouse',
        'Salwar Kameez - Kameez',
        'Salwar Kameez - Salwar',
      ],
      'Modern & Fusion Wear': [
        'Kurti / Tunic',
        'Maxi Dress',
        'Long Skirt',
        'Western Top',
        'Denim Trousers',
      ],
      'Modest & Religious Wear': [
        'Abaya / Burqa',
        'Hijab / Shrug',
      ],
    },
    'Men\'s Clothing': {
      'Traditional & Festive': [
        'Panjabi',
        'Pajama',
        'Lungi',
        'Sherwani / Prince Coat',
      ],
      'Casual & Formal Western Wear': [
        'Formal Shirt',
        'T-Shirt',
        'Polo Shirt',
        'Trousers / Chinos',
        'Jeans',
      ],
    },
    'Children & Infants': {
      'Infants (0-2 years)': [
        'Infant Frock',
        'Fotua',
        'Romper',
      ],
      'Young Girls (3-12 years)': [
        'Miniature Salwar Kameez',
        'Lehenga Set',
        'Western Frock',
      ],
      'Young Boys (3-12 years)': [
        'Miniature Panjabi-Pajama',
        'Boy Polo Shirt',
        'Boy Shorts',
        'Boy Jeans',
      ],
    },
  };

  static List<String> get garmentTypes {
    final List<String> types = [];
    for (var cat in garmentCategories.values) {
      for (var sub in cat.values) {
        types.addAll(sub);
      }
    }
    return types;
  }

  /// Returns all items across all product categories (clothing + manufacturing).
  static List<String> get allProductTypes {
    final List<String> types = [];
    for (var group in productCategories.values) {
      for (var sub in group.values) {
        types.addAll(sub);
      }
    }
    return types;
  }
  
  // Error Messages
  static const String errorInvalidMeasurement = 'Invalid measurement value';
  static const String errorSvgGeneration = 'Failed to generate SVG';
  static const String errorFileExport = 'Failed to export file';
  static const String errorFileImport = 'Failed to import file';
  
  // Success Messages
  static const String successPatternGenerated = 'Pattern generated successfully';
  static const String successSvgExported = 'SVG exported successfully';
  static const String successMeasurementsSaved = 'Measurements saved successfully';
}

class AppPadding {
  static const EdgeInsets small = EdgeInsets.all(8.0);
  static const EdgeInsets medium = EdgeInsets.all(16.0);
  static const EdgeInsets large = EdgeInsets.all(24.0);
  
  static const EdgeInsets horizontal = EdgeInsets.symmetric(horizontal: 16.0);
  static const EdgeInsets vertical = EdgeInsets.symmetric(vertical: 16.0);
}

class AppRadius {
  static const double small = 4.0;
  static const double medium = 8.0;
  static const double large = 16.0;
  static const double circular = 999.0;
}
