import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_api_repository.dart';
import '../utils/csv_export.dart';
import '../widgets/admin_widgets.dart';

class SiteVisitsPage extends ConsumerStatefulWidget {
  const SiteVisitsPage({super.key});

  @override
  ConsumerState<SiteVisitsPage> createState() => _SiteVisitsPageState();
}

class _SiteVisitsPageState extends ConsumerState<SiteVisitsPage> {
  final TextEditingController _search = TextEditingController();

  List<Map<String, dynamic>> _visits = [];

  bool _loading = true;
  bool _deleting = false;
  String? _error;
  String _status = 'All statuses';

  static const List<String> _statuses = [
    'All statuses',
    'REQUESTED',
    'SCHEDULED',
    'CONFIRMED',
    'COMPLETED',
    'CANCELLED',
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadVisits);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadVisits() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await ref.read(adminApiRepositoryProvider).siteVisits();

      if (!mounted) return;

      setState(() {
        _visits = result;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : adminGreen,
      ),
    );
  }

  Future<bool> _confirmDelete({
    required String title,
    required String message,
    required String confirmText,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmText),
          ),
        ],
      ),
    );

    return result == true;
  }

  Future<void> _deleteVisit(Map<String, dynamic> visit) async {
    final id = (visit['id'] ?? '').toString().trim();

    if (id.isEmpty || _deleting) {
      _showMessage('Unable to delete: visit ID is missing.', error: true);
      return;
    }

    final confirmed = await _confirmDelete(
      title: 'Delete site visit?',
      message: 'Are you sure you want to delete this site visit for '
          '"${visit['propertyTitle'] ?? 'this property'}"? '
          'This action cannot be undone.',
      confirmText: 'Delete',
    );

    if (!confirmed || !mounted) return;

    setState(() => _deleting = true);

    try {
      await ref.read(adminApiRepositoryProvider).deleteSiteVisit(id);

      if (!mounted) return;

      setState(() {
        _visits.removeWhere(
          (item) => (item['id'] ?? '').toString() == id,
        );
        _deleting = false;
      });

      _showMessage('Site visit deleted successfully.');
    } catch (error) {
      if (!mounted) return;

      setState(() => _deleting = false);
      _showMessage('Unable to delete site visit: $error', error: true);
    }
  }

  Future<void> _deleteAllVisits() async {
    if (_visits.isEmpty || _deleting) return;

    final count = _visits.length;

    final confirmed = await _confirmDelete(
      title: 'Delete all site visits?',
      message: 'You are about to permanently delete all $count site visit '
          'records. This cannot be undone.',
      confirmText: 'Delete all',
    );

    if (!confirmed || !mounted) return;

    setState(() => _deleting = true);

    try {
      await ref.read(adminApiRepositoryProvider).deleteAllSiteVisits();

      if (!mounted) return;

      setState(() {
        _visits.clear();
        _deleting = false;
      });

      _showMessage('All site visit records deleted successfully.');
    } catch (error) {
      if (!mounted) return;

      setState(() => _deleting = false);
      _showMessage('Unable to delete site visits: $error', error: true);
    }
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return 'Date unavailable';
    }

    final date = DateTime.tryParse(value.toString());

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

  String _normaliseStatus(dynamic value) {
    return (value ?? 'REQUESTED')
        .toString()
        .trim()
        .toUpperCase()
        .replaceAll(' ', '_');
  }

  String _displayStatus(dynamic value) {
    final status = _normaliseStatus(value);

    return status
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

  int _count(String status) {
    return _visits
        .where((visit) => _normaliseStatus(visit['status']) == status)
        .length;
  }

  List<Map<String, dynamic>> get _filteredVisits {
    final query = _search.text.trim().toLowerCase();

    return _visits.where((visit) {
      final buyerName = (visit['userName'] ?? '').toString();
      final buyerEmail = (visit['userEmail'] ?? '').toString();
      final buyerMobile =
          (visit['userMobile'] ?? visit['phone'] ?? '').toString();
      final property = (visit['propertyTitle'] ?? '').toString();
      final propertyId = (visit['propertyId'] ?? '').toString();
      final message = (visit['message'] ?? '').toString();

      final matchesSearch = query.isEmpty ||
          buyerName.toLowerCase().contains(query) ||
          buyerEmail.toLowerCase().contains(query) ||
          buyerMobile.toLowerCase().contains(query) ||
          property.toLowerCase().contains(query) ||
          propertyId.toLowerCase().contains(query) ||
          message.toLowerCase().contains(query);

      final matchesStatus = _status == 'All statuses' ||
          _normaliseStatus(visit['status']) == _status;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _exportVisits(List<Map<String, dynamic>> visits) {
    final rows = <List<Object?>>[
      [
        'Visit ID',
        'Buyer Name',
        'Buyer Email',
        'Buyer Phone',
        'Property Title',
        'Property ID',
        'Requested Date',
        'Status',
        'Message',
      ],
      ...visits.map(
        (visit) => [
          visit['id'] ?? '',
          visit['userName'] ?? '',
          visit['userEmail'] ?? '',
          visit['userMobile'] ?? visit['phone'] ?? '',
          visit['propertyTitle'] ?? '',
          visit['propertyId'] ?? '',
          _formatDate(
            visit['requestedDate'] ?? visit['createdAt'],
          ),
          _displayStatus(visit['status']),
          visit['message'] ?? '',
        ],
      ),
    ];

    downloadAdminExcel(
      filename:
          'indo_estate_site_visits_${DateTime.now().millisecondsSinceEpoch}.csv',
      rows: rows,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredVisits;

    return AdminPageFrame(
      children: [
        AdminPageHeading(
          title: 'Site visits',
          subtitle:
              'View and manage site visit requests submitted through the Indo Estate app.',
          action: Wrap(
            spacing: 6,
            children: [
              IconButton(
                tooltip: 'Refresh',
                onPressed: _loading || _deleting ? null : _loadVisits,
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                tooltip: 'Delete all site visits',
                onPressed:
                    _visits.isEmpty || _deleting ? null : _deleteAllVisits,
                icon: const Icon(
                  Icons.delete_sweep_outlined,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
        if (_deleting) const LinearProgressIndicator(),
        const SizedBox(height: 16),
        AdminResponsiveGrid(
          maxColumns: 4,
          children: [
            AdminMetricCard(
              title: 'Total site visits',
              value: '${_visits.length}',
              icon: Icons.calendar_month,
            ),
            AdminMetricCard(
              title: 'Requested',
              value: '${_count('REQUESTED')}',
              icon: Icons.pending_actions,
              color: const Color(0xFFE18A24),
            ),
            AdminMetricCard(
              title: 'Confirmed',
              value: '${_count('CONFIRMED')}',
              icon: Icons.event_available,
              color: adminBlue,
            ),
            AdminMetricCard(
              title: 'Completed',
              value: '${_count('COMPLETED')}',
              icon: Icons.check_circle,
              color: adminGreen,
            ),
          ],
        ),
        const SizedBox(height: 18),
        AdminPanel(
          title: 'Search & filters',
          subtitle: 'Search buyer name, phone, email, property or message.',
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 290,
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search buyer, phone or property',
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                width: 180,
                child: DropdownButtonFormField<String>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Visit status',
                    isDense: true,
                  ),
                  items: _statuses
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(
                            status == 'All statuses'
                                ? status
                                : _displayStatus(status),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _status = value ?? 'All statuses';
                    });
                  },
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _search.clear();
                    _status = 'All statuses';
                  });
                },
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Clear'),
              ),
              FilledButton.tonalIcon(
                onPressed:
                    filtered.isEmpty ? null : () => _exportVisits(filtered),
                icon: const Icon(Icons.download),
                label: const Text('Export Excel'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AdminPanel(
          title: 'Site visit records',
          subtitle: '${filtered.length} matching records from the backend',
          child: _buildContent(filtered),
        ),
      ],
    );
  }

  Widget _buildContent(List<Map<String, dynamic>> visits) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(35),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return Column(
        children: [
          AdminEmptyState(
            title: 'Unable to load site visits',
            message: _error!,
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _loadVisits,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    }

    if (visits.isEmpty) {
      return const AdminEmptyState(
        title: 'No site visits found',
        message:
            'Try changing the search or status filter. New app requests will appear here.',
      );
    }

    return Column(
      children: visits.map(_buildVisitCard).toList(),
    );
  }

  Widget _buildVisitCard(Map<String, dynamic> visit) {
    final property =
        (visit['propertyTitle'] ?? 'Property unavailable').toString();

    final propertyId = (visit['propertyId'] ?? '').toString();

    final buyerName = (visit['userName'] ?? '').toString().trim();

    final buyerEmail = (visit['userEmail'] ?? 'Unknown user').toString();

    final buyerMobile =
        (visit['userMobile'] ?? visit['phone'] ?? '').toString().trim();

    final message = (visit['message'] ?? '').toString();

    final status = _displayStatus(visit['status']);

    final date = _formatDate(
      visit['requestedDate'] ?? visit['createdAt'],
    );

    final visitId = (visit['id'] ?? '').toString();

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          property,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 9),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.person_outline, size: 16, color: Colors.grey),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                buyerName.isNotEmpty ? buyerName : 'Name unavailable',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.email_outlined, size: 15, color: Colors.grey),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                buyerEmail,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.phone_outlined, size: 15, color: Colors.grey),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                buyerMobile.isNotEmpty
                    ? buyerMobile
                    : 'Phone number unavailable',
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          'Visit date: $date',
          style: const TextStyle(fontSize: 11),
        ),
        if (propertyId.isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(
            'Property ID: $propertyId',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
        ],
        if (visitId.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'Visit ID: $visitId',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
        ],
        if (message.isNotEmpty) ...[
          const Divider(height: 20),
          Text(
            'Message: $message',
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ],
    );

    final statusWidget = AdminStatus(status);

    final deleteButton = IconButton(
      tooltip: 'Delete this site visit',
      onPressed: _deleting ? null : () => _deleteVisit(visit),
      icon: const Icon(
        Icons.delete_outline,
        color: Colors.red,
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        border: Border.all(color: adminBorder),
        borderRadius: BorderRadius.circular(13),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 550;

          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFEAF0FF),
                      child: Icon(
                        Icons.calendar_month,
                        color: adminBlue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: details),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    statusWidget,
                    const SizedBox(width: 8),
                    deleteButton,
                  ],
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFEAF0FF),
                child: Icon(
                  Icons.calendar_month,
                  color: adminBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: details),
              const SizedBox(width: 8),
              Column(
                children: [
                  statusWidget,
                  deleteButton,
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
