import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.logout_rounded,
          color: Theme.of(dialogContext).colorScheme.primary,
        ),
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Ok'),
              ),
            ],
          ),
        ],
      ),
    );
    if (shouldSignOut == true && context.mounted) {
      context.read<AuthBloc>().add(const LogoutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final avatarBackground = isDark
        ? theme.colorScheme.primaryContainer
        : AppTheme.paper;
    final avatarForeground = isDark
        ? theme.colorScheme.onPrimaryContainer
        : AppTheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My profile'),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,

        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: AppTheme.responsiveFontSize(context, 18),
        ),
      ),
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
                        backgroundColor: avatarBackground,
                        foregroundColor: avatarForeground,
                        child: Text(
                          state.name.isEmpty
                              ? '?'
                              : state.name[0].toUpperCase(),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: avatarForeground,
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
                      // const Divider(height: 1, indent: 56),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          return Divider(
                            height: 1,
                            indent: constraints.maxWidth * 0.15,
                            endIndent: constraints.maxWidth * 0.04,
                          );
                        },
                      ),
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
                  onPressed: () => _confirmSignOut(context),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign Out'),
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
