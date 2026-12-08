import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/number_format.dart';
import '../data/mock_purchase.dart';
import '../models/purchase_tracking.dart';

class PurchaseTrackingScreen extends ConsumerWidget {
  const PurchaseTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchasesAsync = ref.watch(purchaseTrackingProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Purchase Tracking',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: purchasesAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => _ErrorView(
            message: error.toString(),
            onRetry: () => ref.invalidate(purchaseTrackingProvider),
          ),
          data: (purchases) {
            if (purchases.isEmpty) {
              return const _EmptyPurchaseView();
            }

            return RefreshIndicator(
              onRefresh: () async {
                await ref.refresh(purchaseTrackingProvider.future);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Text(
                    '${purchases.length} purchase '
                    '${purchases.length == 1 ? 'record' : 'records'}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final purchase in purchases)
                    _PurchaseCard(purchase: purchase),
                  const SizedBox(height: 12),
                  _ownershipDisclaimer(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _ownershipDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4D6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'An accepted offer or a payment does not transfer ownership. '
        'Legal ownership changes only through the registration process '
        'under applicable law.',
        style: TextStyle(fontSize: 12),
      ),
    );
  }
}

class _PurchaseCard extends StatelessWidget {
  const _PurchaseCard({required this.purchase});

  final PurchaseTracking purchase;

  @override
  Widget build(BuildContext context) {
    const stages = PurchaseStage.values;
    final current = purchase.currentStage.index;

    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.landscape_rounded,
                size: 38,
                color: AppColors.royalBlue,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      purchase.propertyTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    if (purchase.propertyId.isNotEmpty)
                      Text(
                        'Property ID: ${purchase.propertyId}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    const SizedBox(height: 4),
                    Text(
                      purchase.amount != null
                          ? 'Offer amount: ${formatRupeesShort(purchase.amount!)}'
                          : 'Offer amount not submitted',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.royalBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Current stage: ${purchase.currentStage.label}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: AppColors.royalBlue,
              ),
            ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < stages.length; i++)
            _TimelineRow(
              label: stages[i].label,
              date: purchase.dates[stages[i]],
              state: i < current
                  ? _StepState.done
                  : i == current
                      ? _StepState.current
                      : _StepState.pending,
              isLast: i == stages.length - 1,
            ),
          if (purchase.message != null && purchase.message!.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Divider(),
            const Text(
              'Your message',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              purchase.message!,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

enum _StepState { done, current, pending }

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.date,
    required this.state,
    required this.isLast,
  });

  final String label;
  final String? date;
  final _StepState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final Color color;
    final Widget icon;

    switch (state) {
      case _StepState.done:
        color = AppColors.green;
        icon = Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: AppColors.green,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 18,
            color: Colors.white,
          ),
        );

      case _StepState.current:
        color = AppColors.royalBlue;
        icon = Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.royalBlue,
              width: 3,
            ),
          ),
          child: const Icon(
            Icons.circle,
            size: 10,
            color: AppColors.royalBlue,
          ),
        );

      case _StepState.pending:
        color = AppColors.textSecondary;
        icon = Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: AppColors.border,
            shape: BoxShape.circle,
          ),
        );
    }

    final dateText = date ??
        (state == _StepState.done
            ? 'Completed'
            : state == _StepState.current
                ? 'In progress'
                : 'Pending');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                icon,
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: state == _StepState.done
                          ? AppColors.green
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: state == _StepState.pending
                          ? FontWeight.w500
                          : FontWeight.w700,
                      fontSize: 15,
                      color: state == _StepState.pending
                          ? AppColors.textSecondary
                          : state == _StepState.current
                              ? AppColors.royalBlue
                              : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    dateText,
                    style: TextStyle(
                      fontSize: 12,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPurchaseView extends StatelessWidget {
  const _EmptyPurchaseView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.real_estate_agent_outlined,
                size: 42,
                color: AppColors.royalBlue,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No purchase activity yet',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'When you enquire about a property, request a site visit '
              'or submit an offer, your real purchase progress will '
              'appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load purchase tracking',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
