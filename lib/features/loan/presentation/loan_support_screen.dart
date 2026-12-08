import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/config/loan_app_config.dart';

class LoanSupportScreen extends StatelessWidget {
  const LoanSupportScreen({super.key});

  static const _documents = [
    'Identity proof (Aadhaar / PAN)',
    'Address proof',
    'Property ownership documents',
    'Income proof and recent bank statements',
    'Latest property tax receipt',
  ];

  Future<void> _openLoanApp(BuildContext context) async {
    final configuredUrl = LoanAppConfig.appUrl.trim();

    if (configuredUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Loan app link is not configured yet. Add LOAN_APP_URL before release.',
          ),
        ),
      );
      return;
    }

    final uri = Uri.tryParse(configuredUrl);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The loan app link is invalid.')),
      );
      return;
    }

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open the loan application.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open the loan application.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 390;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F5F0),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Property Finance',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          padding:
              EdgeInsets.fromLTRB(compact ? 16 : 22, 8, compact ? 16 : 22, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF142D62),
                    Color(0xFF2367C9),
                    Color(0xFF3E8BE8)
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1F5DB5).withValues(alpha: .20),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -8,
                    top: -10,
                    child: Icon(
                      Icons.account_balance_rounded,
                      size: compact ? 104 : 126,
                      color: Colors.white.withValues(alpha: .12),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .15),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          'FINANCE YOUR NEXT MOVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Make your property\nwork for you.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: compact ? 27 : 32,
                          height: 1.12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Explore property-backed finance through our dedicated loan platform.',
                        style: TextStyle(
                          color: Color(0xFFDCEAFF),
                          height: 1.45,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _openLoanApp(context),
                          icon: const Icon(Icons.open_in_new_rounded, size: 18),
                          label: const Text('Continue to Loan App'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF174B9A),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle:
                                const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      const Center(
                        child: Text(
                          'Opens our separate loan application',
                          style:
                              TextStyle(color: Color(0xFFDCEAFF), fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _SectionHeading(
              title: 'A simple way to get started',
              subtitle: 'Your finance journey, in three clear steps.',
            ),
            const SizedBox(height: 13),
            const Row(
              children: [
                Expanded(
                  child: _StepCard(
                    number: '01',
                    icon: Icons.launch_rounded,
                    title: 'Open',
                    detail: 'Continue to our loan platform',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _StepCard(
                    number: '02',
                    icon: Icons.assignment_turned_in_outlined,
                    title: 'Apply',
                    detail: 'Review and submit your details',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _StepCard(
                    number: '03',
                    icon: Icons.verified_outlined,
                    title: 'Track',
                    detail: 'Follow updates from the lender',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE1E4DC)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.folder_open_rounded, color: Color(0xFF3C8C78)),
                      SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'Keep these documents ready',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'The lender may request some or all of the following.',
                    style: TextStyle(color: Color(0xFF778399), fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  for (final document in _documents)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 17,
                            color: Color(0xFF27A477),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              document,
                              style: const TextStyle(
                                color: Color(0xFF34415A),
                                fontSize: 13,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7E8),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF5E4C1)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: Color(0xFFB7791F)),
                  SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'Important: Displayed information is for guidance only. Eligibility, interest rates, fees and approval are determined by the lender after reviewing your application.',
                      style: TextStyle(
                        color: Color(0xFF79551D),
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () => _openLoanApp(context),
              icon: const Icon(Icons.arrow_outward_rounded),
              label: const Text('Visit Loan Application'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.royalBlue,
                side: const BorderSide(color: Color(0xFFB8CBE8)),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(subtitle,
            style: const TextStyle(color: Color(0xFF778399), fontSize: 12)),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.detail,
  });

  final String number;
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 13, 11, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E4DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(number,
              style: const TextStyle(
                  color: Color(0xFF8A99B0),
                  fontSize: 10,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 9),
          Icon(icon, color: const Color(0xFF3C8C78), size: 22),
          const SizedBox(height: 8),
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 4),
          Text(detail,
              style: const TextStyle(
                  color: Color(0xFF7A879B), fontSize: 10, height: 1.35)),
        ],
      ),
    );
  }
}
