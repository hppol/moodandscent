import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/scent_labels.dart';

// 작은 향수병 그림: 유리 색 = 가장 강한 향 계열의 색, 라벨 = 그 계열 이름
class MiniBottle extends StatelessWidget {
  final Map<String, dynamic> perfume;
  final double width; // 병 몸통 너비

  const MiniBottle({super.key, required this.perfume, this.width = 54});

  @override
  Widget build(BuildContext context) {
    final accords = List<String>.from(perfume['accords'] ?? []);
    final tint = Color(accordColorValue(accords.isEmpty ? null : accords.first));
    final s = width / 54;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20 * s,
          height: 9 * s,
          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(3 * s), bottom: Radius.circular(1 * s)),
            gradient: const LinearGradient(
                colors: [Color(0xFFE9D3A3), Color(0xFFB8955A), Color(0xFF8E6E3B)]),
          ),
        ),
        Container(width: 13 * s, height: 4 * s, color: const Color(0xFFDCD3C2)),
        Container(
          width: width,
          height: 64 * s,
          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(14 * s), bottom: Radius.circular(8 * s)),
            gradient: LinearGradient(
              colors: [
                Color.lerp(Colors.white, tint, 0.28)!,
                Color.lerp(Colors.white, tint, 0.62)!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Color.lerp(const Color(0xFFE0D6C3), tint, 0.35)!, width: 1),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 46 * s,
            padding: EdgeInsets.symmetric(vertical: 4 * s),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFDF8).withOpacity(0.92),
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: const Color(0xFFE6DCC8), width: 0.8),
            ),
            child: Text(
              accords.isEmpty ? '' : accordLabel(accords.first),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.notoSans(fontSize: 8 * s, color: const Color(0xFF8C8374)),
            ),
          ),
        ),
      ],
    );
  }
}
