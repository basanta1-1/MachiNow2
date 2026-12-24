import '../../services/account_service.dart';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../app_info.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../theme/header_styles.dart';
import '../../widgets/actions.dart';
import '../../widgets/common.dart';
import '../admin/admin_review_screen.dart';
import '../help/help_screen.dart';
import '../welcome/auth_screen.dart';
import '../welcome/owner_intro_screen.dart';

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
        _Group(
          title: l10n.settingsAccount,
          children: [
            if (state.accountProvider case final provider?)
              ListTile(
                leading: const Icon(Icons.verified_user_rounded, color: Color(0xFF1E7A4F)),
                title: Text(switch (state.accountEmail) {
                  final email? => l10n.signedInAs(email),
                  null => l10n.signedInPreview(provider == 'email' ? l10n.providerEmail : provider),
                }, style: _titleStyle),
                trailing: TextButton(
                  onPressed: () {
                    // Owners land on the welcome screen: close this page first.
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    state.logOut();
                  },
                  child: Text(l10n.logOut),
                ),
              )
            else
              ListTile(
                leading: const Icon(Icons.person_outline_rounded),
                title: Text(l10n.notSignedIn, style: _titleStyle),
                subtitle: Text(l10n.customerAccountWhy),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AuthScreen(
                      state: state,
                      role: state.role ?? UserRole.customer,
                      startWithSignUp: false,
                    ),
                  ),
                ),
              ),
          ],
        ),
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
            if (!isOwner) _HeaderStylePicker(state: state),
          ],
        ),
        // Owners don't follow shops or need distances: these are customer settings.
        if (!isOwner) ...[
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
                leading: state.isLocating
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Icon(
                        state.usingRealLocation ? Icons.my_location_rounded : Icons.place_outlined,
                      ),
                title: Text(
                  state.isLocating ? l10n.locating : locationLabel(context, state),
                  style: _titleStyle,
                ),
                trailing: TextButton(
                  onPressed: state.isLocating
                      ? null
                      : () => RestaurantActions.locate(context, state),
                  child: Text(state.usingRealLocation ? l10n.updateLocation : l10n.useMyLocation),
                ),
              ),
            ],
          ),
        ],
        _Group(
          title: l10n.settingsPrivacy,
          children: [
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: Text(l10n.settingsWhatWeStore, style: _titleStyle),
              subtitle: Text(
                (state.isLive ? l10n.settingsWhatWeStoreBodyLive : l10n.settingsWhatWeStoreBody),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFD93025)),
              title: Text(
                l10n.settingsDeleteData,
                style: _titleStyle.copyWith(color: const Color(0xFFD93025)),
              ),
              onTap: () => _confirmDelete(context),
            ),
            if (state.isSignedIn)
              ListTile(
                leading: const Icon(Icons.person_remove_outlined, color: Color(0xFFD93025)),
                title: Text(
                  l10n.deleteAccount,
                  style: _titleStyle.copyWith(color: const Color(0xFFD93025)),
                ),
                subtitle: Text(l10n.deleteAccountSubtitle),
                onTap: () => _confirmDeleteAccount(context),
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
                subtitle: Text((state.isLive ? l10n.adminReviewBodyLive : l10n.adminReviewBody)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => AdminReviewScreen(state: state))),
              ),
              ListTile(
                leading: Badge(
                  isLabelVisible: state.supportInbox.isNotEmpty,
                  label: Text('${state.supportInbox.length}'),
                  child: const Icon(Icons.inbox_outlined),
                ),
                title: Text(l10n.inboxTitle, style: _titleStyle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => SupportInboxScreen(state: state))),
              ),
            ],
          ),
        _Group(
          title: l10n.settingsHelp,
          children: [
            ListTile(
              leading: const Icon(Icons.help_outline_rounded),
              title: Text(l10n.helpTitle, style: _titleStyle),
              subtitle: Text(l10n.helpSubtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => HelpScreen(state: state))),
            ),
            ListTile(
              leading: const Icon(Icons.support_agent_rounded),
              title: Text(l10n.helpReport, style: _titleStyle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => ReportProblemScreen(state: state))),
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
            if (!state.isLive)
              ListTile(
                leading: const Icon(Icons.restart_alt_rounded),
                title: Text(l10n.settingsSamples, style: _titleStyle),
                subtitle: Text(l10n.restoreSamples),
                onTap: () => _confirmRestore(context),
              ),
            _LinkTile(
              icon: Icons.privacy_tip_outlined,
              title: l10n.settingsPrivacyPolicy,
              url: privacyPolicyUrl,
            ),
            _LinkTile(icon: Icons.gavel_rounded, title: l10n.settingsTerms, url: termsUrl),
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
              subtitle: switch (state.adminStatus) {
                final status? => Text('${state.accountProvider} · $status'),
                null => null,
              },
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
    // Owners need an account: guests sign in first.
    if (next == UserRole.owner && !state.isSignedIn) {
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => OwnerIntroScreen(state: state)));
      return;
    }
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
    if (confirmed != true || !context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    await state.deleteCustomerData();
    messenger.showSnackBar(SnackBar(content: Text(l10n.dataDeleted)));
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final needsPassword = state.isLive && state.accountProvider == 'email';
    final password = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteAccountTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.deleteAccountBody),
            if (state.isLive && !needsPassword) ...[
              const SizedBox(height: Insets.md),
              Text(l10n.deleteAccountGoogleNote),
            ],
            if (needsPassword) ...[
              const SizedBox(height: Insets.md),
              TextField(
                controller: password,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(labelText: l10n.deleteAccountPassword),
              ),
            ],
          ],
        ),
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
    final typed = password.text;
    password.dispose();
    if (confirmed != true) return;
    try {
      await state.deleteAccount(password: needsPassword ? typed : null);
    } on SignInException catch (e) {
      final text = e.problem == SignInProblem.differentAccount
          ? l10n.signInDifferentAccount
          : signInProblemText(l10n, e.problem);
      if (text != null) messenger.showSnackBar(SnackBar(content: Text(text)));
      return;
    }
    navigator.popUntil((route) => route.isFirst);
    messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountDone)));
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

/// Swatches for the Explore header look: sunset, sakura, matcha, indigo,
/// marigold. Each one shows its colours and pattern.
class _HeaderStylePicker extends StatelessWidget {
  const _HeaderStylePicker({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = {
      HeaderStyle.sunset: l10n.styleSunset,
      HeaderStyle.sakura: l10n.styleSakura,
      HeaderStyle.matcha: l10n.styleMatcha,
      HeaderStyle.indigo: l10n.styleIndigo,
      HeaderStyle.marigold: l10n.styleMarigold,
    };
    final current = state.headerStyle;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wallpaper_rounded),
              const SizedBox(width: Insets.lg),
              Text(l10n.settingsHeaderStyle, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: Insets.md),
          Wrap(
            spacing: 10,
            runSpacing: Insets.md,
            children: [
              for (final style in HeaderStyle.values)
                Semantics(
                  button: true,
                  selected: style == current,
                  label: names[style],
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: () => state.setHeaderStyle(style),
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(Corners.md),
                            border: Border.all(
                              color: style == current ? context.palette.ink : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: HeaderBackground(
                            style: style,
                            borderRadius: const BorderRadius.all(Radius.circular(12)),
                            child: const SizedBox.expand(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          names[style]!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: style == current ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A row that opens a web page in the browser.
class _LinkTile extends StatelessWidget {
  const _LinkTile({required this.icon, required this.title, required this.url});

  final IconData icon;
  final String title;
  final String url;

  @override
  Widget build(BuildContext context) => Link(
    uri: Uri.parse(url),
    target: LinkTarget.blank,
    builder: (context, open) => ListTile(
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
      onTap: open,
    ),
  );
}
