import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Privacy Policy',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            Text(
              'Indo Estate – Privacy Policy',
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
            _PolicySection(
              title: '1. Introduction',
              content: 'Welcome to Indo Estate. Indo Estate is a real estate '
                  'platform that helps users discover properties, publish '
                  'property listings, and connect with buyers and sellers. '
                  'We respect your privacy and are committed to protecting '
                  'your personal information.',
            ),
            _PolicySection(
              title: '2. Information We Collect',
              content:
                  'Depending on how you use the application, we may collect '
                  'your name, email address, mobile number, account details, '
                  'profile photograph, property information, photographs, '
                  'videos, location information, verification documents, '
                  'device information, notification tokens, enquiries, '
                  'saved properties and support requests.',
            ),
            _PolicySection(
              title: '3. How We Use Your Information',
              content: 'We use information to create and manage accounts, '
                  'authenticate users, publish property listings, connect '
                  'buyers and sellers, process property verification, '
                  'send notifications, provide support, prevent fraud, '
                  'improve the application and meet legal obligations.',
            ),
            _PolicySection(
              title: '4. Property Listings and Public Information',
              content: 'Information you submit for a public property listing '
                  'may be visible to other users. This may include property '
                  'descriptions, photographs, location details and prices. '
                  'Do not include confidential personal information in '
                  'public listing fields. Verification documents must be '
                  'protected and must not be displayed publicly.',
            ),
            _PolicySection(
              title: '5. Sharing of Information',
              content: 'Indo Estate does not sell users’ personal information. '
                  'Information may be shared with other users when you '
                  'publish it, with trusted service providers needed to '
                  'operate the platform, or when required for security, '
                  'legal compliance or purposes to which you have consented.',
            ),
            _PolicySection(
              title: '6. Location Information',
              content: 'With your permission, the application may access your '
                  'device location to help you discover nearby properties '
                  'or identify property locations. You can manage location '
                  'permissions through your device settings.',
            ),
            _PolicySection(
              title: '7. Notifications',
              content: 'We may send notifications about account activity, '
                  'property enquiries, saved searches, property alerts '
                  'and important service updates. You can manage '
                  'notification permissions through your device settings '
                  'and available application controls.',
            ),
            _PolicySection(
              title: '8. Data Storage and Security',
              content: 'We use appropriate technical and organizational '
                  'safeguards intended to protect personal information '
                  'against unauthorized access, disclosure, alteration, '
                  'loss or misuse. However, no electronic storage or '
                  'transmission method is completely secure.',
            ),
            _PolicySection(
              title: '9. Data Retention',
              content: 'We retain personal information only for as long as '
                  'reasonably necessary to provide our services, maintain '
                  'accounts, resolve disputes, meet legal obligations '
                  'and protect the platform. Information no longer needed '
                  'will be deleted or anonymized where appropriate, '
                  'subject to legal retention requirements.',
            ),
            _PolicySection(
              title: '10. Account Deletion and Privacy Rights',
              content: 'You may request deletion of your Indo Estate account '
                  'and associated personal information through the '
                  'application or the external account deletion process '
                  'provided by Indo Estate. Requests will be verified '
                  'and processed subject to applicable legal retention '
                  'requirements. You may also contact us to request '
                  'access to or correction of your personal information.',
            ),
            _PolicySection(
              title: '11. Children’s Privacy',
              content: 'Indo Estate is not intended for children below the '
                  'minimum age permitted to use the service under '
                  'applicable law. We do not knowingly collect children’s '
                  'personal information in violation of applicable law.',
            ),
            _PolicySection(
              title: '12. Third-Party Services',
              content: 'The application may use third-party services for '
                  'authentication, maps, notifications, hosting, analytics '
                  'or media storage. These providers may process '
                  'information under their own privacy policies.',
            ),
            _PolicySection(
              title: '13. Changes to This Privacy Policy',
              content: 'We may update this Privacy Policy when our services, '
                  'technology or legal requirements change. The updated '
                  'version will be published with a revised update date.',
            ),
            _PolicySection(
              title: '14. Contact Us',
              content: 'Platform: Indo Estate\n'
                  'Privacy Contact Email: indocampasoffice01@gmail.com\n'
                  'Website: https://indocampas.com',
            ),
            SizedBox(height: 20),
            Text(
              'Please contact Indo Estate if you have questions about '
              'this Privacy Policy or the handling of your personal data.',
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

class _PolicySection extends StatelessWidget {
  final String title;
  final String content;

  const _PolicySection({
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
