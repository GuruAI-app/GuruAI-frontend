import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guruai_frontend/main.dart';
import 'package:guruai_frontend/widgets/app/main_app_bar.dart';
import 'package:guruai_frontend/widgets/navigation/main_bottom_nav.dart';

void main() {
  group('CurriculumListPage Widget Tests', () {
    testWidgets('renders App Bar, Header, Chapter Cards and Bottom Nav',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MainApp());

      // App starts on the dashboard; navigate to the curriculum list.
      await tester.tap(find.text('Kurikulum'));
      await tester.pumpAndSettle();

      // Verify App Bar Title
      expect(find.text('GuruAI'), findsOneWidget);

      // Verify Header Subtitle Text
      expect(
        find.text(
            'Pilih bab pembelajaran yang ingin dipelajari atau digunakan untuk menyusun modul ajar.'),
        findsOneWidget,
      );

      // Verify Chapter Badges
      expect(find.text('Bab 1'), findsOneWidget);
      expect(find.text('Bab 2'), findsOneWidget);
      expect(find.text('Bab 3'), findsOneWidget);
      expect(find.text('Bab 4'), findsOneWidget);

      // Verify Chapter Titles
      expect(find.text('Berpikir Komputasional'), findsOneWidget);
      expect(find.text('Literasi Digital untuk Kreasi Konten'), findsOneWidget);
      expect(find.text('Literasi dan Etika Kecerdasan Artifisial'), findsOneWidget);
      expect(find.text('Mengembangkan Sistem Kecerdasan Artifisial'), findsOneWidget);

      // Verify Meeting Footers
      expect(find.text('7 Pertemuan'), findsOneWidget);
      expect(find.text('10 Pertemuan'), findsOneWidget);
      expect(find.text('8 Pertemuan'), findsNWidgets(2));

      // Verify Bottom Nav items
      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Kurikulum'), findsOneWidget);
      expect(find.text('Asisten AI'), findsOneWidget);
    });

    testWidgets('bottom navigation tap changes active index',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MainApp());

      // Tap 'Beranda' item
      await tester.tap(find.text('Beranda'));
      await tester.pump();

      // MainBottomNav should update active index state
      final bottomNavFinder = find.byType(MainBottomNav);
      expect(bottomNavFinder, findsOneWidget);
      final MainBottomNav bottomNav = tester.widget(bottomNavFinder);
      expect(bottomNav.currentIndex, 0);
    });

    testWidgets('MainAppBar respects custom parameters',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: MainAppBar(
              title: 'Custom Title',
              leading: const Icon(Icons.menu),
              actions: const [Icon(Icons.search)],
            ),
            body: const SizedBox(),
          ),
        ),
      );

      expect(find.text('Custom Title'), findsOneWidget);
      expect(find.byIcon(Icons.menu), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });
  });
}
