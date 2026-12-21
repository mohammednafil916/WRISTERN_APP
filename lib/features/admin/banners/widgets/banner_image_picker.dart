import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class BannerImagePicker extends StatefulWidget {
  final ValueChanged<XFile?> onChanged;
  final String? initialImageUrl;
  final bool enabled;

  const BannerImagePicker({
    super.key,
    required this.onChanged,
    this.initialImageUrl,
    this.enabled = true,
  });

  @override
  State<BannerImagePicker> createState() => _BannerImagePickerState();
}

class _BannerImagePickerState extends State<BannerImagePicker> {
  final ImagePicker _picker = ImagePicker();

  Uint8List? _imageBytes;
  String? _existingImageUrl;

  @override
  void initState() {
    super.initState();
    _existingImageUrl = widget.initialImageUrl;
  }

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(source: ImageSource.gallery);

      if (image == null) return;

      final extension = image.name.split('.').last.toLowerCase();

      if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
        _showMessage('Only JPG, PNG and WebP images are allowed.');
        return;
      }

      final bytes = await image.readAsBytes();

      if (bytes.length > 5 * 1024 * 1024) {
        _showMessage('Image exceeds the 5 MB limit.');
        return;
      }

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _existingImageUrl = null;
      });

      widget.onChanged(image);
    } catch (error) {
      _showMessage('Unable to select image: $error');
    }
  }

  void _removeImage() {
    setState(() {
      _imageBytes = null;
      _existingImageUrl = null;
    });

    widget.onChanged(null);
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _imageBytes != null || _existingImageUrl != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Banner Image',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Select one image. Maximum size: 5 MB.',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 12),
        if (hasImage) ...[
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: double.infinity,
                  height: 180,
                  child: _imageBytes != null
                      ? Image.memory(_imageBytes!, fit: BoxFit.cover)
                      : Image.network(
                          _existingImageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(Icons.broken_image_outlined),
                            );
                          },
                        ),
                ),
              ),
              if (widget.enabled)
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    onPressed: _removeImage,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.close),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton.icon(
          onPressed: widget.enabled ? _pickImage : null,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(hasImage ? 'Replace Image' : 'Choose Image'),
        ),
      ],
    );
  }
}
