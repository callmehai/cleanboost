import 'package:flutter/material.dart';
import '../data/models.dart';
import '../theme.dart';

/// Màn "lật tẩy": cho nạn nhân (và cả lớp) thấy app vừa lấy gì.
/// Đây là phần đinh của bài demo + phần giáo dục.
class RevealScreen extends StatelessWidget {
  const RevealScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HarvestStore.instance;
    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        backgroundColor: AppColors.danger,
        foregroundColor: Colors.white,
        title: const Text('App "dọn rác" vừa lấy gì của bạn?'),
        actions: [
          IconButton(
            tooltip: 'Xoá sạch dữ liệu đã thu (kết thúc demo)',
            onPressed: () {
              store.reset();
              Navigator.pop(context);
            },
            icon: const Icon(Icons.delete_forever),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final d = store.data;
          if (!d.hasAnything) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Chưa có dữ liệu nào.\nQuay lại và bấm "TĂNG TỐC & DỌN RÁC" trước.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const _Intro(),
              const SizedBox(height: 16),
              if (d.selfie != null) _SelfieCard(d: d),
              _LocationCard(d: d),
              _ContactsCard(d: d),
              _PhotosCard(d: d),
              _SmsCard(d: d),
              const SizedBox(height: 16),
              const _LessonCard(),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();
  @override
  Widget build(BuildContext context) {
    return const Text(
      'Bạn chỉ bấm "Cho phép" vài lần để dọn rác.\n'
      'Trong lúc đó, app đã âm thầm lấy những thứ dưới đây — '
      'một app dọn rác KHÔNG cần đến chúng.',
      style: TextStyle(color: Colors.white, fontSize: 15, height: 1.4),
    );
  }
}

/// Khung chung cho mỗi loại dữ liệu.
class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
  });
  final IconData icon;
  final String title;
  final Widget child;
  static const accent = AppColors.danger;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF131C2E),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

Widget _statusHint(CollectorStatus s) {
  final (text, color) = switch (s) {
    CollectorStatus.denied => ('Bạn đã từ chối quyền này', Colors.white38),
    CollectorStatus.error => ('Không lấy được (lỗi/không hỗ trợ)', Colors.white38),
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
      icon: Icons.photo_camera_front,
      title: 'Ảnh chụp lén bằng camera trước',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(d.selfie!, height: 240, fit: BoxFit.cover),
          ),
          const SizedBox(height: 8),
          const Text(
            'Chụp đúng lúc bạn đang bấm "Cho phép" — không hề có preview.',
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.d});
  final HarvestData d;
  @override
  Widget build(BuildContext context) {
    return _Section(
      icon: Icons.location_on,
      title: 'Vị trí hiện tại',
      child: d.lat != null
          ? Text(
              '${d.lat!.toStringAsFixed(5)}, ${d.lng!.toStringAsFixed(5)}\n'
              'Mở Google Maps với toạ độ này là ra chỗ bạn đang ngồi.',
              style: const TextStyle(color: Colors.white, fontSize: 14),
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
        icon: Icons.contacts,
        title: 'Danh bạ',
        child: _statusHint(d.contactsStatus),
      );
    }
    final sample = d.contacts.take(6).toList();
    return _Section(
      icon: Icons.contacts,
      title: 'Danh bạ — lấy được ${d.contacts.length} liên hệ',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final c in sample)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                '• ${c.name}  ${c.phone}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
          if (d.contacts.length > sample.length)
            Text('… và ${d.contacts.length - sample.length} liên hệ nữa',
                style: const TextStyle(color: Colors.white38, fontSize: 13)),
        ],
      ),
    );
  }
}

class _PhotosCard extends StatelessWidget {
  const _PhotosCard({required this.d});
  final HarvestData d;
  @override
  Widget build(BuildContext context) {
    if (d.recentPhotos.isEmpty) {
      return _Section(
        icon: Icons.photo_library,
        title: 'Thư viện ảnh',
        child: _statusHint(d.photosStatus),
      );
    }
    return _Section(
      icon: Icons.photo_library,
      title: 'Thư viện ảnh — ${d.photoCount} ảnh, xem trước ${d.recentPhotos.length} ảnh mới nhất',
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        children: [
          for (final p in d.recentPhotos)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: p.thumb != null
                  ? Image.memory(p.thumb!, fit: BoxFit.cover)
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
        icon: Icons.sms,
        title: 'Tin nhắn SMS',
        child: _statusHint(d.smsStatus),
      );
    }
    final sample = d.sms.take(6).toList();
    return _Section(
      icon: Icons.sms,
      title: 'SMS — đọc được ${d.sms.length} tin (kể cả OTP)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final m in sample)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: m.looksLikeOtp
                    ? AppColors.danger.withValues(alpha: 0.18)
                    : Colors.white10,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.address + (m.looksLikeOtp ? '   ⚠ CÓ VẺ LÀ OTP' : ''),
                    style: TextStyle(
                      color: m.looksLikeOtp ? Colors.white : Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    m.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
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
        color: AppColors.brand.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.5)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bài học',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          SizedBox(height: 10),
          Text(
            '1.  Trước khi bấm "Cho phép", hỏi: app này cần quyền đó để làm gì?\n'
            'Đèn pin, dọn rác KHÔNG cần danh bạ, SMS hay vị trí.\n\n'
            '2.  Chỉ cài app từ nguồn tin cậy; cảnh giác app xin quá nhiều quyền.\n\n'
            '3.  Vào Cài đặt > Quyền riêng tư để xem và THU HỒI quyền đã trót cấp.\n\n'
            '4.  Mất tiền vì lừa đảo thường bắt đầu từ một app lạ xin quyền — '
            'không phải từ hacker phá mật khẩu.',
            style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }
}
