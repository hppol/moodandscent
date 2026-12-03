import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/scent_store.dart';
import '../utils/perfume_lookup.dart';
import '../utils/scent_labels.dart';
import '../widgets/mini_bottle.dart';
import 'perfume_detail_screen.dart';
import 'search_screen.dart';

// 위시리스트: 사고 싶은 향수 모음 (Firestore 'wishlist')
// - 카드마다 내 향수 서랍과 비교한 한 줄 (비슷한 향이 이미 있는지 / 서랍에 없는 계열인지)
// - "샀어요"를 누르면 내 향수 서랍으로 옮김
// (좋아요 / 별로예요 목록은 취향 리포트 화면으로 옮김)
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

const _accent = Color(0xFF8C7B65);
const _muted = Color(0xFF8C8374);

class _WishlistScreenState extends State<WishlistScreen> {
  List<Map<String, dynamic>> _wishes = [];
  List<Map<String, dynamic>> _owned = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([ScentStore.getWishlist(), ScentStore.getOwned()]);
    if (!mounted) return;
    setState(() {
      _wishes = results[0].map(perfumeOfDoc).toList();
      _owned = results[1];
      _isLoading = false;
    });
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));
  }

  Future<void> _remove(Map<String, dynamic> perfume) async {
    final ok = await ScentStore.setWished(perfume, false);
    await _load();
    if (!mounted) return;
    _toast(ok ? '위시리스트에서 뺐습니다.' : '변경에 실패했습니다.');
  }

  // 위시리스트의 향수를 샀을 때: 내 향수 서랍에 넣고 위시리스트에서는 뺌
  Future<void> _moveToDrawer(Map<String, dynamic> perfume) async {
    final full = await fullPerfumeInfo(perfume);
    final ok = await ScentStore.setOwned(full, true);
    if (ok) await ScentStore.setWished(perfume, false);
    await _load();
    if (!mounted) return;
    _toast(ok ? '🧴 내 향수 서랍으로 옮겼어요.' : '서랍 저장에 실패했습니다.');
  }

  Future<void> _openDetail(Map<String, dynamic> perfume) async {
    final full = await fullPerfumeInfo(perfume);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PerfumeDetailScreen(perfume: full)),
    );
    _load(); // 상세 화면에서 위시를 풀었을 수 있음
  }

  // 내 향수 서랍과 비교한 한 줄: 사도 되는지 판단을 돕는 정보
  (IconData, String)? _compare(Map<String, dynamic> perfume) {
    final accords = List<String>.from(perfume['accords'] ?? []);
    if (accords.isEmpty || _owned.isEmpty) return null;

    // 1) 상위 향 계열이 많이 겹치는 향수가 서랍에 이미 있는지
    final mine = accords.take(5).toSet();
    double best = 0;
    Map<String, dynamic>? twin;
    for (final o in _owned) {
      final other = List<String>.from(o['accords'] ?? []).take(5).toSet();
      if (other.isEmpty) continue;
      final similarity = mine.intersection(other).length / mine.union(other).length;
      if (similarity > best) {
        best = similarity;
        twin = o;
      }
    }
    if (best >= 0.6 && twin != null) {
      return (Icons.compare_arrows, '비슷한 향이 서랍에 있어요: ${twin['name']}');
    }

    // 2) 대표 계열이 서랍에 얼마나 있는지
    final main = accords.first;
    final count = _owned
        .where((o) => List<String>.from(o['accords'] ?? []).take(3).contains(main))
        .length;
    if (count == 0) {
      return (Icons.auto_awesome, '서랍에 없는 ${accordLabel(main)} 계열이에요');
    }
    return (Icons.inventory_2_outlined, '서랍에 ${accordLabel(main)} 계열이 $count병 있어요');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Color(0xFF222222)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'WISHLIST',
          style: GoogleFonts.cormorantGaramond(
            letterSpacing: 3.5,
            fontWeight: FontWeight.w800,
            fontSize: 17,
            color: const Color(0xFF1E1E1E),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _accent))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
                  children: [
                    Row(
                      children: [
                        Text('사고 싶은 향수 ${_wishes.length}개',
                            style: GoogleFonts.notoSans(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF1F1F1F))),
                        const Spacer(),
                        TextButton.icon(
                          style: TextButton.styleFrom(foregroundColor: _accent),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SearchScreen()),
                            );
                            _load();
                          },
                          icon: const Icon(Icons.add, size: 18),
                          label: Text('향수 담기',
                              style: GoogleFonts.notoSans(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    if (_wishes.isEmpty)
                      _buildEmptyState()
                    else ...[
                      Text('샀으면 "샀어요"를 눌러 내 향수 서랍으로 옮기세요.',
                          style: GoogleFonts.notoSans(fontSize: 12.5, color: _muted)),
                      const SizedBox(height: 14),
                      ..._wishes.map(_buildCard),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildCard(Map<String, dynamic> perfume) {
    final accords =
        List<String>.from(perfume['accords'] ?? []).take(3).map(accordLabel).join(' · ');
    final compare = _compare(perfume);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _openDetail(perfume),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFECE7DE)),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  MiniBottle(perfume: perfume, width: 58),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (perfume['brand'] ?? '').toString().toUpperCase(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 12.5,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                            color: _accent,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          perfume['name'] ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 19,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1F1F1F),
                          ),
                        ),
                        if (accords.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(accords,
                              style: GoogleFonts.notoSans(fontSize: 12, color: _muted)),
                        ],
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Color(0xFFB5AC9E)),
                ],
              ),
              if (compare != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F3EB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(compare.$1, size: 15, color: _accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(compare.$2,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.notoSans(
                                fontSize: 12.5, height: 1.35, color: const Color(0xFF5E5446))),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF3B352D),
                        side: const BorderSide(color: Color(0xFFDED8CE)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape:
                            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _moveToDrawer(perfume),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 17),
                      label: Text('샀어요 · 서랍으로 옮기기',
                          style: GoogleFonts.notoSans(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.favorite, size: 22, color: Color(0xFFB0605F)),
                    tooltip: '위시리스트에서 빼기',
                    onPressed: () => _remove(perfume),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 90, horizontal: 14),
      child: Column(
        children: [
          const Icon(Icons.favorite_border, size: 46, color: Color(0xFFC9BBA4)),
          const SizedBox(height: 14),
          Text('아직 담은 향수가 없습니다',
              style: GoogleFonts.notoSans(
                  fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF3B352D))),
          const SizedBox(height: 6),
          Text(
            '추천 결과나 향수 검색에서 ♡ 위시 버튼을 눌러 사고 싶은 향수를 모아보세요.',
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSans(fontSize: 12.5, color: _muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}
