import 'package:vector_math/vector_math_64.dart';

class MannequinMesh {
  final List<Vector3> vertices;
  final List<int> indices;
  final List<Vector3>? normals;

  const MannequinMesh({
    required this.vertices,
    required this.indices,
    this.normals,
  });
}

class AvatarSlice {
  final double height;
  final double circumference;
  final String label;

  const AvatarSlice({
    required this.height,
    required this.circumference,
    required this.label,
  });
}
