import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

// 위시·피드백 문서에서 향수 정보 꺼내기
// 사실 정보(perfume)가 없으면(이전 버전에서 남긴 기록) 저장된 최소 정보로 대체
Map<String, dynamic> perfumeOfDoc(Map<String, dynamic> doc) {
  final perfume = Map<String, dynamic>.from(doc['perfume'] ?? {});
  if (perfume.isNotEmpty) return perfume;
  return {
    'id': doc['perfumeId'] ?? '',
    'brand': doc['brand'] ?? '',
    'name': doc['name'] ?? '',
    'accords': doc['accords'] ?? [],
  };
}

// 최소 정보만 있는 향수는 서버 DB에서 전체 정보를 찾아 채움 (상세 화면·서랍 저장용)
Future<Map<String, dynamic>> fullPerfumeInfo(Map<String, dynamic> perfume) async {
  if (perfume['tier'] != null) return perfume;
  try {
    final uri = Uri.parse('$kApiBaseUrl/perfumes/search')
        .replace(queryParameters: {'q': '${perfume['name']}', 'limit': '30'});
    final res = await http.get(uri);
    final results =
        List<Map<String, dynamic>>.from(jsonDecode(utf8.decode(res.bodyBytes))['results'] ?? []);
    return results.firstWhere((r) => r['id'] == perfume['id'], orElse: () => perfume);
  } catch (_) {
    return perfume;
  }
}
