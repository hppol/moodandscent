import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'history_screen.dart';
import 'owned_drawer_view.dart';

// MY SCENT ATELIER: [내 향수 서랍] 실제로 가진 향수 / [추천 기록] AI에게 받은 추천
class AtelierScreen extends StatelessWidget {
  // '추천 기록' 탭을 먼저 보여주고 싶을 때 1
  final int initialTab;

  const AtelierScreen({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F5F0), // 고급 아틀리에 크림 베이지
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Color(0xFF222222)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'MY SCENT ATELIER',
            style: GoogleFonts.cormorantGaramond(
              letterSpacing: 3.5,
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: const Color(0xFF1E1E1E),
            ),
          ),
          bottom: TabBar(
            labelColor: const Color(0xFF1F1F1F),
            unselectedLabelColor: const Color(0xFF8C8374),
            indicatorColor: const Color(0xFF8C7B65),
            labelStyle: GoogleFonts.notoSans(fontSize: 13.5, fontWeight: FontWeight.w700),
            unselectedLabelStyle: GoogleFonts.notoSans(fontSize: 13.5, fontWeight: FontWeight.w500),
            tabs: const [Tab(text: '내 향수 서랍'), Tab(text: '추천 기록')],
          ),
        ),
        body: const TabBarView(
          children: [OwnedDrawerView(), HistoryScreen(embedded: true)],
        ),
      ),
    );
  }
}
