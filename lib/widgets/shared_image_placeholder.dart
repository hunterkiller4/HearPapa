import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/core/config/media_config.dart';

class SharedImagePlaceholder extends StatelessWidget {
  const SharedImagePlaceholder({
    this.label = 'Ảnh đang cập nhật',
    this.borderRadius = 24,
    super.key,
  });

  final String label;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: label,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              MediaConfig.placeholderImage,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _fallback(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallback(BuildContext context) {
    return Container(
      color: const Color(0xFFEAF0FF),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.photo,
            size: 56,
            color: Color(0xFF627087),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}
