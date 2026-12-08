import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

class AccountDeletionScreen extends StatelessWidget {
  const AccountDeletionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Account Deletion',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            Icon(
              Icons.delete_forever_outlined,
              size: 48,
              color: Colors.redAccent,
            ),
            SizedBox(height: 16),
            Text(
              'Account Deletion & Data Removal',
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
            _DeletionSection(
              title: '1. Your Right to Request Deletion',
              content: 'You may request deletion of your Indo Estate account '
                  'and associated personal information. We will process '
                  'your request in accordance with applicable laws and '
                  'our Privacy Policy.',
            ),
            _DeletionSection(
              title: '2. How to Request Account Deletion',
              content: 'To request deletion, contact our support team using '
                  'the official support email or account deletion webpage '
                  'provided by Indo Estate. Include the email address or '
                  'phone number associated with your account so that we '
                  'can verify your request.',
            ),
            _DeletionSection(
              title: '3. What Happens After Your Request',
              content: 'We may verify your identity before processing the '
                  'request. Once verified, we will process account '
                  'deletion and remove or anonymise associated personal '
                  'data where required by applicable law.',
            ),
            _DeletionSection(
              title: '4. Data That May Be Retained',
              content: 'Certain information may need to be retained where '
                  'required or permitted by law, including information '
                  'relating to legal obligations, fraud prevention, '
                  'disputes, security, or financial records. Any retained '
                  'information will be handled in accordance with our '
                  'Privacy Policy and applicable law.',
            ),
            _DeletionSection(
              title: '5. Property Listings and Related Information',
              content: 'Deleting your account may affect property listings, '
                  'saved properties, saved searches, messages, and other '
                  'account-related information. Information involving '
                  'other users or legal and transaction records may be '
                  'handled separately where necessary.',
            ),
            _DeletionSection(
              title: '6. Deletion Is Different from Logging Out',
              content: 'Logging out or uninstalling the Indo Estate app does '
                  'not delete your account or personal information. You '
                  'must submit an account deletion request to initiate '
                  'the process.',
            ),
            _DeletionSection(
              title: '7. Contact Us',
              content: 'For account deletion assistance, contact:\n\n'
                  'Email: indocampasoffice01@gmail.com\n'
                  'Website: YOUR_ACCOUNT_DELETION_URL\n\n'
                  'Replace these placeholders with your official support '
                  'details before publishing this page.',
            ),
            SizedBox(height: 24),
            Text(
              'Indo Estate reserves the right to verify deletion requests '
              'and retain information where legally required.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeletionSection extends StatelessWidget {
  final String title;
  final String content;

  const _DeletionSection({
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
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
