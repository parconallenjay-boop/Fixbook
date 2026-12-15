import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/app_theme.dart';
import '../../core/session_controller.dart';
import '../../core/widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.session,
    required this.onSignedOut,
  });

  final SessionController session;
  final VoidCallback onSignedOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _occupation = TextEditingController();
  final _credentials = TextEditingController();
  final _picker = ImagePicker();
  Map<String, dynamic>? _profile;
  String? _error;
  bool _loading = true;
  bool _saving = false;
  bool _uploadingPhoto = false;
  bool _loggingOut = false;

  bool get _isProvider => widget.session.user?['role'] == 'provider';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _address.dispose();
    _phone.dispose();
    _occupation.dispose();
    _credentials.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await widget.session.api.get('/profile');
      if (!mounted) return;
      final user = Map<String, dynamic>.from(response['user'] as Map);
      setState(() {
        _profile = user;
        _name.text = user['name']?.toString() ?? '';
        _age.text = user['age']?.toString() ?? '';
        _address.text = user['address']?.toString() ?? '';
        _phone.text = user['phone']?.toString() ?? '';
        _occupation.text = user['occupation']?.toString() ?? '';
        _credentials.text = user['credentials']?.toString() ?? '';
      });
    } catch (error) {
      if (mounted) setState(() => _error = readableError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final provider = _isProvider;
      final response = await widget.session.api.patch(
        provider ? '/profile/provider' : '/profile/customer',
        body: provider
            ? {
                'address': _address.text.trim(),
                'phone': _phone.text.trim(),
                'credentials': _credentials.text.trim(),
              }
            : {
                'name': _name.text.trim(),
                'age': int.parse(_age.text.trim()),
                'address': _address.text.trim(),
                'phone': _phone.text.trim(),
                'occupation': _occupation.text.trim(),
              },
      );
      final user = Map<String, dynamic>.from(response['user'] as Map);
      widget.session.updateUser(user);
      if (!mounted) return;
      setState(() => _profile = user);
      showAppMessage(context, 'Profile saved.');
    } catch (error) {
      if (mounted) showAppMessage(context, readableError(error), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changePhoto() async {
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2400,
        maxHeight: 2400,
        imageQuality: 88,
      );
      if (photo == null) return;
      setState(() => _uploadingPhoto = true);
      final response = await widget.session.api.uploadPhoto(photo);
      final user = Map<String, dynamic>.from(response['user'] as Map);
      widget.session.updateUser(user);
      if (!mounted) return;
      setState(() => _profile = user);
      showAppMessage(context, 'Profile photo updated.');
    } catch (error) {
      if (mounted) showAppMessage(context, readableError(error), error: true);
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign back in any time.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay signed in'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _loggingOut = true);
    try {
      await widget.session.logout();
      widget.onSignedOut();
    } catch (error) {
      if (!widget.session.isSignedIn) widget.onSignedOut();
      if (mounted) showAppMessage(context, readableError(error), error: true);
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile ?? widget.session.user ?? {};
    return Scaffold(
      appBar: AppBar(
        title: const BrandMark(compact: true),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh profile',
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading && _profile == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _profile == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _load,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              UserAvatar(
                                name: profile['name']?.toString() ?? '',
                                imageUrl: profile['profile_picture_url']
                                    ?.toString(),
                                radius: 46,
                              ),
                              Material(
                                color: AppTheme.aqua,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: _uploadingPhoto ? null : _changePhoto,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: _uploadingPhoto
                                        ? const SizedBox(
                                            width: 15,
                                            height: 15,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.camera_alt_outlined,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            profile['name']?.toString() ?? '',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 3),
                          Text(profile['email']?.toString() ?? ''),
                          const SizedBox(height: 9),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.panelLight,
                              borderRadius: BorderRadius.zero,
                            ),
                            child: Text(
                              _isProvider ? 'Service provider' : 'Customer',
                              style: const TextStyle(
                                color: AppTheme.aqua,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                          TextButton.icon(
                            onPressed: _uploadingPhoto ? null : _changePhoto,
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Change profile photo'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Eyebrow('Account details'),
                  const SizedBox(height: 12),
                  if (!_isProvider) ...[
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Full name'),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _age,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Age'),
                      validator: (value) {
                        final age = int.tryParse(value?.trim() ?? '');
                        return age == null || age < 1 || age > 120
                            ? 'Enter an age from 1 to 120.'
                            : null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _occupation,
                      decoration: const InputDecoration(
                        labelText: 'Occupation',
                      ),
                      validator: _required,
                    ),
                  ] else ...[
                    InputDecorator(
                      decoration: const InputDecoration(labelText: 'Service'),
                      child: Text(profile['service']?.toString() ?? 'Not set'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _credentials,
                      maxLines: 4,
                      maxLength: 1000,
                      decoration: const InputDecoration(
                        labelText: 'Working experience',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone number',
                    ),
                    validator: (value) =>
                        (value?.replaceAll(RegExp(r'\D'), '').length ?? 0) < 7
                        ? 'Enter a valid phone number.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _address,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      alignLabelWithHint: true,
                    ),
                    validator: _required,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(color: Color(0xFF9B3934)),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 21,
                            height: 21,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Save profile changes'),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _loggingOut ? null : _signOut,
                    icon: const Icon(Icons.logout_rounded),
                    label: Text(_loggingOut ? 'Signing out…' : 'Sign out'),
                  ),
                ],
              ),
            ),
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;
}
