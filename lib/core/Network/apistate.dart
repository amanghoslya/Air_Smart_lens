import 'package:air_smart_lens/core/Data/BodyModel/GenrateLensQrCodeBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/ProfileUpdateBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SearchPowerBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/AddToCartBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/CheckoutBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/WishlistProductBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/StockDecisionBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/catalogBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SubCustomerCreateBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SubCustomerUpdateBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/SubCustomerSaveResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/SubCustomersResModel.dart';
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
import 'package:air_smart_lens/core/Data/responseModel/AddToCartResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/CheckoutResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/WishlistUpdateResModel.dart';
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
import 'package:air_smart_lens/core/Data/responseModel/creditHistoryResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/getProfileResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/mediaResModel.dart';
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

  /// A lens tapped in the parcel product list, with the power saved on Continue (product_id is required).
  @POST("/customer/order/add-to-cart")
  Future<AddToCartResModel> addToCart(@Body() AddToCartBodyModel body);

  /// Places the server's cart (filled by add-to-cart) as one order.
  @POST('/customer/order/checkout')
  Future<CheckoutResModel> checkout(@Body() CheckoutBodyModel body);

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

  /// Saves a lens to Favorites.
  @POST('/customer/wishlist/add')
  Future<WishlistUpdateResModel> addToWishlist(@Body() WishlistProductBodyModel body);

  /// Takes a lens out of Favorites.
  @POST('/customer/wishlist/remove')
  Future<WishlistUpdateResModel> removeFromWishlist(@Body() WishlistProductBodyModel body);

  /// Marketing posters and videos. Leave [type] null for both.
  @GET('/customer/media')
  Future<MediaResModel> getMedia(
    @Query('type') String? type,
    @Query('page') int page,
    @Query('limit') int limit,
  );

  /// The ledger: bills (DEBIT) and payments / released credit (CREDIT). Leave [type] null for both.
  @GET('/customer/credit-history')
  Future<CreditHistoryResModel> getCreditHistory(
    @Query('pageNo') int pageNo,
    @Query('size') int size,
    @Query('type') String? type,
  );

  /// The owner's staff logins.
  @GET('/customer/sub-customers')
  Future<SubCustomersResModel> getSubCustomers();

  /// Adds a staff login (name, phone and the four permissions; no password).
  @POST('/customer/sub-customers')
  Future<SubCustomerSaveResModel> createSubCustomer(@Body() SubCustomerCreateBodyModel body);

  /// Saves a staff login's name, phone, active flag and permissions.
  @PUT('/customer/sub-customers/{id}')
  Future<SubCustomerSaveResModel> updateSubCustomer(
    @Path('id') String id,
    @Body() SubCustomerUpdateBodyModel body,
  );
}
