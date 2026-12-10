import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../widgets/auth_flow_layout.dart';
import '../../widgets/register_form.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthFlowLayout(
      header: AuthHeroHeader(
        title: 'Create ',
        accentTitle: 'Account',
        subtitle: 'Join us and be part of our community',
        icon: Icons.person_add_alt_1_rounded,
        centered: true,
        showAddBadge: true,
        leading: IconButton(
          onPressed: () => context.go('/login'),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.14),
            foregroundColor: Colors.white,
            fixedSize: Size.square(AppTheme.responsiveExtent(context, 42)),
          ),
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to sign in',
        ),
      ),
      form: const RegisterForm(),
      footer: AuthFlowFooter(
        prompt: 'Already have an account?',
        actionLabel: 'Login',
        onPressed: () => context.go('/login'),
        actionIcon: Icons.login_rounded,
      ),
    );
  }
}
