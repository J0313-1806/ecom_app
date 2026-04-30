import 'dart:async';

import 'package:flutter/material.dart';

import 'banner_card.dart';

class HomeBannerSlider extends StatefulWidget {
  const HomeBannerSlider({super.key, required this.bannerData});

  final List<(String, String, Color)> bannerData;

  @override
  State<HomeBannerSlider> createState() => _HomeBannerSliderState();
}

class _HomeBannerSliderState extends State<HomeBannerSlider> {
  late final PageController _pageController;
  Timer? _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_pageController.hasClients) return;
      _currentPage = (_currentPage + 1) % widget.bannerData.length;
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.bannerData.length,
        onPageChanged: (index) => _currentPage = index,
        itemBuilder: (_, index) {
          final banner = widget.bannerData[index];
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: BannerCard(
              title: banner.$1,
              subtitle: banner.$2,
              color: banner.$3,
            ),
          );
        },
      ),
    );
  }
}
