import 'package:material_ui/material_ui.dart';

import 'auth_api.dart';

void main() {
  runApp(const ReviewSenseApp());
}

class ReviewSenseApp extends StatelessWidget {
  const ReviewSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF176F65);
    return MaterialApp(
      title: 'ReviewSense',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: teal),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFDCE2E7)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFDCE2E7)),
          ),
        ),
      ),
      home: const AuthShell(),
    );
  }
}

class AuthShell extends StatefulWidget {
  const AuthShell({super.key});

  @override
  State<AuthShell> createState() => _AuthShellState();
}

class _AuthShellState extends State<AuthShell> {
  final _api = AuthApi();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  AuthSession? _session;
  bool _isRegister = false;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _api.close();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      if (_isRegister) {
        await _api.register(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          fullName: _nameController.text.trim(),
        );
        setState(() {
          _isRegister = false;
          _passwordController.clear();
          _successMessage = 'Account created. You can now sign in.';
        });
      } else {
        final session = await _api.login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        setState(() => _session = session);
      }
    } on AuthApiException catch (error) {
      setState(() => _errorMessage = error.message);
    } catch (_) {
      setState(() => _errorMessage = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final session = _session;
    if (session == null) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await _api.logout(session.refreshToken);
      if (mounted) setState(() => _session = null);
    } on AuthApiException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = 'Could not log out. Check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _switchMode() {
    setState(() {
      _isRegister = !_isRegister;
      _errorMessage = null;
      _successMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const _Brand(),
        actions: [
          if (session == null)
            TextButton(
              onPressed: _switchMode,
              child: Text(_isRegister ? 'Sign in' : 'Create account'),
            )
          else
            TextButton.icon(
              onPressed: _isLoading ? null : _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
            ),
          const SizedBox(width: 12),
        ],
      ),
      body: session == null ? _buildAuthForm() : _buildDashboard(session),
    );
  }

  Widget _buildAuthForm() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Card(
            color: Colors.white,
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _isRegister ? 'GET STARTED' : 'WELCOME BACK',
                      style: const TextStyle(
                        color: Color(0xFF176F65),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isRegister ? 'Create your account' : 'Sign in',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isRegister
                          ? 'Create an account to get started.'
                          : 'Enter your details to continue.',
                      style: const TextStyle(color: Color(0xFF718095)),
                    ),
                    if (_successMessage != null) ...[
                      const SizedBox(height: 16),
                      _MessageBox(message: _successMessage!, success: true),
                    ],
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      _MessageBox(message: _errorMessage!, success: false),
                    ],
                    if (_isRegister) ...[
                      const SizedBox(height: 22),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(labelText: 'Full name'),
                        textCapitalization: TextCapitalization.words,
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Enter your name.'
                            : value.length > 160
                                ? 'Name must be 160 characters or fewer.'
                                : null,
                      ),
                    ],
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: 'Email address'),
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                            ? null
                            : 'Enter a valid email address.';
                      },
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _passwordController,
                      decoration: const InputDecoration(labelText: 'Password'),
                      obscureText: true,
                      autofillHints: [
                        _isRegister ? AutofillHints.newPassword : AutofillHints.password,
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Enter your password.';
                        if (_isRegister && value.length < 12) {
                          return 'Use at least 12 characters.';
                        }
                        if (_isRegister && value.length > 72) {
                          return 'Password must be 72 characters or fewer.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isLoading ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          _isLoading
                              ? 'Please wait…'
                              : _isRegister
                                  ? 'Create account'
                                  : 'Sign in',
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextButton(
                      onPressed: _switchMode,
                      child: Text(
                        _isRegister
                            ? 'Already have an account? Sign in'
                            : 'New to ReviewSense? Create an account',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(AuthSession session) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR WORKSPACE',
                style: TextStyle(
                  color: Color(0xFF176F65),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Welcome, ${session.user.fullName}.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                session.user.email,
                style: const TextStyle(color: Color(0xFF718095)),
              ),
              const SizedBox(height: 28),
              Card(
                color: Colors.white,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(20),
                  leading: const CircleAvatar(
                    child: Icon(Icons.insights_outlined),
                  ),
                  title: const Text('Your insights start here'),
                  subtitle: const Text(
                    'Once reviews are connected, your team’s feedback and analysis will appear here.',
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                _MessageBox(message: _errorMessage!, success: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: Color(0xFF176F65),
          child: Text('R', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        SizedBox(width: 10),
        Text('ReviewSense', style: TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.message, required this.success});

  final String message;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final color = success ? const Color(0xFF17664E) : const Color(0xFFA2342F);
    return Container(
      decoration: BoxDecoration(
        color: success ? const Color(0xFFEAF6F0) : const Color(0xFFFFF0EF),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(12),
      child: Text(message, style: TextStyle(color: color)),
    );
  }
}
