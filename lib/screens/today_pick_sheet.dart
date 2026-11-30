import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../utils/scent_labels.dart';

// ==========================================
// 오늘 뭐 뿌릴까?: 서랍 안에서 오늘 뿌릴 향수 2개를 가볍게 추천 (서버 /drawer/today)
// - 글을 비워 두면 오늘 기온·날씨만으로 (AI 없음), 글을 쓰면 그 상황에 맞게
// - 최근에 뿌린 향수는 뒤로, 오래 안 뿌린 향수는 앞으로
// ==========================================
class TodayPickSheet extends StatefulWidget {
  final Future<void> Function(Map<String, dynamic> perfume) onDecide;

  const TodayPickSheet({super.key, required this.onDecide});

  @override
  State<TodayPickSheet> createState() => _TodayPickSheetState();
}

const _accent = Color(0xFF8C7B65);
const _muted = Color(0xFF8C8374);

class _TodayPickSheetState extends State<TodayPickSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _request(); // 열자마자 오늘 날씨 기준으로 먼저 보여줌
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final req = http.MultipartRequest('POST', Uri.parse('$kApiBaseUrl/drawer/today'))
        ..fields['mood_text'] = _controller.text.trim();
      final res = await http.Response.fromStream(await req.send());
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (data['status'] == 'success') {
          _result = Map<String, dynamic>.from(data);
        } else {
          _error = data['message']?.toString() ?? '추천을 불러오지 못했어요.';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'AI 서버에 연결할 수 없습니다. 서버가 켜져 있는지 확인해 주세요.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final picks = List<Map<String, dynamic>>.from(_result?['picks'] ?? []);
    final byMood = _result?['basis'] == 'mood';
    final wanted =
        List<String>.from(_result?['wanted_accords'] ?? []).take(4).map(accordLabel).join(' · ');
    final basisText = byMood ? '적어 주신 상황 기준' : '오늘 날씨에 어울리는 계열';

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('오늘 뭐 뿌릴까?',
                style: GoogleFonts.notoSans(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('내 향수 서랍 안에서 골라요. 최근에 뿌린 향수는 뒤로 미뤄요.',
                style: GoogleFonts.notoSans(fontSize: 12.5, color: _muted)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _request(),
                    decoration: InputDecoration(
                      hintText: '오늘 일정이나 기분 (비워 두면 날씨로 골라요)',
                      hintStyle:
                          GoogleFonts.notoSans(fontSize: 12.5, color: const Color(0xFFA39A8C)),
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE6E0D4)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE6E0D4)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _loading ? null : _request,
                  child: Text('다시 고르기',
                      style: GoogleFonts.notoSans(fontSize: 12.5, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator(color: _accent)),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Text(_error!,
                    style: GoogleFonts.notoSans(fontSize: 13, color: const Color(0xFF9A5B4F))),
              )
            else ...[
              Text(
                '🌤️ ${_result?['weather_badge'] ?? ''} · $basisText${wanted.isEmpty ? '' : ' ($wanted)'}',
                style: GoogleFonts.notoSans(fontSize: 12, color: const Color(0xFF5E5446)),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < picks.length; i++) _pickCard(picks[i], i == 0),
            ],
          ],
        ),
      ),
    );
  }

  Widget _pickCard(Map<String, dynamic> pick, bool first) {
    final perfume = Map<String, dynamic>.from(pick['perfume'] ?? {});
    final matched = List<String>.from(pick['matched_accords'] ?? []).map(accordLabel).join(', ');
    final days = pick['days_since_worn'];
    final worn = days == null
        ? '아직 안 뿌린 향수'
        : days == 0
            ? '오늘 뿌린 향수'
            : '뿌린 지 $days일';
    final accords = List<String>.from(perfume['accords'] ?? []);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: first ? const Color(0xFFFDF6EA) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: first ? const Color(0xFFEAD9B8) : const Color(0xFFECE7DE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: Color(accordColorValue(accords.isEmpty ? null : accords.first)),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(first ? '오늘의 픽' : '다른 선택지',
                  style: GoogleFonts.notoSans(
                      fontSize: 11.5, fontWeight: FontWeight.w700, color: _accent)),
            ],
          ),
          const SizedBox(height: 6),
          Text((perfume['brand'] ?? '').toString().toUpperCase(),
              style: GoogleFonts.cormorantGaramond(
                  fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2, color: _accent)),
          Text(perfume['name'] ?? '',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF1F1F1F))),
          const SizedBox(height: 6),
          Text(
            '${matched.isEmpty ? '서랍에서 가장 가까운 향' : '맞는 계열: $matched'} · $worn',
            style: GoogleFonts.notoSans(
                fontSize: 12, height: 1.4, color: const Color(0xFF4A5E43)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF3B352D),
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFDED8CE)),
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => widget.onDecide(perfume),
              icon: const Icon(Icons.event_available, size: 16),
              label: Text('오늘 이걸로 결정!',
                  style: GoogleFonts.notoSans(fontSize: 13, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
