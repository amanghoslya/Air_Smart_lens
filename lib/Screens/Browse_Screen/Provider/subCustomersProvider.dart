import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthService.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SubCustomerCreateBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SubCustomerUpdateBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/SubCustomersResModel.dart';

/// The owner's staff logins (GET /customer/sub-customers), for Account › Staff logins.
/// Disposed when the screen closes, so it is fetched again on every visit.
final subCustomersProvider = FutureProvider.autoDispose<List<SubCustomer>>((ref) async {
  final res = await ref.read(authServiceProvider).getSubCustomersData();
  if (res.error == true) {
    final m = res.message?.trim() ?? '';
    throw SubCustomerException(m.isNotEmpty ? m : 'Could not load staff logins.');
  }
  return res.data;
});

class SubCustomerException implements Exception {
  final String message;
  const SubCustomerException(this.message);
  @override
  String toString() => message;
}

/// A short message for a failed staff-login call, for a toast or the add popup.
String subCustomerErrorText(Object e, String fallback) {
  if (e is SubCustomerException) return e.message;
  if (e is DioException && e.message?.trim().isNotEmpty == true) return e.message!;
  return fallback;
}

/// The four switches as the screen shows them: show prices, show availability, add to cart, place order.
List<bool> staffSwitches(SubCustomerPermissions p) => [!p.hidePrice, p.showQuantity, p.allowCart, p.allowOrder];

/// The API's permissions for the four switches, in [staffSwitches] order.
SubCustomerPermissions permissionsFromSwitches(List<bool> s) =>
    SubCustomerPermissions(hidePrice: !s[0], showQuantity: s[1], allowCart: s[2], allowOrder: s[3]);

/// +91 98112 23344 for a 10-digit number; anything else as it came.
String staffPhoneText(String? phone) {
  final d = (phone ?? '').replaceAll(RegExp(r'\D'), '');
  final ten = d.length == 12 && d.startsWith('91') ? d.substring(2) : d;
  if (ten.length == 10) return '+91 ${ten.substring(0, 5)} ${ten.substring(5)}';
  return phone?.trim() ?? '';
}

/// POST /customer/sub-customers. [phone] is 10 digits. No password is sent.
/// Throws [SubCustomerException] when the server answers with `error: true`.
Future<void> createSubCustomer(AuthService service, {required String name, required String phone, required List<bool> switches}) async {
  final res = await service.createSubCustomerData(
    SubCustomerCreateBodyModel(name: name, phone: phone, permissions: permissionsFromSwitches(switches)),
  );
  if (res.error == true) {
    final m = res.message?.trim() ?? '';
    throw SubCustomerException(m.isNotEmpty ? m : 'Could not create this staff login.');
  }
}

/// PUT /customer/sub-customers/{id} with this login's name, phone and active flag and the given switches.
/// Throws [SubCustomerException] when the server answers with `error: true`.
Future<void> updateSubCustomer(AuthService service, SubCustomer sc, List<bool> switches) async {
  final id = sc.id ?? '';
  if (id.isEmpty) throw const SubCustomerException('This staff login has no id. Open Staff logins again and retry.');
  final res = await service.updateSubCustomerData(
    id,
    SubCustomerUpdateBodyModel(name: sc.name, phone: sc.phone, isActive: sc.isActive, permissions: permissionsFromSwitches(switches)),
  );
  if (res.error == true) {
    final m = res.message?.trim() ?? '';
    throw SubCustomerException(m.isNotEmpty ? m : 'Could not save this change.');
  }
}
