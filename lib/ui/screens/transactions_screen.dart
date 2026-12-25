import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Screens/Home_Screen/Provider/TransactionsProvider.dart';
import '../../core/Data/responseModel/TransactionsResModel.dart';
import '../../core/format.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../lens3d.dart' show LoaderLens;
import '../shell.dart';
import '../theme.dart';
import '../page_end_loader.dart';
import '../widgets.dart';

ScreenView transactionsScreen(BuildContext context, AppState s) => ScreenView([
      TransactionsScreenWidget(s: s),
    ]);

class TransactionsScreenWidget extends ConsumerWidget {
  final AppState s;
  const TransactionsScreenWidget({super.key, required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final transactionsAsync = ref.watch(transactionsProvider);

    return transactionsAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Hd('Transactions'),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LoaderLens(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading transactions...',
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
          const Hd('Transactions'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline_rounded, size: 48, color: c.bad),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load transactions',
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
                  SBtn('Retry', onTap: () => ref.refresh(transactionsProvider)),
                ],
              ),
            ),
          ),
        ],
      ),
      data: (page) {
        final transactions = page.items;
        final summary = page.first.data?.summary;

        if (transactions.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Hd('Transactions'),
              Padding(
                padding: const EdgeInsets.only(top: 50),
                child: Column(
                  children: [
                    const EmptyState(
                      'No transactions yet',
                      'Payments and credit notes will appear here once processed.',
                    ),
                    const SizedBox(height: 20),
                    SBtn('Refresh', onTap: () => ref.refresh(transactionsProvider)),
                  ],
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Hd('Transactions'),
            const Muted(
              'Payments and credit notes received from your shop.',
              margin: EdgeInsets.only(bottom: 12),
            ),

            // Summary Card (Total Amount, Payments, Credit Notes)
            if (summary != null)
              CardBox(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                child: Tots([
                  TotRow(
                    'Total Amount',
                    money(summary.totalAmount ?? 0),
                  ),
                  TotRow(
                    'Payments Received',
                    money(summary.payments ?? 0),
                    valueColor: c.good,
                  ),
                  TotRow(
                    'Credit Notes',
                    money(summary.creditNotes ?? 0),
                    valueColor: c.good,
                  ),
                ]),
              ),

            // Transactions List
            Gap([
              for (final r in transactions)
                RowCard(
                  thumb: _buildThumb(context, r.kind),
                  title: _formatTitle(r),
                  sub: _formatSub(r),
                  extra: _buildExtra(r, c),
                  trailing: Text(
                    '+ ${money(r.amount ?? 0)}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: c.good,
                      fontFeatures: kTabular,
                    ),
                  ),
                  onTap: () {
                    if (r.remarks != null && r.remarks!.isNotEmpty) {
                      s.info(r.remarks!);
                    }
                  },
                ),
            ]),
            PageEndLoader(
              hasMore: page.hasMore,
              loading: page.loadingMore,
              onLoadMore: () => ref.read(transactionsProvider.notifier).loadMore(),
            ),
            if (c.dark) const SizedBox.shrink(),
          ],
        );
      },
    );
  }

  Widget _buildThumb(BuildContext context, String? kind) {
    if (kind == 'credit_note') {
      return ThumbBox(child: SvgIcon(Ic.mi['award']!, size: 24, color: context.c.ink2));
    }
    return ThumbBox(child: SvgIcon(Ic.mi['swap']!, size: 24, color: context.c.ink2));
  }

  String _formatTitle(TransactionItem r) {
    if (r.kind == 'credit_note') {
      final cn = r.creditNoteNumber?.isNotEmpty == true ? r.creditNoteNumber! : 'Credit Note';
      final ord = r.orderNumber?.isNotEmpty == true ? ' · ${r.orderNumber}' : '';
      return '$cn$ord';
    }

    final rc = r.receiptNumber?.isNotEmpty == true ? 'Receipt ${r.receiptNumber}' : 'Payment';
    final mode = r.mode?.isNotEmpty == true ? ' · ${r.mode}' : '';
    return '$rc$mode';
  }

  String _formatSub(TransactionItem r) {
    final dateStr = _formatDate(r.date);
    final details = <String>[];
    if (dateStr.isNotEmpty) details.add(dateStr);

    if (r.kind == 'credit_note') {
      if (r.returnNumber?.isNotEmpty == true) {
        details.add(r.returnNumber!);
      } else if (r.reason?.isNotEmpty == true) {
        details.add(r.reason!);
      }
    } else {
      if (r.reference?.isNotEmpty == true) {
        details.add('Ref: ${r.reference}');
      } else if (r.remarks?.isNotEmpty == true) {
        details.add(r.remarks!);
      }
    }

    return details.join(' · ');
  }

  List<Widget> _buildExtra(TransactionItem r, AppColors c) {
    final widgets = <Widget>[];
    if (r.setAgainst != null && r.setAgainst!.isNotEmpty) {
      final againstList = r.setAgainst!
          .where((sa) => sa.invoiceNumber != null && sa.invoiceNumber!.isNotEmpty)
          .map((sa) => '${sa.invoiceNumber!} (${money(sa.amount ?? 0)})')
          .toList();
      if (againstList.isNotEmpty) {
        widgets.add(
          Text(
            'Against: ${againstList.join(', ')}',
            style: TextStyle(fontSize: 11.5, color: c.ink2),
          ),
        );
      }
    }
    return widgets;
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
