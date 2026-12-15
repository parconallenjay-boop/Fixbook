import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../core/app_theme.dart';
import '../../core/session_controller.dart';
import '../../core/widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.session});

  final SessionController session;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _data;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await widget.session.api.get('/dashboard');
      if (mounted) {
        setState(() => _data = Map<String, dynamic>.from(response as Map));
      }
    } catch (error) {
      if (mounted) setState(() => _error = readableError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.session.user!;
    final data = _data;
    final summary = data == null
        ? const <String, dynamic>{}
        : Map<String, dynamic>.from(data['summary'] as Map);
    final bookings = data == null
        ? <Map<String, dynamic>>[]
        : _asMapList(data['bookings']);
    final reviews = data == null
        ? <Map<String, dynamic>>[]
        : _asMapList(data['recent_reviews']);

    return Scaffold(
      appBar: AppBar(
        title: const BrandMark(compact: true),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh dashboard',
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
          children: [
            const Eyebrow('Provider workspace'),
            const SizedBox(height: 7),
            Text(
              'Hello, ${user['name']?.toString().split(' ').first ?? 'there'}.',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            const Text('Here’s an overview of your service requests.'),
            if (_error != null) ...[
              const SizedBox(height: 16),
              _ErrorPanel(message: _error!, onRetry: _load),
            ],
            if (_loading && data == null)
              const Padding(
                padding: EdgeInsets.all(36),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (data != null) ...[
              const SizedBox(height: 22),
              _ProviderSummary(user: user),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: 'Total bookings',
                      value: '${summary['total_bookings'] ?? 0}',
                      foot: 'All requests',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      label: 'Pending',
                      value: '${summary['pending_bookings'] ?? 0}',
                      foot: 'Awaiting an update',
                      warning: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      label: 'Completed',
                      value: '${summary['completed_bookings'] ?? 0}',
                      foot: 'Finished appointments',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppTheme.warning.withValues(alpha: .1),
                        ),
                        child: const Icon(
                          Icons.star_rounded,
                          color: AppTheme.warning,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Customer rating'),
                            const SizedBox(height: 3),
                            Text(
                              data['provider_rating']?.toString() ??
                                  'No ratings yet',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.verified_outlined, color: AppTheme.aqua),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Text(
                'Recent requests',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (bookings.isEmpty)
                const EmptyState(
                  title: 'No jobs to show',
                  message:
                      'New customer requests will appear on your dashboard.',
                  icon: Icons.calendar_month_outlined,
                )
              else
                ...bookings.map((booking) {
                  final date = DateTime.tryParse(
                    booking['appointment_date']?.toString() ?? '',
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 6,
                        ),
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.panelLight,
                          child: Icon(
                            Icons.person_outline_rounded,
                            color: AppTheme.aqua,
                          ),
                        ),
                        title: Text(
                          booking['customer_name']?.toString() ?? 'Customer',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${booking['service']} · ${date == null ? '' : DateFormat('MMM d').format(date)} ${booking['appointment_time'] ?? ''}',
                        ),
                        trailing: _SmallStatus(
                          status: booking['status']?.toString() ?? 'pending',
                        ),
                      ),
                    ),
                  );
                }),
              if (reviews.isNotEmpty) ...[
                const SizedBox(height: 19),
                Text(
                  'Latest feedback',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ...reviews.map(
                  (review) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: AppTheme.warning,
                                  size: 19,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${review['rating']}/5',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  review['customer_email']?.toString() ?? '',
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(review['feedback']?.toString() ?? ''),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ProviderSummary extends StatelessWidget {
  const _ProviderSummary({required this.user});

  final Map<String, dynamic> user;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: const BoxDecoration(
      color: AppTheme.panel,
      border: Border.fromBorderSide(BorderSide(color: AppTheme.line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('Your provider profile'),
        _ProfileDetail(
          label: 'Working experience',
          value: user['credentials']?.toString(),
        ),
        _ProfileDetail(
          label: 'Current address',
          value: user['address']?.toString(),
        ),
        _ProfileDetail(
          label: 'Contact number',
          value: user['phone']?.toString(),
        ),
      ],
    ),
  );
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 7),
    child: RichText(
      text: TextSpan(
        style: const TextStyle(color: Color(0xFFC2D2CE), fontSize: 11),
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(
              color: AppTheme.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(
            text: value == null || value!.isEmpty ? 'Not added yet' : value,
          ),
        ],
      ),
    ),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.foot,
    this.warning = false,
  });

  final String label;
  final String value;
  final String foot;
  final bool warning;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 103),
    padding: const EdgeInsets.all(11),
    decoration: const BoxDecoration(
      color: AppTheme.panel,
      border: Border.fromBorderSide(BorderSide(color: AppTheme.line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppTheme.muted,
            fontSize: 8,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            color: warning ? AppTheme.warning : AppTheme.aqua,
            fontSize: 26,
            fontWeight: FontWeight.w500,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          foot,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppTheme.muted, fontSize: 9),
        ),
      ],
    ),
  );
}

class _SmallStatus extends StatelessWidget {
  const _SmallStatus({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = status == 'completed' || status == 'accepted'
        ? AppTheme.aqua
        : AppTheme.warning;
    return Text(
      status[0].toUpperCase() + status.substring(1),
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}

List<Map<String, dynamic>> _asMapList(dynamic value) {
  if (value is! List) return [];
  return value.map((item) => Map<String, dynamic>.from(item as Map)).toList();
}
