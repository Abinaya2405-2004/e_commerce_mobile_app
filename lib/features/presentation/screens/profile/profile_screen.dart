import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('My profile')),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.storeContentMaxWidth,
            ),
            child: ListView(
              padding: EdgeInsets.all(AppTheme.storePagePadding),
              children: [
                Container(
                  padding: EdgeInsets.all(
                    AppTheme.responsiveExtent(context, 20),
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.deepOlive],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: AppTheme.responsiveExtent(context, 30),
                        backgroundColor: AppTheme.paper,
                        foregroundColor: AppTheme.primary,
                        child: Text(
                          state.name.isEmpty
                              ? '?'
                              : state.name[0].toUpperCase(),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                      SizedBox(width: AppTheme.responsiveExtent(context, 14)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: AppTheme.paper,
                              ),
                            ),
                            SizedBox(
                              height: AppTheme.responsiveExtent(context, 3),
                            ),
                            Text(
                              state.email,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppTheme.paper.withValues(alpha: 0.82),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppTheme.responsiveExtent(context, 4),
                    AppTheme.storeSectionGap,
                    AppTheme.responsiveExtent(context, 4),
                    AppTheme.responsiveExtent(context, 8),
                  ),
                  child: Text(
                    'Your account',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Card(
                  child: Column(
                    children: [
                      _ProfileLink(
                        icon: Icons.receipt_long_outlined,
                        title: 'My orders',
                        onTap: () => context.push('/orders'),
                      ),
                      const Divider(height: 1, indent: 56),
                      _ProfileLink(
                        icon: Icons.location_on_outlined,
                        title: 'Saved addresses',
                        onTap: () => context.push('/addresses'),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppTheme.responsiveExtent(context, 14)),
                OutlinedButton.icon(
                  onPressed: () =>
                      context.read<AuthBloc>().add(const LogoutRequested()),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
