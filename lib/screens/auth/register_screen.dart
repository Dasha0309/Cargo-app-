import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_exception.dart';
import '../../core/validators.dart';
import '../../providers/auth_provider.dart';
import '../../router/app_router.dart';
import '../../widgets/submit_section.dart';

/// Шинэ хэрэглэгч бүртгүүлэх дэлгэц.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  /// Дэлгэцийн төлөвийг үүсгэнэ.
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _isBusy = false;
  String? _error;

  /// Controller-уудыг чөлөөлнө.
  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  /// Формыг шалгаад бүртгэнэ. Амжилттай бол шууд нэвтэрсэн болно.
  Future<void> _submit() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await context.read<AuthProvider>().register(
        name: _name.text,
        phone: _phone.text,
        password: _password.text,
      );
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  /// Нэр, утас, нууц үгийн форм.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бүртгүүлэх'),
        leading: BackButton(onPressed: () => context.go(AppRoutes.login)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Нэр'),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: Validators.name,
                ),
                const SizedBox(height: 16),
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
                  textInputAction: TextInputAction.next,
                  validator: Validators.password,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _repeat,
                  decoration: const InputDecoration(
                    labelText: 'Нууц үг давтах',
                  ),
                  obscureText: true,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (value) => value == _password.text
                      ? null
                      : 'Нууц үг таарахгүй байна',
                ),
                const SizedBox(height: 24),
                SubmitSection(
                  label: 'Бүртгүүлэх',
                  isBusy: _isBusy,
                  error: _error,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
