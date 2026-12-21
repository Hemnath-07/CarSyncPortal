import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/theme_settings_button.dart';
import '../../../data/demo_mode_provider.dart';
import '../../../data/demo_seed_data.dart';
import '../domain/user_role.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'owner@carsync.demo');
  final _passwordController = TextEditingController(text: 'demo1234');
  UserRole _selectedRole = UserRole.owner;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _selectRole(UserRole role) {
    setState(() {
      _selectedRole = role;
      if (ref.read(demoModeProvider)) {
        _emailController.text = DemoSeedData.userForRole(role).email;
      }
    });
  }

  Future<void> _submitLogin() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authControllerProvider.notifier).signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
          expectedRole: _selectedRole,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isDemoMode = ref.watch(demoModeProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.directions_car_filled_rounded,
                color: colorScheme.onPrimary,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              AppConstants.appName,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: FilterChip(
              avatar: Icon(
                isDemoMode ? Icons.science_outlined : Icons.cloud_done_outlined,
                size: 16,
              ),
              label: Text(isDemoMode ? 'Demo Mode' : 'Live Firebase'),
              selected: isDemoMode,
              onSelected: (value) =>
                  ref.read(demoModeProvider.notifier).setEnabled(value),
            ),
          ),
          const ThemeSettingsButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 920;

          final formCard = ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(isWide ? 32 : 22),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Sign in to your portal',
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isDemoMode
                            ? 'Demo/Mock Repository is enabled. Sign in or jump straight into any role below.'
                            : 'Authenticate with your Firebase account to access live Cloud Firestore data.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Select Role',
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<UserRole>(
                        segments: const [
                          ButtonSegment(
                            value: UserRole.owner,
                            label: Text('Owner'),
                            icon: Icon(Icons.analytics_outlined, size: 16),
                          ),
                          ButtonSegment(
                            value: UserRole.dealer,
                            label: Text('Dealer'),
                            icon: Icon(Icons.build_circle_outlined, size: 16),
                          ),
                          ButtonSegment(
                            value: UserRole.customer,
                            label: Text('Customer'),
                            icon: Icon(Icons.person_outline, size: 16),
                          ),
                        ],
                        selected: {_selectedRole},
                        onSelectionChanged: (selection) =>
                            _selectRole(selection.first),
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter your email address';
                          }
                          if (!value.contains('@')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.length < 4) {
                            return 'Enter at least 4 characters';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) => _submitLogin(),
                      ),
                      if (authState.errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.criticalColor.withAlpha(28),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppTheme.criticalColor.withAlpha(110),
                            ),
                          ),
                          child: Text(
                            authState.errorMessage!,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppTheme.criticalColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: authState.isLoading ? null : _submitLogin,
                        icon: authState.isLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.login_rounded),
                        label: Text(
                          authState.isLoading
                              ? 'Signing in...'
                              : 'Enter ${_selectedRole.label} Portal',
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                      if (isDemoMode) ...[
                        const SizedBox(height: 20),
                        const Divider(height: 1),
                        const SizedBox(height: 14),
                        Text(
                          'Instant Demo Previews',
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: UserRole.values.map((role) {
                            return OutlinedButton.icon(
                              onPressed: authState.isLoading
                                  ? null
                                  : () => ref
                                      .read(authControllerProvider.notifier)
                                      .signInAsDemoRole(role),
                              icon: Icon(
                                switch (role) {
                                  UserRole.owner => Icons.hub_outlined,
                                  UserRole.dealer => Icons.handyman_outlined,
                                  UserRole.customer =>
                                    Icons.directions_car_outlined,
                                },
                                size: 16,
                              ),
                              label: Text(role.label),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );

          final heroPanel = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withAlpha(28),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: colorScheme.primary.withAlpha(90)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sensors_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Real-Time OBD-II & Support Operations',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Connected-Car Diagnostics.\nUnified Across Every Role.',
                style: (isWide
                        ? textTheme.displaySmall
                        : textTheme.headlineMedium)
                    ?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.0,
                  height: 1.12,
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  'Connect fleet telemetry, dealer service bays, and driver support in one responsive workspace with automated critical fault escalation and SLA tracking.',
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _FeatureChip(
                    icon: Icons.analytics_outlined,
                    title: 'Company Owner',
                    detail: 'Fleet KPIs & escalations (/owner)',
                  ),
                  _FeatureChip(
                    icon: Icons.build_circle_outlined,
                    title: 'Dealer Service',
                    detail: 'Triage queue & SLA timers (/dealer)',
                  ),
                  _FeatureChip(
                    icon: Icons.health_and_safety_outlined,
                    title: 'Customer Portal',
                    detail: 'Health card, SOS & booking (/customer)',
                  ),
                ],
              ),
            ],
          );

          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : 20,
                vertical: 28,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 6, child: heroPanel),
                          const SizedBox(width: 48),
                          Expanded(flex: 5, child: Align(child: formCard)),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          heroPanel,
                          const SizedBox(height: 28),
                          Center(child: formCard),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: 235,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
