import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Screens/Home_Screen/Provider/InvoiceListProvider.dart';
import '../../core/AuthService/AuthServiceProvider.dart';
import '../../core/Data/responseModel/InvoicesFetchedListResModel.dart';
import '../../core/Services/invoice_pdf_service.dart';
import '../../core/format.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../lens3d.dart' show LoaderLens;
import '../shell.dart';
import '../theme.dart';
import '../page_end_loader.dart';
import '../widgets.dart';
import 'invoice_detail_view_screen.dart';

ScreenView invoicesScreen(BuildContext context, AppState s) => ScreenView([
      InvoicesScreenWidget(s: s),
    ]);

class InvoicesScreenWidget extends ConsumerWidget {
  final AppState s;
  const InvoicesScreenWidget({super.key, required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final invoiceListAsync = ref.watch(invoiceListProvider);

    return invoiceListAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Hd('Invoices'),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LoaderLens(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading invoices...',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: c.ink2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      error: (e, st) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Hd('Invoices'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline_rounded, size: 48, color: c.bad),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load invoices',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    e.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: c.ink2),
                  ),
                  const SizedBox(height: 20),
                  SBtn('Retry', onTap: () => ref.refresh(invoiceListProvider)),
                ],
              ),
            ),
          ),
        ],
      ),
      data: (page) {
        final invoices = page.items;

        if (invoices.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Hd('Invoices'),
              Padding(
                padding: const EdgeInsets.only(top: 50),
                child: Column(
                  children: [
                    const EmptyState(
                      'No invoices yet',
                      'When your orders are invoiced, bills will appear here.',
                    ),
                    const SizedBox(height: 20),
                    SBtn('Refresh', onTap: () => ref.refresh(invoiceListProvider)),
                  ],
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Hd('Invoices'),
            const Muted(
              'Every bill as a PDF. Freight is on the bill.',
              margin: EdgeInsets.only(bottom: 10),
            ),
            Gap([
              for (final r in invoices)
                RowCard(
                  thumb: _miThumb(context, 'file'),
                  title: _formatTitle(r),
                  sub: _formatSub(r),
                  extra: [PriceLineText(price: money(r.totalAmount ?? r.subtotal ?? 0), suffix: '')],
                  onTap: () {
                    final targetId = (r.id != null && r.id!.isNotEmpty)
                        ? r.id!
                        : (r.invoiceNumber ?? '');
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => InvoiceDetailViewScreen(
                          invoiceId: targetId,
                          invoiceListElement: r,
                          s: s,
                        ),
                      ),
                    );
                  },
                  trailing: Column(
                    children: [
                      SBtn('PDF', onTap: () {
                        final targetId = (r.id != null && r.id!.isNotEmpty) ? r.id! : (r.invoiceNumber ?? '');
                        final authService = ref.read(authServiceProvider);
                        InvoicePdfService.downloadInvoicePdf(
                          context: context,
                          authService: authService,
                          invoiceId: targetId,
                          s: s,
                        );
                      }),
                      const SizedBox(height: 6),
                      SBtn('Share', onTap: () {
                        final targetId = (r.id != null && r.id!.isNotEmpty) ? r.id! : (r.invoiceNumber ?? '');
                        final authService = ref.read(authServiceProvider);
                        InvoicePdfService.shareInvoicePdf(
                          context: context,
                          authService: authService,
                          invoiceId: targetId,
                          s: s,
                        );
                      }),
                    ],
                  ),
                ),
            ]),
            PageEndLoader(
              hasMore: page.hasMore,
              loading: page.loadingMore,
              onLoadMore: () => ref.read(invoiceListProvider.notifier).loadMore(),
            ),
            if (c.dark) const SizedBox.shrink(),
          ],
        );
      },
    );
  }

  Widget _miThumb(BuildContext context, String k) =>
      ThumbBox(child: SvgIcon(Ic.mi[k]!, size: 24, color: context.c.ink2));

  String _formatTitle(ListElement r) {
    if (r.invoiceNumber != null && r.invoiceNumber!.trim().isNotEmpty) {
      return r.invoiceNumber!.trim().replaceFirst('Invoice ', '');
    }
    if (r.orderNumber != null && r.orderNumber!.trim().isNotEmpty) {
      final ord = r.orderNumber!.trim();
      return ord.startsWith('#') || ord.startsWith('INV-') ? ord : 'INV-$ord';
    }
    if (r.id != null && r.id!.isNotEmpty) {
      return 'INV-${r.id}';
    }
    return 'Invoice';
  }

  String _formatSub(ListElement r) {
    final dateStr = _formatDate(r.date ?? r.dispatchedAt);
    final orderNo = (r.orderNumber != null && r.orderNumber!.trim().isNotEmpty)
        ? (r.orderNumber!.trim().startsWith('SO-') || r.orderNumber!.trim().startsWith('#')
            ? r.orderNumber!.trim()
            : 'SO-${r.orderNumber!.trim()}')
        : '';

    if (dateStr.isNotEmpty && orderNo.isNotEmpty) {
      return '$dateStr · $orderNo';
    } else if (dateStr.isNotEmpty) {
      return dateStr;
    } else if (orderNo.isNotEmpty) {
      return orderNo;
    }
    return r.statusLabel ?? r.status ?? '';
  }

  String _formatDate(dynamic date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    if (date != null) {
      if (date is int) {
        final ms = date > 1000000000000 ? date : (date > 1000000000 ? date * 1000 : date);
        if (ms > 1000000000) {
          final dt = DateTime.fromMillisecondsSinceEpoch(ms);
          return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
        }
      } else {
        final dt = DateTime.tryParse(date.toString());
        if (dt != null) {
          return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
        }
      }
    }
    return '';
  }
}
