import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';

/// Bottom sheet untuk mengirim tautan reset kata sandi.
Future<void> showForgotPasswordSheet(
  BuildContext context, {
  required Future<String?> Function(String email) onSubmit,
  String initialEmail = '',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _ForgotPasswordSheet(
      onSubmit: onSubmit,
      initialEmail: initialEmail,
    ),
  );
}

class _ForgotPasswordSheet extends StatefulWidget {
  const _ForgotPasswordSheet({
    required this.onSubmit,
    required this.initialEmail,
  });

  final Future<String?> Function(String email) onSubmit;
  final String initialEmail;

  @override
  State<_ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<_ForgotPasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  bool _isSending = false;
  bool _sent = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSending = true;
      _error = null;
    });

    final errorMessage = await widget.onSubmit(_emailController.text);
    if (!mounted) return;

    setState(() {
      _isSending = false;
      if (errorMessage == null) {
        _sent = true;
      } else {
        _error = errorMessage;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottomInset),
      child: _sent ? _buildSuccess(context) : _buildForm(context),
    );
  }

  Widget _buildSuccess(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.statusSuccess.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.mark_email_read_rounded,
            color: AppColors.statusSuccess,
            size: 28,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Tautan reset terkirim',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Silakan periksa kotak masuk atau folder spam pada '
          '${_emailController.text.trim()} untuk mengatur ulang kata sandi.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        SkyGradientButton(
          label: 'Mengerti',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Lupa kata sandi?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Masukkan email akunmu dan kami akan mengirimkan tautan untuk membuat kata sandi baru.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'Alamat email',
              hintText: 'nama@contoh.com',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (value) {
              final email = (value ?? '').trim();
              if (email.isEmpty) return 'Email wajib diisi.';
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                return 'Masukkan format email yang valid.';
              }
              return null;
            },
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(
                color: AppColors.statusError,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 20),
          SkyGradientButton(
            label: 'Kirim Tautan Reset',
            isLoading: _isSending,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
