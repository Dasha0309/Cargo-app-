import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_exception.dart';
import '../../core/validators.dart';
import '../../providers/auth_provider.dart';
import '../../router/app_router.dart';
import '../../widgets/submit_section.dart';

/// Нэвтрэх дэлгэц.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  /// Дэлгэцийн төлөвийг үүсгэнэ.
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _isBusy = false;
  String? _error;

  /// Controller-уудыг чөлөөлнө.
  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Формыг шалгаад нэвтэрнэ. Амжилттай бол router нүүр рүү нь оруулна.
  Future<void> _submit() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await context.read<AuthProvider>().login(_phone.text, _password.text);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  /// Утас, нууц үгийн форм.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.local_shipping_outlined,
                    size: 72,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Карго',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _phone,
                    decoration: const InputDecoration(labelText: 'Утас'),
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _password,
                    decoration: const InputDecoration(labelText: 'Нууц үг'),
                    obscureText: true,
                    onFieldSubmitted: (_) => _submit(),
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 24),
                  SubmitSection(
                    label: 'Нэвтрэх',
                    isBusy: _isBusy,
                    error: _error,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _isBusy
                        ? null
                        : () => context.go(AppRoutes.register),
                    child: const Text('Шинээр бүртгүүлэх'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
