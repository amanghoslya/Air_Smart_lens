import 'package:air_smart_lens/core/Data/BodyModel/GenrateLensQrCodeBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/ProfileUpdateBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SearchPowerBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/StockDecisionBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/catalogBodyModel.dart';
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
import 'package:air_smart_lens/core/Data/responseModel/SearchPowerResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/StockDecisionResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/productDetailsResModel.dart' hide Data;
import 'package:air_smart_lens/core/Data/responseModel/rangesResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/rangeProductsResModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:air_smart_lens/core/Data/BodyModel/sendOtpBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/verifyOtpBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/brandsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/getProfileResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/verifyOtpResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/WishlistFetchedResModel.dart' hide Data;

import '../Data/responseModel/sendOtpResModel.dart';

part 'apistate.g.dart';

@RestApi(baseUrl: 'https://opticale-backend.onrender.com/api/v1')
abstract class ApiState {
  factory ApiState(Dio dio, {String baseUrl}) = _ApiState;

  @POST('/customer/send-login-otp')
  Future<SendOtpResModel> sendOTP(@Body() SendOtpBodyModel body);

  @POST('/customer/verify-login-otp')
  Future<VerifyOtpResModel> verifyOtp(@Body() VerifyOtpBodyModel body);

  @GET('/customer/profile')
  Future<GetProfileResModel> getProfile();

  @GET('/customer/brands')
  Future<BrandsResModel> getBrands();

  @POST("/customer/catalog")
  Future<CatalogResModel> filterCatalog(@Body() CatalogeBodyModel body);

  @GET("/customer/product/{id}/detail")
  Future<ProductDetailsResModel> productDetails(@Path("id") String id);

  @POST("/customer/search/power")
  Future<SearchPowerResModel> searchPower(@Body() SearchPowerBodyModel body);

  @GET("/customer/orders?page=1&limit=20&status=ALL")
  Future<OrderListResModel> orderList();

  @GET("/customer/order/{id}")
  Future<OrderDetailsResModel> orderDetails(@Path("id") String id);

  @POST("/customer/profile/update")
  Future<ProfileUpdateResModel> profileUpdate(@Body() ProfileUpdateBodyModel bod);

  @GET('/customer/ranges')
  Future<RangesResModel> getRanges(@Query('type') String? type);

  @GET('/customer/ranges/products')
  Future<RangeProductsResModel> getRangeProducts(
    @Query('code') String code,
    @Query('type') String? type,
  );

  @POST("/customer/order/{id}/cancel")
  Future<OrderCancelledResModel> orderCancelled(
    @Path("id") String id,
  );

  @POST("/customer/order/{id}/stock-decision")
  Future<StockDecisionResModel> orderStockDecision(
    @Path("id") String id,
    @Body() StockDecisionBodyModel body,
  );

  @GET("/customer/invoices?page=1&limit=20&status=all&order_type=all&from=&to=&search=&sort=newest")
  Future<InvoicesFetchedListResModel> invoiceList();

  @GET("/customer/invoices/{id}")
  Future<InvoicesFetchedDetailsResModel> invoiceFetchedDetails(@Path("id") String id);

  @GET("/customer/transactions?page=1&limit=20&kind=all&from=&to=")
  Future<TransactionsResModel> transactionsList();

  @GET('/customer/notifications/list')
  Future<NotificationsResModel> notificationsList({
    @Query('pageNo') int pageNo = 1,
    @Query('limit') int limit = 20,
  });

  @GET('/customer/notifications/unread-count')
  Future<NotificationUnreadCountResModel> notificationUnreadCount();

  @PATCH('/customer/notifications/read-all')
  Future<NotificationAllMarkReadResModel> notificationAllMarkRead();

  @PATCH('/customer/notifications/{id}/read')
  Future<NotificationMarkReadResModel> notificationMarkRead(@Path('id') String id);

  @POST('/customer/qr')
  Future<GenrateLensQrCodeResModel> generateLensQrCode(
    @Body() GenrateLensQrCodeBodyModel body,
  );

  @GET('/customer/wishlist')
  Future<WishlistFetchedResModel> getWishlist();
}
