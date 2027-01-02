// import 'package:air_smart_lens/core/Data/BodyModel/GenrateLensQrCodeBodyModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/QrCodeResModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/ProfileUpdateBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/RxRequestBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/SearchPowerBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/AddToCartBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/RemoveFromCartBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/SaveForLaterBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/CheckoutBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/WishlistProductBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/StockDecisionBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/catalogBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/SubCustomerCreateBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/SubCustomerUpdateBodyModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/SubCustomerSaveResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/SubCustomersResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/GenrateLensQrCodeResModel.dart';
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
// import 'package:air_smart_lens/core/Data/responseModel/TransactionsResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/SearchPowerResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/AddToCartResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/AddToCartListResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/RemoveFromCartResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/SaveForLaterResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/CheckoutOptionsResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/CheckoutResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/WishlistUpdateResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/StockDecisionResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/productDetailsResModel.dart' hide Data;
// import 'package:air_smart_lens/core/Data/responseModel/rangesResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/rangeProductsResModel.dart';
// import 'package:dio/dio.dart';
// import 'package:retrofit/retrofit.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/sendOtpBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/verifyOtpBodyModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/brandsResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/creditHistoryResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/getProfileResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/mediaResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/verifyOtpResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/WishlistFetchedResModel.dart' hide Data;
// import '../Data/responseModel/getSaveletterResModel.dart';
// import '../Data/responseModel/moveToCartResModel.dart';
// import '../Data/BodyModel/smartSearchBodyModel.dart';
// import '../Data/responseModel/deleteSavedResModel.dart';
// import '../Data/responseModel/smartSearchResModel.dart';
// import '../Data/responseModel/priceListResModel.dart';
// import '../Data/responseModel/sendOtpResModel.dart';
// part 'apistate.g.dart';

// @RestApi(baseUrl: 'https://opticale-backend.onrender.com/api/v1')
// abstract class ApiState {
//   factory ApiState(Dio dio, {String baseUrl}) = _ApiState;

//   @POST('/customer/send-login-otp')
//   Future<SendOtpResModel> sendOTP(@Body() SendOtpBodyModel body);

//   @POST('/customer/verify-login-otp')
//   Future<VerifyOtpResModel> verifyOtp(@Body() VerifyOtpBodyModel body);

//   @GET('/customer/profile')
//   Future<GetProfileResModel> getProfile();

//   @GET('/customer/brands')
//   Future<BrandsResModel> getBrands();

//   @POST("/customer/catalog")
//   Future<CatalogResModel> filterCatalog(@Body() CatalogeBodyModel body);

//   @GET("/customer/product/{id}/detail")
//   Future<ProductDetailsResModel> productDetails(@Path("id") String id);

//   @POST("/customer/search/power")
//   Future<SearchPowerResModel> searchPower(@Body() SearchPowerBodyModel body);

//   /// A lens tapped in the parcel product list, with the power saved on Continue (product_id is required).
//   @POST("/customer/order/add-to-cart")
//   Future<AddToCartResModel> addToCart(@Body() AddToCartBodyModel body);

//   /// Fetches the server's cart items (parcel and bulk).
//   @GET('/customer/order/cart')
//   Future<AddToCartListResModel> getCartList(
//     @Query('isUrgent') bool isUrgent,
//     @Query('order_type') String orderType,
//     @Query('filter') String filter,
//     @Query('consolidated') String consolidated,
//   );

//   /// Removes one or more items from the server's cart.
//   @POST('/customer/order/remove-from-cart')
//   Future<RemoveFromCartResModel> removeFromCart(@Body() RemoveFromCartBodyModel body);

//   /// Saves a cart item for later or applies a choice on `/customer/order/cart/{id}/choice`.
//   @POST('/customer/order/cart/{id}/choice')
//   Future<SaveForLaterResModel> saveForLater(
//     @Path('id') String id,
//     @Body() SaveForLaterBodyModel body,
//   );

//   /// Places the server's cart (filled by add-to-cart) as one order.
//   @POST('/customer/order/checkout')
//   Future<CheckoutResModel> checkout(@Body() CheckoutBodyModel body);

//   @GET('/customer/order/checkout-options')
//   Future<CheckoutOptionsResModel> checkoutOptions();

//   @GET('/customer/orders')
//   Future<OrderListResModel> orderList(
//     @Query('page') int page,
//     @Query('limit') int limit,
//     @Query('status') String status,
//   );

//   @GET('/customer/rx-orders')
//   Future<RxOrderResModel> rxOrders();

//   @POST('/customer/rx-requests')
//   Future<RxRequestResModel> createRxRequest(@Body() RxRequestBodyModel body);

//   @GET("/customer/order/{id}")
//   Future<OrderDetailsResModel> orderDetails(@Path("id") String id);

//   @POST("/customer/profile/update")
//   Future<ProfileUpdateResModel> profileUpdate(@Body() ProfileUpdateBodyModel bod);

//   @GET('/customer/ranges')
//   Future<RangesResModel> getRanges(@Query('type') String? type);

//   @GET('/customer/ranges/products')
//   Future<RangeProductsResModel> getRangeProducts(
//     @Query('code') String code,
//     @Query('type') String? type,
//   );

//   @POST("/customer/order/{id}/cancel")
//   Future<OrderCancelledResModel> orderCancelled(
//     @Path("id") String id,
//   );

//   @POST("/customer/order/{id}/stock-decision")
//   Future<StockDecisionResModel> orderStockDecision(
//     @Path("id") String id,
//     @Body() StockDecisionBodyModel body,
//   );

//   @GET('/customer/invoices')
//   Future<InvoicesFetchedListResModel> invoiceList(
//     @Query('page') int page,
//     @Query('limit') int limit, {
//     @Query('status') String status = 'all',
//     @Query('order_type') String orderType = 'all',
//     @Query('from') String from = '',
//     @Query('to') String to = '',
//     @Query('search') String search = '',
//     @Query('sort') String sort = 'newest',
//   });

//   @GET("/customer/invoices/{id}")
//   Future<InvoicesFetchedDetailsResModel> invoiceFetchedDetails(@Path("id") String id);

//   @GET('/customer/transactions')
//   Future<TransactionsResModel> transactionsList(
//     @Query('page') int page,
//     @Query('limit') int limit, {
//     @Query('kind') String kind = 'all',
//     @Query('from') String from = '',
//     @Query('to') String to = '',
//   });

//   @GET('/customer/notifications/list')
//   Future<NotificationsResModel> notificationsList({
//     @Query('pageNo') int pageNo = 1,
//     @Query('limit') int limit = 10,
//   });

//   @GET('/customer/notifications/unread-count')
//   Future<NotificationUnreadCountResModel> notificationUnreadCount();

//   @PATCH('/customer/notifications/read-all')
//   Future<NotificationAllMarkReadResModel> notificationAllMarkRead();

//   @PATCH('/customer/notifications/{id}/read')
//   Future<NotificationMarkReadResModel> notificationMarkRead(@Path('id') String id);

//   @POST('/customer/qr')
//   Future<GenrateLensQrCodeResModel> generateLensQrCode(
//     @Body() GenrateLensQrCodeBodyModel body,
//   );

//   @GET('/customer/qr')
//   Future<QrListResModel> getQrCodes(
//     @Query('pageNo') int pageNo,
//     @Query('limit') int limit,
//   );

//   @GET('/customer/qr/resolve/{qrId}')
//   Future<QrResolveResModel> resolveQrCode(@Path('qrId') String qrId);

//   @DELETE('/customer/qr/{qrId}')
//   Future<QrDeleteResModel> deleteQrCode(@Path('qrId') String qrId);

//   @GET('/customer/wishlist')
//   Future<WishlistFetchedResModel> getWishlist();

//   /// Saves a lens to Favorites.
//   @POST('/customer/wishlist/add')
//   Future<WishlistUpdateResModel> addToWishlist(@Body() WishlistProductBodyModel body);

//   /// Takes a lens out of Favorites.
//   @POST('/customer/wishlist/remove')
//   Future<WishlistUpdateResModel> removeFromWishlist(@Body() WishlistProductBodyModel body);

//   /// Marketing posters and videos. Leave [type] null for both.
//   @GET('/customer/media')
//   Future<MediaResModel> getMedia(
//     @Query('type') String? type,
//     @Query('page') int page,
//     @Query('limit') int limit,
//   );

//   /// The ledger: bills (DEBIT) and payments / released credit (CREDIT). Leave [type] null for both.
//   @GET('/customer/credit-history')
//   Future<CreditHistoryResModel> getCreditHistory(
//     @Query('pageNo') int pageNo,
//     @Query('size') int size,
//     @Query('type') String? type,
//   );

//   /// The owner's staff logins.
//   @GET('/customer/sub-customers')
//   Future<SubCustomersResModel> getSubCustomers();

//   /// Adds a staff login (name, phone and the four permissions; no password).
//   @POST('/customer/sub-customers')
//   Future<SubCustomerSaveResModel> createSubCustomer(@Body() SubCustomerCreateBodyModel body);

//   /// Saves a staff login's name, phone, active flag and permissions.
//   @PUT('/customer/sub-customers/{id}')
//   Future<SubCustomerSaveResModel> updateSubCustomer(
//     @Path('id') String id,
//     @Body() SubCustomerUpdateBodyModel body,
//   );

//   //////////////////////// Code with sajiv ////////////////
//   @GET("/customer/saved")
//   Future<GetSaveLetterResModel> getSaveLetter();

//   @POST("/customer/saved/{savedId}/to-cart")
//   Future<MoveToCartResModel> moveToCart(@Path("savedId") String savedId);

//   @DELETE("/customer/saved/{savedId}")
//   Future<DeleteSavedResModel> deleteSaved(@Path("savedId") String savedId);

//   @POST("/customer/search")
//   Future<SmartSearchResModel> smartSearch(@Body() SmartSearchBodyModel body);

//   @GET("/customer/price-list")
//   Future<PriceListResModel> getPriceList(
//     @Query("brand") String? brand,
//     @Query("lens_type") String? lensType,
//     @Query("search") String? search,
//     @Query("page") int page,
//     @Query("limit") int limit,
//   );
// }

import 'package:air_smart_lens/core/Data/BodyModel/GenrateLensQrCodeBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/QrCodeResModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/ProfileUpdateBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/RxRequestBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SearchPowerBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/AddToCartBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/RemoveFromCartBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/UpdateCartQuantityBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/ApiDataResModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SaveForLaterBodyModel.dart';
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
import 'package:air_smart_lens/core/Data/responseModel/RxOrderResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/RxRequestResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/ProfileUpdateResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/TransactionsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/SearchPowerResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/AddToCartResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/AddToCartListResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/RemoveFromCartResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/SaveForLaterResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/CheckoutOptionsResModel.dart';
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
import '../Data/responseModel/getSaveletterResModel.dart';
import '../Data/responseModel/moveToCartResModel.dart';
import '../Data/BodyModel/smartSearchBodyModel.dart';
import '../Data/responseModel/deleteSavedResModel.dart';
import '../Data/responseModel/smartSearchResModel.dart';
import '../Data/responseModel/priceListResModel.dart';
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

  /// Every power of one lens with its stock.
  @GET("/customer/product/{id}/powers")
  Future<ApiDataResModel> productPowers(@Path("id") String id);

  /// The lab lens (with its price) that covers an RX power, or that it has to go as an RX request.
  @GET("/customer/rx/find")
  Future<ApiDataResModel> findRxLens(
    @Query("sph") double sph,
    @Query("cyl") double cyl,
    @Query("axis") int axis,
    @Query("add") String add,
  );

  /// Changes the quantity of a power that is already in the cart.
  @POST("/customer/order/update-cart-quantity")
  Future<ApiDataResModel> updateCartQuantity(@Body() UpdateCartQuantityBodyModel body);

  @POST("/customer/search/power")
  Future<SearchPowerResModel> searchPower(@Body() SearchPowerBodyModel body);

  /// A lens tapped in the parcel product list, with the power saved on Continue (product_id is required).
  @POST("/customer/order/add-to-cart")
  Future<AddToCartResModel> addToCart(@Body() AddToCartBodyModel body);

  /// Fetches the server's cart items (parcel and bulk).
  @GET('/customer/order/cart')
  Future<AddToCartListResModel> getCartList(
    @Query('isUrgent') bool isUrgent,
    @Query('order_type') String orderType,
    @Query('filter') String filter,
    @Query('consolidated') String consolidated,
  );

  /// Removes one or more items from the server's cart.
  @POST('/customer/order/remove-from-cart')
  Future<RemoveFromCartResModel> removeFromCart(@Body() RemoveFromCartBodyModel body);

  /// Saves a cart item for later or applies a choice on `/customer/order/cart/{id}/choice`.
  @POST('/customer/order/cart/{id}/choice')
  Future<SaveForLaterResModel> saveForLater(
    @Path('id') String id,
    @Body() SaveForLaterBodyModel body,
  );

  /// Places the server's cart (filled by add-to-cart) as one order.
  @POST('/customer/order/checkout')
  Future<CheckoutResModel> checkout(@Body() CheckoutBodyModel body);

  @GET('/customer/order/checkout-options')
  Future<CheckoutOptionsResModel> checkoutOptions();

  @GET('/customer/orders')
  Future<OrderListResModel> orderList(
    @Query('page') int page,
    @Query('limit') int limit,
    @Query('status') String status,
  );

  @GET('/customer/rx-orders')
  Future<RxOrderResModel> rxOrders();

  @POST('/customer/rx-requests')
  Future<RxRequestResModel> createRxRequest(@Body() RxRequestBodyModel body);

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

  /// Lowers quantities of an order or removes lines (quantity 0). Body: {items: [...]}.
  @POST("/customer/order/{id}/change")
  Future<ApiDataResModel> changeOrder(@Path("id") String id, @Body() Map<String, dynamic> body);

  @POST("/customer/order/{id}/cancel")
  Future<OrderCancelledResModel> orderCancelled(
    @Path("id") String id,
  );

  @POST("/customer/order/{id}/stock-decision")
  Future<StockDecisionResModel> orderStockDecision(
    @Path("id") String id,
    @Body() StockDecisionBodyModel body,
  );

  @GET('/customer/invoices')
  Future<InvoicesFetchedListResModel> invoiceList(
    @Query('page') int page,
    @Query('limit') int limit, {
    @Query('status') String status = 'all',
    @Query('order_type') String orderType = 'all',
    @Query('from') String from = '',
    @Query('to') String to = '',
    @Query('search') String search = '',
    @Query('sort') String sort = 'newest',
  });

  @GET("/customer/invoices/{id}")
  Future<InvoicesFetchedDetailsResModel> invoiceFetchedDetails(@Path("id") String id);

  @GET('/customer/transactions')
  Future<TransactionsResModel> transactionsList(
    @Query('page') int page,
    @Query('limit') int limit, {
    @Query('kind') String kind = 'all',
    @Query('from') String from = '',
    @Query('to') String to = '',
  });

  @GET('/customer/notifications/list')
  Future<NotificationsResModel> notificationsList({
    @Query('pageNo') int pageNo = 1,
    @Query('limit') int limit = 10,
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

  @GET('/customer/qr')
  Future<QrListResModel> getQrCodes(
    @Query('pageNo') int pageNo,
    @Query('limit') int limit,
  );

  @GET('/customer/qr/resolve/{qrId}')
  Future<QrResolveResModel> resolveQrCode(@Path('qrId') String qrId);

  @DELETE('/customer/qr/{qrId}')
  Future<QrDeleteResModel> deleteQrCode(@Path('qrId') String qrId);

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

  //////////////////////// Code with sajiv ////////////////
  @GET("/customer/saved")
  Future<GetSaveLetterResModel> getSaveLetter();

  @POST("/customer/saved/{savedId}/to-cart")
  Future<MoveToCartResModel> moveToCart(@Path("savedId") String savedId);

  @DELETE("/customer/saved/{savedId}")
  Future<DeleteSavedResModel> deleteSaved(@Path("savedId") String savedId);

  @POST("/customer/search")
  Future<SmartSearchResModel> smartSearch(@Body() SmartSearchBodyModel body);

  @GET("/customer/price-list")
  Future<PriceListResModel> getPriceList(
    @Query("brand") String? brand,
    @Query("lens_type") String? lensType,
    @Query("search") String? search,
    @Query("page") int page,
    @Query("limit") int limit,
  );
}
