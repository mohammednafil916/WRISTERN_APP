import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class AdminProductSpecifications extends StatelessWidget {
  final ProductModel product;

  const AdminProductSpecifications({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final specifications = <MapEntry<String, String>>[];

    if (product.movementType?.trim().isNotEmpty == true) {
      specifications.add(MapEntry('Movement Type', product.movementType!));
    }

    if (product.caseDiameterMm != null) {
      specifications.add(
        MapEntry(
          'Case Diameter',
          '${product.caseDiameterMm!.toStringAsFixed(1)} mm',
        ),
      );
    }

    if (product.waterResistance?.trim().isNotEmpty == true) {
      specifications.add(
        MapEntry('Water Resistance', product.waterResistance!),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Specifications',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (specifications.isEmpty)
            const Text(
              'No specifications added.',
              style: TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
            )
          else
            ...specifications.map(
              (specification) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        specification.key,
                        style: const TextStyle(
                          color: Color(0xFFAAAAAA),
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        specification.value,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
