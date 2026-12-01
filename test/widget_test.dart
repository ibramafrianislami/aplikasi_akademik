
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_akademik/main.dart';

void main() {
  group('Widget Test Aplikasi Akademik', () {
    testWidgets('Aplikasi berhasil ditampilkan', (tester) async {
      await tester.pumpWidget(const MyApp());

      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
      );

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.text('Akademik SQLite'), findsOneWidget);
    });

    testWidgets('Dashboard menampilkan menu navigasi', (tester) async {
      await tester.pumpWidget(const MyApp());

      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
      );

      final navigation = find.byType(NavigationBar);

      expect(navigation, findsOneWidget);

      expect(
        find.descendant(
          of: navigation,
          matching: find.text('Mahasiswa'),
        ),
        findsOneWidget,
      );

      expect(
        find.descendant(
          of: navigation,
          matching: find.text('Mata Kuliah'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Menu mata kuliah dapat dibuka', (tester) async {
      await tester.pumpWidget(const MyApp());

      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
      );

      final navigation = find.byType(NavigationBar);

      await tester.tap(
        find.descendant(
          of: navigation,
          matching: find.text('Mata Kuliah'),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Tambah Mata Kuliah'), findsOneWidget);
    });

    testWidgets('Menu mahasiswa dapat dibuka', (tester) async {
      await tester.pumpWidget(const MyApp());

      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
      );

      final navigation = find.byType(NavigationBar);

      await tester.tap(
        find.descendant(
          of: navigation,
          matching: find.text('Mahasiswa'),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Tambah Mahasiswa'), findsOneWidget);
    });
  });
}
