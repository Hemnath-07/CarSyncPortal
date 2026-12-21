import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_mode_provider.dart';
import '../theme/theme_controller.dart';

/// Settings gear icon button in the top bar that opens a popover/sheet
/// containing dark/light mode, multi-color accent switcher, and Demo Mode toggle.
class ThemeSettingsButton extends ConsumerWidget {
  const ThemeSettingsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'Appearance & Data Settings',
      icon: const Icon(Icons.settings_outlined),
      offset: const Offset(0, 44),
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 320),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (_) {},
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          padding: const EdgeInsets.all(16),
          child: _SettingsPanelContent(
            onToggleBrightness: () =>
                ref.read(themeControllerProvider.notifier).toggleBrightness(),
            onSelectAccent: (accent) =>
                ref.read(themeControllerProvider.notifier).setAccent(accent),
            onToggleDemoMode: () =>
                ref.read(demoModeProvider.notifier).toggle(),
          ),
        ),
      ],
    );
  }
}

class _SettingsPanelContent extends ConsumerWidget {
  const _SettingsPanelContent({
    required this.onToggleBrightness,
    required this.onSelectAccent,
    required this.onToggleDemoMode,
  });

  final VoidCallback onToggleBrightness;
  final ValueChanged<AppAccentPalette> onSelectAccent;
  final VoidCallback onToggleDemoMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveTheme = ref.watch(themeControllerProvider);
    final liveDemo = ref.watch(demoModeProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.palette_outlined, size: 18, color: colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Theme & Settings',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Material(
          color: colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onToggleBrightness,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    liveTheme.isDark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    size: 18,
                    color: colorScheme.onSurface,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      liveTheme.isDark ? 'Dark Mode' : 'Light Mode',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Switch(
                    value: liveTheme.isDark,
                    onChanged: (_) => onToggleBrightness(),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Accent Palette',
          style: textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppAccentPalette.values.map((palette) {
            final isSelected = liveTheme.accent == palette;
            return Tooltip(
              message: palette.label,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onSelectAccent(palette),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: palette.seedColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? colorScheme.onSurface
                          : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        const Divider(height: 1),
        const SizedBox(height: 10),
        Material(
          color: colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onToggleDemoMode,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    liveDemo ? Icons.science_outlined : Icons.cloud_done_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          liveDemo ? 'Demo / Mock Data' : 'Live Firebase',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          liveDemo
                              ? 'Preview all roles offline'
                              : 'Using Cloud Firestore',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: liveDemo,
                    onChanged: (_) => onToggleDemoMode(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
