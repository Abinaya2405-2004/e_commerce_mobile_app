import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class PasswordRequirement {
  const PasswordRequirement(this.label, this.isSatisfied, this.errorMessage);

  final String label;
  final bool isSatisfied;
  final String errorMessage;
}

abstract final class PasswordRules {
  static final _uppercase = RegExp('[A-Z]');
  static final _lowercase = RegExp('[a-z]');
  static final _number = RegExp('[0-9]');
  static final _special = RegExp('[^A-Za-z0-9]');

  static List<PasswordRequirement> evaluate(String value) => [
    PasswordRequirement(
      'At least one uppercase letter',
      _uppercase.hasMatch(value),
      'Include at least one uppercase letter',
    ),
    PasswordRequirement(
      'At least one lowercase letter',
      _lowercase.hasMatch(value),
      'Include at least one lowercase letter',
    ),
    PasswordRequirement(
      'At least one number',
      _number.hasMatch(value),
      'Include at least one number',
    ),
    PasswordRequirement(
      'At least one special character',
      _special.hasMatch(value),
      'Include at least one special character',
    ),
    PasswordRequirement(
      'At least 8 characters',
      value.length >= 8,
      'Password must be at least 8 characters',
    ),
    PasswordRequirement(
      'No more than 20 characters',
      value.isNotEmpty && value.length <= 20,
      'Password must be no more than 20 characters',
    ),
  ];

  static String? errorFor(String? value) {
    if (value == null || value.isEmpty) return 'Enter a password';
    for (final requirement in evaluate(value)) {
      if (!requirement.isSatisfied) return requirement.errorMessage;
    }
    return null;
  }
}

class PasswordRequirements extends StatelessWidget {
  const PasswordRequirements({
    super.key,
    required this.password,
    this.heading = 'Password requirements',
  });

  final String password;
  final String heading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final requirements = PasswordRules.evaluate(password);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.all(AppTheme.responsiveExtent(context, 12)),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(
          AppTheme.responsiveExtent(context, 14),
        ),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: AppTheme.responsiveFontSize(
                context,
                AppTheme.authCaptionSize,
              ),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppTheme.responsiveExtent(context, 6)),
          for (final requirement in requirements)
            _RequirementRow(requirement: requirement),
        ],
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({required this.requirement});

  final PasswordRequirement requirement;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = requirement.isSatisfied
        ? colors.secondary
        : colors.onSurfaceVariant;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: AppTheme.responsiveExtent(context, 1),
      ),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Icon(
              requirement.isSatisfied
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              key: ValueKey(requirement.isSatisfied),
              color: color,
              size: AppTheme.responsiveExtent(context, 17),
            ),
          ),
          SizedBox(width: AppTheme.responsiveExtent(context, 8)),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 180),
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: color,
                fontSize: AppTheme.responsiveFontSize(
                  context,
                  AppTheme.authCaptionSize,
                ),
                fontWeight: requirement.isSatisfied
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
              child: Text(requirement.label),
            ),
          ),
        ],
      ),
    );
  }
}
