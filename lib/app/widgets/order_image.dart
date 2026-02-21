import 'dart:io';
import 'package:flutter/material.dart';

/// Shows an order image from either a file path or a network URL.
class OrderImage extends StatelessWidget {
  const OrderImage({
    super.key,
    required this.source,
    this.width = 100,
    this.height = 100,
    this.fit = BoxFit.cover,
  });

  final String source;
  final double width;
  final double height;
  final BoxFit fit;

  static bool isFilePath(String s) {
    return !s.startsWith('http://') && !s.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    if (isFilePath(source)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(source),
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) => _placeholder(context),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        source,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _placeholder(context),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.broken_image, size: 32),
    );
  }
}
