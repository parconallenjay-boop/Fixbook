import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../core/app_theme.dart';
import '../../core/session_controller.dart';
import '../../core/widgets.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({
    super.key,
    required this.session,
    required this.onChanged,
  });

  final SessionController session;
  final VoidCallback onChanged;

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  List<Map<String, dynamic>> _bookings = [];
  String? _error;
  bool _loading = true;

  bool get _isProvider => widget.session.user?['role'] == 'provider';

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
      final response = await widget.session.api.get('/bookings');
      if (mounted) {
        setState(() {
          _bookings = (response as List)
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = readableError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateStatus(
    Map<String, dynamic> booking,
    String status,
  ) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${_statusTitle(status)} booking?'),
        content: Text(
          status == 'completed'
              ? 'Mark this repair request as completed?'
              : 'Change this booking to ${_statusTitle(status).toLowerCase()}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep booking'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_statusTitle(status)),
          ),
        ],
      ),
    );
    if (accepted != true) return;
    try {
      await widget.session.api.patch(
        '/bookings/${booking['id']}/status',
        body: {'status': status},
      );
      if (!mounted) return;
      showAppMessage(context, 'Booking updated.');
      widget.onChanged();
      await _load();
    } catch (error) {
      if (mounted) showAppMessage(context, readableError(error), error: true);
    }
  }

  Future<void> _review(Map<String, dynamic> booking) async {
    var rating = 5;
    final feedback = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Review your repair'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (index) => IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setDialogState(() => rating = index + 1),
                      icon: Icon(
                        index < rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: AppTheme.warning,
                        size: 31,
                      ),
                    ),
                  ),
                ),
                TextFormField(
                  controller: feedback,
                  maxLines: 4,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    hintText: 'How did the service go?',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Write a short review.'
                      : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Send review'),
            ),
          ],
        ),
      ),
    );
    if (submitted != true) {
      feedback.dispose();
      return;
    }
    try {
      await widget.session.api.post(
        '/bookings/${booking['id']}/reviews',
        body: {'rating': rating, 'feedback': feedback.text.trim()},
      );
      if (mounted) {
        showAppMessage(context, 'Thank you for sharing your feedback.');
        widget.onChanged();
        await _load();
      }
    } catch (error) {
      if (mounted) showAppMessage(context, readableError(error), error: true);
    } finally {
      feedback.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const BrandMark(compact: true),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1),
      ),
      actions: [
        IconButton(
          tooltip: 'Refresh',
          onPressed: _load,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
    body: RefreshIndicator(
      onRefresh: _load,
      child: _loading && _bookings.isEmpty
          ? ListView(
              children: [
                SizedBox(height: 180),
                Center(child: CircularProgressIndicator()),
                SizedBox(height: 180),
              ],
            )
          : _error != null
          ? ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _pageHeading(context),
                EmptyState(
                  title: 'Bookings unavailable',
                  message: _error!,
                  icon: Icons.cloud_off_outlined,
                ),
                OutlinedButton(
                  onPressed: _load,
                  child: const Text('Try again'),
                ),
              ],
            )
          : _bookings.isEmpty
          ? ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              children: [
                _pageHeading(context),
                EmptyState(
                  title: _isProvider
                      ? 'No appointment requests'
                      : 'No bookings yet',
                  message: _isProvider
                      ? 'New customer requests will show up here.'
                      : 'Explore FixBook to find a professional for your repair.',
                  icon: Icons.calendar_month_outlined,
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemCount: _bookings.length + 1,
              itemBuilder: (context, index) => index == 0
                  ? _pageHeading(context)
                  : _BookingCard(
                      booking: _bookings[index - 1],
                      providerView: _isProvider,
                      onStatusChange: (status) =>
                          _updateStatus(_bookings[index - 1], status),
                      onReview: () => _review(_bookings[index - 1]),
                    ),
            ),
    ),
  );

  Widget _pageHeading(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(_isProvider ? 'Provider workspace' : 'Your FixBook account'),
        const SizedBox(height: 6),
        Text(
          _isProvider ? 'Service requests' : 'Booking history',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          _isProvider
              ? 'Here’s an overview of your service requests.'
              : 'Here’s an overview of your home service bookings.',
        ),
      ],
    ),
  );
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.providerView,
    required this.onStatusChange,
    required this.onReview,
  });

  final Map<String, dynamic> booking;
  final bool providerView;
  final ValueChanged<String> onStatusChange;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final status = booking['status']?.toString() ?? 'pending';
    final date = DateTime.tryParse(
      booking['appointment_date']?.toString() ?? '',
    );
    final time = booking['appointment_time']?.toString() ?? '';
    final contactName = providerView
        ? booking['customer_name']?.toString() ?? 'Customer'
        : booking['provider_name']?.toString() ??
              booking['provider_email']?.toString() ??
              'Service provider';
    final details = <(IconData, String)>[
      (Icons.build_outlined, booking['service']?.toString() ?? 'Home repair'),
      (
        Icons.location_on_outlined,
        booking['service_location']?.toString() ?? '',
      ),
      (
        Icons.payments_outlined,
        '${booking['payment_method'] ?? 'Cash'} · ${booking['payment_currency'] ?? 'PHP'}',
      ),
    ];
    if (providerView &&
        (booking['customer_phone']?.toString().isNotEmpty ?? false)) {
      details.add((Icons.phone_outlined, booking['customer_phone'].toString()));
    }
    if (providerView &&
        (booking['customer_email']?.toString().isNotEmpty ?? false)) {
      details.add((
        Icons.mail_outline_rounded,
        booking['customer_email'].toString(),
      ));
    }
    if (providerView &&
        (booking['customer_address']?.toString().isNotEmpty ?? false)) {
      details.add((
        Icons.home_outlined,
        'Customer address: ${booking['customer_address']}',
      ));
    }
    if (providerView &&
        ((booking['customer_age']?.toString().isNotEmpty ?? false) ||
            (booking['customer_occupation']?.toString().isNotEmpty ?? false))) {
      details.add((
        Icons.badge_outlined,
        [
          if (booking['customer_age']?.toString().isNotEmpty ?? false)
            'Age ${booking['customer_age']}',
          if (booking['customer_occupation']?.toString().isNotEmpty ?? false)
            booking['customer_occupation'].toString(),
        ].join(' · '),
      ));
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contactName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        date == null
                            ? '$time appointment'
                            : '${DateFormat('EEE, MMM d, y').format(date)} · $time',
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StatusBadge(status: status),
                    if (providerView)
                      PopupMenuButton<String>(
                        tooltip: 'Change booking status',
                        onSelected: onStatusChange,
                        itemBuilder: (context) => [
                          for (final option in const [
                            'pending',
                            'accepted',
                            'rejected',
                            'completed',
                            'cancelled',
                          ])
                            if (option != status)
                              PopupMenuItem(
                                value: option,
                                child: Text(_statusTitle(option)),
                              ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            ...details.map(
              (detail) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(detail.$1, size: 17, color: AppTheme.muted),
                    const SizedBox(width: 8),
                    Expanded(child: Text(detail.$2)),
                  ],
                ),
              ),
            ),
            if ((booking['description']?.toString().isNotEmpty ?? false)) ...[
              const SizedBox(height: 3),
              Text(
                booking['description'].toString(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (providerView && status == 'pending') ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => onStatusChange('accepted'),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Accept'),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => onStatusChange('rejected'),
                      icon: const Icon(Icons.close_rounded),
                      label: const Text('Decline'),
                    ),
                  ),
                ],
              ),
            ] else if (providerView && status == 'accepted') ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => onStatusChange('completed'),
                icon: const Icon(Icons.task_alt_rounded),
                label: const Text('Mark as completed'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => onStatusChange('cancelled'),
                  child: const Text('Cancel booking'),
                ),
              ),
            ] else if (!providerView && booking['can_review'] == true) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onReview,
                icon: const Icon(Icons.star_outline_rounded),
                label: const Text('Leave a review'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'accepted' || 'completed' => AppTheme.aqua,
      'rejected' || 'cancelled' => AppTheme.danger,
      _ => AppTheme.warning,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        border: Border.all(color: color.withValues(alpha: .3)),
      ),
      child: Text(
        _statusTitle(status),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

String _statusTitle(String status) => status.isEmpty
    ? 'Pending'
    : '${status[0].toUpperCase()}${status.substring(1)}';
