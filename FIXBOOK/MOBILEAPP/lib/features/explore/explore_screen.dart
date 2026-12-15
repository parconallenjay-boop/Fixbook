import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../core/app_theme.dart';
import '../../core/session_controller.dart';
import '../../core/widgets.dart';
import '../dashboard/dashboard_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.session,
    required this.onDataChanged,
    required this.onSignIn,
    required this.onRegister,
    required this.onSignedOut,
  });

  final SessionController session;
  final VoidCallback onDataChanged;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;
  final VoidCallback onSignedOut;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _scrollController = ScrollController();
  final _servicesKey = GlobalKey();
  List<Map<String, dynamic>> _services = [];
  List<Map<String, dynamic>> _providers = [];
  Map<String, dynamic>? _customerDashboard;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.session.api.get('/services', authenticated: false),
        widget.session.api.get('/providers', authenticated: false),
        if (widget.session.user?['role'] == 'customer')
          widget.session.api.get('/dashboard'),
      ]);
      if (!mounted) return;
      setState(() {
        _services = _asMapList(results[0]);
        _providers = _asMapList(results[1]);
        _customerDashboard = results.length > 2
            ? Map<String, dynamic>.from(results[2] as Map)
            : null;
      });
    } catch (error) {
      if (mounted) setState(() => _error = readableError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openProvider(Map<String, dynamic> card) async {
    if (widget.session.user?['role'] != 'customer') {
      if (widget.session.user == null) {
        widget.onSignIn();
      } else {
        showAppMessage(
          context,
          'Provider profiles are available to customer accounts.',
        );
      }
      return;
    }
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProviderDetailScreen(
          session: widget.session,
          email: card['email'] as String,
        ),
      ),
    );
    if (created == true && mounted) {
      widget.onDataChanged();
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.session.user;
    final guest = user == null;
    final groupedProviders = <String, List<Map<String, dynamic>>>{};
    for (final provider in _providers) {
      groupedProviders
          .putIfAbsent(provider['service']?.toString() ?? '', () => [])
          .add(provider);
    }
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const BrandMark(compact: true),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
        actions: [
          if (guest)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: widget.onSignIn,
                  child: const Text('Log in'),
                ),
                TextButton(
                  onPressed: widget.onRegister,
                  child: const Text('Get started'),
                ),
              ],
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 15),
              child: PopupMenuButton<String>(
                tooltip: 'Account menu',
                onSelected: (value) {
                  if (value == 'dashboard') {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            DashboardScreen(session: widget.session),
                      ),
                    );
                  } else if (value == 'logout') {
                    widget.session
                        .logout()
                        .catchError((error) {
                          if (context.mounted) {
                            showAppMessage(
                              context,
                              readableError(error),
                              error: true,
                            );
                          }
                        })
                        .whenComplete(() {
                          if (context.mounted && !widget.session.isSignedIn) {
                            widget.onSignedOut();
                          }
                        });
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'dashboard',
                    child: Text('My dashboard'),
                  ),
                  const PopupMenuItem(value: 'logout', child: Text('Log out')),
                ],
                child: Row(
                  children: [
                    UserAvatar(
                      name: user['name']?.toString() ?? '',
                      imageUrl: user['profile_picture_url']?.toString(),
                      radius: 17,
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.expand_more_rounded, size: 18),
                    const SizedBox(width: 7),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _HeroPanel(
              guest: guest,
              onBrowse: _scrollToServices,
              onRegister: widget.onRegister,
            ),
            if (_customerDashboard != null) ...[
              const SizedBox(height: 15),
              _CustomerBookingSummary(data: _customerDashboard!),
            ],
            const SizedBox(height: 32),
            Container(
              key: _servicesKey,
              child: const Eyebrow('Find the right help'),
            ),
            const SizedBox(height: 5),
            Text(
              'Services we offer',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            const Text('Browse a service and find a local provider.'),
            const SizedBox(height: 16),
            if (_loading && _providers.isEmpty)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _RetryPanel(message: _error!, onRetry: _load)
            else if (_services.isEmpty)
              const EmptyState(
                title: 'No services available',
                message: 'Check back soon for local repair services.',
                icon: Icons.home_repair_service_outlined,
              )
            else ...[
              for (final service in _services)
                Padding(
                  padding: const EdgeInsets.only(bottom: 13),
                  child: _ServiceCard(
                    service: service,
                    providers: groupedProviders[service['name']] ?? const [],
                    guest: guest,
                    onProviderTap: _openProvider,
                    onSignIn: widget.onSignIn,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  void _scrollToServices() {
    final context = _servicesKey.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.guest,
    required this.onBrowse,
    required this.onRegister,
  });

  final bool guest;
  final VoidCallback onBrowse;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(22, 27, 22, 23),
    decoration: BoxDecoration(
      border: Border.all(color: AppTheme.line),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xF20E2120), Color(0xE00B1718), Color(0xCC101D19)],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.circle, size: 8, color: AppTheme.aqua),
            SizedBox(width: 8),
            Expanded(child: Eyebrow('A better way to care for your home')),
          ],
        ),
        const SizedBox(height: 14),
        RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontSize: 43),
            children: const [
              TextSpan(text: 'Home repairs,\n'),
              TextSpan(
                text: 'handled.',
                style: TextStyle(color: AppTheme.aqua),
              ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        const Text(
          'Find a local service provider, choose a time that works, and keep every appointment in one place.',
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 16,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              onPressed: onBrowse,
              child: const Text('Explore services  →'),
            ),
            if (guest)
              TextButton(
                onPressed: onRegister,
                child: const Text('Join as a provider'),
              ),
          ],
        ),
      ],
    ),
  );
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.providers,
    required this.guest,
    required this.onProviderTap,
    required this.onSignIn,
  });

  final Map<String, dynamic> service;
  final List<Map<String, dynamic>> providers;
  final bool guest;
  final ValueChanged<Map<String, dynamic>> onProviderTap;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final name = service['name']?.toString() ?? '';
    final image = switch (name) {
      'Plumbing' => 'assets/images/services/PLUMBING.png',
      'Electrical repair' => 'assets/images/services/ELECTRICIAN.png',
      'Painting' => 'assets/images/services/PAINTER.png',
      _ => 'assets/images/services/APPLIANCEREPAIR.png',
    };
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: const BoxDecoration(
        color: AppTheme.panel,
        border: Border.fromBorderSide(BorderSide(color: AppTheme.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRect(
            child: Image.asset(
              image,
              width: double.infinity,
              height: 146,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.aqua.withValues(alpha: .22),
                  ),
                  color: AppTheme.aqua.withValues(alpha: .06),
                ),
                child: Text(
                  name.isEmpty ? 'H' : name[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.aqua,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              const Text(
                'HOME SERVICE',
                style: TextStyle(
                  color: AppTheme.muted,
                  fontSize: 9,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${providers.length} ${providers.length == 1 ? 'provider' : 'providers'} available',
            style: const TextStyle(color: AppTheme.muted, fontSize: 11),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          if (providers.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: Text(
                'No providers yet. Check back soon.',
                style: TextStyle(color: AppTheme.muted, fontSize: 12),
              ),
            )
          else
            ...providers.map(
              (provider) => _ProviderRow(
                provider: provider,
                guest: guest,
                onTap: () => guest ? onSignIn() : onProviderTap(provider),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProviderRow extends StatelessWidget {
  const _ProviderRow({
    required this.provider,
    required this.guest,
    required this.onTap,
  });

  final Map<String, dynamic> provider;
  final bool guest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = provider['name']?.toString() ?? '';
    final booked = provider['is_booked'] == true;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(
                name: name,
                imageUrl: provider['profile_picture_url']?.toString(),
                radius: 17,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      provider['email']?.toString() ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                booked ? 'Booked' : 'Available',
                style: TextStyle(
                  color: booked ? AppTheme.warning : AppTheme.aqua,
                  fontSize: 10,
                ),
              ),
              IconButton(
                onPressed: onTap,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                color: AppTheme.aqua,
                visualDensity: VisualDensity.compact,
                tooltip: guest ? 'Log in to book' : 'View provider',
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 43, top: 4),
            child: Text(
              'Rating: ${provider['average_rating'] ?? 'No ratings yet'}',
              style: const TextStyle(color: AppTheme.muted, fontSize: 10),
            ),
          ),
          if ((provider['credentials']?.toString().isNotEmpty ?? false))
            Padding(
              padding: const EdgeInsets.only(left: 43, top: 4),
              child: Text(
                provider['credentials'].toString(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppTheme.muted, fontSize: 11),
              ),
            ),
          if (!guest)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onTap,
                child: const Text('View provider profile'),
              ),
            ),
          const Divider(height: 1),
        ],
      ),
    );
  }
}

class _CustomerBookingSummary extends StatelessWidget {
  const _CustomerBookingSummary({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final summary = Map<String, dynamic>.from(data['summary'] as Map);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.panelLight,
        border: Border.all(color: AppTheme.line),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_available_rounded, color: AppTheme.aqua),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${summary['total_bookings']} booking${summary['total_bookings'] == 1 ? '' : 's'} on your account',
              style: const TextStyle(
                color: AppTheme.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '${summary['pending_bookings']} pending',
            style: const TextStyle(
              color: AppTheme.aqua,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class ProviderDetailScreen extends StatefulWidget {
  const ProviderDetailScreen({
    super.key,
    required this.session,
    required this.email,
  });

  final SessionController session;
  final String email;

  @override
  State<ProviderDetailScreen> createState() => _ProviderDetailScreenState();
}

class _ProviderDetailScreenState extends State<ProviderDetailScreen> {
  Map<String, dynamic>? _provider;
  List<Map<String, dynamic>> _reviews = [];
  String? _rating;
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
      final path = '/providers/${Uri.encodeComponent(widget.email)}';
      final results = await Future.wait([
        widget.session.api.get(path),
        widget.session.api.get('$path/reviews'),
      ]);
      if (!mounted) return;
      setState(() {
        _provider = Map<String, dynamic>.from(results[0] as Map);
        final feedback = Map<String, dynamic>.from(results[1] as Map);
        _rating = feedback['average_rating']?.toString();
        _reviews = _asMapList(feedback['reviews']);
      });
    } catch (error) {
      if (mounted) setState(() => _error = readableError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _book() async {
    final provider = _provider;
    if (provider == null) return;
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          _BookingRequestSheet(session: widget.session, provider: provider),
    );
    if (created == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = _provider;
    return Scaffold(
      appBar: AppBar(title: const Text('Provider profile')),
      body: _loading && provider == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _RetryPanel(message: _error!, onRetry: _load)
          : provider == null
          ? const EmptyState(
              title: 'Profile unavailable',
              message: 'This provider profile could not be loaded.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        UserAvatar(
                          name: provider['name']?.toString() ?? '',
                          imageUrl: provider['profile_picture_url']?.toString(),
                          radius: 44,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          provider['name']?.toString() ?? 'Provider',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 5),
                        Text(provider['service']?.toString() ?? 'Home repair'),
                        const SizedBox(height: 12),
                        _RatingBadge(rating: _rating ?? 'No ratings yet'),
                        if (provider['credentials'] != null &&
                            provider['credentials'].toString().isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            provider['credentials'].toString(),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 16),
                        _ProviderContact(
                          icon: Icons.mail_outline_rounded,
                          value: provider['email']?.toString() ?? '',
                        ),
                        _ProviderContact(
                          icon: Icons.phone_outlined,
                          value:
                              provider['phone']?.toString() ?? 'Not provided',
                        ),
                        _ProviderContact(
                          icon: Icons.location_on_outlined,
                          value:
                              provider['address']?.toString() ?? 'Not provided',
                        ),
                        _ProviderContact(
                          icon: Icons.circle,
                          value: provider['is_booked'] == true
                              ? 'Currently booked'
                              : 'Available for requests',
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: _book,
                          icon: const Icon(Icons.calendar_month_rounded),
                          label: const Text('Request an appointment'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Customer reviews',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                if (_reviews.isEmpty)
                  const EmptyState(
                    title: 'No reviews yet',
                    message: 'Be the first to share feedback after a completed repair.',
                    icon: Icons.star_outline_rounded,
                  )
                else
                  ..._reviews.map(
                    (review) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ReviewCard(review: review),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _BookingRequestSheet extends StatefulWidget {
  const _BookingRequestSheet({required this.session, required this.provider});

  final SessionController session;
  final Map<String, dynamic> provider;

  @override
  State<_BookingRequestSheet> createState() => _BookingRequestSheetState();
}

class _BookingRequestSheetState extends State<_BookingRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _location;
  final _description = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 10, minute: 0);
  String _payment = 'Cash';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _location = TextEditingController(
      text: widget.session.user?['address']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final time = TimeOfDay(hour: _time.hour, minute: _time.minute);
      final data = await widget.session.api.post(
        '/bookings',
        body: {
          'provider_email': widget.provider['email'],
          'appointment_date': DateFormat('yyyy-MM-dd').format(_date),
          'appointment_time':
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
          'service_location': _location.text.trim(),
          'description': _description.text.trim(),
          'payment_method': _payment,
        },
      );
      if (!mounted) return;
      Navigator.pop(context, data != null);
    } catch (error) {
      if (mounted) showAppMessage(context, readableError(error), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      18,
      20,
      18 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Request appointment',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Text(
              'with ${widget.provider['name']} · ${widget.provider['service']}',
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(DateFormat('EEE, MMM d').format(_date)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule_rounded),
                    label: Text(_time.format(context)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(
                labelText: 'Service address',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter where the repair is needed.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              maxLines: 4,
              maxLength: 5000,
              decoration: const InputDecoration(
                labelText: 'Describe the repair',
                alignLabelWithHint: true,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Describe what needs fixing.'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _payment,
              decoration: const InputDecoration(labelText: 'Payment method'),
              items: const [
                DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                DropdownMenuItem(value: 'GCash', child: Text('GCash')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _payment = value);
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Send booking request'),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(DateTime.now()) ? DateTime.now() : _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (date != null) setState(() => _date = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: _time);
    if (time != null) setState(() => _time = time);
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Map<String, dynamic> review;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppTheme.warning),
              const SizedBox(width: 5),
              Text(
                '${review['rating']}/5',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                review['created_at']?.toString().split(' ').first ?? '',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(review['feedback']?.toString() ?? ''),
        ],
      ),
    ),
  );
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final String rating;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: AppTheme.panelLight,
      borderRadius: BorderRadius.zero,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 18, color: AppTheme.warning),
        const SizedBox(width: 5),
        Text(rating, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

class _ProviderContact extends StatelessWidget {
  const _ProviderContact({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, size: 17, color: AppTheme.aqua),
        const SizedBox(width: 8),
        Expanded(
          child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    ),
  );
}

class _RetryPanel extends StatelessWidget {
  const _RetryPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 18),
    child: Column(
      children: [
        const Icon(Icons.cloud_off_outlined, size: 38, color: AppTheme.muted),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try again'),
        ),
      ],
    ),
  );
}

List<Map<String, dynamic>> _asMapList(dynamic value) {
  if (value is! List) return [];
  return value.map((item) => Map<String, dynamic>.from(item as Map)).toList();
}
