import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = [
    (
      'How do I list a property?',
      'Switch to Seller mode, tap Add Property, choose the property type, '
          'add photos, measure the land and enter your asking price.',
    ),
    (
      'What is the estimated market value?',
      'It is a rough estimate shown next to your asking price. It is not a '
          'certified valuation, and you are free to set any asking price.',
    ),
    (
      'Does "Verified" mean the seller legally owns the property?',
      'No. Verified means our team reviewed the listing and documents. Always '
          'do your own due diligence before buying.',
    ),
    (
      'How do I switch between Buyer and Seller?',
      'Use the BUYER / SELLER switch on the home screen. You stay logged in.',
    ),
    (
      'Is a loan enquiry the same as a loan approval?',
      'No. Final approval is always the lender\'s decision.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Help & Support',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Material(
              color: AppColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.border),
              ),
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: Column(
                  children: [
                    for (final faq in _faqs)
                      ExpansionTile(
                        title: Text(
                          faq.$1,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          14,
                        ),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [Text(faq.$2)],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.contact),
              icon: const Icon(Icons.support_agent_rounded),
              label: const Text('Still need help? Contact Us'),
            ),
          ],
        ),
      ),
    );
  }
}
