import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/models/lost_item.dart';
import 'package:flutter_application_1/screens/detail_screen.dart';
import 'package:flutter_application_1/widgets/empty_state.dart';
import 'package:flutter_application_1/widgets/item_card.dart';

void main() {
  testWidgets('Splash screen tampil dan navigasi ke LoginScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const UnsikaFinderApp());

    expect(find.text('Unsika Finder'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang!'), findsOneWidget);
  });

  testWidgets('ItemCard dan DetailScreen menampilkan data tanpa dummy',
      (WidgetTester tester) async {
    const item = LostItem(
      id: 'abc123',
      name: 'Flashdisk 32GB',
      category: 'Elektronik',
      date: '12 Desember 2026',
      location: 'Lab Komputer Fasilkom',
      description: 'Flashdisk warna hitam dengan gantungan merah.',
      found: true,
      contactName: 'Fajar',
      contactPhone: '081111111111',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ItemCard(
            item: item,
            heroTag: 'test-item',
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Flashdisk 32GB'), findsOneWidget);
    expect(find.text('Ditemukan'), findsOneWidget);
    expect(find.text('Lab Komputer Fasilkom'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: DetailScreen(item: item),
      ),
    );

    expect(find.text('Detail Barang'), findsOneWidget);
    expect(find.text('Kontak Penemu'), findsOneWidget);
    expect(find.text('081111111111'), findsOneWidget);
  });

  testWidgets('EmptyState menampilkan judul, pesan, dan tombol aksi',
      (WidgetTester tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Belum Ada Laporan',
            message: 'Belum ada data.',
            actionLabel: 'Buat Laporan',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Belum Ada Laporan'), findsOneWidget);
    await tester.tap(find.text('Buat Laporan'));
    expect(tapped, isTrue);
  });
}
