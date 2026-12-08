import 'package:flutter/material.dart';
import 'package:indo_estate/core/network/api_client.dart';
import 'package:indo_estate/core/utils/number_format.dart';

class SaveSearchScreen extends StatefulWidget {
  const SaveSearchScreen({super.key});

  @override
  State<SaveSearchScreen> createState() => _SaveSearchScreenState();
}

class _SaveSearchScreenState extends State<SaveSearchScreen>
    with SingleTickerProviderStateMixin {
  final ApiClient _api = ApiClient();
  late final TabController _tabs = TabController(length: 2, vsync: this);
  List<Map<String, dynamic>> _saved = [];
  Map<String, dynamic>? _insights;
  bool _loadingSaved = true;
  bool _loadingInsights = false;
  String? _savedError;
  String? _insightsError;
  final _locality = TextEditingController();
  String _insightType = 'SALE';

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _locality.dispose();
    super.dispose();
  }

  Future<void> _loadSaved() async {
    setState(() {
      _loadingSaved = true;
      _savedError = null;
    });
    try {
      final rows = await _api.getListJson('/api/v1/saved-searches');
      if (mounted) {
        setState(() {
          _saved = rows;
          _loadingSaved = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _savedError = e.toString();
          _loadingSaved = false;
        });
      }
    }
  }

  Future<void> _editSearch({Map<String, dynamic>? existing}) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _SavedSearchDialog(existing: existing),
    );
    if (result == null) return;
    try {
      if (existing == null) {
        await _api.postJson('/api/v1/saved-searches', result);
      } else {
        await _api.putJson('/api/v1/saved-searches/${existing['id']}', result);
      }
      await _loadSaved();
      if (mounted) {
        _message(existing == null ? 'Search saved' : 'Search updated');
      }
    } catch (e) {
      if (mounted) _message(e.toString());
    }
  }

  Future<void> _toggleAlerts(Map<String, dynamic> row, bool enabled) async {
    final payload = _payloadFrom(row)..['alertsEnabled'] = enabled;
    try {
      await _api.putJson('/api/v1/saved-searches/${row['id']}', payload);
      await _loadSaved();
    } catch (e) {
      if (mounted) _message(e.toString());
    }
  }

  Map<String, dynamic> _payloadFrom(Map<String, dynamic> row) => {
        'name': row['name'] ?? 'My search',
        'listingType': row['listingType'] ?? 'SALE',
        'locality': row['locality'],
        'category': row['category'],
        'minPrice': row['minPrice'],
        'maxPrice': row['maxPrice'],
        'minAreaSqFt': row['minAreaSqFt'],
        'maxAreaSqFt': row['maxAreaSqFt'],
        'alertsEnabled': row['alertsEnabled'] ?? true,
      };

  Future<void> _deleteSearch(Map<String, dynamic> row) async {
    try {
      await _api.delete('/api/v1/saved-searches/${row['id']}');
      await _loadSaved();
    } catch (e) {
      if (mounted) _message(e.toString());
    }
  }

  Future<void> _loadInsights() async {
    final locality = _locality.text.trim();
    if (locality.isEmpty) {
      _message('Enter a locality first');
      return;
    }
    setState(() {
      _loadingInsights = true;
      _insightsError = null;
      _insights = null;
    });
    try {
      final query = Uri(queryParameters: {
        'locality': locality,
        'listingType': _insightType
      }).query;
      final result = await _api.getJson('/api/v1/market-insights?$query');
      if (mounted) {
        setState(() {
          _insights = result;
          _loadingInsights = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _insightsError = e.toString();
          _loadingInsights = false;
        });
      }
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Smart Property Tools'),
            bottom: TabBar(controller: _tabs, tabs: const [
              Tab(text: 'Saved searches'),
              Tab(text: 'Locality insights')
            ])),
        floatingActionButton: AnimatedBuilder(
            animation: _tabs,
            builder: (_, __) => _tabs.index == 0
                ? FloatingActionButton.extended(
                    onPressed: () => _editSearch(),
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Save search'))
                : const SizedBox.shrink()),
        body: TabBarView(
            controller: _tabs, children: [_savedSearches(), _marketInsights()]),
      );

  Widget _savedSearches() {
    if (_loadingSaved) return const Center(child: CircularProgressIndicator());
    if (_savedError != null) return _error(_savedError!, _loadSaved);
    if (_saved.isEmpty) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                  'No saved searches yet. Save a search to get notified when matching properties are published.',
                  textAlign: TextAlign.center)));
    }
    return RefreshIndicator(
        onRefresh: _loadSaved,
        child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _saved.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final row = _saved[i];
              final filters = [
                row['listingType'] == 'RENT' ? 'Rent' : 'Buy',
                row['locality'],
                row['category'],
                if (row['minPrice'] != null)
                  'Min ${formatRupees((row['minPrice'] as num).toInt())}',
                if (row['maxPrice'] != null)
                  'Max ${formatRupees((row['maxPrice'] as num).toInt())}'
              ].where((e) => e != null && e.toString().isNotEmpty).join(' • ');
              return Card(
                  child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Expanded(
                                  child: Text(
                                      (row['name'] ?? 'Saved search')
                                          .toString(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium)),
                              PopupMenuButton<String>(
                                  onSelected: (v) {
                                    if (v == 'edit') _editSearch(existing: row);
                                    if (v == 'delete') _deleteSearch(row);
                                  },
                                  itemBuilder: (_) => const [
                                        PopupMenuItem(
                                            value: 'edit', child: Text('Edit')),
                                        PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Delete'))
                                      ])
                            ]),
                            const SizedBox(height: 4),
                            Text(filters,
                                style: Theme.of(context).textTheme.bodySmall),
                            const Divider(height: 20),
                            Row(children: [
                              const Expanded(
                                  child: Text('Instant property alerts')),
                              Switch(
                                  value: row['alertsEnabled'] != false,
                                  onChanged: (v) => _toggleAlerts(row, v))
                            ]),
                          ])));
            }));
  }

  Widget _marketInsights() =>
      ListView(padding: const EdgeInsets.all(16), children: [
        Text('Explore asking prices in a locality',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        TextField(
            controller: _locality,
            decoration: const InputDecoration(
                labelText: 'Locality',
                hintText: 'e.g. Lawspet',
                border: OutlineInputBorder())),
        const SizedBox(height: 12),
        SegmentedButton<String>(segments: const [
          ButtonSegment(value: 'SALE', label: Text('Buy')),
          ButtonSegment(value: 'RENT', label: Text('Rent'))
        ], selected: {
          _insightType
        }, onSelectionChanged: (v) => setState(() => _insightType = v.first)),
        const SizedBox(height: 12),
        FilledButton.icon(
            onPressed: _loadingInsights ? null : _loadInsights,
            icon: const Icon(Icons.insights_outlined),
            label: const Text('Get locality insights')),
        if (_loadingInsights)
          const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator())),
        if (_insightsError != null) _error(_insightsError!, _loadInsights),
        if (_insights != null) _insightCard(_insights!),
      ]);

  Widget _insightCard(Map<String, dynamic> d) {
    final enough = d['sufficientData'] == true;
    Widget metric(String label, dynamic value) => Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(value == null ? '—' : formatRupees((value as num).toInt()),
              style: Theme.of(context).textTheme.titleMedium)
        ]));
    return Card(
        margin: const EdgeInsets.only(top: 18),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  '${d['locality']} • ${d['listingType'] == 'RENT' ? 'Rent' : 'Buy'}',
                  style: Theme.of(context).textTheme.titleLarge),
              Text(
                  '${d['sampleCount'] ?? 0} published/verified listings analysed'),
              const SizedBox(height: 14),
              if (enough) ...[
                Row(children: [
                  metric('Median asking price', d['medianAskingPrice']),
                  metric('Average asking price', d['averageAskingPrice'])
                ]),
                const SizedBox(height: 14),
                Row(children: [
                  metric('Median price / sq.ft.', d['medianPricePerSqFt']),
                  metric('Average price / sq.ft.', d['averagePricePerSqFt'])
                ]),
                const SizedBox(height: 12),
                Text(
                    'Range: ${formatRupees((d['lowestAskingPrice'] as num).toInt())} – ${formatRupees((d['highestAskingPrice'] as num).toInt())}'),
              ] else
                const Text(
                    'There are not enough matching listings to show reliable statistics.'),
              const SizedBox(height: 12),
              Text((d['note'] ?? '').toString(),
                  style: Theme.of(context).textTheme.bodySmall),
            ])));
  }

  Widget _error(String message, VoidCallback retry) => Center(
      child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: retry, child: const Text('Try again'))
          ])));
}

class _SavedSearchDialog extends StatefulWidget {
  const _SavedSearchDialog({this.existing});

  final Map<String, dynamic>? existing;

  @override
  State<_SavedSearchDialog> createState() => _SavedSearchDialogState();
}

class _SavedSearchDialogState extends State<_SavedSearchDialog> {
  late final name =
      TextEditingController(text: widget.existing?['name']?.toString() ?? '');
  late final locality = TextEditingController(
      text: widget.existing?['locality']?.toString() ?? '');
  late final category = TextEditingController(
      text: widget.existing?['category']?.toString() ?? '');
  late final minPrice = TextEditingController(
      text: widget.existing?['minPrice']?.toString() ?? '');
  late final maxPrice = TextEditingController(
      text: widget.existing?['maxPrice']?.toString() ?? '');
  String type = 'SALE';

  @override
  void initState() {
    super.initState();
    type = widget.existing?['listingType']?.toString() ?? 'SALE';
  }

  @override
  void dispose() {
    name.dispose();
    locality.dispose();
    category.dispose();
    minPrice.dispose();
    maxPrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(
            widget.existing == null ? 'Save this search' : 'Edit saved search'),
        content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Search name')),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
              value: type,
              decoration: const InputDecoration(labelText: 'Listing type'),
              items: const [
                DropdownMenuItem(value: 'SALE', child: Text('Buy')),
                DropdownMenuItem(value: 'RENT', child: Text('Rent'))
              ],
              onChanged: (v) => setState(() => type = v ?? 'SALE')),
          TextField(
              controller: locality,
              decoration:
                  const InputDecoration(labelText: 'Locality (optional)')),
          TextField(
              controller: category,
              decoration:
                  const InputDecoration(labelText: 'Category (optional)')),
          TextField(
              controller: minPrice,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Minimum price (₹)')),
          TextField(
              controller: maxPrice,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Maximum price (₹)')),
        ])),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) return;
                int? parse(String s) =>
                    s.trim().isEmpty ? null : int.tryParse(s.trim());
                final lo = parse(minPrice.text), hi = parse(maxPrice.text);
                if (lo != null && hi != null && lo > hi) return;
                Navigator.pop(context, {
                  'name': name.text.trim(),
                  'listingType': type,
                  'locality': locality.text.trim().isEmpty
                      ? null
                      : locality.text.trim(),
                  'category': category.text.trim().isEmpty
                      ? null
                      : category.text.trim(),
                  'minPrice': lo,
                  'maxPrice': hi,
                  'alertsEnabled': widget.existing?['alertsEnabled'] ?? true
                });
              },
              child: const Text('Save'))
        ],
      );
}
