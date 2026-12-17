import 'package:material_ui/material_ui.dart';

class AdminProductImageGallery extends StatefulWidget {
  final List<String> imageUrls;

  const AdminProductImageGallery({super.key, required this.imageUrls});

  @override
  State<AdminProductImageGallery> createState() =>
      _AdminProductImageGalleryState();
}

class _AdminProductImageGalleryState extends State<AdminProductImageGallery> {
  int _currentImageIndex = 0;

  static const Color _surfaceColor = Color(0xFF1E1E1E);
  static const Color _goldColor = Color(0xFFD4AF37);

  @override
  Widget build(BuildContext context) {
    final images = widget.imageUrls;

    return Column(
      children: [
        Container(
          height: 320,
          width: double.infinity,
          decoration: BoxDecoration(
            color: _surfaceColor,
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: images.isEmpty
              ? _buildPlaceholder()
              : PageView.builder(
                  itemCount: images.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentImageIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return Image.network(
                      images[index],
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholder();
                      },
                    );
                  },
                ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              images.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 7,
                width: _currentImageIndex == index ? 22 : 7,
                decoration: BoxDecoration(
                  color: _currentImageIndex == index
                      ? _goldColor
                      : Colors.grey.shade700,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPlaceholder() {
    return const Center(
      child: Icon(Icons.watch_outlined, color: _goldColor, size: 80),
    );
  }
}
