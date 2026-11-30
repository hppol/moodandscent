import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../services/scent_store.dart';
import '../utils/scent_labels.dart';
import 'perfume_detail_screen.dart';
import 'search_screen.dart';
import 'today_pick_sheet.dart';

// ==========================================
// 내 향수 서랍: 실제로 가지고 있는 향수 (Firestore 'owned')
// - 선반 위 향수병: 병 색은 그 향수의 가장 강한 향 계열, 아래에 착용 횟수
// - 서랍 통계(향 계열 분포) · 오래 안 뿌린 향수 · 서랍에 없는 향 계열 제안
// 추천 기록(진열장)과 달리 향수 하나당 한 번만 들어감
// ==========================================
class OwnedDrawerView extends StatefulWidget {
  const OwnedDrawerView({super.key});

  @override
  State<OwnedDrawerView> createState() => _OwnedDrawerViewState();
}

const _accent = Color(0xFF8C7B65);
const _muted = Color(0xFF8C8374);

class _WearStat {
  int count = 0;
  String last = ''; // 'yyyy-MM-dd'
}

class _OwnedDrawerViewState extends State<OwnedDrawerView> {
  List<Map<String, dynamic>> _owned = [];
  Map<String, _WearStat> _wear = {};
  List<Map<String, dynamic>> _gaps = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([ScentStore.getOwned(), ScentStore.getWearLog()]);
    final owned = results[0] as List<Map<String, dynamic>>;
    final wearLog = results[1] as Map<String, Map<String, dynamic>>;
    final wear = <String, _WearStat>{};
    wearLog.forEach((dateKey, entry) {
      final id = ((entry['perfume'] as Map?)?['id'] ?? '').toString();
      if (id.isEmpty) return;
      final stat = wear.putIfAbsent(id, () => _WearStat());
      stat.count++;
      if (dateKey.compareTo(stat.last) > 0) stat.last = dateKey;
    });
    if (!mounted) return;
    setState(() {
      _owned = owned;
      _wear = wear;
      _isLoading = false;
    });
    _loadGaps(owned);
  }

  // 서랍에 없는 향 계열과 대표 향수 (서버가 DB에서 계산, AI 없음)
  Future<void> _loadGaps(List<Map<String, dynamic>> owned) async {
    if (owned.isEmpty) {
      if (mounted) setState(() => _gaps = []);
      return;
    }
    try {
      final uri = Uri.parse('$kApiBaseUrl/perfumes/gaps').replace(
          queryParameters: {'ids': owned.map((p) => p['id']).join(','), 'limit': '3'});
      final res = await http.get(uri);
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (mounted) {
        setState(() => _gaps = List<Map<String, dynamic>>.from(data['results'] ?? []));
      }
    } catch (_) {
      // 서버가 꺼져 있으면 이 칸만 생략
    }
  }

  Future<void> _openSearch() async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => const SearchScreen()));
    _load();
  }

  Future<void> _openDetail(Map<String, dynamic> perfume) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => PerfumeDetailScreen(perfume: perfume)));
    _load(); // 상세 화면에서 보유를 해제했을 수 있음
  }

  Future<void> _confirmRemove(Map<String, dynamic> perfume) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFBF9F5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('서랍에서 뺄까요?',
            style: GoogleFonts.notoSans(fontWeight: FontWeight.w700, fontSize: 16)),
        content: Text('${perfume['brand'] ?? ''} · ${perfume['name'] ?? ''}',
            style: GoogleFonts.notoSans(fontSize: 13, color: const Color(0xFF55504A))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('취소', style: GoogleFonts.notoSans(color: const Color(0xFF7A7062))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('빼기',
                style: GoogleFonts.notoSans(
                    color: const Color(0xFFB33927), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ScentStore.setOwned(perfume, false);
      _load();
    }
  }

  Future<void> _wearToday(Map<String, dynamic> perfume) async {
    final ok = await ScentStore.setWear(
        dateKey: ScentStore.dateKey(DateTime.now()), perfume: perfume);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? '📅 오늘 착용 기록에 ${perfume['name']}을(를) 남겼어요.'
            : '착용 기록 저장에 실패했습니다.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openTodayPick() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF9F8F6),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => TodayPickSheet(
        onDecide: (perfume) async {
          Navigator.pop(sheetContext);
          await _wearToday(perfume);
        },
      ),
    );
  }

  int? _daysSince(String dateKey) {
    if (dateKey.isEmpty) return null;
    final p = dateKey.split('-');
    final d = DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).difference(d).inDays;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: _accent));
    }
    if (_owned.isEmpty) return _buildEmptyState();

    // 향 계열 분포: 향수마다 가장 강한 계열 3개
    final accordCount = <String, int>{};
    for (final p in _owned) {
      for (final a in List<String>.from(p['accords'] ?? []).take(3)) {
        accordCount[a] = (accordCount[a] ?? 0) + 1;
      }
    }
    final accordTotal = accordCount.values.fold<int>(0, (a, b) => a + b);
    final topAccords = accordCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // 오래 안 뿌린 향수: 기록이 없거나 14일 넘게 지난 것, 오래된 순
    final resting = _owned.where((p) {
      final days = _daysSince(_wear[p['id']]?.last ?? '');
      return days == null || days >= 14;
    }).toList()
      ..sort((a, b) =>
          (_wear[a['id']]?.last ?? '').compareTo(_wear[b['id']]?.last ?? ''));

    final rows = <List<Map<String, dynamic>>>[];
    for (var i = 0; i < _owned.length; i += 3) {
      rows.add(_owned.sublist(i, (i + 3).clamp(0, _owned.length)));
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Row(
              children: [
                Text('보유 향수 ${_owned.length}병',
                    style: GoogleFonts.notoSans(
                        fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF1F1F1F))),
                const Spacer(),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: _accent),
                  onPressed: _openSearch,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text('향수 넣기',
                      style: GoogleFonts.notoSans(fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            // 내 컬렉션의 향 계열 분포
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: topAccords.take(5).map((e) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE6E0D4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                            color: Color(accordColorValue(e.key)), shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${accordLabel(e.key)} ${(e.value / accordTotal * 100).round()}%',
                        style: GoogleFonts.notoSans(fontSize: 11.5, color: const Color(0xFF4A443C)),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            // 오늘 뭐 뿌릴까?: 서랍 안에서 오늘 날씨(또는 한 줄 글)에 맞는 향수 고르기
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E1E1E),
                foregroundColor: const Color(0xFFFAF7F2),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _openTodayPick,
              icon: const Icon(Icons.auto_awesome, size: 17, color: Color(0xFFE2C275)),
              label: Text('오늘 뭐 뿌릴까?',
                  style: GoogleFonts.notoSans(fontSize: 14, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 14),

            for (final row in rows) _shelfRow(row),

            if (resting.isNotEmpty) ...[
              const SizedBox(height: 8),
              _sectionTitle('오래 안 뿌린 향수', '2주 넘게 기록이 없는 향수예요.'),
              for (final p in resting.take(3)) _restingTile(p),
            ],

            if (_gaps.isNotEmpty) ...[
              const SizedBox(height: 16),
              _sectionTitle('서랍에 없는 향 계열', '가진 향수들에 없는 계열과, 그 계열의 대표 향수예요.'),
              for (final g in _gaps) _gapTile(g),
            ],

            const SizedBox(height: 14),
            Text('향수병을 누르면 상세 정보를, 길게 누르면 서랍에서 뺄 수 있어요.',
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSans(fontSize: 11, color: const Color(0xFFA69D8F))),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.notoSans(
                  fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF1F1F1F))),
          const SizedBox(height: 2),
          Text(subtitle, style: GoogleFonts.notoSans(fontSize: 12, color: _muted)),
        ],
      ),
    );
  }

  Widget _shelfRow(List<Map<String, dynamic>> row) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -1.1),
                    radius: 1.1,
                    colors: [Color(0xFFFFFBF1), Color(0x00F7F5F0)],
                  ),
                ),
              ),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: row.map(_bottle).toList(),
              ),
              const SizedBox(height: 8),
              Container(
                height: 7,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
                  gradient: LinearGradient(
                      colors: [Color(0xFFB59775), Color(0xFFA2835F), Color(0xFFB59775)]),
                ),
              ),
              Container(
                height: 10,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(3)),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7A5E44), Color(0xFF5A4331)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 향수병: 유리 색 = 가장 강한 향 계열의 색
  Widget _bottle(Map<String, dynamic> perfume) {
    final accords = List<String>.from(perfume['accords'] ?? []);
    final tint = Color(accordColorValue(accords.isEmpty ? null : accords.first));
    final stat = _wear[perfume['id']];
    final wearLabel = stat == null ? '아직 안 뿌림' : '${stat.count}회 착용';

    return GestureDetector(
      onTap: () => _openDetail(perfume),
      onLongPress: () => _confirmRemove(perfume),
      child: SizedBox(
        width: 98,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4), bottom: Radius.circular(2)),
                gradient: const LinearGradient(
                  colors: [Color(0xFFE9D3A3), Color(0xFFB8955A), Color(0xFF8E6E3B)],
                  stops: [0.0, 0.55, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.18),
                      blurRadius: 3,
                      offset: const Offset(0, 1)),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFDCD3C2),
                border: Border.all(color: const Color(0xFFCFC4AF), width: 0.8),
              ),
            ),
            Container(
              width: 90,
              height: 116,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24), bottom: Radius.circular(12)),
                gradient: LinearGradient(
                  colors: [
                    Color.lerp(Colors.white, tint, 0.28)!,
                    Color.lerp(Colors.white, tint, 0.62)!,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Color.lerp(const Color(0xFFE0D6C3), tint, 0.35)!, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF382A1E).withOpacity(0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // 라벨
                  Center(
                    child: Container(
                      width: 66,
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFDF8).withOpacity(0.92),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFE6DCC8)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            (perfume['brand'] ?? '').toString().toUpperCase(),
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 8.5,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: const Color(0xFF3A2F22),
                            ),
                          ),
                          if (accords.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              accordLabel(accords.first),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.notoSans(fontSize: 8, color: _muted),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  // 유리 반사광
                  Positioned(
                    left: 4,
                    top: 12,
                    bottom: 16,
                    child: Container(
                      width: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.white.withOpacity(0.9), Colors.white.withOpacity(0.0)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 98,
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                gradient: const LinearGradient(colors: [Color(0xFFF6EBD3), Color(0xFFE6D3AB)]),
                border: Border.all(color: const Color(0xFFD5C19A)),
              ),
              child: Text(
                perfume['name'] ?? '',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 10,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF3A2F22),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(wearLabel, style: GoogleFonts.notoSans(fontSize: 9.5, color: _muted)),
          ],
        ),
      ),
    );
  }

  Widget _tile({required Widget child, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFECE7DE)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _restingTile(Map<String, dynamic> perfume) {
    final days = _daysSince(_wear[perfume['id']]?.last ?? '');
    return _tile(
      onTap: () => _openDetail(perfume),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${perfume['brand'] ?? ''} · ${perfume['name'] ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.notoSans(
                        fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF2B2824))),
                const SizedBox(height: 2),
                Text(days == null ? '아직 착용 기록이 없어요' : '마지막으로 뿌린 지 $days일',
                    style: GoogleFonts.notoSans(fontSize: 11.5, color: _muted)),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: _accent),
            onPressed: () => _wearToday(perfume),
            child: Text('오늘 뿌렸어요',
                style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _gapTile(Map<String, dynamic> gap) {
    final perfume = Map<String, dynamic>.from(gap['perfume'] ?? {});
    final accord = (gap['accord'] ?? '').toString();
    return _tile(
      onTap: () => _openDetail(perfume),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration:
                BoxDecoration(color: Color(accordColorValue(accord)), shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${accordLabel(accord)} 계열이 없어요',
                    style: GoogleFonts.notoSans(
                        fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF2B2824))),
                const SizedBox(height: 2),
                Text('이런 건 어때요? ${perfume['brand'] ?? ''} · ${perfume['name'] ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.notoSans(fontSize: 11.5, color: const Color(0xFF6B7A62))),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: Icon(Icons.chevron_right, color: Color(0xFFB5AC9E)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inventory_2_outlined, size: 46, color: Color(0xFFC9BBA4)),
            const SizedBox(height: 14),
            Text('서랍이 비어 있어요',
                style: GoogleFonts.notoSans(
                    fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF3B352D))),
            const SizedBox(height: 6),
            Text(
              '실제로 가지고 있는 향수를 넣어 보세요.\n검색이나 추천 결과에서 "보유" 버튼을 누르면 돼요.',
              textAlign: TextAlign.center,
              style: GoogleFonts.notoSans(fontSize: 12.5, color: _muted, height: 1.5),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E1E1E),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _openSearch,
              icon: const Icon(Icons.search, size: 18),
              label: Text('향수 검색해서 넣기',
                  style: GoogleFonts.notoSans(fontSize: 13.5, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}
