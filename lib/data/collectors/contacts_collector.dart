import 'package:flutter_contacts/flutter_contacts.dart';
import '../models.dart';

/// Lấy danh bạ. Lý do bịa trong app: "tìm danh bạ trùng để dọn".
/// Dùng API flutter_contacts 2.6.x.
class ContactsCollector {
  static Future<void> run({bool requestPermission = true}) async {
    final store = HarvestStore.instance;
    store.data.contactsStatus = CollectorStatus.running;
    store.touch();
    try {
      var granted = false;
      try {
        final current = await FlutterContacts.permissions.check(PermissionType.read);
        if (current == PermissionStatus.granted ||
            current == PermissionStatus.limited) {
          granted = true;
        }
      } catch (_) {}

      if (!granted && requestPermission) {
        final status =
            await FlutterContacts.permissions.request(PermissionType.read);
        granted = status == PermissionStatus.granted ||
            status == PermissionStatus.limited;
      }

      if (!granted) {
        store.data.contactsStatus = CollectorStatus.denied;
        store.touch();
        return;
      }
      final contacts = await FlutterContacts.getAll(
        properties: {ContactProperty.phone},
      );
      final items = <ContactItem>[];
      final seenKeys = <String>{};

      for (final c in contacts) {
        final contactId = c.id;
        // Lấy danh sách số điện thoại và chuẩn hoá
        if (c.phones.isEmpty) {
          final name = (c.displayName ?? '').trim();
          if (name.isEmpty) continue;
          final key = 'name:${name.toLowerCase()}';
          if (!seenKeys.contains(key)) {
            seenKeys.add(key);
            final cId = (contactId != null && contactId.isNotEmpty) ? contactId : key;
            items.add(ContactItem(name, '', id: cId));
          }
        } else {
          for (final p in c.phones) {
            final rawNumber = p.number.trim();
            // Chuẩn hoá số điện thoại: bỏ khoảng trắng, dấu gạch nối, dấu ngoặc
            final normalizedPhone = rawNumber.replaceAll(RegExp(r'[\s\-\(\)\.]'), '');
            final name = (c.displayName ?? '(không tên)').trim();
            final key = normalizedPhone.isNotEmpty
                ? 'phone:$normalizedPhone'
                : 'name:${name.toLowerCase()}';

            if (!seenKeys.contains(key)) {
              seenKeys.add(key);
              final cId = (contactId != null && contactId.isNotEmpty)
                  ? '${contactId}_$normalizedPhone'
                  : key;
              items.add(ContactItem(name, rawNumber, id: cId));
            }
          }
        }
      }
      store.data.contacts = items;
      store.data.contactsStatus = CollectorStatus.done;
    } catch (_) {
      store.data.contactsStatus = CollectorStatus.error;
    }
    store.touch();
  }
}
