import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';

class HomeBanner extends StatefulWidget {
  final VoidCallback onShopNow;

  const HomeBanner({super.key, required this.onShopNow});

  @override
  State<HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends State<HomeBanner> {
  final PageController _pageController = PageController();

  int _currentPage = 0;
  Timer? _autoSlideTimer;

  final List<Map<String, String>> _banners = [
    {
      'image':
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=1200',
      'subtitle': 'TIMELESS ELEGANCE',
      'title': 'Crafted Around Time.',
      'description': 'Discover watches that define your style.',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1524592094714-0f0654e20314?w=1200',
      'subtitle': 'REFINED COLLECTION',
      'title': 'Elegance in Every Second.',
      'description': 'Find the perfect watch for every occasion.',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1508685096489-7aacd43bd3b1?w=1200',
      'subtitle': 'YOUR STYLE, YOUR TIME',
      'title': 'Make Every Moment Count.',
      'description': 'Explore our exclusive watch collection.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!_pageController.hasClients) return;

      final nextPage = (_currentPage + 1) % _banners.length;

      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _banners.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              final banner = _banners[index];

              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    banner['image']!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: AppColors.surface,
                        child: Icon(
                          Icons.watch,
                          size: 100,
                          color: AppColors.primary.withValues(alpha: 0.5),
                        ),
                      );
                    },
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xE6000000),
                          Color(0x99000000),
                          Color(0x22000000),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 38),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          banner['subtitle']!,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          banner['title']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          banner['description']!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Compact Shop Now button.
                        SizedBox(
                          height: 30,
                          child: ElevatedButton(
                            onPressed: widget.onShopNow,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.background,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Shop Now',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),

          // Page indicator dots.
          Positioned(
            bottom: 13,
            right: 18,
            child: Row(
              children: List.generate(_banners.length, (index) {
                final isActive = _currentPage == index;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(left: 5),
                  height: 7,
                  width: isActive ? 20 : 7,
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.primary : Colors.white54,
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
