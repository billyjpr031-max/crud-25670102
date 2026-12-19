import 'package:flutter/material.dart';

import '../batik_colors.dart';
import '../models/batik.dart';

class BatikImage extends StatelessWidget {
  final Batik batik;
  final double? width;
  final double? height;

  const BatikImage({
    super.key,
    required this.batik,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    Widget placeholder() => Container(
      width: width,
      height: height,
      color: BatikColors.cream,
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, color: BatikColors.brown),
    );

    final bytes = batik.imageBytes;
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(
        bytes,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder(),
      );
    }
    if (batik.image.isNotEmpty) {
      return Image.asset(
        batik.image,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder(),
      );
    }
    return placeholder();
  }
}
