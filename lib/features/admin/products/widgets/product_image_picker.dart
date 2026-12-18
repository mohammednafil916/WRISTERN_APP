import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class ProductImagePicker extends StatefulWidget {
  final ValueChanged<List<XFile>> onChanged;
  final ValueChanged<List<String>>? onExistingImagesChanged;
  final List<String> initialImageUrls;
  final bool enabled;

  const ProductImagePicker({
    super.key,
    required this.onChanged,
    this.onExistingImagesChanged,
    this.initialImageUrls = const [],
    this.enabled = true,
  });

  @override
  State<ProductImagePicker> createState() => _ProductImagePickerState();
}

class _ProductImagePickerState extends State<ProductImagePicker> {
  final ImagePicker _picker = ImagePicker();

  final List<XFile> _images = [];
  final List<Uint8List> _imageBytes = [];
  late List<String> _existingImageUrls;

  @override
  void initState() {
    super.initState();
    _existingImageUrls = List<String>.from(widget.initialImageUrls);
  }

  Future<void> _pickImages() async {
    try {
      final selected = await _picker.pickMultiImage();

      if (selected.isEmpty) return;

      final newImages = <XFile>[];
      final newBytes = <Uint8List>[];

      for (final image in selected) {
        final extension = image.name.split('.').last.toLowerCase();

        if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
          _showMessage('Only JPG, PNG and WebP images are allowed.');
          continue;
        }

        final bytes = await image.readAsBytes();

        if (bytes.length > 5 * 1024 * 1024) {
          _showMessage('${image.name} exceeds the 5 MB limit.');
          continue;
        }

        newImages.add(image);
        newBytes.add(bytes);
      }

      if (!mounted || newImages.isEmpty) return;

      setState(() {
        _images.addAll(newImages);
        _imageBytes.addAll(newBytes);
      });

      widget.onChanged(List.unmodifiable(_images));
    } catch (e) {
      _showMessage('Unable to select images: $e');
    }
  }

  void _removeExistingImage(int index) {
    setState(() {
      _existingImageUrls.removeAt(index);
    });

    widget.onExistingImagesChanged?.call(List.unmodifiable(_existingImageUrls));
  }

  void _removeNewImage(int index) {
    setState(() {
      _images.removeAt(index);
      _imageBytes.removeAt(index);
    });

    widget.onChanged(List.unmodifiable(_images));
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildImageTile({
    required Widget image,
    required VoidCallback onRemove,
    required bool isMain,
  }) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(width: 100, height: 100, child: image),
        ),
        if (isMain)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.black54,
              padding: const EdgeInsets.all(4),
              child: const Text(
                'Main',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
        Positioned(
          top: 4,
          right: 4,
          child: InkWell(
            onTap: widget.enabled ? onRemove : null,
            child: const CircleAvatar(
              radius: 12,
              backgroundColor: Colors.red,
              child: Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImages = _existingImageUrls.isNotEmpty || _imageBytes.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Product Images',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Select multiple images. Maximum size: 5 MB per image.',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: widget.enabled ? _pickImages : null,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: const Text('Choose Images'),
        ),
        if (hasImages) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ...List.generate(_existingImageUrls.length, (index) {
                return _buildImageTile(
                  image: Image.network(
                    _existingImageUrls[index],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.broken_image_outlined);
                    },
                  ),
                  onRemove: () => _removeExistingImage(index),
                  isMain: index == 0,
                );
              }),
              ...List.generate(_imageBytes.length, (index) {
                return _buildImageTile(
                  image: Image.memory(_imageBytes[index], fit: BoxFit.cover),
                  onRemove: () => _removeNewImage(index),
                  isMain: _existingImageUrls.isEmpty && index == 0,
                );
              }),
            ],
          ),
        ],
      ],
    );
  }
}
