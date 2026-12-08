import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_api_repository.dart';
import '../widgets/admin_widgets.dart';

class PurchasesPage extends ConsumerStatefulWidget {
  const PurchasesPage({super.key});

  @override
  ConsumerState<PurchasesPage> createState() => _PurchasesPageState();
}

class _PurchasesPageState extends ConsumerState<PurchasesPage> {
  List<Map<String, dynamic>> _purchases = [];

  bool _loading = true;
  String? _error;

  final TextEditingController _searchController = TextEditingController();

  String _selectedStatus = 'ALL';

  static const List<String> _purchaseStatuses = [
    'INITIATED',
    'ENQUIRY_SENT',
    'SELLER_CONTACTED',
    'SITE_VISIT_SCHEDULED',
    'SITE_VISIT_COMPLETED',
    'OFFER_SUBMITTED',
    'OFFER_ACCEPTED',
    'DUE_DILIGENCE',
    'AGREEMENT_PROCESS',
    'PAYMENT_PROCESS',
    'REGISTRATION_PROCESS',
    'PURCHASE_COMPLETED',
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadPurchases);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? Colors.red.shade700 : adminGreen,
        ),
      );
  }

  Future<void> _loadPurchases() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await ref.read(adminApiRepositoryProvider).purchases();

      if (!mounted) return;

      setState(() {
        _purchases = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  String _value(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;

    final result = value.toString().trim();
    return result.isEmpty ? fallback : result;
  }

  String _normaliseStatus(dynamic value) {
    return _value(value, fallback: 'INITIATED')
        .toUpperCase()
        .replaceAll(' ', '_')
        .replaceAll('-', '_');
  }

  String _displayStatus(dynamic value) {
    return _normaliseStatus(value)
        .replaceAll('_', ' ')
        .toLowerCase()
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    final text = value.toString().trim();
    if (text.isEmpty) return null;

    final parsed = DateTime.tryParse(text);
    if (parsed != null) return parsed;

    final parts = text.split('/');

    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);

      if (day != null && month != null && year != null) {
        try {
          return DateTime(year, month, day);
        } catch (_) {
          return null;
        }
      }
    }

    return null;
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Date unavailable';
    }

    final date = _parseDate(value);
    if (date == null) return value.toString();

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  String _formatAmount(dynamic value) {
    if (value == null) return 'Not available';

    final amount = num.tryParse(value.toString());
    if (amount == null) return value.toString();

    final negative = amount < 0;
    final absoluteAmount = amount.abs();

    final wholePart = absoluteAmount.toInt();
    final decimalPart = absoluteAmount - wholePart;

    final digits = wholePart.toString();
    String formatted;

    if (digits.length <= 3) {
      formatted = digits;
    } else {
      final lastThree = digits.substring(digits.length - 3);
      final remaining = digits.substring(0, digits.length - 3);

      final groups = <String>[];

      for (int i = remaining.length; i > 0; i -= 2) {
        final start = i - 2 < 0 ? 0 : i - 2;
        groups.insert(0, remaining.substring(start, i));
      }

      formatted = '${groups.join(',')},$lastThree';
    }

    final decimal = decimalPart > 0
        ? '.${(decimalPart * 100).round().toString().padLeft(2, '0')}'
        : '';

    return '${negative ? '-' : ''}₹$formatted$decimal';
  }

  num _amountOf(Map<String, dynamic> purchase) {
    return num.tryParse('${purchase['amount'] ?? 0}') ?? 0;
  }

  String _buyerName(Map<String, dynamic> purchase) {
    return _value(
      purchase['userName'] ?? purchase['fullName'] ?? purchase['name'],
      fallback: 'Name not available',
    );
  }

  String _buyerPhone(Map<String, dynamic> purchase) {
    return _value(
      purchase['userMobile'] ??
          purchase['mobile'] ??
          purchase['phoneNumber'] ??
          purchase['phone'],
      fallback: 'Phone not available',
    );
  }

  String _buyerEmail(Map<String, dynamic> purchase) {
    return _value(
      purchase['userEmail'],
      fallback: 'Email not available',
    );
  }

  List<String> get _availableStatuses {
    final statuses = _purchases
        .map((purchase) => _normaliseStatus(purchase['status']))
        .toSet()
        .toList()
      ..sort();

    return statuses;
  }

  List<Map<String, dynamic>> get _filteredPurchases {
    final query = _searchController.text.trim().toLowerCase();

    return _purchases.where((purchase) {
      final property = _value(purchase['propertyTitle']).toLowerCase();
      final propertyId = _value(purchase['propertyId']).toLowerCase();
      final buyerName = _buyerName(purchase).toLowerCase();
      final buyerPhone = _buyerPhone(purchase).toLowerCase();
      final buyerEmail = _buyerEmail(purchase).toLowerCase();
      final message = _value(purchase['message']).toLowerCase();

      final matchesSearch = query.isEmpty ||
          property.contains(query) ||
          propertyId.contains(query) ||
          buyerName.contains(query) ||
          buyerPhone.contains(query) ||
          buyerEmail.contains(query) ||
          message.contains(query);

      final matchesStatus = _selectedStatus == 'ALL' ||
          _normaliseStatus(purchase['status']) == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  Future<void> _editPurchase(
    Map<String, dynamic> purchase,
  ) async {
    final id = _value(purchase['id']);

    if (id.isEmpty) {
      _showMessage('Purchase ID is missing.', error: true);
      return;
    }

    final amountController = TextEditingController(
      text: _value(purchase['amount']),
    );

    final messageController = TextEditingController(
      text: _value(purchase['message']),
    );

    final remarksController = TextEditingController(
      text: _value(purchase['adminRemarks']),
    );

    String selectedStatus = _normaliseStatus(purchase['status']);

    if (!_purchaseStatuses.contains(selectedStatus)) {
      selectedStatus = 'INITIATED';
    }

    bool saving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit purchase'),
              content: SizedBox(
                width: 430,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Offer amount (₹)',
                          prefixIcon: Icon(Icons.currency_rupee),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: selectedStatus,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Purchase status',
                          border: OutlineInputBorder(),
                        ),
                        items: _purchaseStatuses.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(
                              _displayStatus(status),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: saving
                            ? null
                            : (value) {
                                if (value == null) return;

                                setDialogState(() {
                                  selectedStatus = value;
                                });
                              },
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: messageController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Buyer message',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: remarksController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Admin remarks',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: saving
                      ? null
                      : () async {
                          final amount =
                              int.tryParse(amountController.text.trim());

                          if (amount == null || amount < 1) {
                            _showMessage(
                              'Enter a valid offer amount.',
                              error: true,
                            );
                            return;
                          }

                          setDialogState(() => saving = true);

                          try {
                            final body = <String, dynamic>{
                              'propertyId': purchase['propertyId'],
                              'propertyTitle': purchase['propertyTitle'],
                              'amount': amount,
                              'message': messageController.text.trim(),
                              'status': selectedStatus,
                              'adminRemarks': remarksController.text.trim(),
                            };

                            await ref
                                .read(adminApiRepositoryProvider)
                                .updatePurchase(id, body);

                            if (!mounted) return;

                            Navigator.pop(dialogContext);
                            _showMessage('Purchase updated successfully.');

                            await _loadPurchases();
                          } catch (e) {
                            setDialogState(() => saving = false);

                            _showMessage(
                              'Unable to update purchase: $e',
                              error: true,
                            );
                          }
                        },
                  icon: saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(saving ? 'Saving...' : 'Save changes'),
                ),
              ],
            );
          },
        );
      },
    );

    amountController.dispose();
    messageController.dispose();
    remarksController.dispose();
  }

  Future<void> _deletePurchase(
    Map<String, dynamic> purchase,
  ) async {
    final id = _value(purchase['id']);

    if (id.isEmpty) {
      _showMessage('Purchase ID is missing.', error: true);
      return;
    }

    final property = _value(
      purchase['propertyTitle'],
      fallback: 'this purchase',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete purchase?'),
          content: Text(
            'Are you sure you want to delete the purchase record for '
            '"$property"? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref.read(adminApiRepositoryProvider).deletePurchase(id);

      if (!mounted) return;

      _showMessage('Purchase deleted successfully.');
      await _loadPurchases();
    } catch (e) {
      _showMessage(
        'Unable to delete purchase: $e',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount = _purchases.fold<num>(
      0,
      (total, purchase) => total + _amountOf(purchase),
    );

    final initiatedCount = _purchases
        .where(
          (p) => _normaliseStatus(p['status']) == 'INITIATED',
        )
        .length;

    final filtered = _filteredPurchases;

    return AdminPageFrame(
      children: [
        AdminPageHeading(
          title: 'Purchase management',
          subtitle:
              'View buyer contact details, manage offers and track purchase progress.',
          action: IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _loadPurchases,
            icon: const Icon(Icons.refresh),
          ),
        ),
        const SizedBox(height: 16),
        AdminResponsiveGrid(
          maxColumns: 3,
          children: [
            AdminMetricCard(
              title: 'Total purchases',
              value: '${_purchases.length}',
              icon: Icons.handshake,
            ),
            AdminMetricCard(
              title: 'Total offer value',
              value: _formatAmount(totalAmount),
              icon: Icons.currency_rupee,
              color: adminGreen,
            ),
            AdminMetricCard(
              title: 'Initiated',
              value: '$initiatedCount',
              icon: Icons.pending_actions,
              color: const Color(0xFFE18A24),
            ),
          ],
        ),
        const SizedBox(height: 18),
        AdminPanel(
          title: 'Purchase records',
          subtitle: '${filtered.length} of ${_purchases.length} records',
          child: Column(
            children: [
              _buildFilters(),
              const SizedBox(height: 16),
              _buildContent(filtered),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    final statuses = _availableStatuses;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;

        final searchField = TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search buyer name, phone, email or property',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close),
                  ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        );

        final statusDropdown = DropdownButtonFormField<String>(
          initialValue: _selectedStatus,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Purchase status',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          items: [
            const DropdownMenuItem(
              value: 'ALL',
              child: Text('All statuses'),
            ),
            ...statuses.map(
              (status) => DropdownMenuItem(
                value: status,
                child: Text(_displayStatus(status)),
              ),
            ),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() => _selectedStatus = value);
          },
        );

        if (isWide) {
          return Row(
            children: [
              Expanded(flex: 3, child: searchField),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: statusDropdown),
            ],
          );
        }

        return Column(
          children: [
            searchField,
            const SizedBox(height: 12),
            statusDropdown,
          ],
        );
      },
    );
  }

  Widget _buildContent(
    List<Map<String, dynamic>> purchases,
  ) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(35),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Column(
        children: [
          AdminEmptyState(
            title: 'Unable to load purchases',
            message: _error!,
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _loadPurchases,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    }

    if (_purchases.isEmpty) {
      return const AdminEmptyState(
        title: 'No purchases found',
        message: 'Purchase requests submitted by app users will appear here.',
      );
    }

    if (purchases.isEmpty) {
      return const AdminEmptyState(
        title: 'No matching purchases',
        message: 'Try changing your search text or selected status.',
      );
    }

    return Column(
      children: purchases.map(_buildPurchaseCard).toList(),
    );
  }

  Widget _buildPurchaseCard(
    Map<String, dynamic> purchase,
  ) {
    final property = _value(
      purchase['propertyTitle'],
      fallback: 'Property unavailable',
    );

    final propertyId = _value(purchase['propertyId']);
    final buyerName = _buyerName(purchase);
    final buyerPhone = _buyerPhone(purchase);
    final buyerEmail = _buyerEmail(purchase);

    final message = _value(purchase['message']);
    final status = _displayStatus(purchase['status']);
    final amount = _formatAmount(purchase['amount']);
    final date = _formatDate(purchase['createdAt']);
    final purchaseId = _value(purchase['id']);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(color: adminBorder),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFEAF0FF),
                child: Icon(
                  Icons.handshake,
                  color: adminBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Buyer: $buyerName',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Offer amount: $amount',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: adminGreen,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: AdminStatus(status)),
            ],
          ),
          const Divider(height: 24),
          _detailRow(
            Icons.person_outline,
            'Buyer name',
            buyerName,
          ),
          _detailRow(
            Icons.phone_outlined,
            'Phone number',
            buyerPhone,
          ),
          _detailRow(
            Icons.email_outlined,
            'Email',
            buyerEmail,
          ),
          _detailRow(
            Icons.calendar_today,
            'Submitted',
            date,
          ),
          if (purchaseId.isNotEmpty)
            _detailRow(
              Icons.receipt_long,
              'Purchase ID',
              purchaseId,
            ),
          if (propertyId.isNotEmpty)
            _detailRow(
              Icons.home_work,
              'Property ID',
              propertyId,
            ),
          if (message.isNotEmpty)
            _detailRow(
              Icons.message_outlined,
              'Buyer message',
              message,
            ),
          const SizedBox(height: 12),
          const Divider(),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _loading ? null : () => _editPurchase(purchase),
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Edit'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.shade300),
                ),
                onPressed: _loading ? null : () => _deletePurchase(purchase),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 17,
                ),
                label: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 15,
            color: Colors.grey,
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 105,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
