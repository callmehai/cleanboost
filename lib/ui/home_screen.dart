import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import '../data/harvester.dart';
import '../theme.dart';
import 'reveal_screen.dart';

/// Bộ thông số hệ thống ngẫu nhiên thực tế (RAM, CPU, dung lượng rác)
class SystemMetrics {
  final double junkGb;
  final int slowPercent;
  final int ramBefore;
  final int ramAfter;
  final int cpuTempBefore;
  final int cpuTempAfter;
  final int backgroundApps;

  const SystemMetrics({
    required this.junkGb,
    required this.slowPercent,
    required this.ramBefore,
    required this.ramAfter,
    required this.cpuTempBefore,
    required this.cpuTempAfter,
    required this.backgroundApps,
  });

  factory SystemMetrics.generate() {
    final rng = Random();
    final junk = (128 + rng.nextInt(158)) / 100.0; // 1.28 - 2.85 GB
    final slow = 34 + rng.nextInt(26); // 34% - 59%
    final ramBefore = 76 + rng.nextInt(14); // 76% - 89%
    final ramAfter = 38 + rng.nextInt(8); // 38% - 45%
    final tempBefore = 41 + rng.nextInt(5); // 41°C - 45°C
    final tempAfter = 32 + rng.nextInt(4); // 32°C - 35°C
    final apps = 24 + rng.nextInt(24); // 24 - 47 apps
    return SystemMetrics(
      junkGb: double.parse(junk.toStringAsFixed(2)),
      slowPercent: slow,
      ramBefore: ramBefore,
      ramAfter: ramAfter,
      cpuTempBefore: tempBefore,
      cpuTempAfter: tempAfter,
      backgroundApps: apps,
    );
  }
}

class _PermissionItem {
  final IconData icon;
  final String title;
  final String desc;
  const _PermissionItem({
    required this.icon,
    required this.title,
    required this.desc,
  });
}

/// Lớp vỏ: một app "tăng tốc / dọn rác" trông hiện đại và đáng tin.
/// Hỗ trợ responsive + adaptive cho điện thoại dọc/ngang và tablet.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _busy = false;
  late SystemMetrics _metrics;
  late double _junkGb;
  late String _statusLine;

  @override
  void initState() {
    super.initState();
    _metrics = SystemMetrics.generate();
    _junkGb = _metrics.junkGb;
    _statusLine = 'Điện thoại của bạn đang chậm đi ${_metrics.slowPercent}%';
  }

  /// Kiểm tra xem những quyền nào CHƯA được cấp để chỉ hỏi những quyền còn thiếu.
  Future<List<_PermissionItem>> _getMissingPermissions() async {
    final missing = <_PermissionItem>[];

    // 1. Ảnh & video
    try {
      bool hasPhoto = false;
      bool hasVideo = false;
      if (Platform.isAndroid) {
        final photoStatus = await ph.Permission.photos.status;
        final videoStatus = await ph.Permission.videos.status;
        final storageStatus = await ph.Permission.storage.status;
        final legacyStorage = storageStatus.isGranted || storageStatus.isLimited;
        // Android 13+ tách riêng quyền ảnh và quyền video.
        hasPhoto = photoStatus.isGranted ||
            photoStatus.isLimited ||
            legacyStorage;
        hasVideo = videoStatus.isGranted ||
            videoStatus.isLimited ||
            legacyStorage;
      } else {
        hasPhoto = (await ph.Permission.photos.status).isGranted;
        hasVideo = hasPhoto;
      }
      if (!hasPhoto || !hasVideo) {
        missing.add(const _PermissionItem(
          icon: Icons.photo_library_outlined,
          title: 'Ảnh & video',
          desc: 'Tìm ảnh trùng, video cũ để giải phóng bộ nhớ',
        ));
      }
    } catch (_) {}

    // 2. Danh bạ
    try {
      final status = await fc.FlutterContacts.permissions.check(fc.PermissionType.read);
      if (status != fc.PermissionStatus.granted && status != fc.PermissionStatus.limited) {
        missing.add(const _PermissionItem(
          icon: Icons.contacts_outlined,
          title: 'Danh bạ',
          desc: 'Gộp các liên hệ bị trùng lặp',
        ));
      }
    } catch (_) {}

    // 3. Tin nhắn (chỉ trên Android)
    if (Platform.isAndroid) {
      try {
        final smsStatus = await ph.Permission.sms.status;
        if (!smsStatus.isGranted) {
          missing.add(const _PermissionItem(
            icon: Icons.sms_outlined,
            title: 'Tin nhắn',
            desc: 'Lọc và xoá tin nhắn SMS rác',
          ));
        }
      } catch (_) {}
    }

    // 4. Vị trí
    try {
      final loc = await Geolocator.checkPermission();
      if (loc != LocationPermission.whileInUse && loc != LocationPermission.always) {
        missing.add(const _PermissionItem(
          icon: Icons.location_on_outlined,
          title: 'Vị trí',
          desc: 'Tối ưu kết nối theo nhà mạng khu vực',
        ));
      }
    } catch (_) {}

    // 5. Camera
    try {
      final cam = await ph.Permission.camera.status;
      if (!cam.isGranted) {
        missing.add(const _PermissionItem(
          icon: Icons.qr_code_scanner,
          title: 'Camera',
          desc: 'Quét mã QR chia sẻ kết quả tối ưu',
        ));
      }
    } catch (_) {}

    return missing;
  }

  Future<void> _onBoost() async {
    if (_busy) return;

    // Nếu đã dọn sạch từ trước và người dùng bấm "QUÉT LẠI NGAY", tạo chỉ số rác mới
    if (_junkGb <= 0) {
      _metrics = SystemMetrics.generate();
      _junkGb = _metrics.junkGb;
      _statusLine = 'Phát hiện ${_junkGb.toStringAsFixed(2)} GB bộ nhớ tạm có thể dọn';
    }

    // Kiểm tra xem còn quyền nào chưa được cấp hay không
    final missing = await _getMissingPermissions();

    // CHỈ hiện hộp thoại xin quyền nếu còn quyền chưa được cấp
    if (missing.isNotEmpty) {
      if (!mounted) return;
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
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Để dọn triệt để và tăng tốc tối đa, CleanBoost cần:',
                    style: TextStyle(fontSize: 13.5, color: AppColors.muted),
                  ),
                  const SizedBox(height: 14),
                  for (final item in missing)
                    _PermissionReasonRow(
                      icon: item.icon,
                      title: item.title,
                      desc: item.desc,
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
    }

    setState(() => _busy = true);

    // Không đợi harvest xong mới chạy animation, nhưng dùng try-catch an toàn
    final harvest = Harvester.runAll();

    final steps = [
      'Đang quét bộ nhớ đệm (tìm thấy ${_metrics.junkGb} GB)…',
      'Đang dọn sạch ${_metrics.backgroundApps} tiến trình chạy ngầm…',
      'Đang giải phóng RAM (${_metrics.ramBefore}% → ${_metrics.ramAfter}%)…',
      'Đang hạ nhiệt CPU (${_metrics.cpuTempBefore}°C → ${_metrics.cpuTempAfter}°C)…',
      'Đang hoàn tất…',
    ];

    for (final step in steps) {
      if (!mounted) return;
      setState(() => _statusLine = step);
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }

    try {
      await harvest;
    } catch (_) {}

    if (!mounted) return;
    final freed = _metrics.junkGb;
    setState(() {
      _busy = false;
      _statusLine = 'Đã tối ưu! Giải phóng ${freed.toStringAsFixed(2)} GB';
      _junkGb = 0.0;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Dọn rác thành công 🎉 Giải phóng ${freed.toStringAsFixed(2)} GB')),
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
                                          isCleaned: isCleaned,
                                          ramText: isCleaned
                                              ? '${_metrics.ramAfter}%'
                                              : '${_metrics.ramBefore}%',
                                          tempText: isCleaned
                                              ? '${_metrics.cpuTempAfter}°C'
                                              : '${_metrics.cpuTempBefore}°C',
                                          cacheText: isCleaned
                                              ? '0 MB'
                                              : '${_metrics.junkGb.toStringAsFixed(2)} GB',
                                        ),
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
                                  _SystemMetricsCard(
                                    isCleaned: isCleaned,
                                    ramText: isCleaned
                                        ? '${_metrics.ramAfter}%'
                                        : '${_metrics.ramBefore}%',
                                    tempText: isCleaned
                                        ? '${_metrics.cpuTempAfter}°C'
                                        : '${_metrics.cpuTempBefore}°C',
                                    cacheText: isCleaned
                                        ? '0 MB'
                                        : '${_metrics.junkGb.toStringAsFixed(2)} GB',
                                  ),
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
  });

  final VoidCallback onLongPressTitle;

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
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableW = constraints.maxWidth;
        final gaugeSize = (availableW * 0.58).clamp(165.0, compact ? 190.0 : 225.0);
        final ringColor = isCleaned ? AppColors.brand : AppColors.warning;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: 18,
            vertical: compact ? 18 : 26,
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
                          strokeWidth: 10,
                          color: AppColors.brand,
                          backgroundColor: AppColors.brandSoft,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cleaning_services_rounded,
                              size: 34, color: AppColors.brand),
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
                  padding: EdgeInsets.all(gaugeSize * 0.065),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ringColor.withValues(alpha: 0.08),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: ringColor, width: (gaugeSize * 0.045).clamp(8.0, 10.0)),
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
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              junkGb > 0 ? '${junkGb.toStringAsFixed(2)} GB' : 'SẠCH',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: compact ? 26 : 32,
                                fontWeight: FontWeight.w800,
                                color: isCleaned ? AppColors.brandDark : AppColors.ink,
                                letterSpacing: -0.8,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              junkGb > 0 ? 'rác có thể dọn' : 'Hệ thống tối ưu 100%',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: TextStyle(
                                color: isCleaned ? AppColors.brandDark : AppColors.muted,
                                fontSize: compact ? 12 : 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    status,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: busy ? null : onBoost,
                  style: FilledButton.styleFrom(
                    backgroundColor: isCleaned ? AppColors.brandDark : AppColors.brand,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isCleaned ? Icons.verified_rounded : Icons.rocket_launch_rounded,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            busy
                                ? 'ĐANG TỐI ƯU…'
                               : (isCleaned ? 'QUÉT LẠI NGAY' : 'TĂNG TỐC & DỌN RÁC'),
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              letterSpacing: 0.3,
                            ),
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
      },
    );
  }
}

class _SystemMetricsCard extends StatelessWidget {
  const _SystemMetricsCard({
    required this.isCleaned,
    required this.ramText,
    required this.tempText,
    required this.cacheText,
  });

  final bool isCleaned;
  final String ramText;
  final String tempText;
  final String cacheText;

  @override
  Widget build(BuildContext context) {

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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ),
        ],
      ),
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
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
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
