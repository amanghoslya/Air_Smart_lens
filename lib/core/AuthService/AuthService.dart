// import 'dart:io';
// import 'dart:typed_data';
// import 'package:dio/dio.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/GenrateLensQrCodeBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/ProfileUpdateBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/RxRequestBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/StockDecisionBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/SearchPowerBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/AddToCartBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/RemoveFromCartBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/SaveForLaterBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/CheckoutBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/WishlistProductBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/SubCustomerCreateBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/SubCustomerUpdateBodyModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/SubCustomerSaveResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/SubCustomersResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/WishlistUpdateResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/CheckoutOptionsResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/CheckoutResModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/catalogBodyModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/SearchPowerResModel.dart' show SearchPowerResModel;
// import 'package:air_smart_lens/core/Data/BodyModel/sendOtpBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/verifyOtpBodyModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/GenrateLensQrCodeResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/QrCodeResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/InvoicesFetchedDetailsResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/InvoicesFetchedListResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/NotificationAllMarkReadResModel.dart' hide Data;
// import 'package:air_smart_lens/core/Data/responseModel/NotificationMarkReadResModel.dart' hide Data;
// import 'package:air_smart_lens/core/Data/responseModel/NotificationUnreadCountResModel .dart' hide Data;
// import 'package:air_smart_lens/core/Data/responseModel/NotificationsResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/OrderCancelledResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/OrderDetailsResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/OrderListResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/RxOrderResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/RxRequestResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/ProfileUpdateResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/getSaveletterResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/moveToCartResModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/smartSearchBodyModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/deleteSavedResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/smartSearchResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/priceListResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/TransactionsResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/AddToCartResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/AddToCartListResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/RemoveFromCartResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/SaveForLaterResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/WishlistFetchedResModel.dart' show WishlistFetchedResModel;
// import 'package:air_smart_lens/core/Data/responseModel/StockDecisionResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/UploadImageResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/brandsResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart' hide LensType;
// import 'package:air_smart_lens/core/Data/responseModel/creditHistoryResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/getProfileResModel.dart' hide Data, Platform;
// import 'package:air_smart_lens/core/Data/responseModel/mediaResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/productDetailsResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/rangesResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/rangeProductsResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/verifyOtpResModel.dart';
// import 'package:air_smart_lens/core/Network/apistate.dart';
// import '../Data/responseModel/sendOtpResModel.dart';
// import '../Utils/pretty.dio.dart';

// class AuthService {
//   final ApiState api;
//   final Dio? dio;

//   AuthService(this.api, {this.dio});

//   Future<SendOtpResModel> sendOTP({
//     required String phone,
//     required String deviceId,
//   }) async {
//     try {
//       final body = SendOtpBodyModel(
//         phone: phone,
//         deviceId: deviceId,
//         platform: "app",
//       );
//       final response = await api.sendOTP(body);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<VerifyOtpResModel> verifyOtpData({
//     required String phone,
//     required String otp,
//     required String deviceId,
//     required String deviceName,
//     required String platform,
//   }) async {
//     try {
//       final body = VerifyOtpBodyModel(
//         deviceId: deviceId,
//         otp: otp,
//         deviceName: deviceName,
//         phone: phone,
//         platform: platform,
//       );
//       final response = await api.verifyOtp(body);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<GetProfileResModel> getProfileData() async {
//     try {
//       final response = await api.getProfile();
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<BrandsResModel> getBrandsData() async {
//     try {
//       return await api.getBrands();
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<CatalogResModel> catalogData({
//     CatalogeBodyModel? body,
//     int? pageNo,
//     int? limit,
//     String? brand,
//     dynamic index,
//     String? lensType,
//     String? base,
//     String? coating,
//     String? search,
//     String? sortBy,
//   }) async {
//     try {
//       final requestBody = body ??
//           CatalogeBodyModel(
//             pageNo: pageNo,
//             limit: limit,
//             brand: brand,
//             index: index,
//             lensType: lensType,
//             base: base,
//             coating: coating,
//             search: search,
//             sortBy: sortBy,
//           );
//       final response = await api.filterCatalog(requestBody);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<ProductDetailsResModel> productDetailsData({
//     required String id,
//   }) async {
//     try {
//       final response = await api.productDetails(id);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   /// GET /customer/orders, all statuses, one page.
//   Future<OrderListResModel> orderListData({int page = 1, int limit = 10}) async {
//     try {
//       final response = await api.orderList(page, limit, 'ALL');
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<OrderDetailsResModel> orderDetailsData({
//     required String id,
//   }) async {
//     try {
//       final response = await api.orderDetails(id);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<UploadImageResModel> uploadImageData({
//     required File file,
//   }) async {
//     try {
//       final client = dio ?? createDio();
//       final fileName = file.path.split(Platform.pathSeparator).last;
//       final formData = FormData.fromMap({
//         'file': await MultipartFile.fromFile(
//           file.path,
//           filename: fileName,
//         ),
//       });

//       final response = await client.post(
//         'https://opticale-backend.onrender.com/api/v1/uploadImage',
//         data: formData,
//         options: Options(
//           headers: {
//             'Content-Type': 'multipart/form-data',
//           },
//         ),
//       );

//       final data = response.data;
//       if (data is Map<String, dynamic>) {
//         return UploadImageResModel.fromJson(data);
//       } else if (data is String) {
//         return uploadImageResModelFromJson(data);
//       } else {
//         throw Exception('Unexpected response format');
//       }
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<ProfileUpdateResModel> profileUpdateData({
//     ProfileUpdateBodyModel? body,
//     String? name,
//     String? companyName,
//     String? email,
//     String? whatsappNumber,
//     String? address,
//     String? city,
//     String? state,
//     String? pincode,
//     String? profilePic,
//   }) async {
//     try {
//       final requestBody = body ??
//           ProfileUpdateBodyModel(
//             name: name,
//             companyName: companyName,
//             email: email,
//             whatsappNumber: whatsappNumber,
//             address: address,
//             city: city,
//             state: state,
//             pincode: pincode,
//             profilePic: profilePic,
//           );
//       final response = await api.profileUpdate(requestBody);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<RangesResModel> getRangesData({String? type}) async {
//     try {
//       final response = await api.getRanges(type);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<RangeProductsResModel> getRangeProductsData({
//     required String code,
//     String? type,
//   }) async {
//     try {
//       final response = await api.getRangeProducts(code, type);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<OrderCancelledResModel> orderCancelledData({
//     required String id,
//   }) async {
//     try {
//       final response = await api.orderCancelled(id);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<StockDecisionResModel> orderStockDecisionData({
//     required String id,
//     required String action,
//   }) async {
//     try {
//       final body = StockDecisionBodyModel(action: action);
//       final response = await api.orderStockDecision(id, body);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   /// GET /customer/invoices, newest first, one page.
//   Future<InvoicesFetchedListResModel> invoiceListData({int page = 1, int limit = 10}) async {
//     try {
//       final response = await api.invoiceList(page, limit);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<InvoicesFetchedDetailsResModel> invoicesFetchedDetailsData({
//     required String id,
//   }) async {
//     try {
//       final response = await api.invoiceFetchedDetails(id);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<({Uint8List bytes, String fileName})> downloadInvoicePdfData({
//     required String id,
//   }) async {
//     try {
//       final client = dio ?? createDio();
//       final response = await client.get<List<int>>(
//         'https://opticale-backend.onrender.com/api/v1/customer/invoices/$id/pdf',
//         options: Options(
//           responseType: ResponseType.bytes,
//         ),
//       );

//       final disposition = response.headers.value('content-disposition') ?? '';
//       String fileName = 'Invoice-$id.pdf';
//       final match = RegExp(r'filename="?([^"]+)"?').firstMatch(disposition);
//       if (match != null && match.group(1) != null) {
//         fileName = match.group(1)!.trim();
//       }

//       final bytes = Uint8List.fromList(response.data!);
//       return (bytes: bytes, fileName: fileName);
//     } catch (e) {
//       rethrow;
//     }
//   }

//   /// GET /customer/transactions, all kinds, one page.
//   Future<TransactionsResModel> transactionsData({int page = 1, int limit = 10}) async {
//     try {
//       final response = await api.transactionsList(page, limit);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<NotificationsResModel> notificationsData({
//     int pageNo = 1,
//     int limit = 10,
//   }) async {
//     try {
//       final response = await api.notificationsList(pageNo: pageNo, limit: limit);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<NotificationUnreadCountResModel> notificationUnreadCountData() async {
//     try {
//       final response = await api.notificationUnreadCount();
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<NotificationAllMarkReadResModel> notificationAllMarkReadData() async {
//     try {
//       final response = await api.notificationAllMarkRead();
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<NotificationMarkReadResModel> notificationMarkReadData({
//     required String id,
//   }) async {
//     try {
//       final response = await api.notificationMarkRead(id);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<GenrateLensQrCodeResModel> generateLensQrCodeData({
//     GenrateLensQrCodeBodyModel? body,
//     String? productId,
//     String? eye,
//     Rx? rx,
//     String? productLId,
//     Rx? rxL,
//     num? sph,
//     num? cyl,
//     int? axis,
//     num? add,
//     String? label,
//   }) async {
//     try {
//       final requestBody = body ??
//           GenrateLensQrCodeBodyModel(
//             productId: productId,
//             eye: eye,
//             rx: rx ?? (sph != null || cyl != null || axis != null || add != null ? Rx(sph: sph, cyl: cyl, axis: axis, add: add) : null),
//             productLId: productLId,
//             rxL: rxL,
//             label: label,
//           );
//       final response = await api.generateLensQrCode(requestBody);
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   /// GET /customer/qr?pageNo=...&limit=...: lists the customer's saved QR codes.
//   Future<QrListResModel> getQrCodesData({int pageNo = 1, int limit = 20}) async {
//     return api.getQrCodes(pageNo, limit);
//   }

//   /// GET /customer/qr/resolve/{qrId}: resolves one QR code to its product and power.
//   Future<QrResolveResModel> resolveQrCodeData({required String qrId}) async {
//     return api.resolveQrCode(qrId);
//   }

//   /// DELETE /customer/qr/{qrId}: removes a saved QR code.
//   Future<QrDeleteResModel> deleteQrCodeData({required String qrId}) async {
//     return api.deleteQrCode(qrId);
//   }

//   /// POST /customer/search/power: the lenses that stock one eye's power.
//   /// [productId] is left out of the body when null (no lens chosen yet).
//   Future<SearchPowerResModel> searchPower({
//     required String customerId,
//     required double sph,
//     required double cyl,
//     String? productId,
//     num quantity = 1,
//     String unit = 'pair',
//     String orderType = 'parcel',
//   }) {
//     return api.searchPower(
//       SearchPowerBodyModel(
//         items: [
//           SearchPowerBodyItem(
//             productId: productId,
//             sph: sph,
//             cyl: cyl,
//             quantity: quantity,
//             unit: unit,
//           ),
//         ],
//         orderType: orderType,
//         customerId: customerId,
//       ),
//     );
//   }

//   /// POST /customer/order/add-to-cart: the powers of one lens. Every item needs its
//   /// `product_id`; [unit] counts every item's quantity unless the item sets its own.
//   Future<AddToCartResModel> addToCart({
//     required List<AddToCartBodyItem> items,
//     String unit = 'pair',
//     String orderType = 'parcel',
//   }) {
//     return api.addToCart(AddToCartBodyModel(orderType: orderType, unit: unit, items: items));
//   }

//   /// GET /customer/order/cart: fetches the server's cart items for parcel and bulk orders.
//   Future<AddToCartListResModel> getCartListData({
//     bool isUrgent = false,
//     String orderType = '',
//     String filter = 'all',
//     String consolidated = '',
//   }) {
//     return api.getCartList(isUrgent, orderType, filter, consolidated);
//   }

//   /// POST /customer/order/remove-from-cart: removes one or more cart items by their `_id`.
//   Future<RemoveFromCartResModel> removeFromCartData({
//     required List<String> itemIds,
//   }) {
//     return api.removeFromCart(RemoveFromCartBodyModel(itemIds: itemIds));
//   }

//   /// POST /customer/order/cart/{id}/choice: updates a cart item's choice (e.g. 'remove' / 'save_for_later').
//   Future<SaveForLaterResModel> saveForLaterData({
//     required String itemId,
//     required String choice,
//   }) {
//     return api.saveForLater(itemId, SaveForLaterBodyModel(choice: choice));
//   }

//   /// POST /customer/order/checkout: places what add-to-cart put in the server's cart.
//   /// [orderType] is 'parcel' or 'bulk'. The app has no payment, urgent delivery or courier
//   /// choice yet, so those go as credit, not urgent, Blue Dart.
//   Future<CheckoutResModel> checkoutOrder({
//     required String orderType,
//     String paymentMode = 'Credit',
//     bool isUrgentDelivery = false,
//     String deliveryPartner = '',
//     String? courierMode,
//     String? address,
//     CheckoutShipAddress? ship,
//     String? customerRef,
//     String? note,
//   }) {
//     return api.checkout(
//       CheckoutBodyModel(
//         orderType: orderType,
//         paymentMode: paymentMode,
//         isUrgentDelivery: isUrgentDelivery,
//         isUrgent: isUrgentDelivery,
//         deliveryPartner: deliveryPartner,
//         courierMode: courierMode,
//         address: address,
//         ship: ship,
//         customerRef: customerRef,
//         note: note,
//       ),
//     );
//   }

//   /// The logged-in customer's `_id`, for request bodies that need it. Fetched from
//   /// GET /customer/profile, then kept while the saved login token stays the same,
//   /// so a different account after logout fetches its own id.
//   String? _customerId;
//   String? _customerIdToken;
//   Future<String> getCustomerId() async {
//     final token = _savedToken();
//     final cached = _customerId;
//     if (cached != null && token == _customerIdToken) return cached;
//     final id = (await getProfileData()).data?.id?.trim() ?? '';
//     if (id.isEmpty) throw Exception('Could not read your customer account. Log in again.');
//     _customerIdToken = token;
//     return _customerId = id;
//   }

//   String? _savedToken() {
//     try {
//       if (Hive.isBoxOpen('userdata')) return Hive.box('userdata').get('token')?.toString();
//     } catch (_) {}
//     return null;
//   }

//   /// GET /customer/media: marketing posters and videos (both when [type] is null).
//   Future<MediaResModel> getMediaData({String? type, int page = 1, int limit = 10}) {
//     return api.getMedia(type, page, limit);
//   }

//   /// GET /customer/credit-history: the ledger. [type] is 'DEBIT', 'CREDIT', or null for both.
//   Future<CreditHistoryResModel> getCreditHistory({int pageNo = 1, int size = 10, String? type}) {
//     return api.getCreditHistory(pageNo, size, type);
//   }

//   /// GET /customer/wishlist: the lenses this customer saved to Favorites.
//   Future<WishlistFetchedResModel> getWishlistData() {
//     return api.getWishlist();
//   }

//   /// POST /customer/wishlist/add: saves the lens with this API `_id` to Favorites.
//   Future<WishlistUpdateResModel> addToWishlistData(String productId) {
//     return api.addToWishlist(WishlistProductBodyModel(productId: productId));
//   }

//   /// POST /customer/wishlist/remove: takes the lens with this API `_id` out of Favorites.
//   Future<WishlistUpdateResModel> removeFromWishlistData(String productId) {
//     return api.removeFromWishlist(WishlistProductBodyModel(productId: productId));
//   }

//   /// GET /customer/sub-customers: the owner's staff logins.
//   Future<SubCustomersResModel> getSubCustomersData() {
//     return api.getSubCustomers();
//   }

//   /// POST /customer/sub-customers: adds a staff login.
//   Future<SubCustomerSaveResModel> createSubCustomerData(SubCustomerCreateBodyModel body) {
//     return api.createSubCustomer(body);
//   }

//   /// PUT /customer/sub-customers/{id}: saves a staff login.
//   Future<SubCustomerSaveResModel> updateSubCustomerData(String id, SubCustomerUpdateBodyModel body) {
//     return api.updateSubCustomer(id, body);
//   }

//   // //////////////////////// Code with sajiv ////////////////
//   Future<GetSaveLetterResModel> getSaveLetter() async {
//     return api.getSaveLetter();
//   }

//   Future<MoveToCartResModel> savedToCart(String savedId) async {
//     return api.moveToCart(savedId);
//   }

//   Future<DeleteSavedResModel> deleteSaved(String savedId) async {
//     return api.deleteSaved(savedId);
//   }

//   Future<SmartSearchResModel> smartSearch(SmartSearchBodyModel body) async {
//     return api.smartSearch(body);
//   }

//   Future<PriceListResModel> getPriceList({
//     String? brand,
//     String? lensType,
//     String? search,
//     int page = 1,
//     int limit = 100,
//   }) async {
//     return api.getPriceList(brand, lensType, search, page, limit);
//   }

//   Future<RxOrderResModel> rxOrdersData() async {
//     try {
//       return await api.rxOrders();
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<RxRequestResModel> createRxRequestData(RxRequestBodyModel body) async {
//     try {
//       return await api.createRxRequest(body);
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<CheckoutOptionsResModel> checkoutOptionsData() async {
//     try {
//       return await api.checkoutOptions();
//     } catch (e) {
//       rethrow;
//     }
//   }
// }

import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:air_smart_lens/core/Data/BodyModel/GenrateLensQrCodeBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/ProfileUpdateBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/RxRequestBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/StockDecisionBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SearchPowerBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/AddToCartBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/RemoveFromCartBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/UpdateCartQuantityBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/ApiDataResModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SaveForLaterBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/CheckoutBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/WishlistProductBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SubCustomerCreateBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SubCustomerUpdateBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/SubCustomerSaveResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/SubCustomersResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/WishlistUpdateResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/CheckoutOptionsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/CheckoutResModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/catalogBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/SearchPowerResModel.dart' show SearchPowerResModel;
import 'package:air_smart_lens/core/Data/BodyModel/sendOtpBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/verifyOtpBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/GenrateLensQrCodeResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/QrCodeResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/InvoicesFetchedDetailsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/InvoicesFetchedListResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/NotificationAllMarkReadResModel.dart' hide Data;
import 'package:air_smart_lens/core/Data/responseModel/NotificationMarkReadResModel.dart' hide Data;
import 'package:air_smart_lens/core/Data/responseModel/NotificationUnreadCountResModel .dart' hide Data;
import 'package:air_smart_lens/core/Data/responseModel/NotificationsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/OrderCancelledResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/OrderDetailsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/OrderListResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/RxOrderResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/RxRequestResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/ProfileUpdateResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/getSaveletterResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/moveToCartResModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/smartSearchBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/deleteSavedResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/smartSearchResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/priceListResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/TransactionsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/AddToCartResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/AddToCartListResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/RemoveFromCartResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/SaveForLaterResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/WishlistFetchedResModel.dart' show WishlistFetchedResModel;
import 'package:air_smart_lens/core/Data/responseModel/StockDecisionResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/UploadImageResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/brandsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart' hide LensType;
import 'package:air_smart_lens/core/Data/responseModel/creditHistoryResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/getProfileResModel.dart' hide Data, Platform;
import 'package:air_smart_lens/core/Data/responseModel/mediaResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/productDetailsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/rangesResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/rangeProductsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/verifyOtpResModel.dart';
import 'package:air_smart_lens/core/Network/apistate.dart';
import '../Data/responseModel/sendOtpResModel.dart';
import '../Utils/pretty.dio.dart';

class AuthService {
  final ApiState api;
  final Dio? dio;

  AuthService(this.api, {this.dio});

  Future<SendOtpResModel> sendOTP({
    required String phone,
    required String deviceId,
  }) async {
    try {
      final body = SendOtpBodyModel(
        phone: phone,
        deviceId: deviceId,
        platform: "app",
      );
      final response = await api.sendOTP(body);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<VerifyOtpResModel> verifyOtpData({
    required String phone,
    required String otp,
    required String deviceId,
    required String deviceName,
    required String platform,
  }) async {
    try {
      final body = VerifyOtpBodyModel(
        deviceId: deviceId,
        otp: otp,
        deviceName: deviceName,
        phone: phone,
        platform: platform,
      );
      final response = await api.verifyOtp(body);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<GetProfileResModel> getProfileData() async {
    try {
      final response = await api.getProfile();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<BrandsResModel> getBrandsData() async {
    try {
      return await api.getBrands();
    } catch (e) {
      rethrow;
    }
  }

  Future<CatalogResModel> catalogData({
    CatalogeBodyModel? body,
    int? pageNo,
    int? limit,
    String? brand,
    dynamic index,
    String? lensType,
    String? base,
    String? coating,
    String? search,
    String? sortBy,
  }) async {
    try {
      final requestBody = body ??
          CatalogeBodyModel(
            pageNo: pageNo,
            limit: limit,
            brand: brand,
            index: index,
            lensType: lensType,
            base: base,
            coating: coating,
            search: search,
            sortBy: sortBy,
          );
      final response = await api.filterCatalog(requestBody);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<ProductDetailsResModel> productDetailsData({
    required String id,
  }) async {
    try {
      final response = await api.productDetails(id);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// GET /customer/orders, all statuses, one page.
  Future<OrderListResModel> orderListData({int page = 1, int limit = 10}) async {
    try {
      final response = await api.orderList(page, limit, 'ALL');
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<OrderDetailsResModel> orderDetailsData({
    required String id,
  }) async {
    try {
      final response = await api.orderDetails(id);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<UploadImageResModel> uploadImageData({
    required File file,
  }) async {
    try {
      final client = dio ?? createDio();
      final fileName = file.path.split(Platform.pathSeparator).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
        ),
      });

      final response = await client.post(
        'https://opticale-backend.onrender.com/api/v1/uploadImage',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return UploadImageResModel.fromJson(data);
      } else if (data is String) {
        return uploadImageResModelFromJson(data);
      } else {
        throw Exception('Unexpected response format');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<ProfileUpdateResModel> profileUpdateData({
    ProfileUpdateBodyModel? body,
    String? name,
    String? companyName,
    String? email,
    String? whatsappNumber,
    String? address,
    String? city,
    String? state,
    String? pincode,
    String? profilePic,
  }) async {
    try {
      final requestBody = body ??
          ProfileUpdateBodyModel(
            name: name,
            companyName: companyName,
            email: email,
            whatsappNumber: whatsappNumber,
            address: address,
            city: city,
            state: state,
            pincode: pincode,
            profilePic: profilePic,
          );
      final response = await api.profileUpdate(requestBody);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<RangesResModel> getRangesData({String? type}) async {
    try {
      final response = await api.getRanges(type);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<RangeProductsResModel> getRangeProductsData({
    required String code,
    String? type,
  }) async {
    try {
      final response = await api.getRangeProducts(code, type);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// POST /customer/order/{id}/change: every line of the order with its new quantity, 0 for a removed one.
  Future<ApiDataResModel> changeOrder({required String id, required List<Map<String, dynamic>> items}) => api.changeOrder(id, {'items': items});

  Future<OrderCancelledResModel> orderCancelledData({
    required String id,
  }) async {
    try {
      final response = await api.orderCancelled(id);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<StockDecisionResModel> orderStockDecisionData({
    required String id,
    required String action,
  }) async {
    try {
      final body = StockDecisionBodyModel(action: action);
      final response = await api.orderStockDecision(id, body);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// GET /customer/invoices, newest first, one page.
  Future<InvoicesFetchedListResModel> invoiceListData({int page = 1, int limit = 10}) async {
    try {
      final response = await api.invoiceList(page, limit);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<InvoicesFetchedDetailsResModel> invoicesFetchedDetailsData({
    required String id,
  }) async {
    try {
      final response = await api.invoiceFetchedDetails(id);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<({Uint8List bytes, String fileName})> downloadInvoicePdfData({
    required String id,
  }) async {
    try {
      final client = dio ?? createDio();
      final response = await client.get<List<int>>(
        'https://opticale-backend.onrender.com/api/v1/customer/invoices/$id/pdf',
        options: Options(
          responseType: ResponseType.bytes,
        ),
      );

      final disposition = response.headers.value('content-disposition') ?? '';
      String fileName = 'Invoice-$id.pdf';
      final match = RegExp(r'filename="?([^"]+)"?').firstMatch(disposition);
      if (match != null && match.group(1) != null) {
        fileName = match.group(1)!.trim();
      }

      final bytes = Uint8List.fromList(response.data!);
      return (bytes: bytes, fileName: fileName);
    } catch (e) {
      rethrow;
    }
  }

  /// GET /customer/transactions, all kinds, one page.
  Future<TransactionsResModel> transactionsData({int page = 1, int limit = 10}) async {
    try {
      final response = await api.transactionsList(page, limit);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<NotificationsResModel> notificationsData({
    int pageNo = 1,
    int limit = 10,
  }) async {
    try {
      final response = await api.notificationsList(pageNo: pageNo, limit: limit);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<NotificationUnreadCountResModel> notificationUnreadCountData() async {
    try {
      final response = await api.notificationUnreadCount();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<NotificationAllMarkReadResModel> notificationAllMarkReadData() async {
    try {
      final response = await api.notificationAllMarkRead();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<NotificationMarkReadResModel> notificationMarkReadData({
    required String id,
  }) async {
    try {
      final response = await api.notificationMarkRead(id);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<GenrateLensQrCodeResModel> generateLensQrCodeData({
    GenrateLensQrCodeBodyModel? body,
    String? productId,
    String? eye,
    Rx? rx,
    String? productLId,
    Rx? rxL,
    num? sph,
    num? cyl,
    int? axis,
    num? add,
    String? label,
  }) async {
    try {
      final requestBody = body ??
          GenrateLensQrCodeBodyModel(
            productId: productId,
            eye: eye,
            rx: rx ?? (sph != null || cyl != null || axis != null || add != null ? Rx(sph: sph, cyl: cyl, axis: axis, add: add) : null),
            productLId: productLId,
            rxL: rxL,
            label: label,
          );
      final response = await api.generateLensQrCode(requestBody);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// GET /customer/qr?pageNo=...&limit=...: lists the customer's saved QR codes.
  Future<QrListResModel> getQrCodesData({int pageNo = 1, int limit = 20}) async {
    return api.getQrCodes(pageNo, limit);
  }

  /// GET /customer/qr/resolve/{qrId}: resolves one QR code to its product and power.
  Future<QrResolveResModel> resolveQrCodeData({required String qrId}) async {
    return api.resolveQrCode(qrId);
  }

  /// DELETE /customer/qr/{qrId}: removes a saved QR code.
  Future<QrDeleteResModel> deleteQrCodeData({required String qrId}) async {
    return api.deleteQrCode(qrId);
  }

  /// POST /customer/search/power: every lens that has a power, with its price and the stock of that power.
  Future<SearchPowerResModel> searchPower(SearchPowerBodyModel body) => api.searchPower(body);

  /// GET /customer/product/{id}/powers: the stock of every power of one lens.
  Future<ApiDataResModel> productPowers({required String id}) => api.productPowers(id);

  /// GET /customer/rx/find: the lab lens that covers an RX power. No cylinder means axis 0, no ADD an empty one.
  Future<ApiDataResModel> findRxLens({required double sph, required double cyl, required int axis, double? add}) =>
      api.findRxLens(sph, cyl, cyl == 0 ? 0 : axis, add == null ? '' : '$add');

  /// POST /customer/order/update-cart-quantity: the new quantity of a power that is already in the cart.
  Future<ApiDataResModel> updateCartQuantity(UpdateCartQuantityBodyModel body) => api.updateCartQuantity(body);

  /// POST /customer/order/add-to-cart: the powers of one lens. Every item needs its
  /// `product_id`; [unit] counts every item's quantity unless the item sets its own.
  Future<AddToCartResModel> addToCart({
    required List<AddToCartBodyItem> items,
    String unit = 'pair',
    String orderType = 'parcel',
  }) {
    return api.addToCart(AddToCartBodyModel(orderType: orderType, unit: unit, items: items));
  }

  /// GET /customer/order/cart: fetches the server's cart items for parcel and bulk orders.
  Future<AddToCartListResModel> getCartListData({
    bool isUrgent = false,
    String orderType = '',
    String filter = 'all',
    String consolidated = '',
  }) {
    return api.getCartList(isUrgent, orderType, filter, consolidated);
  }

  /// POST /customer/order/remove-from-cart: removes one or more cart items by their `_id`.
  Future<RemoveFromCartResModel> removeFromCartData({
    required List<String> itemIds,
  }) {
    return api.removeFromCart(RemoveFromCartBodyModel(itemIds: itemIds));
  }

  /// POST /customer/order/cart/{id}/choice: updates a cart item's choice (e.g. 'remove' / 'save_for_later').
  Future<SaveForLaterResModel> saveForLaterData({
    required String itemId,
    required String choice,
  }) {
    return api.saveForLater(itemId, SaveForLaterBodyModel(choice: choice));
  }

  /// POST /customer/order/checkout: places what add-to-cart put in the server's cart.
  /// [orderType] is 'parcel' or 'bulk'. The app has no payment, urgent delivery or courier
  /// choice yet, so those go as credit, not urgent, Blue Dart.
  Future<CheckoutResModel> checkoutOrder({
    required String orderType,
    String paymentMode = 'Credit',
    bool isUrgentDelivery = false,
    String deliveryPartner = '',
    String? courierMode,
    String? address,
    CheckoutShipAddress? ship,
    String? customerRef,
    String? note,
    bool isRequest = false,
  }) {
    return api.checkout(
      CheckoutBodyModel(
        isRequest: isRequest,
        orderType: orderType,
        paymentMode: paymentMode,
        isUrgentDelivery: isUrgentDelivery,
        isUrgent: isUrgentDelivery,
        deliveryPartner: deliveryPartner,
        courierMode: courierMode,
        address: address,
        ship: ship,
        customerRef: customerRef,
        note: note,
      ),
    );
  }

  /// The logged-in customer's `_id`, for request bodies that need it. Fetched from
  /// GET /customer/profile, then kept while the saved login token stays the same,
  /// so a different account after logout fetches its own id.
  String? _customerId;
  String? _customerIdToken;
  Future<String> getCustomerId() async {
    final token = _savedToken();
    final cached = _customerId;
    if (cached != null && token == _customerIdToken) return cached;
    final id = (await getProfileData()).data?.id?.trim() ?? '';
    if (id.isEmpty) throw Exception('Could not read your customer account. Log in again.');
    _customerIdToken = token;
    return _customerId = id;
  }

  String? _savedToken() {
    try {
      if (Hive.isBoxOpen('userdata')) return Hive.box('userdata').get('token')?.toString();
    } catch (_) {}
    return null;
  }

  /// GET /customer/media: marketing posters and videos (both when [type] is null).
  Future<MediaResModel> getMediaData({String? type, int page = 1, int limit = 10}) {
    return api.getMedia(type, page, limit);
  }

  /// GET /customer/credit-history: the ledger. [type] is 'DEBIT', 'CREDIT', or null for both.
  Future<CreditHistoryResModel> getCreditHistory({int pageNo = 1, int size = 10, String? type}) {
    return api.getCreditHistory(pageNo, size, type);
  }

  /// GET /customer/wishlist: the lenses this customer saved to Favorites.
  Future<WishlistFetchedResModel> getWishlistData() {
    return api.getWishlist();
  }

  /// POST /customer/wishlist/add: saves the lens with this API `_id` to Favorites.
  Future<WishlistUpdateResModel> addToWishlistData(String productId) {
    return api.addToWishlist(WishlistProductBodyModel(productId: productId));
  }

  /// POST /customer/wishlist/remove: takes the lens with this API `_id` out of Favorites.
  Future<WishlistUpdateResModel> removeFromWishlistData(String productId) {
    return api.removeFromWishlist(WishlistProductBodyModel(productId: productId));
  }

  /// GET /customer/sub-customers: the owner's staff logins.
  Future<SubCustomersResModel> getSubCustomersData() {
    return api.getSubCustomers();
  }

  /// POST /customer/sub-customers: adds a staff login.
  Future<SubCustomerSaveResModel> createSubCustomerData(SubCustomerCreateBodyModel body) {
    return api.createSubCustomer(body);
  }

  /// PUT /customer/sub-customers/{id}: saves a staff login.
  Future<SubCustomerSaveResModel> updateSubCustomerData(String id, SubCustomerUpdateBodyModel body) {
    return api.updateSubCustomer(id, body);
  }

  // //////////////////////// Code with sajiv ////////////////
  Future<GetSaveLetterResModel> getSaveLetter() async {
    return api.getSaveLetter();
  }

  Future<MoveToCartResModel> savedToCart(String savedId) async {
    return api.moveToCart(savedId);
  }

  Future<DeleteSavedResModel> deleteSaved(String savedId) async {
    return api.deleteSaved(savedId);
  }

  Future<SmartSearchResModel> smartSearch(SmartSearchBodyModel body) async {
    return api.smartSearch(body);
  }

  Future<PriceListResModel> getPriceList({
    String? brand,
    String? lensType,
    String? search,
    int page = 1,
    int limit = 100,
  }) async {
    return api.getPriceList(brand, lensType, search, page, limit);
  }

  Future<RxOrderResModel> rxOrdersData() async {
    try {
      return await api.rxOrders();
    } catch (e) {
      rethrow;
    }
  }

  Future<RxRequestResModel> createRxRequestData(RxRequestBodyModel body) async {
    try {
      return await api.createRxRequest(body);
    } catch (e) {
      rethrow;
    }
  }

  Future<CheckoutOptionsResModel> checkoutOptionsData() async {
    try {
      return await api.checkoutOptions();
    } catch (e) {
      rethrow;
    }
  }
}
