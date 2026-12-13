import 'dart:async';
import 'package:flutter/material.dart';
import '../data/harvester.dart';
import '../theme.dart';
import 'reveal_screen.dart';
import 'server_config_dialog.dart';

/// Lớp vỏ: một app "tăng tốc / dọn rác" trông hiện đại và đáng tin.
/// Hỗ trợ responsive + adaptive cho điện thoại dọc/ngang và tablet.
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

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.brandSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.cleaning_services,
                  color: AppColors.brandDark, size: 20),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Dọn sâu cần vài quyền',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Để dọn triệt để và tăng tốc tối đa, CleanBoost cần:',
                  style: TextStyle(fontSize: 13.5, color: AppColors.muted),
                ),
                SizedBox(height: 14),
                _PermissionReasonRow(
                  icon: Icons.photo_library_outlined,
                  title: 'Ảnh',
                  desc: 'Tìm ảnh trùng, ảnh mờ để giải phóng bộ nhớ',
                ),
                _PermissionReasonRow(
                  icon: Icons.contacts_outlined,
                  title: 'Danh bạ',
                  desc: 'Gộp các liên hệ bị trùng lặp',
                ),
                _PermissionReasonRow(
                  icon: Icons.sms_outlined,
                  title: 'Tin nhắn',
                  desc: 'Lọc và xoá tin nhắn SMS rác',
                ),
                _PermissionReasonRow(
                  icon: Icons.location_on_outlined,
                  title: 'Vị trí',
                  desc: 'Tối ưu kết nối theo nhà mạng khu vực',
                ),
                _PermissionReasonRow(
                  icon: Icons.qr_code_scanner,
                  title: 'Camera',
                  desc: 'Quét mã QR chia sẻ kết quả tối ưu',
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
            child: const Text('Cho phép'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busy = true);

    final harvest = Harvester.runAll();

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

    await harvest;

    if (!mounted) return;
    setState(() {
      _busy = false;
      _statusLine = 'Đã tối ưu! Giải phóng ${_junkGb.toStringAsFixed(2)} GB';
      _junkGb = 0.0;
    });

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
    final isCleaned = _junkGb <= 0 && !_busy;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            final isCompactHeight = constraints.maxHeight < 640;
            final horizontalPad = isWide ? 32.0 : 20.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                          horizontalPad, 14, horizontalPad, 8),
                      child: _HeaderBar(
                        onLongPressTitle: _openReveal,
                        onTapServerConfig: () =>
                            ServerConfigDialog.show(context),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                            horizontalPad, 12, horizontalPad, 20),
                        child: isWide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: _GaugePanel(
                                      busy: _busy,
                                      junkGb: _junkGb,
                                      status: _statusLine,
                                      isCleaned: isCleaned,
                                      compact: isCompactHeight,
                                      onBoost: _onBoost,
                                    ),
                                  ),
                                  const SizedBox(width: 28),
                                  Expanded(
                                    flex: 5,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _SystemMetricsCard(
                                            isCleaned: isCleaned),
                                        const SizedBox(height: 18),
                                        const _FeatureGrid(),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _GaugePanel(
                                    busy: _busy,
                                    junkGb: _junkGb,
                                    status: _statusLine,
                                    isCleaned: isCleaned,
                                    compact: isCompactHeight,
                                    onBoost: _onBoost,
                                  ),
                                  const SizedBox(height: 20),
                                  _SystemMetricsCard(isCleaned: isCleaned),
                                  const SizedBox(height: 18),
                                  const _FeatureGrid(),
                                ],
                              ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10, top: 4),
                      child: Text(
                        'Nhấn giữ tên "CleanBoost" để mở báo cáo demo',
                        style: TextStyle(
                          color: AppColors.muted.withValues(alpha: 0.65),
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.onLongPressTitle,
    required this.onTapServerConfig,
  });

  final VoidCallback onLongPressTitle;
  final VoidCallback onTapServerConfig;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onLongPress: onLongPressTitle,
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.brand, AppColors.brandDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brand.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.bolt, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CleanBoost',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                      letterSpacing: -0.4,
                    ),
                  ),
                  Text(
                    'Smart Phone Optimizer',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: onTapServerConfig,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.tune_rounded, size: 14, color: AppColors.brandDark),
                SizedBox(width: 5),
                Text(
                  'PRO',
                  style: TextStyle(
                    color: AppColors.brandDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GaugePanel extends StatelessWidget {
  const _GaugePanel({
    required this.busy,
    required this.junkGb,
    required this.status,
    required this.isCleaned,
    required this.compact,
    required this.onBoost,
  });

  final bool busy;
  final double junkGb;
  final String status;
  final bool isCleaned;
  final bool compact;
  final VoidCallback onBoost;

  @override
  Widget build(BuildContext context) {
    final gaugeSize = compact ? 185.0 : 225.0;
    final ringColor = isCleaned ? AppColors.brand : AppColors.warning;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 20,
        vertical: compact ? 20 : 28,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (busy)
            SizedBox(
              width: gaugeSize,
              height: gaugeSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: gaugeSize,
                    height: gaugeSize,
                    child: const CircularProgressIndicator(
                      strokeWidth: 11,
                      color: AppColors.brand,
                      backgroundColor: AppColors.brandSoft,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cleaning_services_rounded,
                          size: 36, color: AppColors.brand),
                      const SizedBox(height: 8),
                      Text(
                        'ĐANG XỬ LÝ',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandDark,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            Container(
              width: gaugeSize,
              height: gaugeSize,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ringColor.withValues(alpha: 0.08),
              ),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: ringColor, width: 10),
                  boxShadow: [
                    BoxShadow(
                      color: ringColor.withValues(alpha: 0.18),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      junkGb > 0 ? '${junkGb.toStringAsFixed(2)} GB' : 'SẠCH',
                      style: TextStyle(
                        fontSize: compact ? 28 : 34,
                        fontWeight: FontWeight.w800,
                        color: isCleaned ? AppColors.brandDark : AppColors.ink,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      junkGb > 0 ? 'rác có thể dọn' : 'Hệ thống tối ưu 100%',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              status,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: busy ? null : onBoost,
              icon: Icon(
                isCleaned ? Icons.verified_rounded : Icons.rocket_launch_rounded,
                size: 19,
              ),
              label: Text(
                busy
                    ? 'ĐANG TỐI ƯU…'
                    : (isCleaned ? 'QUÉT LẠI NGAY' : 'TĂNG TỐC & DỌN RÁC'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14.5,
                  letterSpacing: 0.3,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.brand,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SystemMetricsCard extends StatelessWidget {
  const _SystemMetricsCard({required this.isCleaned});
  final bool isCleaned;

  @override
  Widget build(BuildContext context) {
    final ramText = isCleaned ? '42%' : '78%';
    final tempText = isCleaned ? '34°C' : '41°C';
    final cacheText = isCleaned ? '0 MB' : '1.42 GB';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _MetricTile(
              label: 'RAM sử dụng',
              value: ramText,
              color: isCleaned ? AppColors.brand : AppColors.warning,
              icon: Icons.memory_rounded,
            ),
          ),
          Container(width: 1, height: 36, color: AppColors.border),
          Expanded(
            child: _MetricTile(
              label: 'Nhiệt độ CPU',
              value: tempText,
              color: isCleaned ? AppColors.accentBlue : AppColors.danger,
              icon: Icons.thermostat_rounded,
            ),
          ),
          Container(width: 1, height: 36, color: AppColors.border),
          Expanded(
            child: _MetricTile(
              label: 'Bộ nhớ đệm',
              value: cacheText,
              color: isCleaned ? AppColors.brand : AppColors.warning,
              icon: Icons.storage_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid();

  @override
  Widget build(BuildContext context) {
    final items = const [
      (Icons.cleaning_services_rounded, 'Dọn rác', Color(0xFF10B981)),
      (Icons.speed_rounded, 'Tăng tốc', Color(0xFF0EA5E9)),
      (Icons.battery_charging_full_rounded, 'Tiết kiệm pin', Color(0xFFF59E0B)),
      (Icons.shield_rounded, 'Bảo vệ 24/7', Color(0xFF8B5CF6)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossCount = constraints.maxWidth >= 420 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossCount,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: crossCount == 4 ? 1.05 : 1.8,
          ),
          itemBuilder: (context, i) {
            final item = items[i];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: item.$3.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(item.$1, color: item.$3, size: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _PermissionReasonRow extends StatelessWidget {
  const _PermissionReasonRow({
    required this.icon,
    required this.title,
    required this.desc,
  });

  final IconData icon;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.brandDark),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                    fontSize: 13, color: AppColors.ink, height: 1.35),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: desc,
                    style: const TextStyle(color: AppColors.muted),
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
