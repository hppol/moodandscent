import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../services/scent_store.dart';
import 'perfume_detail_screen.dart';
import 'search_screen.dart';

// MY PICKS: 내가 반응을 남긴 향수 모음
// - 위시: 사고 싶은 향수 (Firestore 'wishlist')
// - 좋아요 / 별로예요: 다음 추천에 반영되는 피드백 (Firestore 'feedback')
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

enum _PickKind { wish, like, dislike }

class _WishlistScreenState extends State<WishlistScreen> {
  List<Map<String, dynamic>> _wishes = [];
  List<Map<String, dynamic>> _likes = [];
  List<Map<String, dynamic>> _dislikes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // 피드백 문서에 사실 정보(perfume)가 없으면(이전 버전에서 남긴 기록) 저장된 최소 정보로 대체
  Map<String, dynamic> _perfumeOf(Map<String, dynamic> doc) {
    final perfume = Map<String, dynamic>.from(doc['perfume'] ?? {});
    if (perfume.isNotEmpty) return perfume;
    return {
      'id': doc['perfumeId'] ?? '',
      'brand': doc['brand'] ?? '',
      'name': doc['name'] ?? '',
      'accords': doc['accords'] ?? [],
    };
  }

  Future<void> _load() async {
    final results = await Future.wait([
      ScentStore.getWishlist(),
      ScentStore.getAllFeedback(),
    ]);
    if (!mounted) return;
    final feedback = results[1];
    setState(() {
      _wishes = results[0].map(_perfumeOf).toList();
      _likes = feedback.where((f) => f['vote'] == 1).map(_perfumeOf).toList();
      _dislikes =
          feedback.where((f) => f['vote'] == -1).map(_perfumeOf).toList();
      _isLoading = false;
    });
  }

  Future<void> _remove(_PickKind kind, Map<String, dynamic> perfume) async {
    final ok = kind == _PickKind.wish
        ? await ScentStore.setWished(perfume, false)
        : await ScentStore.setVote(perfume, 0);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(!ok
            ? '변경에 실패했습니다.'
            : switch (kind) {
                _PickKind.wish => '위시리스트에서 뺐습니다.',
                _PickKind.like => '좋아요를 취소했습니다.',
                _PickKind.dislike => '별로예요를 취소했습니다. 다시 추천 후보에 포함돼요.',
              }),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // 위시리스트의 향수를 샀을 때: 내 향수 서랍에 넣고 위시리스트에서는 뺌
  Future<void> _moveToDrawer(Map<String, dynamic> perfume) async {
    final full = await _fullInfo(perfume);
    final ok = await ScentStore.setOwned(full, true);
    if (ok) await ScentStore.setWished(perfume, false);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? '🧴 내 향수 서랍으로 옮겼어요.' : '서랍 저장에 실패했습니다.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // 최소 정보만 있는 향수는 상세 화면을 열기 전에 서버 DB에서 전체 정보를 찾아 채움
  Future<Map<String, dynamic>> _fullInfo(Map<String, dynamic> perfume) async {
    if (perfume['tier'] != null) return perfume;
    try {
      final uri = Uri.parse('$kApiBaseUrl/perfumes/search')
          .replace(queryParameters: {'q': '${perfume['name']}', 'limit': '30'});
      final res = await http.get(uri);
      final results = List<Map<String, dynamic>>.from(
          jsonDecode(utf8.decode(res.bodyBytes))['results'] ?? []);
      return results.firstWhere((r) => r['id'] == perfume['id'],
          orElse: () => perfume);
    } catch (_) {
      return perfume;
    }
  }

  Future<void> _openDetail(Map<String, dynamic> perfume) async {
    final full = await _fullInfo(perfume);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PerfumeDetailScreen(perfume: full)),
    );
    _load(); // 상세 화면에서 반응을 바꿨을 수 있음
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new,
                size: 18, color: Color(0xFF222222)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'MY PICKS',
            style: GoogleFonts.cormorantGaramond(
              letterSpacing: 3.5,
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: const Color(0xFF1E1E1E),
            ),
          ),
          actions: [
            IconButton(
              icon:
                  const Icon(Icons.search, size: 22, color: Color(0xFF222222)),
              tooltip: '향수 검색해서 담기',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                );
                _load();
              },
            ),
          ],
          bottom: TabBar(
            labelColor: const Color(0xFF1F1F1F),
            unselectedLabelColor: const Color(0xFF8C8374),
            indicatorColor: const Color(0xFF8C7B65),
            labelStyle: GoogleFonts.notoSans(
                fontSize: 13.5, fontWeight: FontWeight.w700),
            unselectedLabelStyle: GoogleFonts.notoSans(
                fontSize: 13.5, fontWeight: FontWeight.w500),
            tabs: [
              Tab(text: '♡ 위시 ${_wishes.length}'),
              Tab(text: '👍 좋아요 ${_likes.length}'),
              Tab(text: '👎 별로예요 ${_dislikes.length}'),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF8C7B65)))
            : TabBarView(
                children: [
                  _buildTab(
                    kind: _PickKind.wish,
                    items: _wishes,
                    hint: '사고 싶은 향수 모음이에요. 샀으면 "샀어요"를 눌러 내 향수 서랍으로 옮기세요.',
                    emptyIcon: Icons.favorite_border,
                    emptyTitle: '아직 담은 향수가 없습니다',
                    emptyBody: '추천 결과나 🔍 향수 검색에서 ♡ 위시 버튼을 눌러 사고 싶은 향수를 모아보세요.',
                  ),
                  _buildTab(
                    kind: _PickKind.like,
                    items: _likes,
                    hint: '이 향수들과 비슷한 향 계열이 다음 추천에서 우선돼요.',
                    emptyIcon: Icons.thumb_up_outlined,
                    emptyTitle: '아직 좋아요한 향수가 없습니다',
                    emptyBody: '마음에 드는 향수에 👍를 누르면 비슷한 계열을 더 추천해 드려요.',
                  ),
                  _buildTab(
                    kind: _PickKind.dislike,
                    items: _dislikes,
                    hint: '이 향수들은 추천 후보에서 빠져 있어요. 취소하면 다시 추천될 수 있어요.',
                    emptyIcon: Icons.thumb_down_outlined,
                    emptyTitle: '별로예요를 누른 향수가 없습니다',
                    emptyBody: '취향이 아닌 향수에 👎를 누르면 다음 추천부터 제외돼요.',
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildTab({
    required _PickKind kind,
    required List<Map<String, dynamic>> items,
    required String hint,
    required IconData emptyIcon,
    required String emptyTitle,
    required String emptyBody,
  }) {
    if (items.isEmpty) return _buildEmptyState(emptyIcon, emptyTitle, emptyBody);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 2),
            child: Text(
              hint,
              style: GoogleFonts.notoSans(
                  fontSize: 12, color: const Color(0xFF8C8374)),
            ),
          );
        }
        return _buildCard(kind, items[i - 1]);
      },
    );
  }

  // 브랜드·이름만 보여주고, 누르면 상세 화면(노트·비슷한 향수·나와의 기록·Fragrantica 링크)
  Widget _buildCard(_PickKind kind, Map<String, dynamic> perfume) {
    final tierMark = switch (perfume['tier']) {
      'luxury' => '👑  ',
      'affordable' => '🌿  ',
      _ => '',
    };
    final (icon, color, tooltip) = switch (kind) {
      _PickKind.wish => (
          Icons.favorite,
          const Color(0xFFB0605F),
          '위시리스트에서 빼기'
        ),
      _PickKind.like => (
          Icons.thumb_up,
          const Color(0xFF5E7A55),
          '좋아요 취소'
        ),
      _PickKind.dislike => (
          Icons.thumb_down,
          const Color(0xFF9A5B4F),
          '별로예요 취소'
        ),
    };
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _openDetail(perfume),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFECE7DE)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$tierMark${(perfume['brand'] ?? '').toString().toUpperCase()}',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.2,
                      color: const Color(0xFF8C7B65),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    perfume['name'] ?? '',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F1F1F),
                    ),
                  ),
                ],
              ),
            ),
            if (kind == _PickKind.wish)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF8C7B65),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => _moveToDrawer(perfume),
                child: Text('샀어요',
                    style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: Icon(icon, size: 20, color: color),
              tooltip: tooltip,
              onPressed: () => _remove(kind, perfume),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFB5AC9E)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String title, String body) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 46, color: const Color(0xFFC9BBA4)),
            const SizedBox(height: 14),
            Text(
              title,
              style: GoogleFonts.notoSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF3B352D),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: GoogleFonts.notoSans(
                fontSize: 12.5,
                color: const Color(0xFF8C8374),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
