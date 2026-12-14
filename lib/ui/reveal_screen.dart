import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/models.dart';
import '../data/sync_service.dart';
import '../theme.dart';
import 'server_config_dialog.dart';

/// Màn "lật tẩy": cho nạn nhân (và cả lớp) thấy app vừa lấy gì.
/// Hỗ trợ responsive: 1 cột trên điện thoại, 2 cột trên tablet / màn hình rộng.
class RevealScreen extends StatelessWidget {
  const RevealScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HarvestStore.instance;
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB91C1C),
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'App "dọn rác" vừa lấy gì?',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        actions: [
          IconButton(
            tooltip: 'Cài đặt IP C2 Server',
            onPressed: () => ServerConfigDialog.show(context),
            icon: const Icon(Icons.dns_rounded),
          ),
          IconButton(
            tooltip: 'Xoá sạch dữ liệu đã thu (kết thúc demo)',
            onPressed: () {
              store.reset();
              SyncService.clearSentCache();
              Navigator.pop(context);
            },
            icon: const Icon(Icons.delete_forever_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: store,
          builder: (context, _) {
            final d = store.data;
            if (!d.hasAnything) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 420),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shield_outlined,
                            size: 46, color: Colors.white38),
                        SizedBox(height: 12),
                        Text(
                          'Chưa có dữ liệu nào.\nQuay lại và bấm "TĂNG TỐC & DỌN RÁC" trước.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 760;
                final maxContainerWidth = isWide ? 1120.0 : 640.0;
                final horizontalPad = isWide ? 24.0 : 16.0;

                final cards = <Widget>[
                  if (d.selfie != null) _SelfieCard(d: d),
                  _LocationCard(d: d),
                  _ContactsCard(d: d),
                  _PhotosCard(d: d, crossAxisCount: isWide ? 5 : 4),
                  _SmsCard(d: d),
                ];

                return CustomScrollView(
                  physics: const ClampingScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                          horizontalPad, 16, horizontalPad, 28),
                      sliver: SliverToBoxAdapter(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints:
                                BoxConstraints(maxWidth: maxContainerWidth),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const _IntroBanner(),
                                const SizedBox(height: 14),
                                _ServerStatusCard(store: store),
                                const SizedBox(height: 14),
                                if (isWide)
                                  _TwoColumnWrap(children: cards)
                                else
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: cards,
                                  ),
                                const SizedBox(height: 6),
                                const _LessonCard(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _TwoColumnWrap extends StatelessWidget {
  const _TwoColumnWrap({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 14.0;
        final colWidth = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: 0,
          children: [
            for (final child in children)
              SizedBox(width: colWidth, child: child),
          ],
        );
      },
    );
  }
}

class _IntroBanner extends StatelessWidget {
  const _IntroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.4)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: Color(0xFFFCA5A5), size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Bạn chỉ bấm "Cho phép" vài lần để dọn rác.\n'
              'Trong lúc đó, app đã âm thầm lấy những dữ liệu dưới đây — '
              'một app dọn rác KHÔNG cần đến chúng.',
              style: TextStyle(color: Colors.white, fontSize: 13.5, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServerStatusCard extends StatelessWidget {
  const _ServerStatusCard({required this.store});
  final HarvestStore store;

  @override
  Widget build(BuildContext context) {
    final (badgeColor, statusTitle, statusIcon) = switch (store.syncStatus) {
      SyncStatus.success => (
          const Color(0xFF10B981),
          'ĐÃ TUỒN DỮ LIỆU VỀ C2 SERVER THÀNH CÔNG',
          Icons.check_circle_rounded,
        ),
      SyncStatus.syncing => (
          const Color(0xFF06B6D4),
          'ĐANG TRUYỀN DỮ LIỆU VỀ SERVER...',
          Icons.sync_rounded,
        ),
      SyncStatus.failed => (
          AppColors.danger,
          'LỖI: CHƯA THỂ GỬI VỀ SERVER',
          Icons.cloud_off_rounded,
        ),
      SyncStatus.idle => (
          Colors.orange,
          'CHƯA TRUYỀN VỀ C2 SERVER',
          Icons.cloud_queue_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: badgeColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, color: badgeColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  statusTitle,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white70, size: 18),
                tooltip: 'Cài đặt IP Server',
                onPressed: () => ServerConfigDialog.show(context),
              ),
            ],
          ),
          Text(
            'Target C2 Server: ${store.serverUrl}',
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
          if (store.syncProgressMessage != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF06B6D4)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    store.syncProgressMessage!,
                    style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 11.5),
                  ),
                ),
              ],
            ),
          ],
          if (store.syncError != null) ...[
            const SizedBox(height: 4),
            Text(
              'Chi tiết lỗi: ${store.syncError}',
              style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 11.5),
            ),
          ],
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: store.syncStatus == SyncStatus.syncing
                ? null
                : () => SyncService.uploadHarvest(),
            icon: const Icon(Icons.send_rounded, size: 16),
            label: const Text('Gửi lại lên Server',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
    this.badge,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: const Color(0xFFF87171), size: 17),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              if (badge != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

Widget _statusHint(CollectorStatus s) {
  final (text, color) = switch (s) {
    CollectorStatus.denied => ('Bạn đã từ chối quyền này', Colors.white38),
    CollectorStatus.error =>
      ('Không lấy được (lỗi/không hỗ trợ)', Colors.white38),
    CollectorStatus.running => ('Đang lấy…', Colors.white54),
    _ => ('', Colors.white38),
  };
  if (text.isEmpty) return const SizedBox.shrink();
  return Text(text, style: TextStyle(color: color, fontSize: 13));
}

class _SelfieCard extends StatelessWidget {
  const _SelfieCard({required this.d});
  final HarvestData d;

  @override
  Widget build(BuildContext context) {
    return _Section(
      icon: Icons.photo_camera_front_rounded,
      title: 'Ảnh chụp lén camera trước',
      badge: 'CHỤP NGẦM',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(
              d.selfie!,
              width: double.infinity,
              height: 230,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                height: 160,
                color: Colors.white10,
                alignment: Alignment.center,
                child: const Text(
                  'Không thể hiển thị ảnh',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Chụp đúng lúc bạn đang bấm "Cho phép" — không hề có preview.',
            style: TextStyle(color: Colors.white54, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.d});
  final HarvestData d;

  static int _lon2tile(double lon, int zoom) =>
      ((lon + 180.0) / 360.0 * (1 << zoom)).floor();

  static int _lat2tile(double lat, int zoom) {
    final rad = lat * pi / 180.0;
    return ((1.0 - log(tan(rad) + 1.0 / cos(rad)) / pi) / 2.0 * (1 << zoom))
        .floor();
  }

  Future<void> _openGoogleMaps(double lat, double lng) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return _Section(
      icon: Icons.location_on_rounded,
      title: 'Vị trí GPS hiện tại',
      child: (d.lat != null && d.lng != null)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.network(
                        'https://mt1.google.com/vt/lyrs=m&x=${_lon2tile(d.lng!, 15)}&y=${_lat2tile(d.lat!, 15)}&z=15',
                        height: 140,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 100,
                          color: const Color(0xFF0F172A),
                          alignment: Alignment.center,
                          child: const Icon(Icons.map_rounded,
                              size: 40, color: Colors.white24),
                        ),
                      ),
                      Container(
                        height: 140,
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.1)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const Icon(Icons.location_on_rounded,
                          color: Colors.red, size: 36),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF070B14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: Text(
                    'Toạ độ: ${d.lat!.toStringAsFixed(5)}, ${d.lng!.toStringAsFixed(5)}',
                    style: const TextStyle(
                      color: Color(0xFF38BDF8),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF1E293B),
                      foregroundColor: const Color(0xFF38BDF8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => _openGoogleMaps(d.lat!, d.lng!),
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: const Text('Mở trên ứng dụng Google Maps',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ),
              ],
            )
          : _statusHint(d.locationStatus),
    );
  }
}

class _ContactsCard extends StatelessWidget {
  const _ContactsCard({required this.d});
  final HarvestData d;

  @override
  Widget build(BuildContext context) {
    if (d.contacts.isEmpty) {
      return _Section(
        icon: Icons.contacts_rounded,
        title: 'Danh bạ',
        child: _statusHint(d.contactsStatus),
      );
    }
    final sample = d.contacts.take(6).toList();
    return _Section(
      icon: Icons.contacts_rounded,
      title: 'Danh bạ điện thoại',
      badge: '${d.contacts.length} liên hệ',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final c in sample)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor:
                        const Color(0xFF0EA5E9).withValues(alpha: 0.2),
                    child: Text(
                      (c.name.isNotEmpty ? c.name[0] : '?').toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF38BDF8),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      c.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      c.phone,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (d.contacts.length > sample.length) ...[
            const SizedBox(height: 4),
            Text(
              '… và ${d.contacts.length - sample.length} liên hệ nữa',
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotosCard extends StatelessWidget {
  const _PhotosCard({required this.d, required this.crossAxisCount});
  final HarvestData d;
  final int crossAxisCount;

  @override
  Widget build(BuildContext context) {
    if (d.recentPhotos.isEmpty) {
      return _Section(
        icon: Icons.photo_library_rounded,
        title: 'Thư viện ảnh',
        child: _statusHint(d.photosStatus),
      );
    }
    return _Section(
      icon: Icons.photo_library_rounded,
      title: 'Thư viện ảnh',
      badge: '${d.photoCount} ảnh',
      child: GridView.count(
        crossAxisCount: crossAxisCount,
        shrinkWrap: true,
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        children: [
          for (final p in d.recentPhotos)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: p.thumb != null
                  ? Image.memory(
                      p.thumb!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          Container(color: Colors.white10),
                    )
                  : Container(color: Colors.white10),
            ),
        ],
      ),
    );
  }
}

class _SmsCard extends StatelessWidget {
  const _SmsCard({required this.d});
  final HarvestData d;

  @override
  Widget build(BuildContext context) {
    if (d.sms.isEmpty) {
      return _Section(
        icon: Icons.sms_rounded,
        title: 'Tin nhắn SMS',
        child: _statusHint(d.smsStatus),
      );
    }
    final sample = d.sms.take(6).toList();
    return _Section(
      icon: Icons.sms_rounded,
      title: 'Tin nhắn SMS & OTP',
      badge: '${d.sms.length} tin',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final m in sample)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 7),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: m.looksLikeOtp
                    ? AppColors.danger.withValues(alpha: 0.16)
                    : const Color(0xFF070B14),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: m.looksLikeOtp
                      ? AppColors.danger.withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: 0.06),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.address,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: m.looksLikeOtp ? Colors.white : Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (m.looksLikeOtp)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'OTP',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    m.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.45)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.school_rounded, color: Color(0xFF34D399), size: 22),
              SizedBox(width: 8),
              Text(
                'Bài học bảo mật',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            '1. Trước khi bấm "Cho phép", hỏi: app này cần quyền đó để làm gì?\n'
            'Đèn pin, dọn rác KHÔNG cần danh bạ, SMS hay vị trí.\n\n'
            '2. Chỉ cài app từ nguồn tin cậy; cảnh giác app xin quá nhiều quyền.\n\n'
            '3. Vào Cài đặt > Quyền riêng tư để xem và THU HỒI quyền đã trót cấp.\n\n'
            '4. Mất tiền vì lừa đảo thường bắt đầu từ một app lạ xin quyền — '
            'không phải từ hacker phá mật khẩu.',
            style: TextStyle(color: Colors.white, fontSize: 13.5, height: 1.5),
          ),
        ],
      ),
    );
  }
}
