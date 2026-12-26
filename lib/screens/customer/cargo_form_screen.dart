import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_exception.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../models/cargo.dart';
import '../../providers/customer_cargo_provider.dart';
import '../../providers/load_provider.dart';
import '../../widgets/status_views.dart';
import '../../widgets/submit_section.dart';

/// Ачаа нэмэх, засах дэлгэц. [cargoId] өгвөл засна, үгүй бол шинээр нэмнэ.
class CargoFormScreen extends StatelessWidget {
  const CargoFormScreen({super.key, this.cargoId});

  final int? cargoId;

  /// Засах үед ачааг жагсаалтаас олж формд өгнө.
  @override
  Widget build(BuildContext context) {
    final cargos = context.watch<CustomerCargoProvider>();
    final matches = cargos.items.where((cargo) => cargo.id == cargoId);
    return Scaffold(
      appBar: AppBar(
        title: Text(cargoId == null ? 'Ачаа нэмэх' : 'Ачаа засах'),
      ),
      body: SafeArea(
        child: switch (cargos.state) {
          _ when cargoId == null => const _CargoForm(),
          _ when matches.isNotEmpty => _CargoForm(cargo: matches.first),
          LoadState.loading => const LoadingView(),
          LoadState.error => ErrorView(
            message: cargos.error,
            onRetry: cargos.load,
          ),
          LoadState.ready => const MessageView(
            icon: Icons.search_off,
            message: 'Ачаа олдсонгүй',
          ),
        },
      ),
    );
  }
}

class _CargoForm extends StatefulWidget {
  const _CargoForm({this.cargo});

  final Cargo? cargo;

  /// Формын төлөвийг үүсгэнэ.
  @override
  State<_CargoForm> createState() => _CargoFormState();
}

class _CargoFormState extends State<_CargoForm> {
  final _formKey = GlobalKey<FormState>();
  late final _trackCode = TextEditingController(text: widget.cargo?.trackCode);
  late final _description = TextEditingController(
    text: widget.cargo?.description,
  );
  bool _isBusy = false;
  String? _error;

  /// Controller-уудыг чөлөөлнө.
  @override
  void dispose() {
    _trackCode.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Шалгаад хадгална. Амжилттай бол өмнөх дэлгэц рүү буцна.
  Future<void> _submit() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    final cargos = context.read<CustomerCargoProvider>();
    final cargo = widget.cargo;
    try {
      if (cargo == null) {
        await cargos.add(_trackCode.text, _description.text);
      } else {
        await cargos.edit(cargo.id, _trackCode.text, _description.text);
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isBusy = false;
          _error = errorText(e);
        });
      }
    }
  }

  /// Трак код, тайлбарын форм.
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _trackCode,
            decoration: const InputDecoration(
              labelText: 'Трак код',
              helperText: '8–20 тэмдэгт, латин үсэг, тоо',
            ),
            autocorrect: false,
            inputFormatters: const [UpperCaseFormatter()],
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            validator: Validators.trackCode,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _description,
            decoration: const InputDecoration(labelText: 'Барааны тайлбар'),
            minLines: 2,
            maxLines: 4,
            validator: Validators.description,
          ),
          const SizedBox(height: 24),
          SubmitSection(
            label: 'Хадгалах',
            isBusy: _isBusy,
            error: _error,
            onPressed: _submit,
          ),
        ],
      ),
    ),
  );
}
