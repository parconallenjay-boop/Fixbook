import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../core/session_controller.dart';
import '../../core/widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.session,
    required this.startupMessage,
    required this.onBrowseAsGuest,
    required this.initialRegistering,
  });

  final SessionController session;
  final String? startupMessage;
  final VoidCallback onBrowseAsGuest;
  final bool initialRegistering;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _age = TextEditingController();
  final _occupation = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  late bool _registering;
  bool _busy = false;
  bool _obscurePassword = true;
  String _role = 'customer';
  String? _service;
  List<Map<String, dynamic>> _services = [];
  String? _servicesError;

  @override
  void initState() {
    super.initState();
    _registering = widget.initialRegistering;
    _loadServices();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _age.dispose();
    _occupation.dispose();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _loadServices() async {
    try {
      final response = await widget.session.api.get(
        '/services',
        authenticated: false,
      );
      if (!mounted) return;
      setState(() {
        _servicesError = null;
        _services = (response as List)
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
        if (_services.isNotEmpty &&
            !_services.any((item) => item['name'] == _service)) {
          _service = _services.first['name'] as String;
        }
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _services = [];
          _servicesError = readableError(error);
        });
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      if (_registering) {
        final payload = <String, dynamic>{
          'name': _name.text.trim(),
          'email': _email.text.trim(),
          'password': _password.text,
          'role': _role,
          'address': _address.text.trim(),
          'phone': _phone.text.trim(),
        };
        if (_role == 'provider') {
          payload['service'] = _service;
        } else {
          payload
            ..['age'] = int.tryParse(_age.text.trim())
            ..['occupation'] = _occupation.text.trim();
        }
        await widget.session.register(payload);
      } else {
        await widget.session.login(_email.text.trim(), _password.text);
      }
    } catch (error) {
      if (mounted) showAppMessage(context, readableError(error), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _configureServer() async {
    final controller = TextEditingController(
      text: widget.session.api.baseUrl.replaceFirst('/api/v1', ''),
    );
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('FixBook server'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Use your computer’s Wi-Fi/LAN IP address. Do not use localhost '
              'on a phone because it points to the phone itself.',
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Server URL',
                hintText: 'http://192.168.1.59/FIXBOOK',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !mounted) return;
    try {
      await widget.session.updateBaseUrl(value);
      if (!mounted) return;
      await _loadServices();
      if (!mounted) return;
      showAppMessage(context, 'Server address saved.');
    } catch (error) {
      if (mounted) showAppMessage(context, readableError(error), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 720;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 950),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 28 : 18,
                vertical: 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const BrandMark(compact: true),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: widget.onBrowseAsGuest,
                            child: const Text('Services'),
                          ),
                          IconButton(
                            tooltip: 'Configure server',
                            onPressed: _configureServer,
                            icon: const Icon(Icons.settings_ethernet_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _authPanel(context)),
                        const SizedBox(width: 34),
                        Expanded(child: _authAside(context)),
                      ],
                    )
                  else ...[
                    _authPanel(context),
                    const SizedBox(height: 20),
                    _authAside(context),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _authPanel(BuildContext context) {
    final title = _registering
        ? const [
            TextSpan(text: 'Your home,\n'),
            TextSpan(
              text: 'in good hands.',
              style: TextStyle(color: AppTheme.aqua),
            ),
          ]
        : const [
            TextSpan(text: 'Good to see\n'),
            TextSpan(
              text: 'you again.',
              style: TextStyle(color: AppTheme.aqua),
            ),
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(_registering ? 'Get started' : 'Welcome back'),
        const SizedBox(height: 7),
        RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontSize: 43),
            children: title,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _registering
              ? 'Create an account to book a repair or offer your services to the community.'
              : 'Log in to check your appointments or manage your service requests.',
        ),
        if (widget.startupMessage != null) ...[
          const SizedBox(height: 12),
          _Notice(message: widget.startupMessage!, error: true),
        ],
        if (_servicesError != null && _registering) ...[
          const SizedBox(height: 10),
          _Notice(message: _servicesError!, error: true),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: AppTheme.panel,
            border: Border.fromBorderSide(BorderSide(color: AppTheme.line)),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                if (_registering) ...[
                  _field(
                    controller: _name,
                    label: 'Your name',
                    hint: 'Full name',
                    validator: (value) => _required(value, 'Enter your name.'),
                    capitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 11),
                  _field(
                    controller: _email,
                    label: 'Email address',
                    hint: 'you@example.com',
                    keyboard: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 11),
                  _field(
                    controller: _address,
                    label: 'Current address',
                    hint: 'Your current address',
                    capitalization: TextCapitalization.sentences,
                    validator: (value) =>
                        _required(value, 'Enter your current address.'),
                  ),
                  const SizedBox(height: 11),
                  _field(
                    controller: _phone,
                    label: 'Contact number',
                    hint: 'e.g. 09171234567',
                    keyboard: TextInputType.phone,
                    validator: _validatePhone,
                  ),
                  if (_role == 'customer') ...[
                    const SizedBox(height: 11),
                    _field(
                      controller: _age,
                      label: 'Age',
                      keyboard: TextInputType.number,
                      validator: _validateAge,
                    ),
                    const SizedBox(height: 11),
                    _field(
                      controller: _occupation,
                      label: 'Occupation',
                      hint: 'Your occupation',
                      validator: (value) =>
                          _required(value, 'Enter your occupation.'),
                    ),
                  ],
                  const SizedBox(height: 11),
                ] else ...[
                  _field(
                    controller: _email,
                    label: 'Email address',
                    hint: 'you@example.com',
                    keyboard: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 11),
                ],
                _field(
                  controller: _password,
                  label: 'Password',
                  hint: _registering
                      ? 'Create a password'
                      : 'Enter your password',
                  obscure: _obscurePassword,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                  helper: _registering ? 'At least 8 characters' : null,
                  validator: (value) => (value?.length ?? 0) < 8
                      ? 'Password must be at least 8 characters.'
                      : null,
                ),
                if (_registering) ...[
                  const SizedBox(height: 11),
                  DropdownButtonFormField<String>(
                    initialValue: _role,
                    decoration: const InputDecoration(
                      labelText: 'Account type',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'customer',
                        child: Text('Customer'),
                      ),
                      DropdownMenuItem(
                        value: 'provider',
                        child: Text('Service provider'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _role = value);
                      }
                    },
                  ),
                  if (_role == 'provider') ...[
                    const SizedBox(height: 11),
                    DropdownButtonFormField<String>(
                      initialValue: _service,
                      decoration: const InputDecoration(
                        labelText: 'Service you provide',
                      ),
                      items: _services
                          .map(
                            (service) => DropdownMenuItem(
                              value: service['name'] as String,
                              child: Text(service['name'] as String),
                            ),
                          )
                          .toList(),
                      onChanged: _services.isEmpty
                          ? null
                          : (value) => setState(() => _service = value),
                      validator: (value) =>
                          value == null ? 'Choose a service.' : null,
                    ),
                  ],
                ],
                const SizedBox(height: 15),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.background,
                          ),
                        )
                      : Text(_registering ? 'Create account  →' : 'Log in  →'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 13),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _registering ? 'Already registered? ' : 'New to FixBook? ',
                style: const TextStyle(color: AppTheme.muted, fontSize: 11),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _registering = !_registering;
                  _formKey.currentState?.reset();
                }),
                child: Text(
                  _registering ? 'Log in' : 'Create an account',
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _authAside(BuildContext context) {
    final registering = _registering;
    final steps = registering
        ? const [
            'Browse home services',
            'Request a convenient time',
            'Track your appointment',
          ]
        : const [
            'Find a service provider',
            'Pick a date and time',
            'Follow your booking',
          ];
    return Container(
      constraints: const BoxConstraints(minHeight: 290),
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.line),
        gradient: const RadialGradient(
          center: Alignment(.8, -.8),
          radius: 1.3,
          colors: [Color(0x2475F5D2), Color(0xEB0A1415)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Align(
            alignment: Alignment.topRight,
            heightFactor: .4,
            child: Text(
              'F',
              style: TextStyle(
                color: Color(0x1A75F5D2),
                fontSize: 115,
                fontWeight: FontWeight.w700,
                height: .9,
              ),
            ),
          ),
          Eyebrow(
            registering
                ? 'A little less home hassle'
                : 'Home care, made easier',
          ),
          const SizedBox(height: 8),
          Text(
            registering
                ? 'Good help is closer than you think.'
                : 'One place for every repair.',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontSize: 28, height: 1.12),
          ),
          const SizedBox(height: 9),
          Text(
            registering
                ? 'FixBook brings customers and local repair professionals together with straightforward booking and updates.'
                : 'Browse services, send a request, and keep up with appointment updates from your dashboard.',
          ),
          const SizedBox(height: 12),
          for (var index = 0; index < steps.length; index++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  Text(
                    '0${index + 1}',
                    style: const TextStyle(color: AppTheme.aqua, fontSize: 10),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      steps[index],
                      style: const TextStyle(color: AppTheme.ink, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboard,
    TextCapitalization capitalization = TextCapitalization.none,
    bool obscure = false,
    Widget? suffix,
    String? helper,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboard,
    textCapitalization: capitalization,
    obscureText: obscure,
    maxLength: label == 'Your name'
        ? 150
        : label == 'Email address'
        ? 190
        : label == 'Current address'
        ? 250
        : label == 'Contact number'
        ? 20
        : null,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      suffixIcon: suffix,
      counterText: '',
    ),
  );

  String? _required(String? value, String message) =>
      value == null || value.trim().isEmpty ? message : null;

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
        ? null
        : 'Enter a valid email address.';
  }

  String? _validatePhone(String? value) =>
      (value?.replaceAll(RegExp(r'\D'), '').length ?? 0) < 7
      ? 'Enter a valid contact number.'
      : null;

  String? _validateAge(String? value) {
    final age = int.tryParse(value?.trim() ?? '');
    return age == null || age < 1 || age > 120
        ? 'Age must be between 1 and 120.'
        : null;
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, this.error = false});

  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      border: Border.all(
        color: (error ? AppTheme.danger : AppTheme.aqua).withValues(alpha: .3),
      ),
      color: (error ? AppTheme.danger : AppTheme.aqua).withValues(alpha: .06),
    ),
    child: Text(
      message,
      style: TextStyle(color: error ? AppTheme.danger : AppTheme.aqua),
    ),
  );
}
