import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_event.dart';
import '../blocs/auth/auth_state.dart';
import 'olive_gradient_button.dart';
import 'password_requirements.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final _confirmPasswordFieldKey = GlobalKey<FormFieldState<String>>();
  bool obscurePassword = true;
  bool obscureConfirm = true;
  bool _registrationAttempted = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 8,
      shadowColor: colors.primary.withValues(alpha: 0.18),
      child: Padding(
        padding: EdgeInsets.all(
          AppTheme.responsiveExtent(context, AppTheme.authCardPadding),
        ),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: name,
                style: _inputTextStyle(context),
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(
                  context: context,
                  hint: 'Full Name',
                  icon: Icons.person_rounded,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter your name'
                    : null,
              ),
              _fieldGap(context),
              TextFormField(
                controller: email,
                style: _inputTextStyle(context),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: _decoration(
                  context: context,
                  hint: 'Email Address',
                  icon: Icons.email_rounded,
                ),
                validator: (value) => value == null || !value.contains('@')
                    ? 'Enter a valid email'
                    : null,
              ),
              _fieldGap(context),
              TextFormField(
                controller: password,
                style: _inputTextStyle(context),
                obscureText: obscurePassword,
                onChanged: _onPasswordChanged,
                validator: PasswordRules.errorFor,
                autofillHints: const [AutofillHints.newPassword],
                decoration: _decoration(
                  context: context,
                  hint: 'Password',
                  icon: Icons.lock_rounded,
                  suffix: _visibilityButton(
                    context: context,
                    isObscured: obscurePassword,
                    onPressed: () =>
                        setState(() => obscurePassword = !obscurePassword),
                  ),
                ),
              ),
              _fieldGap(context),
              TextFormField(
                key: _confirmPasswordFieldKey,
                controller: confirmPassword,
                style: _inputTextStyle(context),
                obscureText: obscureConfirm,
                onChanged: _onConfirmPasswordChanged,
                autofillHints: const [AutofillHints.newPassword],
                decoration: _decoration(
                  context: context,
                  hint: 'Confirm Password',
                  icon: Icons.lock_rounded,
                  suffix: _visibilityButton(
                    context: context,
                    isObscured: obscureConfirm,
                    onPressed: () =>
                        setState(() => obscureConfirm = !obscureConfirm),
                  ),
                ),
                validator: (value) =>
                    value != password.text ? 'Passwords do not match' : null,
              ),
              _fieldGap(context),
              PasswordRequirements(
                password: password.text,
                heading: 'Password must include:',
              ),
              SizedBox(height: AppTheme.responsiveExtent(context, 14)),
              BlocConsumer<AuthBloc, AuthState>(
                listener: (context, state) {
                  if (state is AuthRegistrationSuccess) {
                    context.go('/login');
                  }
                },
                builder: (context, state) {
                  final error = state is AuthFailure &&
                          state.source == AuthFailureSource.registration
                      ? state.error
                      : null;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (error != null) ...[
                        Text(
                          error,
                          style: TextStyle(
                            color: colors.error,
                            fontSize: AppTheme.responsiveFontSize(context, 13),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: AppTheme.responsiveExtent(context, 8)),
                      ],
                      OliveGradientButton(
                        label: 'Create Account',
                        isLoading: state is AuthLoading,
                        onPressed: _submit,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle? _inputTextStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium?.copyWith(
        fontSize: AppTheme.responsiveFontSize(context, AppTheme.authInputSize),
      );

  InputDecoration _decoration({
    required BuildContext context,
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    final fieldHeight = AppTheme.responsiveExtent(
      context,
      AppTheme.authFieldHeight,
    );
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: AppTheme.responsiveExtent(context, 19)),
      suffixIcon: suffix,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppTheme.responsiveExtent(context, 12),
        vertical: AppTheme.responsiveExtent(context, 11),
      ),
      prefixIconConstraints: BoxConstraints(
        minWidth: fieldHeight,
        minHeight: fieldHeight,
      ),
      suffixIconConstraints: BoxConstraints(
        minWidth: fieldHeight,
        minHeight: fieldHeight,
      ),
    );
  }

  Widget _visibilityButton({
    required BuildContext context,
    required bool isObscured,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      tooltip: isObscured ? 'Show password' : 'Hide password',
      visualDensity: VisualDensity.compact,
      icon: Icon(
        isObscured ? Icons.visibility_off_rounded : Icons.visibility_rounded,
        size: AppTheme.responsiveExtent(context, 19),
      ),
    );
  }

  void _submit() {
    _registrationAttempted = true;
    if (!formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      RegisterSubmitted(
        name: name.text,
        email: email.text,
        password: password.text,
      ),
    );
  }

  void _onPasswordChanged(String _) {
    setState(() {});
    _revalidatePasswordMatch();
  }

  void _onConfirmPasswordChanged(String _) => _revalidatePasswordMatch();

  void _revalidatePasswordMatch() {
    if (_registrationAttempted) {
      _confirmPasswordFieldKey.currentState?.validate();
    }
  }

  Widget _fieldGap(BuildContext context) => SizedBox(
    height: AppTheme.responsiveExtent(context, AppTheme.authSpacing),
  );
}
