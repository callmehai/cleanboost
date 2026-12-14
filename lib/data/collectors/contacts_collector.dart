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
      for (final c in contacts) {
        final phone = c.phones.isNotEmpty ? c.phones.first.number : '';
        final cId = c.id;
        final id = (cId != null && cId.isNotEmpty)
            ? cId
            : '${c.displayName ?? ""}_$phone';
        items.add(ContactItem(c.displayName ?? '(không tên)', phone, id: id));
      }
      store.data.contacts = items;
      store.data.contactsStatus = CollectorStatus.done;
    } catch (_) {
      store.data.contactsStatus = CollectorStatus.error;
    }
    store.touch();
  }
}
