import 'package:cloud_firestore/cloud_firestore.dart';

/// Data satu laporan barang (hilang / ditemukan)
class LostItem {
  final String id;
  final String userId;
  final String name;
  final String category; // Elektronik / Dokumen / Tas / Kunci / Lainnya
  final String date;
  final String location;
  final String description;
  final bool found; // true = Ditemukan, false = Hilang
  final bool isResolved; // true = Sudah selesai / kembali ke pemilik
  final String contactName;
  final String contactPhone;
  final List<String> images; // URL foto (boleh kosong)
  final DateTime? createdAt;

  const LostItem({
    this.id = '',
    this.userId = '',
    required this.name,
    required this.category,
    required this.date,
    required this.location,
    required this.description,
    required this.found,
    this.isResolved = false,
    required this.contactName,
    required this.contactPhone,
    this.images = const [],
    this.createdAt,
  });

  String get statusLabel => isResolved
      ? 'Selesai'
      : (found ? 'Ditemukan' : 'Hilang');

  /// Konversi dari dokumen Firestore ke objek LostItem
  factory LostItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LostItem(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      category: data['category'] ?? 'Lainnya',
      date: data['date'] ?? '',
      location: data['location'] ?? '',
      description: data['description'] ?? '',
      found: data['found'] ?? false,
      isResolved: data['isResolved'] ?? false,
      contactName: data['contactName'] ?? '',
      contactPhone: data['contactPhone'] ?? '',
      images: List<String>.from(data['images'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Konversi dari objek LostItem ke Map untuk disimpan ke Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'name': name,
      'category': category,
      'date': date,
      'location': location,
      'description': description,
      'found': found,
      'isResolved': isResolved,
      'contactName': contactName,
      'contactPhone': contactPhone,
      'images': images,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}