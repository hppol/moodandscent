# ==========================================
# 브랜드 분류표
# - niche     : 니치·하이엔드 하우스   → 추천 등급 luxury, 웬만한 향수는 모두 포함
# - designer  : 디자이너·대형 브랜드    → 추천 등급 luxury, 향수가 매우 많아 널리 알려진 것만 포함
# - affordable: 대중·가성비 브랜드      → 추천 등급 affordable (가성비 대안 후보)
# 데이터셋의 브랜드 표기(URL 슬러그)와 비교할 때는 normalize_brand()로 정규화한 키를 사용합니다.
# 여기에 없는 브랜드의 향수는 DB에 들어가지 않습니다. (등급을 확실히 아는 브랜드만 등록)
# ==========================================

NICHE_BRANDS = [
    "Diptyque", "Le Labo", "Byredo", "Frederic Malle", "Maison Francis Kurkdjian",
    "Creed", "Kilian", "By Kilian", "Aesop", "Maison Martin Margiela",
    "Maison Margiela", "Santa Maria Novella", "Penhaligon's", "Jo Malone London",
    "Acqua di Parma", "Serge Lutens", "L'Artisan Parfumeur", "Atelier Cologne",
    "Xerjoff", "Parfums de Marly", "Amouage", "Initio Parfums Prives", "Nishane",
    "Memo Paris", "Ormonde Jayne", "Juliette Has A Gun", "D.S. & Durga",
    "Maison Crivelli", "Goldfield & Banks Australia", "Escentric Molecules",
    "Louis Vuitton", "Annick Goutal", "Goutal", "Etat Libre d'Orange", "Comme des Garcons",
    "Mancera", "Montale", "Histoires de Parfums", "Floraiku", "Ex Nihilo", "BDK Parfums",
    "Vilhelm Parfumerie", "Roja Dove", "Clive Christian",
    # --- 추가 니치 하우스 ---
    "Boadicea-the-Victorious", "M-Micallef", "Bond-No-9", "Caron", "Tiziana-Terenzi",
    "Miller-Harris", "Nicolai-Parfumeur-Createur", "Fueguia-1833", "Areej-Le-Dore", "Bois-1920",
    "Les-Parfums-de-Rosine", "House-Of-Sillage", "Pierre-Guillaume-Paris", "Franck-Boclet",
    "Laurent-Mazzone-Parfums", "Gritti", "The-Merchant-of-Venice", "Sospiro-Perfumes",
    "Zoologist-Perfumes", "Maitre-Parfumeur-et-Gantier", "Nobile-1942", "Filippo-Sorcinelli",
    "Bortnikoff", "Fragrance-Du-Bois", "Moresque", "Farmacia-SS-Annunziata", "Lubin", "Illuminum",
    "V-Canto", "Rance-1795", "Alexandre-J", "Houbigant", "Mizensir", "Eisenberg", "Carner-Barcelona",
    "Haute-Fragrance-Company-HFC", "The-House-of-Oud", "Robert-Piguet", "The-Different-Company",
    "Il-Profvmo", "D-ORSAY", "Laboratorio-Olfattivo", "Perris-Monte-Carlo", "Royal-Crown",
    "Sultan-Pasha-Attars", "Thameen", "Jovoy-Paris", "Stephane-Humbert-Lucas-777", "Tauer-Perfumes",
    "Lorenzo-Villoresi", "Les-Liquides-Imaginaires", "DSH-Perfumes", "Lorenzo-Pazzaglia", "WIDIAN",
    "Ramon-Monegal", "Masque-Milano", "Electimuss", "Profumum-Roma", "Vertus", "MDCI-Parfums",
    "Amouroud", "Mark-Buxton", "James-Heeley", "Heretic-Parfums", "Oriza-L-Legrand", "Parfum-d-Empire",
    "BORNTOSTANDOUT", "Le-Galion", "Atelier-des-Ors", "Keiko-Mecheri", "Olfactive-Studio",
    "Teo-Cabanel", "Profumi-del-Forte", "Orlov-Paris", "Mind-Games", "Kajal", "Frapin", "Carthusia",
    "Jacques-Zolty", "Maria-Candida-Gentile", "Brecourt", "Imaginary-Authors",
    "Rosendo-Mateu-Olfactive-Expressions", "Jardins-d-Ecrivains", "The-Woods-Collection",
    "ZARKOPERFUME", "Francesca-dell-Oro", "Francesca-Bianchi", "Evody-Parfums", "Attar-Collection",
    "Mona-di-Orio", "The-Spirit-of-Dubai", "Ojar", "MiN-New-York", "House-of-Matriarch",
    "Jul-et-Mad-Paris", "Les-EAUX-Primordiales", "Eau-D-Italie", "Agonist", "Bohoboco",
    "Thomas-Kosmala", "Miguel-Matos", "Alghabra-Parfums", "biehl-parfumkunstwerke", "Czech-Speake",
    "Gallivant", "Mendittorosa", "Kerosene", "Astrophil-Stella", "Arquiste", "Chris-Collins",
    "Memoize-London", "Nasomatto", "Orto-Parisi", "Henry-Jacques", "Aedes-de-Venustas",
    "Andrea-Maack", "Essential-Parfums", "Fort-Manle", "Eric-Buterbaugh-Florals", "Grossmith",
    "BeauFort-London", "Olympic-Orchids-Artisan-Perfumes", "Rook-Perfumes", "Blood-Concept", "Abel",
    "Atelier-Materi", "Aftelier", "Bruno-Acampora", "Roos-Roos", "Roads", "Akro", "Simone-Andreoli",
    "Jorum-Studio", "Nejma", "Divine", "EIGHT-BOB", "Auphorie", "Hayari-Parfums", "Floris",
    "Atkinsons", "Comptoir-Sud-Pacifique", "Jousset-Parfums", "Maissa-Parfums", "Morph", "J-Scent",
    "Coquillete", "ArteOlfatto", "Omnia-Profumi", "Welton-London", "Giardini-Di-Toscana",
    "Cale-Fragranze-d-Autore", "Mirko-Buffini-Firenze", "Majouri", "Angela-Ciampagna",
    "Libertin-Louison-Technique-Indiscrete", "Antonio-Alessandria", "Manos-Gerakinis",
    "Herve-Gambs-Paris", "Fugazzi", "Parfum-Satori", "Miya-Shinma", "The-Fragrance-Kitchen",
    "Argos", "Bjork-and-Berries", "Eutopie",
]

DESIGNER_BRANDS = [
    "Tom Ford", "Hermes", "Chanel", "Guerlain", "Dior", "Lancome", "Bvlgari", "Narciso Rodriguez",
    # --- 추가 디자이너·대형 브랜드 ---
    "Yves-Saint-Laurent", "Giorgio-Armani", "Givenchy", "Carolina-Herrera", "Jean-Paul-Gaultier",
    "Mugler", "Donna-Karan", "Hugo-Boss", "Estee-Lauder", "Paco-Rabanne", "Dolce-Gabbana", "Gucci",
    "Marc-Jacobs", "Salvatore-Ferragamo", "Issey-Miyake", "Azzaro", "Nina-Ricci", "Burberry",
    "Ralph-Lauren", "Loewe", "Prada", "Escada", "Cartier", "Cacharel", "Trussardi",
    "Lacoste-Fragrances", "Lalique", "Rochas", "Salvador-Dali", "Versace", "Lanvin",
    "Emanuel-Ungaro", "Viktor-Rolf", "Tommy-Hilfiger", "Van-Cleef-Arpels", "Chopard", "Boucheron",
    "Oscar-de-la-Renta", "Valentino", "Lolita-Lempicka", "Michael-Kors", "Juicy-Couture", "Gres",
    "Shiseido", "S-T-Dupont", "Angel-Schlesser", "Joop", "Chloe", "Roberto-Cavalli", "Diesel",
    "Mercedes-Benz", "Alfred-Dunhill", "Jean-Patou", "Jimmy-Choo", "Anna-Sui", "Etro", "Montblanc",
    "Carven", "Laura-Biagiotti", "Masaki-Matsushima", "La-Perla", "Jacques-Fath", "Jaguar",
    "Karl-Lagerfeld", "Ferrari", "Ted-Lapidus", "Ermenegildo-Zegna", "Cerruti", "Iceberg",
    "Clinique", "Coach", "Bottega-Veneta", "Armand-Basi", "Zadig-Voltaire", "Aramis", "Vera-Wang",
    "Moschino", "Fendi", "Sisley", "Pierre-Cardin", "Balenciaga", "Jacques-Bogart", "Pierre-Balmain",
    "Agent-Provocateur", "Elie-Saab", "Courreges", "DSQUARED2", "Paul-Smith", "John-Varvatos",
    "Stella-McCartney", "Giorgio-Beverly-Hills", "Blumarine", "Vince-Camuto", "Baldessarini",
    "CoSTUME-NATIONAL", "Yohji-Yamamoto", "Montana", "Kate-Spade", "Tory-Burch", "Halston",
    "Sonia-Rykiel", "Krizia", "Hanae-Mori", "Christian-Louboutin", "Christian-Lacroix", "Celine",
    "Tiffany", "Lancaster", "Guy-Laroche", "Bijan", "Emilio-Pucci", "Dries-Van-Noten",
    "Alexander-McQueen", "Bentley", "Swarovski", "Clarins", "Biotherm", "Nikos", "Gianfranco-Ferre",
    "Mauboussin", "Jesus-Del-Pozo", "Mandarina-Duck", "Byblos", "Animale", "Luciano-Soprani",
    "Louis-Feraud", "Faconnable", "Bill-Blass", "Annayake", "Princesse-Marina-De-Bourbon",
    "Pascal-Morabito",
]

AFFORDABLE_BRANDS = [
    "Zara", "Tamburins", "Nonfiction", "Granhand", "Clean", "Clean Reserve",
    "Innisfree", "The Body Shop", "Dossier", "Lattafa Perfumes", "Armaf",
    "Afnan", "Maison Alhambra", "Al Haramain Perfumes", "Rasasi", "Ajmal",
    "Mango", "Bath & Body Works", "Victoria's Secret", "Jo Loves",
    "Demeter Fragrance", "Kayali Fragrances", "Ariana Grande", "Phlur",
    "Commodity", "Sol de Janeiro", "Forment", "W.Dressroom", "Kenzo",
    "Davidoff", "Calvin Klein", "Elizabeth Arden", "Nautica", "Adidas",
    # --- 추가 대중·가성비 브랜드 ---
    "Avon", "O-Boticario", "Natura", "Oriflame", "Yves-Rocher", "L-Occitane-en-Provence",
    "Jeanne-Arthes", "Faberlic", "Swiss-Arabian", "Brocard", "Eudora", "Dzintars", "La-Rive",
    "Alexandria-Fragrances", "Ulric-de-Varens", "Thera-Cosmeticos", "L-Erbolario", "Benetton",
    "Jequiti", "Mahogany", "Antonio-Banderas", "Paris-Elysees", "Phebo", "Dilis-Parfum", "Police",
    "Mexx", "Milton-Lloyd", "Coty", "Adopt-Parfums", "Korres", "Lush", "Granado", "Mary-Kay",
    "KKW-Fragrance", "Al-Rehab", "Perry-Ellis", "Nuancielo", "Guess", "ID-Parfums", "In-The-Box",
    "Banana-Republic", "Liz-Claiborne", "Franck-Olivier", "Roger-Gallet", "Britney-Spears",
    "Cuba-Paris", "Bi-es", "Playboy", "David-Beckham", "Jennifer-Lopez", "Abercrombie-Fitch",
    "L-Occitane-Au-Bresil", "Nike", "Yardley", "Bon-Parfumeur", "Hinode", "Nabeel", "Paris-Hilton",
    "Replay", "Puma", "Shakira", "Revlon", "Ard-Al-Zaafaran", "Kenneth-Cole", "Bruno-Banani",
    "Naomi-Campbell", "s-Oliver", "Parfums-Berdoues", "Lomani", "Betty-Barclay", "Tesori-d-Oriente",
    "Le-Monde-Gourmand", "LR", "Halloween", "Esprit", "Marks-Spencer", "Massimo-Dutti",
    "Quem-Disse-Berenice", "H-M", "Philosophy", "Tommy-Bahama", "AXE", "Crabtree-Evelyn", "Bourjois",
    "Rituals", "Dana", "JAFRA", "Emper", "Hollister", "Pacifica", "Elizabeth-Taylor",
    "Christina-Aguilera", "Sarah-Jessica-Parker", "Tom-Tailor", "Solinotes", "Jovan", "Aquolina",
    "Women-Secret", "Yves-de-Sistelle", "Pacha-Ibiza", "Gabriela-Sabatini", "essence", "Celine-Dion",
    "Fragrance-World", "Evaflor", "Beyonce", "Zimaya", "Amway", "And-Other-Stories", "Paris-Corner",
    "So", "Remy-Latour", "Gap", "Nicki-Minaj", "Pupa", "New-Brand-Parfums", "The-Dua-Brand", "Oakcha",
    "Sapil", "Khalis", "Body-Fantasies", "American-Eagle", "Lulu-Castagnette", "Sarantis",
]

SEGMENT_TIER = {"niche": "luxury", "designer": "luxury", "affordable": "affordable"}


def normalize_brand(name: str) -> str:
    """대소문자, 하이픈, 악센트, 기호 차이를 무시하고 비교하기 위한 키"""
    import unicodedata

    s = unicodedata.normalize("NFKD", str(name)).encode("ascii", "ignore").decode()
    return "".join(ch for ch in s.lower() if ch.isalnum())


BRAND_SEGMENTS = {}
DISPLAY_NAMES = {}
for _segment, _brands in (("niche", NICHE_BRANDS), ("designer", DESIGNER_BRANDS), ("affordable", AFFORDABLE_BRANDS)):
    for _b in _brands:
        _key = normalize_brand(_b)
        assert _key not in BRAND_SEGMENTS, f"브랜드가 두 분류에 중복 등록됨: {_b}"
        BRAND_SEGMENTS[_key] = _segment
        DISPLAY_NAMES[_key] = _b.replace("-", " ")

BRAND_TIERS = {key: SEGMENT_TIER[segment] for key, segment in BRAND_SEGMENTS.items()}
