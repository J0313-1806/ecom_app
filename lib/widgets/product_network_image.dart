// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';

/// Uses [AppController.parseProductImageUrl] (http-compatible [Uri]) then loads
/// pixels with [CachedNetworkImage] (cache + progress + errors).
class ProductNetworkImage extends StatelessWidget {
  const ProductNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
  });

  final String imageUrl;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    final resolved = app.parseProductImageUrl(imageUrl);
    if (resolved == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Text('No image found'),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: resolved,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      progressIndicatorBuilder: (context, _, progress) {
        return Center(
          child: CircularProgressIndicator(
            value: progress.progress,
          ),
        );
      },
      errorWidget: (context, _, _) => const Center(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Text('No image found'),
        ),
      ),
    );
  }
}
