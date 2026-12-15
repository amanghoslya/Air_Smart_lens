import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:air_smart_lens/core/Data/BodyModel/GenrateLensQrCodeBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/ProfileUpdateBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/StockDecisionBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/catalogBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/sendOtpBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/verifyOtpBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/GenrateLensQrCodeResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/InvoicesFetchedDetailsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/InvoicesFetchedListResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/NotificationAllMarkReadResModel.dart' hide Data;
import 'package:air_smart_lens/core/Data/responseModel/NotificationMarkReadResModel.dart' hide Data;
import 'package:air_smart_lens/core/Data/responseModel/NotificationUnreadCountResModel .dart' hide Data;
import 'package:air_smart_lens/core/Data/responseModel/NotificationsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/OrderCancelledResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/OrderDetailsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/OrderListResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/ProfileUpdateResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/TransactionsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/StockDecisionResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/UploadImageResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/brandsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/getProfileResModel.dart' hide Platform;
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

  Future<OrderListResModel> orderListData() async {
    try {
      final response = await api.orderList();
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

  Future<InvoicesFetchedListResModel> invoiceListData() async {
    try {
      final response = await api.invoiceList();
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

  Future<TransactionsResModel> transactionsData() async {
    try {
      final response = await api.transactionsList();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<NotificationsResModel> notificationsData({
    int pageNo = 1,
    int limit = 20,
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
            rx: rx ??
                (sph != null || cyl != null || axis != null || add != null
                    ? Rx(sph: sph, cyl: cyl, axis: axis, add: add)
                    : null),
            label: label,
          );
      final response = await api.generateLensQrCode(requestBody);
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
