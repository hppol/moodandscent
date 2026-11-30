// ==========================================
// 향 노트 / 어코드 한국어 표기 (DB에 자주 나오는 것 위주, 없으면 영어 그대로)
// ==========================================

const Map<String, String> _accordKr = {
  'woody': '우디', 'citrus': '시트러스', 'sweet': '스위트', 'powdery': '파우더리',
  'aromatic': '아로마틱', 'warm spicy': '따뜻한 스파이시', 'fresh spicy': '상쾌한 스파이시',
  'soft spicy': '부드러운 스파이시', 'fruity': '프루티', 'vanilla': '바닐라', 'amber': '앰버',
  'musky': '머스키', 'floral': '플로럴', 'white floral': '화이트 플로럴',
  'yellow floral': '옐로 플로럴', 'green': '그린', 'fresh': '프레시', 'rose': '로즈',
  'leather': '레더', 'patchouli': '패출리', 'iris': '아이리스', 'earthy': '어시',
  'balsamic': '발사믹', 'aquatic': '아쿠아틱', 'marine': '마린', 'ozonic': '오존',
  'lavender': '라벤더', 'tobacco': '타바코', 'oud': '오우드', 'smoky': '스모키',
  'animalic': '애니멀릭', 'violet': '바이올렛', 'tuberose': '튜베로즈', 'honey': '허니',
  'coffee': '커피', 'cherry': '체리', 'coconut': '코코넛', 'almond': '아몬드',
  'mossy': '모시', 'herbal': '허벌', 'salty': '솔티', 'tropical': '트로피컬',
  'cinnamon': '시나몬', 'caramel': '캐러멜', 'chocolate': '초콜릿', 'cacao': '카카오',
  'rum': '럼', 'nutty': '너티', 'metallic': '메탈릭', 'mineral': '미네랄',
  'aldehydic': '알데하이드', 'lactonic': '락토닉(크리미)', 'conifer': '침엽수',
  'soapy': '비누', 'sour': '사워', 'coca-cola': '콜라', 'terpenic': '테르펜',
  'champagne': '샴페인', 'cannabis': '대마', 'beeswax': '밀랍', 'camphor': '캠퍼',
  'vodka': '보드카', 'anis': '아니스',
};

const Map<String, String> _noteKr = {
  'musk': '머스크', 'white musk': '화이트 머스크', 'bergamot': '베르가못',
  'calabrian bergamot': '칼라브리안 베르가못', 'sandalwood': '샌달우드', 'jasmine': '재스민',
  'jasmine sambac': '재스민 삼박', 'egyptian jasmine': '이집트 재스민', 'amber': '앰버',
  'vanilla': '바닐라', 'vanille': '바닐라', 'madagascar vanilla': '마다가스카르 바닐라',
  'bourbon vanilla': '버번 바닐라', 'vanilla orchid': '바닐라 오키드', 'patchouli': '패출리',
  'indonesian patchouli leaf': '인도네시아 패출리 잎', 'rose': '장미', 'bulgarian rose': '불가리안 로즈',
  'turkish rose': '터키 로즈', 'damask rose': '다마스크 로즈', 'cedar': '시더',
  'virginia cedar': '버지니아 시더', 'vetiver': '베티버', 'haitian vetiver': '아이티 베티버',
  'tonka bean': '통카빈', 'mandarin orange': '만다린 오렌지', 'iris': '아이리스',
  'orris root': '오리스 뿌리', 'orris': '오리스', 'orange blossom': '오렌지 블라썸',
  'african orange flower': '아프리칸 오렌지 플라워', 'pink pepper': '핑크 페퍼',
  'lemon': '레몬', 'amalfi lemon': '아말피 레몬', 'lavender': '라벤더', 'leather': '레더',
  'suede': '스웨이드', 'lily-of-the-valley': '은방울꽃', 'cardamom': '카다멈',
  'violet': '바이올렛', 'violet leaf': '바이올렛 잎', 'oakmoss': '오크모스', 'oak moss': '오크모스',
  'moss': '이끼', 'peach': '복숭아', 'black currant': '블랙커런트', 'cassis': '카시스',
  'benzoin': '벤조인', 'ylang-ylang': '일랑일랑', 'geranium': '제라늄', 'cinnamon': '시나몬',
  'incense': '인센스', 'olibanum': '올리바넘(유향)', 'ginger': '생강', 'grapefruit': '자몽',
  'saffron': '사프란', 'nutmeg': '넛맥', 'agarwood (oud)': '오우드', 'peony': '작약',
  'freesia': '프리지아', 'labdanum': '랍다넘', 'tuberose': '튜베로즈', 'woody notes': '우디 노트',
  'woodsy notes': '우디 노트', 'ambergris': '앰버그리스', 'heliotrope': '헬리오트로프',
  'pear': '배', 'pepper': '후추', 'black pepper': '흑후추', 'neroli': '네롤리',
  'coriander': '고수 씨', 'orange': '오렌지', 'bitter orange': '비터 오렌지', 'plum': '자두',
  'green notes': '그린 노트', 'mint': '민트', 'apple': '사과', 'red apple': '빨간 사과',
  'pineapple': '파인애플', 'guaiac wood': '구아이악우드', 'orchid': '난초', 'coconut': '코코넛',
  'ambroxan': '앰브록산', 'raspberry': '라즈베리', 'lime': '라임', 'magnolia': '목련',
  'aldehydes': '알데하이드', 'caramel': '캐러멜', 'spices': '스파이스', 'fig': '무화과',
  'almond': '아몬드', 'ambrette (musk mallow)': '앰브레트', 'tobacco': '타바코',
  'tobacco leaf': '담뱃잎', 'praline': '프랄린', 'carnation': '카네이션', 'rosemary': '로즈마리',
  'gardenia': '치자꽃', 'cloves': '정향', 'clove': '정향', 'cashmeran': '캐시머란',
  'cashmere wood': '캐시미어 우드', 'lily': '백합', 'basil': '바질', 'mimosa': '미모사',
  'citruses': '시트러스', 'litchi': '리치', 'tea': '차', 'green tea': '녹차', 'mate': '마테',
  'galbanum': '갈바넘', 'honey': '꿀', 'amberwood': '앰버우드', 'styrax': '스티락스',
  'lotus': '연꽃', 'water lily': '수련', 'birch': '자작나무', 'clary sage': '클라리 세이지',
  'sage': '세이지', 'coffee': '커피', 'apricot': '살구', 'osmanthus': '금목서', 'rum': '럼',
  'juniper berries': '주니퍼 베리', 'juniper': '주니퍼', 'red berries': '레드 베리',
  'opoponax': '오포포낙스', 'caraway': '캐러웨이', 'blackberry': '블랙베리',
  'sea notes': '바다 노트', 'cyclamen': '시클라멘', 'petitgrain': '쁘띠그레인', 'sugar': '설탕',
  'brazilian rosewood': '브라질 로즈우드', 'melon': '멜론', 'licorice': '감초',
  'narcissus': '수선화', 'angelica': '안젤리카', 'lilac': '라일락', 'tangerine': '탄제린',
  'thyme': '타임', 'artemisia': '쑥', 'cacao': '카카오', 'honeysuckle': '인동덩굴',
  'cypress': '사이프러스', 'myrrh': '몰약', 'white flowers': '흰 꽃', 'citron': '시트론',
  'iso e super': '이소 이 슈퍼', 'civet': '시벳', 'anise': '아니스', 'star anise': '팔각',
  'cumin': '커민', 'papyrus': '파피루스', 'floral notes': '플로럴 노트',
  'marshmallow': '마시멜로', 'dried fruits': '말린 과일', 'pomegranate': '석류',
  'nectarine': '천도복숭아', 'salt': '소금',
};

String accordLabel(String accord) => _accordKr[accord] ?? accord;

String noteLabel(String note) => _noteKr[note.toLowerCase()] ?? note;

// 향 계열별 대표 색 (내 향수 서랍의 향수병 색). 없는 계열은 중립 베이지
const Map<String, int> _accordColor = {
  'woody': 0xFF8B6B4A, 'citrus': 0xFFE3B93C, 'sweet': 0xFFD98BA5, 'powdery': 0xFFCDB7D6,
  'aromatic': 0xFF7FA08C, 'warm spicy': 0xFFB5623E, 'fresh spicy': 0xFF9DB36A,
  'soft spicy': 0xFFC79A6B, 'fruity': 0xFFE58B6B, 'vanilla': 0xFFE6CFA0, 'amber': 0xFFC98A3A,
  'musky': 0xFFD9CFC6, 'floral': 0xFFE7A6B8, 'white floral': 0xFFEDE6D6, 'yellow floral': 0xFFE9CF6E,
  'green': 0xFF7DAA6A, 'fresh': 0xFF9CCFD0, 'rose': 0xFFD4728A, 'leather': 0xFF6B4A3A,
  'patchouli': 0xFF7A6A4F, 'iris': 0xFFA9A3D0, 'earthy': 0xFF8A7A5E, 'balsamic': 0xFF9C6B4E,
  'aquatic': 0xFF6FB3D2, 'marine': 0xFF5D9DBF, 'ozonic': 0xFFBFDDE8, 'lavender': 0xFF9C8FCB,
  'tobacco': 0xFF7B5A3C, 'oud': 0xFF5A4030, 'smoky': 0xFF7D7773, 'animalic': 0xFF8C6E5A,
  'violet': 0xFF8E79B8, 'tuberose': 0xFFF0DCE0, 'honey': 0xFFDDAA3B, 'coffee': 0xFF6B4B36,
  'cherry': 0xFFB43C4E, 'coconut': 0xFFEDE3D0, 'almond': 0xFFDCC7A6, 'mossy': 0xFF6E8660,
  'herbal': 0xFF86A86F, 'tropical': 0xFFEFA24B, 'cinnamon': 0xFFA9643A, 'caramel': 0xFFC98B4B,
  'chocolate': 0xFF5E3D2E, 'cacao': 0xFF6A4632, 'rum': 0xFF9A5B33, 'nutty': 0xFFB08C62,
  'aldehydic': 0xFFE4E0DA, 'lactonic': 0xFFF1E6D4, 'conifer': 0xFF4F7A5E, 'soapy': 0xFFD6E6EC,
};

int accordColorValue(String? accord) => _accordColor[accord] ?? 0xFFCDBFA8;
