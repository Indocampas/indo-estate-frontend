import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Terms & Conditions',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            Text(
              'Indo Estate – Terms & Conditions',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Last Updated: 5 December 2026',
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 20),
            _TermsSection(
              title: '1. Acceptance of Terms',
              content: 'Welcome to Indo Estate. By accessing or using our '
                  'application, website or services, you agree to these '
                  'Terms & Conditions. If you do not agree with these '
                  'terms, please do not use the platform.',
            ),
            _TermsSection(
              title: '2. About Indo Estate',
              content: 'Indo Estate is a real estate platform designed to help '
                  'users discover properties, publish property listings, '
                  'connect with buyers and sellers, and access property-'
                  'related services. Indo Estate provides a platform for '
                  'users and does not automatically become a party to '
                  'transactions between users.',
            ),
            _TermsSection(
              title: '3. User Accounts',
              content: 'You must provide accurate and current information when '
                  'creating an account. You are responsible for maintaining '
                  'the confidentiality of your login credentials and for '
                  'activities performed through your account. Notify us '
                  'promptly if you suspect unauthorized account access. '
                  'You must not impersonate another person or create an '
                  'account using false information.',
            ),
            _TermsSection(
              title: '4. Property Listings',
              content: 'Users who publish property listings must ensure that '
                  'the information is accurate, current and not misleading. '
                  'You must have the legal authority or appropriate '
                  'permission to publish the property information, images '
                  'and documents you submit. You must not publish fake, '
                  'fraudulent, duplicate or unauthorized listings.',
            ),
            _TermsSection(
              title: '5. Property Verification',
              content:
                  'Indo Estate may provide property verification or document '
                  'review features. Any verification result is limited to '
                  'the checks actually performed by the platform. Unless '
                  'expressly confirmed in writing, verification does not '
                  'constitute a legal title certificate, ownership '
                  'guarantee, government approval or guarantee that a '
                  'property is free from disputes, loans or claims. Users '
                  'should independently verify property documents and '
                  'seek qualified legal advice before completing a '
                  'transaction.',
            ),
            _TermsSection(
              title: '6. Buyer and Seller Responsibilities',
              content: 'Buyers should independently inspect properties, verify '
                  'ownership and documents, confirm prices and terms, and '
                  'complete appropriate legal checks before making a '
                  'payment or signing an agreement. Sellers must provide '
                  'truthful property information and respond honestly to '
                  'enquiries. Users are responsible for their own '
                  'communications, negotiations and transactions.',
            ),
            _TermsSection(
              title: '7. Prohibited Activities',
              content: 'You must not use Indo Estate to:\n'
                  '• Publish false or misleading property information.\n'
                  '• Commit fraud or impersonate another person.\n'
                  '• Upload unlawful, harmful or infringing content.\n'
                  '• Harass, threaten or abuse other users.\n'
                  '• Collect another user’s information without permission.\n'
                  '• Interfere with the security or operation of the platform.\n'
                  '• Use the platform for any unlawful purpose.',
            ),
            _TermsSection(
              title: '8. User Content',
              content: 'You retain responsibility for the content you upload, '
                  'including property descriptions, photographs, videos '
                  'and documents. By submitting content, you grant Indo '
                  'Estate permission to host, store, display and process '
                  'that content as reasonably necessary to operate the '
                  'services and provide the features you request. You '
                  'must have the rights and permissions required to '
                  'submit that content.',
            ),
            _TermsSection(
              title: '9. Payments and Transactions',
              content: 'Unless a specific payment feature is expressly offered '
                  'by Indo Estate, property prices, deposits, brokerage, '
                  'fees and transaction payments are matters between the '
                  'relevant users and service providers. Users should '
                  'verify payment instructions and never transfer money '
                  'based solely on an unverified message or listing. '
                  'Any payment-related terms for a specific service will '
                  'be presented separately where applicable.',
            ),
            _TermsSection(
              title: '10. Third-Party Services',
              content: 'The application may contain or rely on third-party '
                  'services, websites, maps, authentication systems or '
                  'payment providers. Their services may be governed by '
                  'separate terms and privacy policies. Indo Estate is '
                  'not responsible for third-party services beyond the '
                  'responsibilities imposed by applicable law.',
            ),
            _TermsSection(
              title: '11. Suspension and Termination',
              content: 'We may restrict, suspend or terminate access to an '
                  'account if we reasonably believe that the user has '
                  'violated these terms, submitted fraudulent content, '
                  'misused the platform or created a security or legal '
                  'risk. Where appropriate and legally permitted, we may '
                  'provide notice and an opportunity to address the issue.',
            ),
            _TermsSection(
              title: '12. Service Availability',
              content: 'We aim to keep Indo Estate available and functioning '
                  'properly. However, we do not guarantee uninterrupted '
                  'or error-free service. Features may be changed, '
                  'temporarily unavailable or discontinued for maintenance, '
                  'security, operational or business reasons.',
            ),
            _TermsSection(
              title: '13. Limitation of Responsibility',
              content: 'To the extent permitted by applicable law, Indo Estate '
                  'is not responsible for the accuracy of user-submitted '
                  'listings, independent user conduct, property disputes '
                  'or agreements made directly between users. Nothing '
                  'in these terms excludes any liability that cannot '
                  'lawfully be excluded.',
            ),
            _TermsSection(
              title: '14. Changes to These Terms',
              content: 'We may update these Terms & Conditions from time to '
                  'time. Updated terms will be published with a revised '
                  'date. Continued use of the platform after an update '
                  'takes effect constitutes acceptance where permitted '
                  'by applicable law.',
            ),
            _TermsSection(
              title: '15. Governing Law',
              content:
                  'These terms are subject to the applicable laws of India. '
                  'Any disputes will be handled by the courts or other '
                  'authorities having jurisdiction under applicable law.',
            ),
            _TermsSection(
              title: '16. Contact Us',
              content: 'Platform: Indo Estate\n'
                  'Email: indocampasoffice01@gmail.com\n'
                  'Website: https://indocampas.com',
            ),
            SizedBox(height: 20),
            Text(
              'By continuing to use Indo Estate, you agree to comply '
              'with these Terms & Conditions.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TermsSection extends StatelessWidget {
  final String title;
  final String content;

  const _TermsSection({
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }
}
