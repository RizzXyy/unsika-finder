import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Menampilkan foto barang dari URL internet (http...), Base64 (data:image/...), atau asset.
/// Kalau foto kosong / gagal dimuat, tampil placeholder rapi dengan ikon.
class ItemImage extends StatelessWidget {
  final String? path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double iconSize;

  const ItemImage({
    super.key,
    this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.iconSize = 26,
  });

  Widget _placeholder() => Container(
        width: width,
        height: height,
        color: AppColors.surfaceMuted,
        child: Center(
          child: Icon(
            Icons.image_outlined,
            size: iconSize,
            color: AppColors.grey.withValues(alpha: 0.65),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = path;
    if (p == null || p.isEmpty) return _placeholder();

    if (p.startsWith('data:image')) {
      try {
        final base64Str = p.split(',').last;
        final bytes = base64Decode(base64Str);
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _placeholder(),
        );
      } catch (_) {
        return _placeholder();
      }
    }

    if (p.startsWith('http')) {
      return Image.network(
        p,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            width: width,
            height: height,
            color: AppColors.surfaceMuted,
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.maroon,
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    return Image.asset(
      p,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }
}
