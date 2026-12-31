// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../Screens/Home_Screen/Provider/OrderDetailsProvider.dart';
// import '../../core/Data/responseModel/OrderDetailsResModel.dart' as detail_model;
// import '../../core/Data/responseModel/OrderListResModel.dart' hide Data;
// import '../../core/format.dart';
// import '../../state/app_state.dart';
// import '../theme.dart';

// class OrderDetailViewScreen extends ConsumerWidget {
//   final ListElement? order;
//   final String? orderId;
//   final String mockId;
//   final String mockDate;
//   final String mockStatus;
//   final String mockStatusKind;
//   final String mockText;
//   final String? mockCourier;
//   final AppState s;

//   const OrderDetailViewScreen({
//     super.key,
//     this.order,
//     this.orderId,
//     required this.mockId,
//     required this.mockDate,
//     required this.mockStatus,
//     required this.mockStatusKind,
//     required this.mockText,
//     this.mockCourier,
//     required this.s,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final c = context.c;
//     final isDark = c.dark;

//     // Theme color palette: adjusts to light & dark theme
//     final bgColor = isDark ? const Color(0xFF0D0F14) : c.paper;
//     final cardBg = isDark ? const Color(0xFF161922) : c.card;
//     final cardBorder = isDark ? const Color(0xFF222734) : c.line;
//     final textPrimary = isDark ? Colors.white : c.ink;
//     final textSecondary = isDark ? const Color(0xFF9CA3AF) : c.ink2;
//     final textMuted = isDark ? const Color(0xFF64748B) : c.mute;
//     final chipBg = isDark ? const Color(0xFF222734) : c.sunk;
//     final chipBorder = isDark ? const Color(0xFF2C3242) : c.line;
//     final chipText = isDark ? const Color(0xFFE2E8F0) : c.ink;
//     final dividerColor = isDark ? const Color(0xFF222734) : c.line;

//     // Determine target order ID to hit the Order Details API
//     final targetId =
//         (orderId != null && orderId!.isNotEmpty && !orderId!.startsWith('#')) ? orderId! : (order?.id?.isNotEmpty == true ? order!.id! : (orderId ?? ''));

//     // Hit the order details API using orderDetailsProvider
//     final detailsAsync = targetId.isNotEmpty ? ref.watch(orderDetailsProvider(targetId)) : null;
//     final apiDetail = detailsAsync?.valueOrNull?.data;

//     // If order was not passed and API is still loading, show loading spinner
//     if (order == null && detailsAsync?.isLoading == true) {
//       return Scaffold(
//         backgroundColor: bgColor,
//         body: Center(
//           child: CircularProgressIndicator(
//             color: isDark ? const Color(0xFFE5A93C) : c.navy,
//           ),
//         ),
//       );
//     }

//     // Dynamic order ID
//     final rawId = apiDetail?.orderNumber?.isNotEmpty == true
//         ? apiDetail!.orderNumber!
//         : (order?.orderNumber?.isNotEmpty == true
//             ? order!.orderNumber!
//             : (apiDetail?.id?.isNotEmpty == true ? apiDetail!.id! : (order?.id?.isNotEmpty == true ? order!.id! : mockId)));
//     final displayOrderId = rawId.startsWith('#') ? rawId : '#$rawId';

//     // Dynamic status
//     final status = apiDetail?.status?.isNotEmpty == true
//         ? _formatStatus(apiDetail!.status!)
//         : (order?.status?.isNotEmpty == true ? _formatStatus(order!.status!) : (mockStatus.isNotEmpty ? mockStatus : 'Pending'));

//     // Dynamic courier & tracking
//     final courierName = apiDetail?.deliveryPartner?.trim().isNotEmpty == true
//         ? apiDetail!.deliveryPartner!.trim()
//         : (order?.deliveryPartner?.trim().isNotEmpty == true
//             ? order!.deliveryPartner!.trim()
//             : (mockCourier?.trim().isNotEmpty == true ? mockCourier!.trim() : ''));
//     final trackingNo = apiDetail?.trackingNumber?.trim().isNotEmpty == true
//         ? apiDetail!.trackingNumber!.trim()
//         : (order?.trackingNumber?.trim().isNotEmpty == true ? order!.trackingNumber!.trim() : null);

//     // Dynamic placed date
//     final placedDateStr = _formatFullDateTime(
//       apiDetail?.createdAt ?? order?.createdAt,
//       apiDetail?.date ?? order?.date,
//       apiDetail?.month ?? order?.month,
//       apiDetail?.year ?? order?.year,
//       mockDate,
//     );

//     final isCancelled = status.toLowerCase().contains('cancel');

//     // Dynamic updated date (for cancellation / status updates)
//     final updatedDateStr = _formatFullDateTime(
//       apiDetail?.updatedAt ?? order?.updatedAt,
//       null,
//       null,
//       null,
//       placedDateStr,
//     );

//     // Dynamic order type
//     final orderType = apiDetail?.orderType?.isNotEmpty == true
//         ? _titleCase(apiDetail!.orderType!)
//         : (order?.orderType?.isNotEmpty == true ? _titleCase(order!.orderType!) : 'Parcel');

//     // Stock wait check
//     final isStockWait = !isCancelled && (apiDetail?.isStockWait == true || order?.isStockWait == true || status.toLowerCase().contains('awaiting'));

//     // Dynamic receipt image URL
//     final receiptUrl = apiDetail?.receiptImageUrl?.trim().isNotEmpty == true
//         ? apiDetail!.receiptImageUrl!.trim()
//         : (order?.receiptImageUrl?.trim().isNotEmpty == true ? order!.receiptImageUrl!.trim() : null);

//     // Dynamic items & quantities (using apiDetail.items if available, fallback to order.items)
//     final List<dynamic> items = (apiDetail?.items != null && apiDetail!.items!.isNotEmpty) ? apiDetail.items! : (order?.items ?? []);

//     final totalPcs = items.fold<int>(
//       0,
//       (sum, it) => sum + ((it.requestedQuantity ?? it.allocatedQuantity ?? it.unitQuantity ?? 1) as int),
//     );
//     final totalPairs = (totalPcs / 2);

//     // Dynamic pricing calculation
//     final double calculatedItemsSubtotal = items.fold<double>(
//       0.0,
//       (sum, it) {
//         final p = (it.unitPrice ?? it.unitRate ?? 0).toDouble();
//         final q = (it.requestedQuantity ?? it.allocatedQuantity ?? it.unitQuantity ?? 1).toDouble();
//         return sum + (p * q);
//       },
//     );

//     final double subtotal = apiDetail?.subtotal != null
//         ? apiDetail!.subtotal!.toDouble()
//         : (order?.subtotal != null
//             ? order!.subtotal!.toDouble()
//             : (calculatedItemsSubtotal > 0
//                 ? calculatedItemsSubtotal
//                 : (apiDetail?.totalAmount != null
//                     ? (apiDetail!.totalAmount! - (apiDetail.gstAmount ?? 0.0)).clamp(0.0, double.infinity).toDouble()
//                     : (order?.totalAmount != null ? (order!.totalAmount! - (order?.gstAmount ?? 0.0)).clamp(0.0, double.infinity).toDouble() : 0.0))));

//     final int gstRate = (apiDetail?.gstRate != null) ? apiDetail!.gstRate!.toInt() : ((order?.gstRate != null) ? order!.gstRate!.toInt() : 5);

//     final double gstAmount = apiDetail?.gstAmount != null
//         ? apiDetail!.gstAmount!.toDouble()
//         : (order?.gstAmount != null ? order!.gstAmount!.toDouble() : (subtotal > 0 ? (subtotal * (gstRate / 100)) : 0.0));

//     final urgentSurcharge = apiDetail?.urgentSurcharge ?? order?.urgentSurcharge ?? 0;
//     final cartageCharge = apiDetail?.cartageCharge ?? order?.cartageCharge ?? 0;

//     final double totalAmount = apiDetail?.totalAmount != null
//         ? apiDetail!.totalAmount!.toDouble()
//         : (order?.totalAmount != null ? order!.totalAmount!.toDouble() : (subtotal + gstAmount + urgentSurcharge + cartageCharge));

//     final paymentMode = apiDetail?.paymentMode?.isNotEmpty == true
//         ? _titleCase(apiDetail!.paymentMode!)
//         : (order?.paymentMode?.isNotEmpty == true ? _titleCase(order!.paymentMode!) : 'Credit');

//     return Scaffold(
//       backgroundColor: bgColor,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//           child: LayoutBuilder(
//             builder: (context, constraints) {
//               final isWide = constraints.maxWidth > 750;

//               final topHeader = _buildTopHeader(
//                 context: context,
//                 orderId: displayOrderId,
//                 status: status,
//                 placedDateStr: placedDateStr,
//                 courierName: courierName,
//                 receiptUrl: receiptUrl,
//                 isDark: isDark,
//                 textPrimary: textPrimary,
//                 textSecondary: textSecondary,
//                 cardBorder: cardBorder,
//                 c: c,
//               );

//               final alertBanner = isStockWait
//                   ? _buildAlertBanner(
//                       'Awaiting Stock: Some lenses are currently awaiting stock and will be allocated as soon as available.',
//                       isDark: isDark,
//                     )
//                   : const SizedBox.shrink();

//               final orderedItemsCard = _buildOrderedItemsCard(
//                 order: order,
//                 cartonsCount: apiDetail?.cartonsCount ?? order?.cartonsCount,
//                 items: items,
//                 totalPairs: totalPairs,
//                 totalPcs: totalPcs,
//                 orderType: orderType,
//                 isDark: isDark,
//                 cardBg: cardBg,
//                 cardBorder: cardBorder,
//                 textPrimary: textPrimary,
//                 textSecondary: textSecondary,
//                 chipBg: chipBg,
//                 chipBorder: chipBorder,
//                 chipText: chipText,
//                 dividerColor: dividerColor,
//               );

//               final paymentSummaryCard = _buildPaymentSummaryCard(
//                 urgentSurcharge: urgentSurcharge,
//                 cartageCharge: cartageCharge,
//                 subtotal: subtotal,
//                 totalPairs: totalPairs,
//                 gstRate: gstRate,
//                 gstAmount: gstAmount,
//                 totalAmount: totalAmount,
//                 paymentMode: paymentMode,
//                 cardBg: cardBg,
//                 cardBorder: cardBorder,
//                 textPrimary: textPrimary,
//                 textSecondary: textSecondary,
//                 dividerColor: dividerColor,
//               );

//               final orderStatusCard = _buildOrderStatusCard(
//                 status: status,
//                 isStockWait: isStockWait,
//                 placedDateStr: placedDateStr,
//                 updatedDateStr: updatedDateStr,
//                 courierName: courierName,
//                 trackingNo: trackingNo,
//                 cardBg: cardBg,
//                 cardBorder: cardBorder,
//                 textPrimary: textPrimary,
//                 textSecondary: textSecondary,
//                 textMuted: textMuted,
//                 isDark: isDark,
//               );

//               final dispatchCard = _buildDispatchCard(
//                 courierName: courierName,
//                 trackingNo: trackingNo,
//                 orderType: orderType,
//                 detailCustomer: apiDetail?.customerId,
//                 placedBy: order?.placedBy,
//                 cardBg: cardBg,
//                 cardBorder: cardBorder,
//                 textPrimary: textPrimary,
//                 textSecondary: textSecondary,
//                 isDark: isDark,
//               );

//               if (isWide) {
//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     topHeader,
//                     if (isStockWait) const SizedBox(height: 12),
//                     alertBanner,
//                     const SizedBox(height: 16),
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Expanded(
//                           flex: 5,
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.stretch,
//                             children: [
//                               orderedItemsCard,
//                               const SizedBox(height: 16),
//                               paymentSummaryCard,
//                             ],
//                           ),
//                         ),
//                         const SizedBox(width: 16),
//                         Expanded(
//                           flex: 4,
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.stretch,
//                             children: [
//                               orderStatusCard,
//                               const SizedBox(height: 16),
//                               dispatchCard,
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 );
//               }

//               return Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   topHeader,
//                   if (isStockWait) const SizedBox(height: 12),
//                   alertBanner,
//                   const SizedBox(height: 16),
//                   orderedItemsCard,
//                   const SizedBox(height: 16),
//                   paymentSummaryCard,
//                   const SizedBox(height: 16),
//                   orderStatusCard,
//                   const SizedBox(height: 16),
//                   dispatchCard,
//                 ],
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTopHeader({
//     required BuildContext context,
//     required String orderId,
//     required String status,
//     required String placedDateStr,
//     required String courierName,
//     String? receiptUrl,
//     required bool isDark,
//     required Color textPrimary,
//     required Color textSecondary,
//     required Color cardBorder,
//     required AppColors c,
//   }) {
//     final subParts = <String>[];
//     if (placedDateStr.isNotEmpty) subParts.add('Placed on $placedDateStr');
//     if (courierName.isNotEmpty) subParts.add(courierName);
//     final subtitleText = subParts.join(' · ');

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Expanded(
//               child: Wrap(
//                 crossAxisAlignment: WrapCrossAlignment.center,
//                 spacing: 10,
//                 runSpacing: 6,
//                 children: [
//                   Text(
//                     orderId,
//                     style: TextStyle(
//                       fontSize: 22,
//                       fontWeight: FontWeight.bold,
//                       color: textPrimary,
//                       letterSpacing: -0.5,
//                     ),
//                   ),
//                   _buildStatusPill(status, isDark: isDark),
//                 ],
//               ),
//             ),
//             Wrap(
//               spacing: 8,
//               runSpacing: 6,
//               children: [
//                 InkWell(
//                   onTap: () {
//                     if (receiptUrl != null && receiptUrl.isNotEmpty) {
//                       _showReceiptDialog(context, receiptUrl);
//                     } else {
//                       s.info('Courier receipt is not available yet');
//                     }
//                   },
//                   borderRadius: BorderRadius.circular(99),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
//                     decoration: BoxDecoration(
//                       color: isDark ? Colors.white : c.navy,
//                       borderRadius: BorderRadius.circular(99),
//                     ),
//                     child: Text(
//                       'Courier receipt',
//                       style: TextStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                         color: isDark ? Colors.black : c.onNavy,
//                       ),
//                     ),
//                   ),
//                 ),
//                 InkWell(
//                   onTap: () => Navigator.of(context).pop(),
//                   borderRadius: BorderRadius.circular(99),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
//                     decoration: BoxDecoration(
//                       color: Colors.transparent,
//                       borderRadius: BorderRadius.circular(99),
//                       border: Border.all(color: isDark ? const Color(0xFF383E4E) : c.line),
//                     ),
//                     child: Text(
//                       '← All orders',
//                       style: TextStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                         color: textPrimary,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//         if (subtitleText.isNotEmpty) ...[
//           const SizedBox(height: 6),
//           Text(
//             subtitleText,
//             style: TextStyle(
//               fontSize: 13,
//               color: textSecondary,
//             ),
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _buildAlertBanner(String message, {required bool isDark}) {
//     final bannerBg = isDark ? const Color(0xFF291F0F) : const Color(0xFFFEF3C7);
//     final bannerBorder = isDark ? const Color(0xFF4C3A19) : const Color(0xFFFDE68A);
//     final bannerText = isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309);

//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//       decoration: BoxDecoration(
//         color: bannerBg,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: bannerBorder),
//       ),
//       child: Text(
//         message,
//         style: TextStyle(
//           color: bannerText,
//           fontSize: 12.5,
//           fontWeight: FontWeight.w500,
//           height: 1.35,
//         ),
//       ),
//     );
//   }

//   Widget _buildOrderedItemsCard({
//     required ListElement? order,
//     int? cartonsCount,
//     required List<dynamic> items,
//     required double totalPairs,
//     required int totalPcs,
//     required String orderType,
//     required bool isDark,
//     required Color cardBg,
//     required Color cardBorder,
//     required Color textPrimary,
//     required Color textSecondary,
//     required Color chipBg,
//     required Color chipBorder,
//     required Color chipText,
//     required Color dividerColor,
//   }) {
//     final countLabel = items.isNotEmpty ? ' (${items.length})' : '';
//     final pairsLabel = totalPairs > 0 ? '$totalPairs pairs' : '';
//     final pcsLabel = totalPcs > 0 ? '$totalPcs pc${totalPcs == 1 ? '' : 's'}' : '';
//     final countSummary = pairsLabel.isNotEmpty && pcsLabel.isNotEmpty
//         ? '$pairsLabel ($pcsLabel)'
//         : (pairsLabel.isNotEmpty ? pairsLabel : (pcsLabel.isNotEmpty ? pcsLabel : '$orderType Order'));

//     return Container(
//       decoration: BoxDecoration(
//         color: cardBg,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: cardBorder),
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Ordered items$countLabel',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: textPrimary,
//                     ),
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     countSummary,
//                     style: TextStyle(fontSize: 12.5, color: textSecondary),
//                   ),
//                 ],
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: isDark ? const Color(0xFF242A36) : const Color(0xFFE2E8F0),
//                   borderRadius: BorderRadius.circular(99),
//                 ),
//                 child: Text(
//                   orderType,
//                   style: TextStyle(
//                     fontSize: 11,
//                     fontWeight: FontWeight.w600,
//                     color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Divider(color: dividerColor, height: 1),
//           const SizedBox(height: 16),
//           if (items.isNotEmpty)
//             for (var i = 0; i < items.length; i++) ...[
//               if (i > 0) ...[
//                 const SizedBox(height: 16),
//                 Divider(color: dividerColor, height: 1),
//                 const SizedBox(height: 16),
//               ],
//               _buildSingleItemRow(
//                 item: items[i],
//                 isDark: isDark,
//                 textPrimary: textPrimary,
//                 textSecondary: textSecondary,
//                 chipBg: chipBg,
//                 chipBorder: chipBorder,
//                 chipText: chipText,
//               ),
//             ]
//           else
//             _buildEmptyItemsPlaceholder(
//               cartons: cartonsCount,
//               type: orderType,
//               textSecondary: textSecondary,
//               textPrimary: textPrimary,
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSingleItemRow({
//     required dynamic item,
//     required bool isDark,
//     required Color textPrimary,
//     required Color textSecondary,
//     required Color chipBg,
//     required Color chipBorder,
//     required Color chipText,
//   }) {
//     final p = item.productId;
//     final brand = p?.brand?.toString().trim() ?? '';
//     final index = p?.index != null ? '${p.index}' : '';
//     final lensType = p?.lensType?.toString().trim() ?? '';
//     final coating = p?.coating?.toString().trim() ?? '';
//     final base = p?.base?.toString().trim() ?? '';
//     final dia = p?.diameter != null ? '${p.diameter}mm' : '';

//     final nameParts = [
//       if (brand.isNotEmpty) brand,
//       if (index.isNotEmpty) index,
//       if (lensType.isNotEmpty) lensType,
//       if (coating.isNotEmpty) coating,
//       if (base.isNotEmpty) base,
//       if (dia.isNotEmpty) '($dia)',
//     ];
//     final title = nameParts.isNotEmpty ? nameParts.join(' ') : 'Optical Lens';

//     final isBackorder = item.isBackorder == true;
//     final price = item.unitPrice ?? item.unitRate;
//     final qty = item.requestedQuantity ?? item.allocatedQuantity ?? item.unitQuantity ?? 1;

//     final tags = [
//       if (brand.isNotEmpty) brand,
//       if (index.isNotEmpty) 'Index $index',
//       if (base.isNotEmpty) base,
//       if (coating.isNotEmpty) coating,
//       if (dia.isNotEmpty) 'Dia $dia',
//     ];

//     final sku = p?.productCode?.toString().trim();

//     final powers = <String>[];
//     if (item.sph != null) powers.add('SPH ${fmt(item.sph)}');
//     if (item.cyl != null && item.cyl != 0) powers.add('CYL ${fmt(item.cyl)}');
//     if (item.axis != null && item.axis != 0) powers.add('AXIS ${item.axis}°');
//     if (item.add != null && item.add != 0) powers.add('ADD +${item.add}');

//     final imgUrl = item.brandImage?.toString().trim().isNotEmpty == true
//         ? item.brandImage!.toString().trim()
//         : (p?.brandImage?.toString().trim().isNotEmpty == true ? p!.brandImage!.toString().trim() : null);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: Container(
//                 width: 48,
//                 height: 48,
//                 color: isDark ? const Color(0xFF232834) : const Color(0xFFE2E8F0),
//                 child: imgUrl != null
//                     ? Image.network(
//                         imgUrl,
//                         fit: BoxFit.cover,
//                         errorBuilder: (_, __, ___) => Center(
//                           child: Icon(Icons.remove_red_eye_outlined, color: textSecondary, size: 24),
//                         ),
//                       )
//                     : Center(
//                         child: Icon(Icons.remove_red_eye_outlined, color: textSecondary, size: 24),
//                       ),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         child: Wrap(
//                           crossAxisAlignment: WrapCrossAlignment.center,
//                           spacing: 8,
//                           runSpacing: 4,
//                           children: [
//                             Text(
//                               title,
//                               style: TextStyle(
//                                 fontSize: 13.5,
//                                 fontWeight: FontWeight.bold,
//                                 color: textPrimary,
//                               ),
//                             ),
//                             if (isBackorder)
//                               Container(
//                                 padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
//                                 decoration: BoxDecoration(
//                                   color: isDark ? const Color(0xFF382A14) : const Color(0xFFFEF3C7),
//                                   borderRadius: BorderRadius.circular(6),
//                                 ),
//                                 child: Text(
//                                   'Backorder',
//                                   style: TextStyle(
//                                     fontSize: 10,
//                                     fontWeight: FontWeight.w600,
//                                     color: isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309),
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                       ),
//                       if (price != null)
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.end,
//                           children: [
//                             Text(
//                               '₹$price',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                                 color: textPrimary,
//                               ),
//                             ),
//                             const SizedBox(height: 2),
//                             Text(
//                               '$qty pc${qty == 1 ? '' : 's'} × ₹$price/pc',
//                               style: TextStyle(fontSize: 11, color: textSecondary),
//                             ),
//                           ],
//                         )
//                       else
//                         Text(
//                           '$qty pc${qty == 1 ? '' : 's'}',
//                           style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary),
//                         ),
//                     ],
//                   ),
//                   if (tags.isNotEmpty) ...[
//                     const SizedBox(height: 10),
//                     Wrap(
//                       spacing: 6,
//                       runSpacing: 6,
//                       children: [
//                         for (final tag in tags)
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                             decoration: BoxDecoration(
//                               color: chipBg,
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                             child: Text(
//                               tag,
//                               style: TextStyle(
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.w500,
//                                 color: chipText,
//                               ),
//                             ),
//                           ),
//                       ],
//                     ),
//                   ],
//                   if (sku != null && sku.isNotEmpty) ...[
//                     const SizedBox(height: 8),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                       decoration: BoxDecoration(
//                         color: isDark ? const Color(0xFF1E222D) : const Color(0xFFF1F5F9),
//                         borderRadius: BorderRadius.circular(6),
//                         border: Border.all(color: chipBorder),
//                       ),
//                       child: Text(
//                         'SKU: $sku',
//                         style: TextStyle(
//                           fontSize: 10.5,
//                           fontWeight: FontWeight.w500,
//                           color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
//                         ),
//                       ),
//                     ),
//                   ],
//                   if (powers.isNotEmpty) ...[
//                     const SizedBox(height: 8),
//                     Wrap(
//                       spacing: 6,
//                       runSpacing: 6,
//                       children: [
//                         for (final pwr in powers)
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                             decoration: BoxDecoration(
//                               color: chipBg,
//                               borderRadius: BorderRadius.circular(6),
//                               border: Border.all(color: chipBorder),
//                             ),
//                             child: Text(
//                               pwr,
//                               style: TextStyle(
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.bold,
//                                 color: textPrimary,
//                               ),
//                             ),
//                           ),
//                       ],
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildEmptyItemsPlaceholder({
//     int? cartons,
//     required String type,
//     required Color textSecondary,
//     required Color textPrimary,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         children: [
//           Icon(Icons.inventory_2_outlined, color: textSecondary, size: 28),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   cartons != null && cartons > 0 ? '$cartons Cartons · $type' : type,
//                   style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   'Order items processed per manifest',
//                   style: TextStyle(fontSize: 12, color: textSecondary),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPaymentSummaryCard({
//     int urgentSurcharge = 0,
//     int cartageCharge = 0,
//     required double subtotal,
//     required double totalPairs,
//     required int gstRate,
//     required double gstAmount,
//     required double totalAmount,
//     required String paymentMode,
//     required Color cardBg,
//     required Color cardBorder,
//     required Color textPrimary,
//     required Color textSecondary,
//     required Color dividerColor,
//   }) {
//     final subtotalLabel = totalPairs > 0 ? 'Subtotal ($totalPairs pairs)' : 'Subtotal';

//     return Container(
//       decoration: BoxDecoration(
//         color: cardBg,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: cardBorder),
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           Text(
//             'Payment & billing summary',
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: textPrimary,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(subtotalLabel, style: TextStyle(fontSize: 13, color: textSecondary)),
//               Text(
//                 '₹${_formatNum(subtotal)}',
//                 style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
//               ),
//             ],
//           ),
//           if (gstAmount > 0) ...[
//             const SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('GST ($gstRate%)', style: TextStyle(fontSize: 13, color: textSecondary)),
//                 Text(
//                   '₹${_formatNum(gstAmount)}',
//                   style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
//                 ),
//               ],
//             ),
//           ],
//           if (cartageCharge > 0) ...[
//             const SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Cartage charge', style: TextStyle(fontSize: 13, color: textSecondary)),
//                 Text(
//                   '₹${_formatNum(cartageCharge.toDouble())}',
//                   style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
//                 ),
//               ],
//             ),
//           ],
//           if (urgentSurcharge > 0) ...[
//             const SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Urgent surcharge', style: TextStyle(fontSize: 13, color: textSecondary)),
//                 Text(
//                   '₹${_formatNum(urgentSurcharge.toDouble())}',
//                   style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
//                 ),
//               ],
//             ),
//           ],
//           const SizedBox(height: 14),
//           Divider(color: dividerColor, height: 1),
//           const SizedBox(height: 14),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Total amount',
//                 style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
//               ),
//               Text(
//                 '₹${_formatNum(totalAmount)}',
//                 style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: textPrimary),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Payment mode', style: TextStyle(fontSize: 13, color: textSecondary)),
//               Text(
//                 paymentMode,
//                 style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildOrderStatusCard({
//     required String status,
//     required bool isStockWait,
//     required String placedDateStr,
//     String? updatedDateStr,
//     required String courierName,
//     String? trackingNo,
//     required Color cardBg,
//     required Color cardBorder,
//     required Color textPrimary,
//     required Color textSecondary,
//     required Color textMuted,
//     required bool isDark,
//   }) {
//     final lower = status.toLowerCase();
//     final isCancelled = lower.contains('cancel');

//     if (isCancelled) {
//       final cancelledTime = (updatedDateStr != null && updatedDateStr.isNotEmpty) ? updatedDateStr : placedDateStr;
//       return Container(
//         decoration: BoxDecoration(
//           color: cardBg,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: cardBorder),
//         ),
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Order status',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: textPrimary,
//                   ),
//                 ),
//                 _buildStatusPill(status, isDark: isDark),
//               ],
//             ),
//             const SizedBox(height: 20),

//             // Step 1: Order Placed
//             IntrinsicHeight(
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Column(
//                     children: [
//                       Container(
//                         width: 32,
//                         height: 32,
//                         decoration: BoxDecoration(
//                           color: isDark ? const Color(0xFF132F20) : const Color(0xFFE2EFE5),
//                           shape: BoxShape.circle,
//                         ),
//                         child: Center(
//                           child: Container(
//                             width: 22,
//                             height: 22,
//                             decoration: const BoxDecoration(
//                               color: Color(0xFF2E6930),
//                               shape: BoxShape.circle,
//                             ),
//                             child: const Icon(Icons.check, color: Colors.white, size: 14),
//                           ),
//                         ),
//                       ),
//                       Expanded(
//                         child: Container(
//                           width: 2.5,
//                           color: const Color(0xFF2E6930),
//                           margin: const EdgeInsets.symmetric(vertical: 2),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(width: 14),
//                   Expanded(
//                     child: Padding(
//                       padding: const EdgeInsets.only(bottom: 24, top: 4),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Order Placed',
//                             style: TextStyle(
//                               fontSize: 14.5,
//                               fontWeight: FontWeight.bold,
//                               color: textPrimary,
//                             ),
//                           ),
//                           const SizedBox(height: 3),
//                           Text(
//                             placedDateStr.isNotEmpty ? placedDateStr : 'Order received',
//                             style: TextStyle(
//                               fontSize: 12.5,
//                               color: textSecondary,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             // Step 2: Order Cancelled
//             IntrinsicHeight(
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Column(
//                     children: [
//                       Container(
//                         width: 32,
//                         height: 32,
//                         decoration: BoxDecoration(
//                           color: isDark ? const Color(0xFF381E1E) : const Color(0xFFFDE8E8),
//                           shape: BoxShape.circle,
//                         ),
//                         child: Center(
//                           child: Container(
//                             width: 22,
//                             height: 22,
//                             decoration: const BoxDecoration(
//                               color: Color(0xFFA33A34),
//                               shape: BoxShape.circle,
//                             ),
//                             child: const Icon(Icons.close, color: Colors.white, size: 14),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(width: 14),
//                   Expanded(
//                     child: Padding(
//                       padding: const EdgeInsets.only(top: 4),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               Text(
//                                 'Order Cancelled',
//                                 style: TextStyle(
//                                   fontSize: 14.5,
//                                   fontWeight: FontWeight.bold,
//                                   color: isDark ? const Color(0xFFF87171) : const Color(0xFFA33A34),
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               Container(
//                                 padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
//                                 decoration: BoxDecoration(
//                                   color: isDark ? const Color(0xFF331414) : const Color(0xFFFDE8E8),
//                                   borderRadius: BorderRadius.circular(6),
//                                 ),
//                                 child: Text(
//                                   'Cancelled',
//                                   style: TextStyle(
//                                     fontSize: 11,
//                                     fontWeight: FontWeight.w600,
//                                     color: isDark ? const Color(0xFFF87171) : const Color(0xFFA33A34),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 4),
//                           Text(
//                             'This order has been cancelled. Any blocked credit is auto-refunded in your ledger.',
//                             style: TextStyle(
//                               fontSize: 13,
//                               color: textSecondary,
//                               height: 1.35,
//                             ),
//                           ),
//                           if (cancelledTime.isNotEmpty) ...[
//                             const SizedBox(height: 6),
//                             Text(
//                               'Updated: $cancelledTime',
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: textMuted,
//                               ),
//                             ),
//                           ],
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//     final isPlaced = true;
//     final isAwaiting = isStockWait || lower.contains('awaiting');
//     final isProcessing = lower.contains('processing') || lower.contains('pack');
//     final isDispatched = lower.contains('dispatch') || lower.contains('handed') || lower.contains('transit');
//     final isDelivered = lower.contains('deliver');

//     final courierSub = courierName.isNotEmpty
//         ? 'Assigned to $courierName${trackingNo != null ? ' · $trackingNo' : ''}'
//         : (trackingNo != null ? 'Tracking: $trackingNo' : 'Awaiting dispatch assignment');

//     return Container(
//       decoration: BoxDecoration(
//         color: cardBg,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: cardBorder),
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Order status',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: textPrimary,
//                 ),
//               ),
//               _buildStatusPill(status, isDark: isDark),
//             ],
//           ),
//           const SizedBox(height: 20),
//           _buildTimelineItem(
//             isDone: isPlaced,
//             isCurrent: !isAwaiting && !isProcessing && !isDispatched && !isDelivered,
//             iconType: 1, // check
//             title: 'Order Placed',
//             subtitle: placedDateStr.isNotEmpty ? placedDateStr : 'Order received',
//             isLast: false,
//             isDark: isDark,
//             textPrimary: textPrimary,
//             textSecondary: textSecondary,
//             textMuted: textMuted,
//           ),
//           _buildTimelineItem(
//             isDone: isProcessing || isDispatched || isDelivered,
//             isCurrent: isAwaiting,
//             iconType: 2, // warning exclamation
//             title: 'Awaiting Stock',
//             hasCurrentBadge: isAwaiting,
//             subtitle: 'Some lenses are currently awaiting stock and will be allocated as soon as available.',
//             updatedTime: placedDateStr.isNotEmpty ? 'Updated: $placedDateStr' : null,
//             isLast: false,
//             isDark: isDark,
//             textPrimary: textPrimary,
//             textSecondary: textSecondary,
//             textMuted: textMuted,
//           ),
//           _buildTimelineItem(
//             isDone: isDispatched || isDelivered,
//             isCurrent: isProcessing,
//             stepNumber: 3,
//             title: 'Processing & Packing',
//             subtitle: isAwaiting ? 'Will begin as soon as stock is allocated' : 'Order is being packed and prepared',
//             isLast: false,
//             isDark: isDark,
//             textPrimary: textPrimary,
//             textSecondary: textSecondary,
//             textMuted: textMuted,
//           ),
//           _buildTimelineItem(
//             isDone: isDelivered,
//             isCurrent: isDispatched,
//             stepNumber: 4,
//             title: 'Dispatched',
//             subtitle: courierSub,
//             isLast: true,
//             isDark: isDark,
//             textPrimary: textPrimary,
//             textSecondary: textSecondary,
//             textMuted: textMuted,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTimelineItem({
//     required bool isDone,
//     required bool isCurrent,
//     int? iconType, // 1: check, 2: exclamation
//     int? stepNumber,
//     required String title,
//     bool hasCurrentBadge = false,
//     required String subtitle,
//     String? updatedTime,
//     required bool isLast,
//     required bool isDark,
//     required Color textPrimary,
//     required Color textSecondary,
//     required Color textMuted,
//   }) {
//     Widget circleWidget;
//     Color lineColor;

//     if (isDone && !isCurrent) {
//       circleWidget = Container(
//         width: 24,
//         height: 24,
//         decoration: const BoxDecoration(
//           color: Color(0xFF22C55E),
//           shape: BoxShape.circle,
//         ),
//         child: const Icon(Icons.check, color: Colors.white, size: 15),
//       );
//       lineColor = const Color(0xFF22C55E);
//     } else if (isCurrent) {
//       if (iconType == 2) {
//         circleWidget = Container(
//           width: 24,
//           height: 24,
//           decoration: const BoxDecoration(
//             color: Color(0xFFE5A93C),
//             shape: BoxShape.circle,
//           ),
//           child: const Center(
//             child: Text(
//               '!',
//               style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold),
//             ),
//           ),
//         );
//         lineColor = isDark ? const Color(0xFF384054) : const Color(0xFFCBD5E1);
//       } else {
//         circleWidget = Container(
//           width: 24,
//           height: 24,
//           decoration: BoxDecoration(
//             color: const Color(0xFF22C55E),
//             shape: BoxShape.circle,
//             border: Border.all(color: Colors.white, width: 2),
//           ),
//           child: const Icon(Icons.check, color: Colors.white, size: 14),
//         );
//         lineColor = isDark ? const Color(0xFF384054) : const Color(0xFFCBD5E1);
//       }
//     } else {
//       circleWidget = Container(
//         width: 24,
//         height: 24,
//         decoration: BoxDecoration(
//           color: isDark ? const Color(0xFF1E222D) : const Color(0xFFF1F5F9),
//           shape: BoxShape.circle,
//           border: Border.all(color: isDark ? const Color(0xFF384054) : const Color(0xFFCBD5E1)),
//         ),
//         child: Center(
//           child: Text(
//             stepNumber != null ? '$stepNumber' : '',
//             style: TextStyle(
//               color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
//               fontSize: 11,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       );
//       lineColor = isDark ? const Color(0xFF2A3142) : const Color(0xFFE2E8F0);
//     }

//     return IntrinsicHeight(
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Column(
//             children: [
//               circleWidget,
//               if (!isLast)
//                 Expanded(
//                   child: Container(
//                     width: 2,
//                     color: lineColor,
//                     margin: const EdgeInsets.symmetric(vertical: 4),
//                   ),
//                 ),
//             ],
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Padding(
//               padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Text(
//                         title,
//                         style: TextStyle(
//                           fontSize: 13.5,
//                           fontWeight: FontWeight.bold,
//                           color: isCurrent && iconType == 2
//                               ? (isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309))
//                               : (isDone || isCurrent ? textPrimary : textSecondary),
//                         ),
//                       ),
//                       if (hasCurrentBadge) ...[
//                         const SizedBox(width: 8),
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
//                           decoration: BoxDecoration(
//                             color: isDark ? const Color(0xFF382A14) : const Color(0xFFFEF3C7),
//                             borderRadius: BorderRadius.circular(4),
//                           ),
//                           child: Text(
//                             'Current',
//                             style: TextStyle(
//                               fontSize: 10,
//                               fontWeight: FontWeight.w600,
//                               color: isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                   const SizedBox(height: 3),
//                   Text(
//                     subtitle,
//                     style: TextStyle(
//                       fontSize: 11.5,
//                       color: textSecondary,
//                       height: 1.35,
//                     ),
//                   ),
//                   if (updatedTime != null) ...[
//                     const SizedBox(height: 3),
//                     Text(
//                       updatedTime,
//                       style: TextStyle(
//                         fontSize: 10.5,
//                         color: textMuted,
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDispatchCard({
//     required String courierName,
//     String? trackingNo,
//     required String orderType,
//     detail_model.CustomerId? detailCustomer,
//     PlacedBy? placedBy,
//     required Color cardBg,
//     required Color cardBorder,
//     required Color textPrimary,
//     required Color textSecondary,
//     required bool isDark,
//   }) {
//     // Dynamic customer info (uses order detail customer if available, fallback to s.cust)
//     final companyName = detailCustomer?.name?.trim().isNotEmpty == true
//         ? detailCustomer!.name!.trim()
//         : (placedBy?.name?.trim().isNotEmpty == true ? placedBy!.name!.trim() : s.cust.name);

//     final contactPerson = placedBy?.name?.trim().isNotEmpty == true
//         ? placedBy!.name!.trim()
//         : (detailCustomer?.name?.trim().isNotEmpty == true ? detailCustomer!.name!.trim() : '');

//     final addressParts = [
//       if (detailCustomer?.address?.trim().isNotEmpty == true) detailCustomer!.address!.trim(),
//       if (detailCustomer?.city?.trim().isNotEmpty == true) detailCustomer!.city!.trim(),
//       if (detailCustomer?.state?.trim().isNotEmpty == true) detailCustomer!.state!.trim(),
//       if (detailCustomer?.pincode?.trim().isNotEmpty == true) 'PIN - ${detailCustomer!.pincode!.trim()}',
//     ];
//     final addressStr = addressParts.join(', ');

//     final phone = detailCustomer?.phone?.trim().isNotEmpty == true
//         ? detailCustomer!.phone!.trim()
//         : (placedBy?.phone?.trim().isNotEmpty == true ? placedBy!.phone!.trim() : '');

//     final email = detailCustomer?.email?.trim().isNotEmpty == true ? detailCustomer!.email!.trim() : '';

//     return Container(
//       decoration: BoxDecoration(
//         color: cardBg,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: cardBorder),
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           Text(
//             'Dispatch & delivery',
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: textPrimary,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Courier / Transport', style: TextStyle(fontSize: 13, color: textSecondary)),
//               Text(
//                 courierName.isNotEmpty ? courierName : (trackingNo != null ? 'Tracking: $trackingNo' : 'Not assigned yet'),
//                 style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Order type', style: TextStyle(fontSize: 13, color: textSecondary)),
//               Text(
//                 orderType,
//                 style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
//               ),
//             ],
//           ),
//           const SizedBox(height: 18),
//           Text(
//             'CUSTOMER & DELIVERY ADDRESS',
//             style: TextStyle(
//               fontSize: 11,
//               fontWeight: FontWeight.bold,
//               color: textSecondary,
//               letterSpacing: 0.5,
//             ),
//           ),
//           const SizedBox(height: 10),
//           if (companyName.isNotEmpty)
//             Text(
//               companyName,
//               style: TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//                 color: textPrimary,
//               ),
//             ),
//           if (contactPerson.isNotEmpty && contactPerson != companyName) ...[
//             const SizedBox(height: 3),
//             Text(
//               contactPerson,
//               style: TextStyle(fontSize: 12.5, color: textSecondary),
//             ),
//           ],
//           if (addressStr.isNotEmpty) ...[
//             const SizedBox(height: 3),
//             Text(
//               addressStr,
//               style: TextStyle(fontSize: 12.5, color: textSecondary, height: 1.3),
//             ),
//           ],
//           if (phone.isNotEmpty) ...[
//             const SizedBox(height: 3),
//             Text(
//               phone,
//               style: TextStyle(fontSize: 12.5, color: textSecondary),
//             ),
//           ],
//           if (email.isNotEmpty) ...[
//             const SizedBox(height: 3),
//             Text(
//               email,
//               style: TextStyle(fontSize: 12.5, color: textSecondary),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _buildStatusPill(String status, {required bool isDark}) {
//     Color bg = isDark ? const Color(0xFF382A14) : const Color(0xFFFEF3C7);
//     Color fg = isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309);
//     Color border = isDark ? const Color(0xFF57411C) : const Color(0xFFFDE68A);

//     final lower = status.toLowerCase();
//     if (lower.contains('delivered') || lower.contains('complete')) {
//       bg = isDark ? const Color(0xFF132F20) : const Color(0xFFDCFCE7);
//       fg = isDark ? const Color(0xFF22C55E) : const Color(0xFF15803D);
//       border = isDark ? const Color(0xFF1E5235) : const Color(0xFFBBF7D0);
//     } else if (lower.contains('cancel') || lower.contains('reject')) {
//       bg = isDark ? const Color(0xFF331414) : const Color(0xFFFDE8E8);
//       fg = isDark ? const Color(0xFFF87171) : const Color(0xFFA33A34);
//       border = isDark ? const Color(0xFF5A2020) : const Color(0xFFFBD5D5);
//     }

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.circular(99),
//         border: Border.all(color: border),
//       ),
//       child: Text(
//         status,
//         style: TextStyle(
//           color: fg,
//           fontSize: 11,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }

//   void _showReceiptDialog(BuildContext context, String url) {
//     final c = context.c;
//     final isDark = c.dark;
//     showDialog(
//       context: context,
//       builder: (ctx) => Dialog(
//         backgroundColor: Colors.transparent,
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(16),
//           child: Container(
//             color: isDark ? const Color(0xFF161922) : Colors.white,
//             padding: const EdgeInsets.all(12),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text('Courier Receipt', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
//                     IconButton(
//                       icon: Icon(Icons.close, size: 20, color: isDark ? Colors.white70 : Colors.black87),
//                       onPressed: () => Navigator.of(ctx).pop(),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 InteractiveViewer(
//                   child: Image.network(
//                     url,
//                     fit: BoxFit.contain,
//                     errorBuilder: (_, __, ___) => const Padding(
//                       padding: EdgeInsets.all(24),
//                       child: Text('Unable to load receipt image'),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   String _formatStatus(String s) {
//     return _titleCase(s.replaceAll('_', ' '));
//   }

//   String _titleCase(String s) {
//     return s.toLowerCase().replaceAllMapped(RegExp(r'\b\w'), (m) => m.group(0)!.toUpperCase());
//   }

//   String _formatNum(double n) {
//     return n.toStringAsFixed(n.truncateToDouble() == n ? 0 : 2);
//   }

//   String _formatFullDateTime(dynamic createdAt, int? date, int? month, int? year, String fallback) {
//     const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
//     DateTime? dt;
//     if (createdAt != null) {
//       if (createdAt is int) {
//         final ms = createdAt > 1000000000000 ? createdAt : createdAt * 1000;
//         dt = DateTime.fromMillisecondsSinceEpoch(ms);
//       } else {
//         dt = DateTime.tryParse(createdAt.toString());
//       }
//     }
//     if (dt != null) {
//       final hour = dt.hour;
//       final amPm = hour >= 12 ? 'pm' : 'am';
//       final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
//       final min = dt.minute.toString().padLeft(2, '0');
//       return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour12:$min $amPm';
//     }
//     if (date != null && month != null && month >= 1 && month <= 12) {
//       final y = year != null ? ' $year' : '';
//       return '$date ${months[month - 1]}$y';
//     }
//     return fallback;
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Screens/Home_Screen/Provider/OrderDetailsProvider.dart';
import '../../core/Data/responseModel/OrderDetailsResModel.dart' as detail_model;
import '../../core/Data/responseModel/OrderListResModel.dart' hide Data;
import '../../core/format.dart';
import '../../state/app_state.dart';
import '../theme.dart';

class OrderDetailViewScreen extends ConsumerWidget {
  final ListElement? order;
  final String? orderId;
  final String mockId;
  final String mockDate;
  final String mockStatus;
  final String mockStatusKind;
  final String mockText;
  final String? mockCourier;
  final AppState s;

  const OrderDetailViewScreen({
    super.key,
    this.order,
    this.orderId,
    required this.mockId,
    required this.mockDate,
    required this.mockStatus,
    required this.mockStatusKind,
    required this.mockText,
    this.mockCourier,
    required this.s,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final isDark = c.dark;

    // Theme color palette: adjusts to light & dark theme
    final bgColor = isDark ? const Color(0xFF0D0F14) : c.paper;
    final cardBg = isDark ? const Color(0xFF161922) : c.card;
    final cardBorder = isDark ? const Color(0xFF222734) : c.line;
    final textPrimary = isDark ? Colors.white : c.ink;
    final textSecondary = isDark ? const Color(0xFF9CA3AF) : c.ink2;
    final textMuted = isDark ? const Color(0xFF64748B) : c.mute;
    final chipBg = isDark ? const Color(0xFF222734) : c.sunk;
    final chipBorder = isDark ? const Color(0xFF2C3242) : c.line;
    final chipText = isDark ? const Color(0xFFE2E8F0) : c.ink;
    final dividerColor = isDark ? const Color(0xFF222734) : c.line;

    // Determine target order ID to hit the Order Details API
    final targetId =
        (orderId != null && orderId!.isNotEmpty && !orderId!.startsWith('#')) ? orderId! : (order?.id?.isNotEmpty == true ? order!.id! : (orderId ?? ''));

    // Hit the order details API using orderDetailsProvider
    final detailsAsync = targetId.isNotEmpty ? ref.watch(orderDetailsProvider(targetId)) : null;
    final apiDetail = detailsAsync?.valueOrNull?.data;

    // If order was not passed and API is still loading, show loading spinner
    if (order == null && detailsAsync?.isLoading == true) {
      return Scaffold(
        backgroundColor: bgColor,
        body: Center(
          child: CircularProgressIndicator(
            color: isDark ? const Color(0xFFE5A93C) : c.navy,
          ),
        ),
      );
    }

    // Dynamic order ID
    final rawId = apiDetail?.orderNumber?.isNotEmpty == true
        ? apiDetail!.orderNumber!
        : (order?.orderNumber?.isNotEmpty == true
            ? order!.orderNumber!
            : (apiDetail?.id?.isNotEmpty == true ? apiDetail!.id! : (order?.id?.isNotEmpty == true ? order!.id! : mockId)));
    final displayOrderId = rawId.startsWith('#') ? rawId : '#$rawId';

    // Dynamic status
    final status = apiDetail?.status?.isNotEmpty == true
        ? _formatStatus(apiDetail!.status!)
        : (order?.status?.isNotEmpty == true ? _formatStatus(order!.status!) : (mockStatus.isNotEmpty ? mockStatus : 'Pending'));

    // Dynamic courier & tracking
    final courierName = apiDetail?.deliveryPartner?.trim().isNotEmpty == true
        ? apiDetail!.deliveryPartner!.trim()
        : (order?.deliveryPartner?.trim().isNotEmpty == true
            ? order!.deliveryPartner!.trim()
            : (mockCourier?.trim().isNotEmpty == true ? mockCourier!.trim() : ''));
    final trackingNo = apiDetail?.trackingNumber?.trim().isNotEmpty == true
        ? apiDetail!.trackingNumber!.trim()
        : (order?.trackingNumber?.trim().isNotEmpty == true ? order!.trackingNumber!.trim() : null);

    // Dynamic placed date
    final placedDateStr = _formatFullDateTime(
      apiDetail?.createdAt ?? order?.createdAt,
      apiDetail?.date ?? order?.date,
      apiDetail?.month ?? order?.month,
      apiDetail?.year ?? order?.year,
      mockDate,
    );

    final isCancelled = status.toLowerCase().contains('cancel');

    // Dynamic updated date (for cancellation / status updates)
    final updatedDateStr = _formatFullDateTime(
      apiDetail?.updatedAt ?? order?.updatedAt,
      null,
      null,
      null,
      placedDateStr,
    );

    // Dynamic order type
    final orderType = apiDetail?.orderType?.isNotEmpty == true
        ? _titleCase(apiDetail!.orderType!)
        : (order?.orderType?.isNotEmpty == true ? _titleCase(order!.orderType!) : 'Parcel');

    // Stock wait check
    final isStockWait = !isCancelled && (apiDetail?.isStockWait == true || order?.isStockWait == true || status.toLowerCase().contains('awaiting'));

    // Dynamic receipt image URL
    final receiptUrl = apiDetail?.receiptImageUrl?.trim().isNotEmpty == true
        ? apiDetail!.receiptImageUrl!.trim()
        : (order?.receiptImageUrl?.trim().isNotEmpty == true ? order!.receiptImageUrl!.trim() : null);

    // Dynamic items & quantities (using apiDetail.items if available, fallback to order.items)
    final List<dynamic> items = (apiDetail?.items != null && apiDetail!.items!.isNotEmpty) ? apiDetail.items! : (order?.items ?? []);

    final totalPcs = items.fold<int>(
      0,
      (sum, it) => sum + ((it.requestedQuantity ?? it.allocatedQuantity ?? it.unitQuantity ?? 1) as int),
    );
    final totalPairs = (totalPcs / 2);

    // Dynamic pricing calculation
    final double calculatedItemsSubtotal = items.fold<double>(
      0.0,
      (sum, it) {
        final p = (it.unitPrice ?? it.unitRate ?? 0).toDouble();
        final q = (it.requestedQuantity ?? it.allocatedQuantity ?? it.unitQuantity ?? 1).toDouble();
        return sum + (p * q);
      },
    );

    final double subtotal = apiDetail?.subtotal != null
        ? apiDetail!.subtotal!.toDouble()
        : (order?.subtotal != null
            ? order!.subtotal!.toDouble()
            : (calculatedItemsSubtotal > 0
                ? calculatedItemsSubtotal
                : (apiDetail?.totalAmount != null
                    ? (apiDetail!.totalAmount! - (apiDetail.gstAmount ?? 0.0)).clamp(0.0, double.infinity).toDouble()
                    : (order?.totalAmount != null ? (order!.totalAmount! - (order?.gstAmount ?? 0.0)).clamp(0.0, double.infinity).toDouble() : 0.0))));

    final int gstRate = (apiDetail?.gstRate != null) ? apiDetail!.gstRate!.toInt() : ((order?.gstRate != null) ? order!.gstRate!.toInt() : 5);

    final double gstAmount = apiDetail?.gstAmount != null
        ? apiDetail!.gstAmount!.toDouble()
        : (order?.gstAmount != null ? order!.gstAmount!.toDouble() : (subtotal > 0 ? (subtotal * (gstRate / 100)) : 0.0));

    final urgentSurcharge = apiDetail?.urgentSurcharge ?? order?.urgentSurcharge ?? 0;
    final cartageCharge = apiDetail?.cartageCharge ?? order?.cartageCharge ?? 0;

    final double totalAmount = apiDetail?.totalAmount != null
        ? apiDetail!.totalAmount!.toDouble()
        : (order?.totalAmount != null ? order!.totalAmount!.toDouble() : (subtotal + gstAmount + urgentSurcharge + cartageCharge));

    final paymentMode = apiDetail?.paymentMode?.isNotEmpty == true
        ? _titleCase(apiDetail!.paymentMode!)
        : (order?.paymentMode?.isNotEmpty == true ? _titleCase(order!.paymentMode!) : 'Credit');

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 750;

              final topHeader = _buildTopHeader(
                context: context,
                orderId: displayOrderId,
                status: status,
                placedDateStr: placedDateStr,
                courierName: courierName,
                receiptUrl: receiptUrl,
                isDark: isDark,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                cardBorder: cardBorder,
                c: c,
              );

              final alertBanner = isStockWait
                  ? _buildAlertBanner(
                      'Awaiting Stock: Some lenses are currently awaiting stock and will be allocated as soon as available.',
                      isDark: isDark,
                    )
                  : const SizedBox.shrink();

              final orderedItemsCard = _buildOrderedItemsCard(
                order: order,
                cartonsCount: apiDetail?.cartonsCount ?? order?.cartonsCount,
                items: items,
                totalPairs: totalPairs,
                totalPcs: totalPcs,
                orderType: orderType,
                isDark: isDark,
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                chipBg: chipBg,
                chipBorder: chipBorder,
                chipText: chipText,
                dividerColor: dividerColor,
              );

              final paymentSummaryCard = _buildPaymentSummaryCard(
                urgentSurcharge: urgentSurcharge,
                cartageCharge: cartageCharge,
                subtotal: subtotal,
                totalPairs: totalPairs,
                gstRate: gstRate,
                gstAmount: gstAmount,
                totalAmount: totalAmount,
                paymentMode: paymentMode,
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                dividerColor: dividerColor,
              );

              final orderStatusCard = _buildOrderStatusCard(
                status: status,
                isStockWait: isStockWait,
                placedDateStr: placedDateStr,
                updatedDateStr: updatedDateStr,
                courierName: courierName,
                trackingNo: trackingNo,
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                textMuted: textMuted,
                isDark: isDark,
              );

              final dispatchCard = _buildDispatchCard(
                courierName: courierName,
                trackingNo: trackingNo,
                orderType: orderType,
                detailCustomer: apiDetail?.customerId,
                placedBy: order?.placedBy,
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                isDark: isDark,
              );

              if (isWide) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    topHeader,
                    if (isStockWait) const SizedBox(height: 12),
                    alertBanner,
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              orderedItemsCard,
                              if (s.showPrice) ...[const SizedBox(height: 16), paymentSummaryCard],
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              orderStatusCard,
                              const SizedBox(height: 16),
                              dispatchCard,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  topHeader,
                  if (isStockWait) const SizedBox(height: 12),
                  alertBanner,
                  const SizedBox(height: 16),
                  orderedItemsCard,
                  if (s.showPrice) ...[const SizedBox(height: 16), paymentSummaryCard],
                  const SizedBox(height: 16),
                  orderStatusCard,
                  const SizedBox(height: 16),
                  dispatchCard,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader({
    required BuildContext context,
    required String orderId,
    required String status,
    required String placedDateStr,
    required String courierName,
    String? receiptUrl,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color cardBorder,
    required AppColors c,
  }) {
    final subParts = <String>[];
    if (placedDateStr.isNotEmpty) subParts.add('Placed on $placedDateStr');
    if (courierName.isNotEmpty) subParts.add(courierName);
    final subtitleText = subParts.join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 6,
                children: [
                  Text(
                    orderId,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  _buildStatusPill(status, isDark: isDark),
                ],
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                InkWell(
                  onTap: () {
                    if (receiptUrl != null && receiptUrl.isNotEmpty) {
                      _showReceiptDialog(context, receiptUrl);
                    } else {
                      s.info('Courier receipt is not available yet');
                    }
                  },
                  borderRadius: BorderRadius.circular(99),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white : c.navy,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'Courier receipt',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.black : c.onNavy,
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(99),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: isDark ? const Color(0xFF383E4E) : c.line),
                    ),
                    child: Text(
                      '← All orders',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        if (subtitleText.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            subtitleText,
            style: TextStyle(
              fontSize: 13,
              color: textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAlertBanner(String message, {required bool isDark}) {
    final bannerBg = isDark ? const Color(0xFF291F0F) : const Color(0xFFFEF3C7);
    final bannerBorder = isDark ? const Color(0xFF4C3A19) : const Color(0xFFFDE68A);
    final bannerText = isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bannerBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: bannerBorder),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: bannerText,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.35,
        ),
      ),
    );
  }

  Widget _buildOrderedItemsCard({
    required ListElement? order,
    int? cartonsCount,
    required List<dynamic> items,
    required double totalPairs,
    required int totalPcs,
    required String orderType,
    required bool isDark,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
    required Color chipBg,
    required Color chipBorder,
    required Color chipText,
    required Color dividerColor,
  }) {
    final countLabel = items.isNotEmpty ? ' (${items.length})' : '';
    final pairsLabel = totalPairs > 0 ? '$totalPairs pairs' : '';
    final pcsLabel = totalPcs > 0 ? '$totalPcs pc${totalPcs == 1 ? '' : 's'}' : '';
    final countSummary = pairsLabel.isNotEmpty && pcsLabel.isNotEmpty
        ? '$pairsLabel ($pcsLabel)'
        : (pairsLabel.isNotEmpty ? pairsLabel : (pcsLabel.isNotEmpty ? pcsLabel : '$orderType Order'));

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ordered items$countLabel',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    countSummary,
                    style: TextStyle(fontSize: 12.5, color: textSecondary),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF242A36) : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  orderType,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: dividerColor, height: 1),
          const SizedBox(height: 16),
          if (items.isNotEmpty)
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(height: 16),
                Divider(color: dividerColor, height: 1),
                const SizedBox(height: 16),
              ],
              _buildSingleItemRow(
                item: items[i],
                isDark: isDark,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                chipBg: chipBg,
                chipBorder: chipBorder,
                chipText: chipText,
              ),
            ]
          else
            _buildEmptyItemsPlaceholder(
              cartons: cartonsCount,
              type: orderType,
              textSecondary: textSecondary,
              textPrimary: textPrimary,
            ),
        ],
      ),
    );
  }

  Widget _buildSingleItemRow({
    required dynamic item,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color chipBg,
    required Color chipBorder,
    required Color chipText,
  }) {
    final p = item.productId;
    final brand = p?.brand?.toString().trim() ?? '';
    final index = p?.index != null ? '${p.index}' : '';
    final lensType = p?.lensType?.toString().trim() ?? '';
    final coating = p?.coating?.toString().trim() ?? '';
    final base = p?.base?.toString().trim() ?? '';
    final dia = p?.diameter != null ? '${p.diameter}mm' : '';

    final nameParts = [
      if (brand.isNotEmpty) brand,
      if (index.isNotEmpty) index,
      if (lensType.isNotEmpty) lensType,
      if (coating.isNotEmpty) coating,
      if (base.isNotEmpty) base,
      if (dia.isNotEmpty) '($dia)',
    ];
    final title = nameParts.isNotEmpty ? nameParts.join(' ') : 'Optical Lens';

    final isBackorder = item.isBackorder == true;
    final price = s.showPrice ? (item.unitPrice ?? item.unitRate) : null; // Show prices is off for this login
    final qty = item.requestedQuantity ?? item.allocatedQuantity ?? item.unitQuantity ?? 1;

    final tags = [
      if (brand.isNotEmpty) brand,
      if (index.isNotEmpty) 'Index $index',
      if (base.isNotEmpty) base,
      if (coating.isNotEmpty) coating,
      if (dia.isNotEmpty) 'Dia $dia',
    ];

    final sku = p?.productCode?.toString().trim();

    final powers = <String>[];
    if (item.sph != null) powers.add('SPH ${fmt(item.sph)}');
    if (item.cyl != null && item.cyl != 0) powers.add('CYL ${fmt(item.cyl)}');
    if (item.axis != null && item.axis != 0) powers.add('AXIS ${item.axis}°');
    if (item.add != null && item.add != 0) powers.add('ADD +${item.add}');

    final imgUrl = item.brandImage?.toString().trim().isNotEmpty == true
        ? item.brandImage!.toString().trim()
        : (p?.brandImage?.toString().trim().isNotEmpty == true ? p!.brandImage!.toString().trim() : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 48,
                height: 48,
                color: isDark ? const Color(0xFF232834) : const Color(0xFFE2E8F0),
                child: imgUrl != null
                    ? Image.network(
                        imgUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(
                          child: Icon(Icons.remove_red_eye_outlined, color: textSecondary, size: 24),
                        ),
                      )
                    : Center(
                        child: Icon(Icons.remove_red_eye_outlined, color: textSecondary, size: 24),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                            if (isBackorder)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF382A14) : const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Backorder',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (price != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹$price',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$qty pc${qty == 1 ? '' : 's'} × ₹$price/pc',
                              style: TextStyle(fontSize: 11, color: textSecondary),
                            ),
                          ],
                        )
                      else
                        Text(
                          '$qty pc${qty == 1 ? '' : 's'}',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary),
                        ),
                    ],
                  ),
                  if (tags.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in tags)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: chipBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: chipText,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (sku != null && sku.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E222D) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: chipBorder),
                      ),
                      child: Text(
                        'SKU: $sku',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                  if (powers.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final pwr in powers)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: chipBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: chipBorder),
                            ),
                            child: Text(
                              pwr,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyItemsPlaceholder({
    int? cartons,
    required String type,
    required Color textSecondary,
    required Color textPrimary,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(Icons.inventory_2_outlined, color: textSecondary, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cartons != null && cartons > 0 ? '$cartons Cartons · $type' : type,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  'Order items processed per manifest',
                  style: TextStyle(fontSize: 12, color: textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummaryCard({
    int urgentSurcharge = 0,
    int cartageCharge = 0,
    required double subtotal,
    required double totalPairs,
    required int gstRate,
    required double gstAmount,
    required double totalAmount,
    required String paymentMode,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
    required Color dividerColor,
  }) {
    final subtotalLabel = totalPairs > 0 ? 'Subtotal ($totalPairs pairs)' : 'Subtotal';

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Payment & billing summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(subtotalLabel, style: TextStyle(fontSize: 13, color: textSecondary)),
              Text(
                '₹${_formatNum(subtotal)}',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
              ),
            ],
          ),
          if (gstAmount > 0) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('GST ($gstRate%)', style: TextStyle(fontSize: 13, color: textSecondary)),
                Text(
                  '₹${_formatNum(gstAmount)}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
                ),
              ],
            ),
          ],
          if (cartageCharge > 0) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Cartage charge', style: TextStyle(fontSize: 13, color: textSecondary)),
                Text(
                  '₹${_formatNum(cartageCharge.toDouble())}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
                ),
              ],
            ),
          ],
          if (urgentSurcharge > 0) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Urgent surcharge', style: TextStyle(fontSize: 13, color: textSecondary)),
                Text(
                  '₹${_formatNum(urgentSurcharge.toDouble())}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Divider(color: dividerColor, height: 1),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total amount',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
              ),
              Text(
                '₹${_formatNum(totalAmount)}',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Payment mode', style: TextStyle(fontSize: 13, color: textSecondary)),
              Text(
                paymentMode,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderStatusCard({
    required String status,
    required bool isStockWait,
    required String placedDateStr,
    String? updatedDateStr,
    required String courierName,
    String? trackingNo,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
    required Color textMuted,
    required bool isDark,
  }) {
    final lower = status.toLowerCase();
    final isCancelled = lower.contains('cancel');

    if (isCancelled) {
      final cancelledTime = (updatedDateStr != null && updatedDateStr.isNotEmpty) ? updatedDateStr : placedDateStr;
      return Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorder),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order status',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                _buildStatusPill(status, isDark: isDark),
              ],
            ),
            const SizedBox(height: 20),

            // Step 1: Order Placed
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF132F20) : const Color(0xFFE2EFE5),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2E6930),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check, color: Colors.white, size: 14),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 2.5,
                          color: const Color(0xFF2E6930),
                          margin: const EdgeInsets.symmetric(vertical: 2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24, top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order Placed',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            placedDateStr.isNotEmpty ? placedDateStr : 'Order received',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Step 2: Order Cancelled
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF381E1E) : const Color(0xFFFDE8E8),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Color(0xFFA33A34),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, color: Colors.white, size: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Order Cancelled',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? const Color(0xFFF87171) : const Color(0xFFA33A34),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF331414) : const Color(0xFFFDE8E8),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Cancelled',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? const Color(0xFFF87171) : const Color(0xFFA33A34),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'This order has been cancelled. Any blocked credit is auto-refunded in your ledger.',
                            style: TextStyle(
                              fontSize: 13,
                              color: textSecondary,
                              height: 1.35,
                            ),
                          ),
                          if (cancelledTime.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Updated: $cancelledTime',
                              style: TextStyle(
                                fontSize: 12,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final isPlaced = true;
    final isAwaiting = isStockWait || lower.contains('awaiting');
    final isProcessing = lower.contains('processing') || lower.contains('pack');
    final isDispatched = lower.contains('dispatch') || lower.contains('handed') || lower.contains('transit');
    final isDelivered = lower.contains('deliver');

    final courierSub = courierName.isNotEmpty
        ? 'Assigned to $courierName${trackingNo != null ? ' · $trackingNo' : ''}'
        : (trackingNo != null ? 'Tracking: $trackingNo' : 'Awaiting dispatch assignment');

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order status',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              _buildStatusPill(status, isDark: isDark),
            ],
          ),
          const SizedBox(height: 20),
          _buildTimelineItem(
            isDone: isPlaced,
            isCurrent: !isAwaiting && !isProcessing && !isDispatched && !isDelivered,
            iconType: 1, // check
            title: 'Order Placed',
            subtitle: placedDateStr.isNotEmpty ? placedDateStr : 'Order received',
            isLast: false,
            isDark: isDark,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            textMuted: textMuted,
          ),
          _buildTimelineItem(
            isDone: isProcessing || isDispatched || isDelivered,
            isCurrent: isAwaiting,
            iconType: 2, // warning exclamation
            title: 'Awaiting Stock',
            hasCurrentBadge: isAwaiting,
            subtitle: 'Some lenses are currently awaiting stock and will be allocated as soon as available.',
            updatedTime: placedDateStr.isNotEmpty ? 'Updated: $placedDateStr' : null,
            isLast: false,
            isDark: isDark,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            textMuted: textMuted,
          ),
          _buildTimelineItem(
            isDone: isDispatched || isDelivered,
            isCurrent: isProcessing,
            stepNumber: 3,
            title: 'Processing & Packing',
            subtitle: isAwaiting ? 'Will begin as soon as stock is allocated' : 'Order is being packed and prepared',
            isLast: false,
            isDark: isDark,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            textMuted: textMuted,
          ),
          _buildTimelineItem(
            isDone: isDelivered,
            isCurrent: isDispatched,
            stepNumber: 4,
            title: 'Dispatched',
            subtitle: courierSub,
            isLast: true,
            isDark: isDark,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            textMuted: textMuted,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required bool isDone,
    required bool isCurrent,
    int? iconType, // 1: check, 2: exclamation
    int? stepNumber,
    required String title,
    bool hasCurrentBadge = false,
    required String subtitle,
    String? updatedTime,
    required bool isLast,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color textMuted,
  }) {
    Widget circleWidget;
    Color lineColor;

    if (isDone && !isCurrent) {
      circleWidget = Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: Color(0xFF22C55E),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, color: Colors.white, size: 15),
      );
      lineColor = const Color(0xFF22C55E);
    } else if (isCurrent) {
      if (iconType == 2) {
        circleWidget = Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: Color(0xFFE5A93C),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Text(
              '!',
              style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        );
        lineColor = isDark ? const Color(0xFF384054) : const Color(0xFFCBD5E1);
      } else {
        circleWidget = Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFF22C55E),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 14),
        );
        lineColor = isDark ? const Color(0xFF384054) : const Color(0xFFCBD5E1);
      }
    } else {
      circleWidget = Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E222D) : const Color(0xFFF1F5F9),
          shape: BoxShape.circle,
          border: Border.all(color: isDark ? const Color(0xFF384054) : const Color(0xFFCBD5E1)),
        ),
        child: Center(
          child: Text(
            stepNumber != null ? '$stepNumber' : '',
            style: TextStyle(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
      lineColor = isDark ? const Color(0xFF2A3142) : const Color(0xFFE2E8F0);
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              circleWidget,
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: lineColor,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: isCurrent && iconType == 2
                              ? (isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309))
                              : (isDone || isCurrent ? textPrimary : textSecondary),
                        ),
                      ),
                      if (hasCurrentBadge) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF382A14) : const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Current',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: textSecondary,
                      height: 1.35,
                    ),
                  ),
                  if (updatedTime != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      updatedTime,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDispatchCard({
    required String courierName,
    String? trackingNo,
    required String orderType,
    detail_model.CustomerId? detailCustomer,
    PlacedBy? placedBy,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
    required bool isDark,
  }) {
    // Dynamic customer info (uses order detail customer if available, fallback to s.cust)
    final companyName = detailCustomer?.name?.trim().isNotEmpty == true
        ? detailCustomer!.name!.trim()
        : (placedBy?.name?.trim().isNotEmpty == true ? placedBy!.name!.trim() : s.cust.name);

    final contactPerson = placedBy?.name?.trim().isNotEmpty == true
        ? placedBy!.name!.trim()
        : (detailCustomer?.name?.trim().isNotEmpty == true ? detailCustomer!.name!.trim() : '');

    final addressParts = [
      if (detailCustomer?.address?.trim().isNotEmpty == true) detailCustomer!.address!.trim(),
      if (detailCustomer?.city?.trim().isNotEmpty == true) detailCustomer!.city!.trim(),
      if (detailCustomer?.state?.trim().isNotEmpty == true) detailCustomer!.state!.trim(),
      if (detailCustomer?.pincode?.trim().isNotEmpty == true) 'PIN - ${detailCustomer!.pincode!.trim()}',
    ];
    final addressStr = addressParts.join(', ');

    final phone = detailCustomer?.phone?.trim().isNotEmpty == true
        ? detailCustomer!.phone!.trim()
        : (placedBy?.phone?.trim().isNotEmpty == true ? placedBy!.phone!.trim() : '');

    final email = detailCustomer?.email?.trim().isNotEmpty == true ? detailCustomer!.email!.trim() : '';

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Dispatch & delivery',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Courier / Transport', style: TextStyle(fontSize: 13, color: textSecondary)),
              Text(
                courierName.isNotEmpty ? courierName : (trackingNo != null ? 'Tracking: $trackingNo' : 'Not assigned yet'),
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order type', style: TextStyle(fontSize: 13, color: textSecondary)),
              Text(
                orderType,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'CUSTOMER & DELIVERY ADDRESS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          if (companyName.isNotEmpty)
            Text(
              companyName,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
          if (contactPerson.isNotEmpty && contactPerson != companyName) ...[
            const SizedBox(height: 3),
            Text(
              contactPerson,
              style: TextStyle(fontSize: 12.5, color: textSecondary),
            ),
          ],
          if (addressStr.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              addressStr,
              style: TextStyle(fontSize: 12.5, color: textSecondary, height: 1.3),
            ),
          ],
          if (phone.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              phone,
              style: TextStyle(fontSize: 12.5, color: textSecondary),
            ),
          ],
          if (email.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              email,
              style: TextStyle(fontSize: 12.5, color: textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusPill(String status, {required bool isDark}) {
    Color bg = isDark ? const Color(0xFF382A14) : const Color(0xFFFEF3C7);
    Color fg = isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309);
    Color border = isDark ? const Color(0xFF57411C) : const Color(0xFFFDE68A);

    final lower = status.toLowerCase();
    if (lower.contains('delivered') || lower.contains('complete')) {
      bg = isDark ? const Color(0xFF132F20) : const Color(0xFFDCFCE7);
      fg = isDark ? const Color(0xFF22C55E) : const Color(0xFF15803D);
      border = isDark ? const Color(0xFF1E5235) : const Color(0xFFBBF7D0);
    } else if (lower.contains('cancel') || lower.contains('reject')) {
      bg = isDark ? const Color(0xFF331414) : const Color(0xFFFDE8E8);
      fg = isDark ? const Color(0xFFF87171) : const Color(0xFFA33A34);
      border = isDark ? const Color(0xFF5A2020) : const Color(0xFFFBD5D5);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: border),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showReceiptDialog(BuildContext context, String url) {
    final c = context.c;
    final isDark = c.dark;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            color: isDark ? const Color(0xFF161922) : Colors.white,
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Courier Receipt', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                    IconButton(
                      icon: Icon(Icons.close, size: 20, color: isDark ? Colors.white70 : Colors.black87),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                InteractiveViewer(
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Unable to load receipt image'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatStatus(String s) {
    return _titleCase(s.replaceAll('_', ' '));
  }

  String _titleCase(String s) {
    return s.toLowerCase().replaceAllMapped(RegExp(r'\b\w'), (m) => m.group(0)!.toUpperCase());
  }

  String _formatNum(double n) {
    return n.toStringAsFixed(n.truncateToDouble() == n ? 0 : 2);
  }

  String _formatFullDateTime(dynamic createdAt, int? date, int? month, int? year, String fallback) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    DateTime? dt;
    if (createdAt != null) {
      if (createdAt is int) {
        final ms = createdAt > 1000000000000 ? createdAt : createdAt * 1000;
        dt = DateTime.fromMillisecondsSinceEpoch(ms);
      } else {
        dt = DateTime.tryParse(createdAt.toString());
      }
    }
    if (dt != null) {
      final hour = dt.hour;
      final amPm = hour >= 12 ? 'pm' : 'am';
      final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
      final min = dt.minute.toString().padLeft(2, '0');
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour12:$min $amPm';
    }
    if (date != null && month != null && month >= 1 && month <= 12) {
      final y = year != null ? ' $year' : '';
      return '$date ${months[month - 1]}$y';
    }
    return fallback;
  }
}
