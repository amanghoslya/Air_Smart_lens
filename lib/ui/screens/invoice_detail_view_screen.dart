import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Screens/Home_Screen/Provider/InvoicesFetchedDetailsProvider.dart';
import '../../core/AuthService/AuthServiceProvider.dart';
import '../../core/Data/responseModel/InvoicesFetchedDetailsResModel.dart' as detail_model;
import '../../core/Data/responseModel/InvoicesFetchedListResModel.dart' as list_model;
import '../../core/Services/invoice_pdf_service.dart';
import '../../core/format.dart';
import '../../state/app_state.dart';
import '../lens3d.dart' show LoaderLens;
import '../theme.dart';
import '../widgets.dart';

class InvoiceDetailViewScreen extends ConsumerWidget {
  final String invoiceId;
  final list_model.ListElement? invoiceListElement;
  final AppState s;

  const InvoiceDetailViewScreen({
    super.key,
    required this.invoiceId,
    this.invoiceListElement,
    required this.s,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final isDark = c.dark;

    // Theme color palette
    final bgColor = isDark ? const Color(0xFF0D0F14) : c.paper;
    final cardBg = isDark ? const Color(0xFF161922) : c.card;
    final cardBorder = isDark ? const Color(0xFF222734) : c.line;
    final textPrimary = isDark ? Colors.white : c.ink;
    final textSecondary = isDark ? const Color(0xFF9CA3AF) : c.ink2;
    final chipBg = isDark ? const Color(0xFF222734) : c.sunk;
    final chipBorder = isDark ? const Color(0xFF2C3242) : c.line;
    final chipText = isDark ? const Color(0xFFE2E8F0) : c.ink;
    final dividerColor = isDark ? const Color(0xFF222734) : c.line;

    // Call the invoice details API using the invoice ID
    final targetId = invoiceId.isNotEmpty
        ? invoiceId
        : (invoiceListElement?.id?.isNotEmpty == true
            ? invoiceListElement!.id!
            : (invoiceListElement?.invoiceNumber ?? ''));

    final detailsAsync = targetId.isNotEmpty
        ? ref.watch(invoicesFetchedDetailsProvider(targetId))
        : null;

    final apiDetail = detailsAsync?.valueOrNull?.data;

    // Show loading spinner when no list element is available and API is still loading
    if (invoiceListElement == null && detailsAsync?.isLoading == true) {
      return Scaffold(
        backgroundColor: bgColor,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LoaderLens(),
              const SizedBox(height: 16),
              Text(
                'Loading invoice details...',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Show error state if both API and fallback data failed
    if (detailsAsync?.hasError == true && apiDetail == null && invoiceListElement == null) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded, size: 48, color: c.bad),
                const SizedBox(height: 16),
                Text(
                  'Failed to load invoice details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  detailsAsync?.error?.toString() ?? 'Something went wrong',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: textSecondary),
                ),
                const SizedBox(height: 20),
                SBtn('Retry', onTap: () => ref.refresh(invoicesFetchedDetailsProvider(targetId))),
              ],
            ),
          ),
        ),
      );
    }

    // Dynamic invoice number
    final invoiceNumber = apiDetail?.invoiceNumber?.isNotEmpty == true
        ? apiDetail!.invoiceNumber!
        : (invoiceListElement?.invoiceNumber?.isNotEmpty == true
            ? invoiceListElement!.invoiceNumber!
            : (apiDetail?.id ?? invoiceListElement?.id ?? 'Invoice'));

    // Dynamic order reference
    final orderNumber = apiDetail?.orderNumber?.isNotEmpty == true
        ? apiDetail!.orderNumber!
        : (invoiceListElement?.orderNumber?.isNotEmpty == true ? invoiceListElement!.orderNumber! : '');

    // Dynamic status & label
    final status = apiDetail?.statusLabel?.isNotEmpty == true
        ? apiDetail!.statusLabel!
        : (apiDetail?.status?.isNotEmpty == true
            ? apiDetail!.status!
            : (invoiceListElement?.statusLabel?.isNotEmpty == true
                ? invoiceListElement!.statusLabel!
                : (invoiceListElement?.status ?? 'Generated')));

    // Dynamic date
    final dateVal = apiDetail?.date ?? invoiceListElement?.date;
    final formattedDate = _formatDate(dateVal);

    // Dynamic items
    final List<dynamic> items = (apiDetail?.items != null && apiDetail!.items!.isNotEmpty)
        ? apiDetail.items!
        : (invoiceListElement?.items ?? []);

    // Pieces / pairs count
    final totalPcs = apiDetail?.pieces ??
        invoiceListElement?.pieces ??
        items.fold<int>(0, (sum, it) => sum + ((it.pieces ?? it.quantity ?? 1) as num).toInt());
    final totalPairs = (totalPcs / 2);

    // Pricing calculation
    final subtotal = (apiDetail?.subtotal ?? invoiceListElement?.subtotal ?? 0).toDouble();
    final gstRate = apiDetail?.gstRate ?? invoiceListElement?.gstRate ?? 18;
    final gstAmount = (apiDetail?.gstAmount ?? invoiceListElement?.gstAmount ?? 0).toDouble();
    final urgentSurcharge = (apiDetail?.urgentSurcharge ?? invoiceListElement?.urgentSurcharge ?? 0).toDouble();
    final cartageCharge = (apiDetail?.cartageCharge ?? invoiceListElement?.cartageCharge ?? 0).toDouble();
    final isCartageFree = apiDetail?.isCartageFree ?? invoiceListElement?.isCartageFree ?? false;
    final totalAmount = (apiDetail?.totalAmount ?? invoiceListElement?.totalAmount ?? (subtotal + gstAmount)).toDouble();

    // Customer & billing info
    final billedTo = apiDetail?.billedTo;
    final billedBy = apiDetail?.billedBy ?? invoiceListElement?.billedBy ?? 'Vishal Optical Co.';

    // Courier & tracking info
    final courier = apiDetail?.courier ?? invoiceListElement?.courier;
    final trackingNo = apiDetail?.trackingNumber ?? invoiceListElement?.trackingNumber;
    final dispatchedAt = apiDetail?.dispatchedAt ?? invoiceListElement?.dispatchedAt;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Header with Back button, Invoice # and Status
              _buildTopHeader(
                context: context,
                invoiceNumber: invoiceNumber,
                orderNumber: orderNumber,
                formattedDate: formattedDate,
                status: status,
                isDark: isDark,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                cardBorder: cardBorder,
                c: c,
              ),

              const SizedBox(height: 16),

              // Items Card
              _buildItemsCard(
                items: items,
                totalPairs: totalPairs,
                totalPcs: totalPcs,
                isDark: isDark,
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                chipBg: chipBg,
                chipBorder: chipBorder,
                chipText: chipText,
                dividerColor: dividerColor,
              ),

              const SizedBox(height: 16),

              // Payment / Charges Summary Card
              _buildPaymentSummaryCard(
                subtotal: subtotal,
                gstRate: gstRate,
                gstAmount: gstAmount,
                urgentSurcharge: urgentSurcharge,
                cartageCharge: cartageCharge,
                isCartageFree: isCartageFree,
                totalAmount: totalAmount,
                totalPairs: totalPairs,
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                dividerColor: dividerColor,
                c: c,
              ),

              const SizedBox(height: 16),

              // Billing & Customer Details Card
              _buildBillingCard(
                billedTo: billedTo,
                billedBy: billedBy,
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                dividerColor: dividerColor,
              ),

              // Dispatch info if available
              if ((courier != null && courier.isNotEmpty) || (trackingNo != null && trackingNo.isNotEmpty)) ...[
                const SizedBox(height: 16),
                _buildDispatchCard(
                  courier: courier,
                  trackingNo: trackingNo,
                  dispatchedAt: dispatchedAt,
                  cardBg: cardBg,
                  cardBorder: cardBorder,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
              ],

              const SizedBox(height: 20),

              // Bottom Action Buttons: PDF and Share
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final authService = ref.read(authServiceProvider);
                        final pdfId = (apiDetail?.id?.isNotEmpty == true)
                            ? apiDetail!.id!
                            : (targetId.isNotEmpty ? targetId : (invoiceListElement?.id ?? ''));
                        InvoicePdfService.downloadInvoicePdf(
                          context: context,
                          authService: authService,
                          invoiceId: pdfId,
                          s: s,
                        );
                      },
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: const Text('Download PDF'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        foregroundColor: textPrimary,
                        side: BorderSide(color: cardBorder),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final authService = ref.read(authServiceProvider);
                        final pdfId = (apiDetail?.id?.isNotEmpty == true)
                            ? apiDetail!.id!
                            : (targetId.isNotEmpty ? targetId : (invoiceListElement?.id ?? ''));
                        InvoicePdfService.shareInvoicePdf(
                          context: context,
                          authService: authService,
                          invoiceId: pdfId,
                          s: s,
                        );
                      },
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text('Share Invoice'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader({
    required BuildContext context,
    required String invoiceNumber,
    required String orderNumber,
    required String formattedDate,
    required String status,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color cardBorder,
    required AppColors c,
  }) {
    final subParts = <String>[];
    if (orderNumber.isNotEmpty) {
      subParts.add(orderNumber.startsWith('#') || orderNumber.startsWith('SO-') ? orderNumber : 'Order #$orderNumber');
    }
    if (formattedDate.isNotEmpty) {
      subParts.add(formattedDate);
    }
    final subtitle = subParts.join(' · ');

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
                    invoiceNumber.startsWith('INV-') ? invoiceNumber : 'INV-$invoiceNumber',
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
                  '← Invoices',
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
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildItemsCard({
    required List<dynamic> items,
    required double totalPairs,
    required int totalPcs,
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
    final countSummary = totalPairs > 0
        ? '$totalPairs pairs ($totalPcs pcs)'
        : (totalPcs > 0 ? '$totalPcs pcs' : 'Items');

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
                'Billed items$countLabel',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              Text(
                countSummary,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: dividerColor, height: 1),
          const SizedBox(height: 14),
          if (items.isNotEmpty)
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(height: 14),
                Divider(color: dividerColor, height: 1),
                const SizedBox(height: 14),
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
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No items found on this invoice.',
                  style: TextStyle(fontSize: 13, color: textSecondary),
                ),
              ),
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
    final title = (item.product?.toString().isNotEmpty == true)
        ? item.product.toString()
        : (item.productCode?.toString() ?? 'Prescription Lens');

    final lensType = item.lensType?.toString() ?? '';
    final coating = item.coating?.toString() ?? '';
    final index = item.index != null ? '${item.index}' : '';
    final power = item.power?.toString() ?? '';
    final sph = item.sph != null ? '${item.sph}' : '';
    final cyl = item.cyl != null ? '${item.cyl}' : '';
    final axis = item.axis != null ? '× ${item.axis}°' : '';

    final tags = <String>[];
    if (lensType.isNotEmpty) tags.add(lensType);
    if (index.isNotEmpty) tags.add(index);
    if (coating.isNotEmpty) tags.add(coating);

    String powerText = '';
    if (power.isNotEmpty) {
      powerText = power;
    } else if (sph.isNotEmpty || cyl.isNotEmpty) {
      final parts = <String>[];
      if (sph.isNotEmpty) parts.add(sph);
      if (cyl.isNotEmpty) parts.add(cyl);
      if (axis.isNotEmpty) parts.add(axis);
      powerText = parts.join(' / ');
    }

    final pcs = item.pieces ?? item.quantity?.toInt() ?? 1;
    final rate = item.rate ?? 0;
    final amount = item.amount ?? (rate * pcs);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  if (item.productCode != null && item.productCode.toString().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Code: ${item.productCode}',
                      style: TextStyle(fontSize: 11.5, color: textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              money(amount),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
          ],
        ),
        if (tags.isNotEmpty || powerText.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (powerText.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2B303C) : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Pwr: $powerText',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                ),
              for (final t in tags)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: chipBorder),
                  ),
                  child: Text(
                    t,
                    style: TextStyle(
                      fontSize: 11,
                      color: chipText,
                    ),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 6),
        Text(
          '$pcs pcs · ${money(rate)} each',
          style: TextStyle(fontSize: 12, color: textSecondary),
        ),
      ],
    );
  }

  Widget _buildPaymentSummaryCard({
    required double subtotal,
    required int gstRate,
    required double gstAmount,
    required double urgentSurcharge,
    required double cartageCharge,
    required bool isCartageFree,
    required double totalAmount,
    required double totalPairs,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
    required Color dividerColor,
    required AppColors c,
  }) {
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
            'Payment summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Divider(color: dividerColor, height: 1),
          const SizedBox(height: 12),
          _buildSummaryLine('Subtotal', money(subtotal), textSecondary, textPrimary),
          if (urgentSurcharge > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryLine('Urgent surcharge', money(urgentSurcharge), textSecondary, textPrimary),
          ],
          const SizedBox(height: 8),
          _buildSummaryLine(
            'GST ($gstRate%)',
            money(gstAmount),
            textSecondary,
            textPrimary,
          ),
          const SizedBox(height: 8),
          _buildSummaryLine(
            'Cartage & Freight',
            isCartageFree ? 'FREE' : (cartageCharge > 0 ? money(cartageCharge) : 'FREE'),
            textSecondary,
            isCartageFree || cartageCharge == 0 ? const Color(0xFF22C55E) : textPrimary,
          ),
          const SizedBox(height: 12),
          Divider(color: dividerColor, height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              Text(
                money(totalAmount),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryLine(String label, String value, Color labelColor, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: labelColor)),
        Text(value, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: valueColor)),
      ],
    );
  }

  Widget _buildBillingCard({
    required detail_model.BilledTo? billedTo,
    required String billedBy,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
    required Color dividerColor,
  }) {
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
            'Billing details',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Divider(color: dividerColor, height: 1),
          const SizedBox(height: 12),
          Text(
            'Billed To',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            billedTo?.name ?? billedTo?.owner ?? 'Customer',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          if (billedTo?.owner != null && billedTo?.owner != billedTo?.name) ...[
            const SizedBox(height: 2),
            Text(
              billedTo!.owner!,
              style: TextStyle(fontSize: 12.5, color: textSecondary),
            ),
          ],
          if (billedTo?.customerCode != null && billedTo!.customerCode!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Code: ${billedTo.customerCode}',
              style: TextStyle(fontSize: 12.5, color: textSecondary),
            ),
          ],
          if (billedTo?.gstNo != null && billedTo!.gstNo!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'GSTIN: ${billedTo.gstNo}',
              style: TextStyle(fontSize: 12.5, color: textSecondary),
            ),
          ],
          if (billedTo?.phone != null && billedTo!.phone!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Phone: ${billedTo.phone}',
              style: TextStyle(fontSize: 12.5, color: textSecondary),
            ),
          ],
          if (billedTo?.address != null && billedTo!.address!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              billedTo.address!,
              style: TextStyle(fontSize: 12.5, color: textSecondary, height: 1.3),
            ),
          ],
          const SizedBox(height: 12),
          Divider(color: dividerColor, height: 1),
          const SizedBox(height: 12),
          Text(
            'Billed By',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            billedBy,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDispatchCard({
    required String? courier,
    required String? trackingNo,
    required dynamic dispatchedAt,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Courier & Dispatch',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (courier != null && courier.isNotEmpty)
            Row(
              children: [
                Text('Delivery Partner: ', style: TextStyle(fontSize: 13, color: textSecondary)),
                Text(courier, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary)),
              ],
            ),
          if (trackingNo != null && trackingNo.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Text('Tracking No: ', style: TextStyle(fontSize: 13, color: textSecondary)),
                Text(trackingNo, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary)),
              ],
            ),
          ],
          if (dispatchedAt != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Text('Dispatched on: ', style: TextStyle(fontSize: 13, color: textSecondary)),
                Text(_formatDate(dispatchedAt), style: TextStyle(fontSize: 13, color: textPrimary)),
              ],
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
    if (lower.contains('delivered') || lower.contains('paid') || lower.contains('complete')) {
      bg = isDark ? const Color(0xFF132F20) : const Color(0xFFDCFCE7);
      fg = isDark ? const Color(0xFF22C55E) : const Color(0xFF15803D);
      border = isDark ? const Color(0xFF1E5235) : const Color(0xFFBBF7D0);
    } else if (lower.contains('dispatch') || lower.contains('shipped') || lower.contains('courier')) {
      bg = isDark ? const Color(0xFF132742) : const Color(0xFFDBEAFE);
      fg = isDark ? const Color(0xFF3B82F6) : const Color(0xFF1D4ED8);
      border = isDark ? const Color(0xFF1E3A5F) : const Color(0xFFBFDBFE);
    } else if (lower.contains('cancel')) {
      bg = isDark ? const Color(0xFF321417) : const Color(0xFFFEE2E2);
      fg = isDark ? const Color(0xFFEF4444) : const Color(0xFFB91C1C);
      border = isDark ? const Color(0xFF4C1D24) : const Color(0xFFFECACA);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: border),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: fg,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  String _formatDate(dynamic timestamp) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    if (timestamp == null) return '';
    if (timestamp is int) {
      final ms = timestamp > 1000000000000 ? timestamp : (timestamp > 1000000000 ? timestamp * 1000 : timestamp);
      if (ms > 1000000000) {
        final dt = DateTime.fromMillisecondsSinceEpoch(ms);
        return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
      }
    } else {
      final dt = DateTime.tryParse(timestamp.toString());
      if (dt != null) {
        return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
      }
    }
    return timestamp.toString();
  }
}
