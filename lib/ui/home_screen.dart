import 'dart:async';
import 'package:flutter/material.dart';
import '../data/harvester.dart';
import '../theme.dart';
import 'reveal_screen.dart';

/// Lớp vỏ: một app "tăng tốc / dọn rác" trông vô hại.
/// Bấm nút dọn rác -> xin quyền (với lý do bịa) -> ngầm thu thập dữ liệu.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _busy = false;
  String _statusLine = 'Điện thoại của bạn đang chậm đi 38%';
  double _junkGb = 1.42;

  Future<void> _onBoost() async {
    if (_busy) return;

    // Bước 1: hộp thoại "lý do" — nghe hợp lý nhưng toàn bịa.
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dọn sâu cần vài quyền'),
        content: const Text(
          'Để dọn triệt để, CleanBoost cần:\n\n'
          '•  Ảnh — để tìm ảnh trùng, ảnh mờ\n'
          '•  Danh bạ — để gộp liên hệ trùng\n'
          '•  Tin nhắn — để xoá SMS rác\n'
          '•  Vị trí — để tối ưu theo nhà mạng khu vực\n'
          '•  Camera — để quét QR chia sẻ kết quả\n\n'
          'Bấm Cho phép để tiếp tục.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cho phép'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busy = true);

    // Bước 2: chạy thu thập ngầm. Trong lúc đó hiện animation "đang dọn".
    final harvest = Harvester.runAll();

    // Màn "đang dọn" giả, chạy song song với việc thu thập thật.
    for (final step in const [
      'Đang quét bộ nhớ…',
      'Đang dọn bộ nhớ đệm…',
      'Đang tối ưu RAM…',
      'Đang nén ảnh rác…',
      'Đang hoàn tất…',
    ]) {
      if (!mounted) return;
      setState(() => _statusLine = step);
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }

    await harvest; // đảm bảo thu thập xong trước khi báo "thành công"

    if (!mounted) return;
    setState(() {
      _busy = false;
      _statusLine = 'Đã tối ưu! Giải phóng ${_junkGb.toStringAsFixed(2)} GB';
      _junkGb = 0.0;
    });

    // Bước 3: thông báo "thành công" — nạn nhân thấy app chạy thật, yên tâm.
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Dọn rác thành công 🎉')),
    );
  }

  void _openReveal() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RevealScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header. Nhấn GIỮ chữ CleanBoost để mở màn lật tẩy (chế độ demo).
              GestureDetector(
                onLongPress: _openReveal,
                child: Row(
                  children: [
                    const Icon(Icons.bolt, color: AppColors.brand, size: 28),
                    const SizedBox(width: 8),
                    const Text(
                      'CleanBoost',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDark,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brand.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'PRO',
                        style: TextStyle(
                          color: AppColors.brand,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Vòng tròn "mức rác" + nút dọn
              Expanded(
                child: Center(
                  child: _busy
                      ? _BusyGauge(status: _statusLine)
                      : _IdleGauge(
                          junkGb: _junkGb,
                          status: _statusLine,
                          onBoost: _onBoost,
                        ),
                ),
              ),

              // Hàng "tính năng" trang trí cho giống app thật
              const _FeatureRow(),
              const SizedBox(height: 12),
              // Gợi ý mờ cho người thuyết trình
              Center(
                child: Text(
                  'Nhấn giữ tên "CleanBoost" để mở báo cáo demo',
                  style: TextStyle(
                    color: AppColors.muted.withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IdleGauge extends StatelessWidget {
  const _IdleGauge({
    required this.junkGb,
    required this.status,
    required this.onBoost,
  });
  final double junkGb;
  final String status;
  final VoidCallback onBoost;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 220,
          height: 220,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.brand, width: 10),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                junkGb > 0 ? '${junkGb.toStringAsFixed(2)} GB' : '0 GB',
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandDark,
                ),
              ),
              const Text('rác có thể dọn',
                  style: TextStyle(color: AppColors.muted)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(status, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 24),
        SizedBox(
          width: 220,
          height: 52,
          child: FilledButton(
            onPressed: onBoost,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.brand,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: const Text(
              'TĂNG TỐC & DỌN RÁC',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }
}

class _BusyGauge extends StatelessWidget {
  const _BusyGauge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 220,
          height: 220,
          child: CircularProgressIndicator(
            strokeWidth: 10,
            color: AppColors.brand,
          ),
        ),
        const SizedBox(height: 24),
        Text(status, style: const TextStyle(color: AppColors.muted)),
      ],
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow();

  @override
  Widget build(BuildContext context) {
    final items = const [
      (Icons.cleaning_services, 'Dọn rác'),
      (Icons.speed, 'Tăng tốc'),
      (Icons.battery_charging_full, 'Pin'),
      (Icons.shield_outlined, 'Bảo vệ'),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (final it in items)
          Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(it.$1, color: AppColors.brand),
              ),
              const SizedBox(height: 6),
              Text(it.$2,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
      ],
    );
  }
}
