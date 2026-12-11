import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/auth_flow_layout.dart';
import '../../widgets/login_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthFlowLayout(
      header: AuthHeroHeader(
        title: 'Welcome ',
        accentTitle: 'Back!',
        subtitle: 'Login to continue your journey with us',
        icon: Icons.lock_rounded,
        centered: true,
      ),
      form: const LoginForm(),
      footer: AuthFlowFooter(
        prompt: "Don't have an account?",
        actionLabel: 'Create Account',
        onPressed: () => context.push('/register'),
        prominent: true,
      ),
    );
  }
}
