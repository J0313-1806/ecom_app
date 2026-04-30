import 'package:flutter/material.dart';

import 'product_network_image.dart';

class MiniProductImageSlider extends StatefulWidget {
  const MiniProductImageSlider({super.key, required this.images});

  final List<String> images;

  @override
  State<MiniProductImageSlider> createState() =>
      _MiniProductImageSliderState();
}

class _MiniProductImageSliderState extends State<MiniProductImageSlider> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 1);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.grey.shade100,
      ),
      child: images.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Text('No image found'),
              ),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: PageView.builder(
                controller: _controller,
                itemCount: images.length,
                itemBuilder: (_, index) => ProductNetworkImage(
                  imageUrl: images[index],
                  fit: BoxFit.cover,
                ),
              ),
            ),
    );
  }
}
