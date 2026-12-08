import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/input_sheet.dart';
import '../../../core/utils/login_guard.dart';
import '../data/mock_enquiries.dart';
import '../models/enquiry.dart';

enum _EnquiryFilter { all, newOnes, responded }

class EnquiriesTab extends ConsumerStatefulWidget {
  const EnquiriesTab({super.key});

  @override
  ConsumerState<EnquiriesTab> createState() => _EnquiriesTabState();
}

class _EnquiriesTabState extends ConsumerState<EnquiriesTab> {
  _EnquiryFilter _filter = _EnquiryFilter.all;

  bool _matches(Enquiry e) {
    switch (_filter) {
      case _EnquiryFilter.all:
        return true;
      case _EnquiryFilter.newOnes:
        return !e.responded;
      case _EnquiryFilter.responded:
        return e.responded;
    }
  }

  String _label(_EnquiryFilter f) {
    switch (f) {
      case _EnquiryFilter.all:
        return 'All';
      case _EnquiryFilter.newOnes:
        return 'New';
      case _EnquiryFilter.responded:
        return 'Responded';
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(mockEnquiriesProvider);
    final visible = all.where(_matches).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              'Enquiries',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontSize: 22),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _EnquiryFilter.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final f = _EnquiryFilter.values[i];
                final selected = f == _filter;
                return ChoiceChip(
                  label: Text(_label(f)),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.royalBlue,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _filter = f),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: visible.isEmpty
                ? const Center(
                    child: Text(
                      'No enquiries here yet.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    itemCount: visible.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final e = visible[i];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppColors.skyBlue,
                              child: Text(
                                e.buyerName.substring(0, 1),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.royalBlue,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.buyerName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    e.message,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  Text(
                                    e.timeAgo,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            e.responded
                                ? const Text(
                                    'Replied',
                                    style: TextStyle(
                                      color: AppColors.green,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  )
                                : FilledButton(
                                    onPressed: () async {
                                      if (!ensureLoggedIn(context, ref,
                                          action: 'reply to buyer enquiries')) {
                                        return;
                                      }
                                      final reply = await showInputSheet(
                                        context,
                                        title: 'Reply to ${e.buyerName}',
                                        hint: 'Type your reply',
                                        buttonLabel: 'Send reply',
                                      );
                                      if (reply == null) return;
                                      ref
                                          .read(mockEnquiriesProvider.notifier)
                                          .markResponded(e.id);
                                    },
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(64, 36),
                                    ),
                                    child: const Text('Reply'),
                                  ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
