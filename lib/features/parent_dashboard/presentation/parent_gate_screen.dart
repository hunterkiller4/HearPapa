import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/core/config/app_router.dart';

class ParentGateScreen extends StatefulWidget {
  const ParentGateScreen({super.key});

  @override
  State<ParentGateScreen> createState() => _ParentGateScreenState();
}

class _ParentGateScreenState extends State<ParentGateScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late final AnimationController _holdController;
  bool _holding = false;
  bool _readyToConfirm = false;

  @override
  void initState() {
    super.initState();
    _holdController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _holdController.dispose();
    super.dispose();
  }

  void _startHold() {
    if (_holding) return;
    setState(() => _holding = true);
    _holdController.forward(from: 0);
    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        _holding = false;
        _readyToConfirm = true;
      });
    });
  }

  void _cancelHold() {
    _timer?.cancel();
    _holdController.stop();
    _holdController.reset();
    if (mounted) setState(() => _holding = false);
  }

  Future<void> _confirm() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Mở khu vực cha mẹ?'),
        content: const Text(
          'Chỉ người lớn nên thay đổi cài đặt hoặc xem tiến độ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Không'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đồng ý'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pushReplacementNamed(AppRouter.parentDashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cổng cha mẹ')),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Giữ nút trong 3 giây',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  key: const Key('parent-gate-hold'),
                  onLongPressStart: (_) => _startHold(),
                  onLongPressEnd: (_) => _cancelHold(),
                  onTap: _readyToConfirm ? _confirm : null,
                  child: Semantics(
                    button: true,
                    label: _readyToConfirm
                        ? 'Nhấn để xác nhận mở khu vực cha mẹ'
                        : 'Giữ trong ba giây để mở khu vực cha mẹ',
                    child: AnimatedBuilder(
                      animation: _holdController,
                      builder: (context, _) => SizedBox(
                        width: 160,
                        height: 160,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: _readyToConfirm
                                  ? 1
                                  : _holdController.value,
                              strokeWidth: 12,
                              color: const Color(0xFFF4B942),
                              backgroundColor: const Color(0xFFE7EAF0),
                            ),
                            const Icon(Icons.lock, size: 48),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _readyToConfirm
                      ? 'Đã giữ đủ 3 giây. Nhấn nút để xác nhận.'
                      : 'Không dùng cho trẻ nhỏ để vào khu vực cài đặt.',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
