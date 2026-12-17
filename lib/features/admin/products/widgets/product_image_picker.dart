import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class ProductImagePicker extends StatefulWidget {
  final ValueChanged<List<XFile>> onChanged;
  final bool enabled;

  const ProductImagePicker({
    super.key,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  State<ProductImagePicker> createState() => _ProductImagePickerState();
}

class _ProductImagePickerState extends State<ProductImagePicker> {
  final ImagePicker _picker = ImagePicker();

  final List<XFile> _images = [];
  final List<Uint8List> _imageBytes = [];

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

  void _removeImage(int index) {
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

  @override
  Widget build(BuildContext context) {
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
        if (_imageBytes.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(_imageBytes.length, (index) {
              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      _imageBytes[index],
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (index == 0)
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
                      onTap: widget.enabled ? () => _removeImage(index) : null,
                      child: const CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.red,
                        child: Icon(Icons.close, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ],
    );
  }
}
