import 'package:material_ui/material_ui.dart';

import '../../app_info.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
import '../../widgets/common.dart';
import '../admin/admin_review_screen.dart';

/// Settings tab: profile, look, alerts, location, privacy, about.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isOwner = state.role == UserRole.owner;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xl, Insets.lg, Insets.xxl),
      children: [
        Text(l10n.navSettings, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: Insets.lg),
        _ProfileCard(state: state),
        _Group(
          title: l10n.settingsRole,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        isOwner ? Icons.storefront_rounded : Icons.restaurant_rounded,
                        color: AppColors.brand,
                      ),
                      const SizedBox(width: Insets.lg),
                      Expanded(
                        child: Text(
                          isOwner ? l10n.roleOwnerName : l10n.roleCustomerName,
                          style: _titleStyle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Insets.md),
                  OutlinedButton.icon(
                    onPressed: () => _switchRole(context),
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: Text(isOwner ? l10n.switchToCustomer : l10n.switchToOwner),
                  ),
                ],
              ),
            ),
          ],
        ),
        _Group(
          title: l10n.settingsAppearance,
          children: [
            _ChoiceRow<String?>(
              icon: Icons.palette_outlined,
              title: l10n.settingsTheme,
              value: state.theme,
              options: {null: l10n.themeSystem, 'light': l10n.themeLight, 'dark': l10n.themeDark},
              onChanged: state.setTheme,
            ),
            _ChoiceRow<String?>(
              icon: Icons.translate_rounded,
              title: l10n.settingsLanguage,
              value: state.languageCode,
              options: {null: l10n.themeSystem, 'en': 'English', 'ja': '日本語'},
              onChanged: state.setLanguage,
            ),
          ],
        ),
        _Group(
          title: l10n.settingsNotifications,
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.notifications_active_outlined),
              title: Text(l10n.settingsSeatAlerts, style: _titleStyle),
              subtitle: Text(l10n.settingsSeatAlertsBody),
              value: state.seatAlertsOn,
              onChanged: state.setSeatAlertsOn,
            ),
          ],
        ),
        _Group(
          title: l10n.settingsLocation,
          children: [
            ListTile(
              leading: Icon(
                state.usingRealLocation ? Icons.my_location_rounded : Icons.place_outlined,
              ),
              title: Text(
                state.usingRealLocation ? l10n.settingsLocationOn : l10n.settingsLocationOff,
                style: _titleStyle,
              ),
              trailing: state.usingRealLocation
                  ? null
                  : TextButton(onPressed: state.locateCustomer, child: Text(l10n.useMyLocation)),
            ),
          ],
        ),
        _Group(
          title: l10n.settingsPrivacy,
          children: [
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: Text(l10n.settingsWhatWeStore, style: _titleStyle),
              subtitle: Text(l10n.settingsWhatWeStoreBody),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFD93025)),
              title: Text(
                l10n.settingsDeleteData,
                style: _titleStyle.copyWith(color: const Color(0xFFD93025)),
              ),
              onTap: () => _confirmDelete(context),
            ),
          ],
        ),
        if (state.isAdmin)
          _Group(
            title: l10n.adminSection,
            children: [
              ListTile(
                leading: Badge(
                  isLabelVisible: state.pendingShops.isNotEmpty,
                  label: Text('${state.pendingShops.length}'),
                  child: const Icon(Icons.fact_check_outlined),
                ),
                title: Text(l10n.adminReview, style: _titleStyle),
                subtitle: Text(l10n.adminReviewBody),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => AdminReviewScreen(state: state))),
              ),
            ],
          ),
        _Group(
          title: l10n.settingsAbout,
          children: [
            ListTile(
              leading: const Icon(Icons.ios_share_rounded),
              title: Text(l10n.settingsTellFriend, style: _titleStyle),
              onTap: () =>
                  RestaurantActions.shareTextAndConfirm(context, state, l10n.tellFriendText),
            ),
            ListTile(
              leading: const Icon(Icons.restart_alt_rounded),
              title: Text(l10n.settingsSamples, style: _titleStyle),
              subtitle: Text(l10n.restoreSamples),
              onTap: () => _confirmRestore(context),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(l10n.settingsLicenses, style: _titleStyle),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'MachiNow',
                applicationVersion: appVersion,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(l10n.settingsVersion, style: _titleStyle),
              trailing: Text(appVersion, style: TextStyle(color: context.palette.inkMuted)),
            ),
          ],
        ),
      ],
    );
  }

  static const _titleStyle = TextStyle(fontWeight: FontWeight.w700);

  Future<void> _switchRole(BuildContext context) async {
    final next = state.role == UserRole.owner ? UserRole.customer : UserRole.owner;
    // Settings may be a pushed page (owner side): go back to the new home.
    Navigator.of(context).popUntil((route) => route.isFirst);
    await state.setRole(next);
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteDataTitle),
        content: Text(l10n.deleteDataBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD93025)),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await state.deleteCustomerData();
    messenger.showSnackBar(SnackBar(content: Text(l10n.dataDeleted)));
  }

  Future<void> _confirmRestore(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.restoreTitle),
        content: Text(l10n.restoreBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.restore)),
        ],
      ),
    );
    if (confirmed == true) await state.restoreSampleRestaurants();
  }
}

/// Name (no password yet: real accounts come with Firebase Auth).
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = state.customerName;
    return Panel(
      padding: const EdgeInsets.all(Insets.lg),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: const BoxDecoration(gradient: AppColors.sunset, shape: BoxShape.circle),
            child: name == null
                ? const Icon(Icons.person_rounded, color: Colors.white, size: 28)
                : Text(
                    name.characters.first.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          const SizedBox(width: Insets.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsProfile,
                  style: TextStyle(color: context.palette.inkMuted, fontSize: 13),
                ),
                Text(
                  name ?? l10n.settingsNameNotSet,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          if (name != null)
            TextButton(onPressed: state.signOut, child: Text(l10n.signOut))
          else
            FilledButton(
              onPressed: () => _askName(context),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              child: Text(l10n.signIn),
            ),
        ],
      ),
    );
  }

  Future<void> _askName(BuildContext context) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.yourName),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (value) => Navigator.pop(context, value),
          decoration: InputDecoration(hintText: l10n.yourName, counterText: ''),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(l10n.saveButton),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.trim().isNotEmpty) await state.signIn(name);
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Insets.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: Insets.xs),
            child: SectionLabel(title),
          ),
          Panel(
            padding: const EdgeInsets.symmetric(vertical: Insets.xs),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

/// A row with a small segmented choice, e.g. Theme: Match phone / Light / Dark.
class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: context.palette.inkMuted),
              const SizedBox(width: Insets.lg),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: Insets.md),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final entry in options.entries)
                ChoiceChip(
                  label: Text(entry.value),
                  selected: entry.key == value,
                  showCheckmark: false,
                  onSelected: (_) => onChanged(entry.key),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
