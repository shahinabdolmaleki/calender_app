import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calender_io/blocs/profile/profile_bloc.dart';
import 'package:calender_io/blocs/theme/theme_bloc.dart';
import 'package:calender_io/models/holiday.dart';
import 'package:calender_io/utils/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (ctx, profileState) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Font section
              _SectionLabel('App Font'),
              const SizedBox(height: 12),
              _FontSelector(current: profileState.font),
              const SizedBox(height: 28),

              // Theme toggle
              _SectionLabel('Appearance'),
              const SizedBox(height: 12),
              BlocBuilder<ThemeBloc, ThemeState>(
                builder: (ctx, ts) => _SettingRow(
                  icon: ts.mode == ThemeMode.dark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  label: 'Dark Mode',
                  trailing: Switch(
                    value: ts.mode == ThemeMode.dark,
                    onChanged: (_) => ctx.read<ThemeBloc>().add(ToggleTheme()),
                    activeColor: AppTheme.primaryPurple,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // European Holidays
              _SectionLabel('European Public Holidays'),
              const SizedBox(height: 4),
              Text(
                'Select countries to show holidays on your calendar',
                style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withOpacity(0.5)),
              ),
              const SizedBox(height: 12),
              _HolidayCountrySelector(
                  enabled: profileState.enabledHolidayCountries),
              const SizedBox(height: 28),

              // About
              _SectionLabel('About'),
              const SizedBox(height: 12),
              _SettingRow(
                icon: Icons.info_outline_rounded,
                label: 'Version',
                trailing: Text('1.0.0',
                    style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.onSurface.withOpacity(0.4))),
              ),
              _SettingRow(
                icon: Icons.code_rounded,
                label: 'Built with Flutter & BLoC',
                trailing:
                    Icon(Icons.favorite_rounded, size: 16, color: Colors.red.shade300),
              ),
              const SizedBox(height: 80),
            ],
          ),
        );
      },
    );
  }
}

class _FontSelector extends StatelessWidget {
  final AppFont current;
  const _FontSelector({required this.current});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fonts = [
      (AppFont.roboto, 'Roboto', 'Sans-serif'),
      (AppFont.serif, 'Serif', 'Traditional'),
      (AppFont.monospace, 'Mono', 'Monospaced'),
      (AppFont.cursive, 'Cursive', 'Elegant'),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: fonts.map((f) {
        final isSelected = current == f.$1;
        return GestureDetector(
          onTap: () => context.read<ProfileBloc>().add(ChangeFont(f.$1)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryPurple : theme.cardTheme.color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryPurple
                    : theme.colorScheme.outline.withOpacity(0.5),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Aa',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: _fontFamily(f.$1),
                      color: isSelected
                          ? Colors.white
                          : theme.colorScheme.onSurface,
                    )),
                const SizedBox(height: 2),
                Text(f.$2,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? Colors.white70
                          : theme.colorScheme.onSurface.withOpacity(0.5),
                    )),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  String _fontFamily(AppFont f) {
    switch (f) {
      case AppFont.roboto:    return 'Roboto';
      case AppFont.serif:     return 'serif';
      case AppFont.monospace: return 'monospace';
      case AppFont.cursive:   return 'cursive';
    }
  }
}

class _HolidayCountrySelector extends StatelessWidget {
  final Set<String> enabled;
  const _HolidayCountrySelector({required this.enabled});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: HolidayData.countryNames.entries.map((entry) {
        final code = entry.key;
        final name = entry.value;
        final flag = HolidayData.countryFlags[code] ?? '';
        final isEnabled = enabled.contains(code);

        return GestureDetector(
          onTap: () =>
              context.read<ProfileBloc>().add(ToggleHolidayCountry(code)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.only(bottom: 8),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isEnabled
                  ? AppTheme.primaryPurple.withOpacity(0.06)
                  : theme.cardTheme.color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isEnabled
                    ? AppTheme.primaryPurple.withOpacity(0.4)
                    : theme.colorScheme.outline.withOpacity(0.4),
              ),
            ),
            child: Row(children: [
              Text(flag, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface)),
                    Text('$code · Public Holidays',
                        style: TextStyle(
                            fontSize: 11,
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.4))),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: isEnabled ? AppTheme.primaryPurple : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isEnabled
                        ? AppTheme.primaryPurple
                        : theme.colorScheme.outline,
                    width: 1.5,
                  ),
                ),
                child: isEnabled
                    ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                    : null,
              ),
            ]),
          ),
        );
      }).toList(),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
          letterSpacing: 0.3,
        ));
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;
  const _SettingRow(
      {required this.icon, required this.label, required this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: theme.colorScheme.outline.withOpacity(0.4)),
      ),
      child: Row(children: [
        Icon(icon, size: 18, color: AppTheme.primaryPurple),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface))),
        trailing,
      ]),
    );
  }
}
