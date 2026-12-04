import 'package:material_ui/material_ui.dart';

class AudioButton extends StatelessWidget {
  const AudioButton({
    required this.onPressed,
    this.label = 'Nghe',
    this.enabled = true,
    this.mediaStatusLabel = 'Chưa có âm thanh thực.',
    super.key,
  });

  final VoidCallback? onPressed;
  final String label;
  final bool enabled;
  final String mediaStatusLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label. $mediaStatusLabel',
      child: ElevatedButton.icon(
        onPressed: enabled ? onPressed : null,
        icon: const Icon(Icons.volume_up),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(120, 56),
          backgroundColor: const Color(0xFFF4B942),
          foregroundColor: const Color(0xFF24324A),
        ),
      ),
    );
  }
}
