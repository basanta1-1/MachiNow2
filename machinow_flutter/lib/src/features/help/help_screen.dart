import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../app_info.dart';
import '../../data/report_store.dart';
import '../../data/support_store.dart';
import '../admin/reported_shop_screen.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
import '../../widgets/common.dart';

/// Help & FAQ: answers for the user's side of the app, and a way to reach
/// the MachiNow team.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isOwner = state.role == UserRole.owner;
    final faqs = isOwner
        ? [
            (l10n.faqOwnerQ1, l10n.faqOwnerA1),
            (l10n.faqOwnerQ2, l10n.faqOwnerA2),
            (l10n.faqOwnerQ3, l10n.faqOwnerA3),
            (l10n.faqOwnerQ4, l10n.faqOwnerA4),
            (l10n.faqOwnerQ5, l10n.faqOwnerA5),
          ]
        : [
            (l10n.faqCustomerQ1, l10n.faqCustomerA1),
            (l10n.faqCustomerQ2, l10n.faqCustomerA2),
            (l10n.faqCustomerQ3, l10n.faqCustomerA3),
            (l10n.faqCustomerQ4, l10n.faqCustomerA4),
            (l10n.faqCustomerQ5, l10n.faqCustomerA5),
          ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, Insets.xxl),
        children: [
          SectionLabel(l10n.helpFaq),
          Panel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (question, answer) in faqs)
                  ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    title: Text(question, style: const TextStyle(fontWeight: FontWeight.w700)),
                    childrenPadding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.lg),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(answer, style: TextStyle(color: context.palette.inkMuted, height: 1.4)),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: Insets.xl),
          SectionLabel(l10n.helpStillStuck),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.helpContactBody, style: const TextStyle(height: 1.4)),
                const SizedBox(height: Insets.md),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => ReportProblemScreen(state: state)),
                  ),
                  icon: const Icon(Icons.support_agent_rounded),
                  label: Text(l10n.helpReport),
                ),
                const SizedBox(height: Insets.sm),
                Link(
                  uri: Uri(scheme: 'mailto', path: supportEmail),
                  builder: (context, open) => OutlinedButton.icon(
                    onPressed: open,
                    icon: const Icon(Icons.mail_outline_rounded),
                    label: Text(l10n.helpEmailUs(supportEmail)),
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

/// "Report a problem": topic, what happened, optional contact. The app
/// version, role and device are attached so nobody has to ask.
class ReportProblemScreen extends StatefulWidget {
  const ReportProblemScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  final _text = TextEditingController();
  final _contact = TextEditingController();
  SupportTopic _topic = SupportTopic.bug;
  bool _sending = false;
  bool _showEmptyError = false;

  @override
  void dispose() {
    _text.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_text.text.trim().isEmpty) {
      setState(() => _showEmptyError = true);
      return;
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _sending = true);
    bool? sent;
    try {
      sent = await widget.state.sendSupport(_topic, _text.text, contact: _contact.text);
    } on Exception {
      sent = null;
    }
    if (!mounted) return;
    setState(() => _sending = false);
    final message = switch (sent) {
      true => l10n.helpSent,
      false => l10n.helpTooLong,
      null => l10n.sendFailed,
    };
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    if (sent == true) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpReport)),
      body: ListView(
        padding: const EdgeInsets.all(Insets.lg),
        children: [
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final topic in SupportTopic.values)
                ChoiceChip(
                  label: Text(supportTopicLabel(l10n, topic)),
                  selected: _topic == topic,
                  onSelected: (_) => setState(() => _topic = topic),
                ),
            ],
          ),
          const SizedBox(height: Insets.lg),
          TextField(
            controller: _text,
            maxLength: SupportMessage.maxText,
            minLines: 4,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) {
              if (_showEmptyError) setState(() => _showEmptyError = false);
            },
            decoration: InputDecoration(
              labelText: l10n.helpWhatHappened,
              hintText: l10n.helpWhatHappenedHint,
              alignLabelWithHint: true,
              errorText: _showEmptyError ? l10n.helpEmpty : null,
            ),
          ),
          const SizedBox(height: Insets.sm),
          TextField(
            controller: _contact,
            maxLength: SupportMessage.maxContact,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: l10n.helpContactLabel,
              helperText: l10n.helpContactHelper,
              helperMaxLines: 2,
              counterText: '',
            ),
          ),
          const SizedBox(height: Insets.md),
          Text(
            l10n.helpAttached(widget.state.role?.name ?? '-'),
            style: TextStyle(color: context.palette.inkFaint, fontSize: 12.5),
          ),
          const SizedBox(height: Insets.xl),
          FilledButton.icon(
            onPressed: _sending ? null : _send,
            icon: const Icon(Icons.send_rounded),
            label: Text(l10n.helpSend),
          ),
        ],
      ),
    );
  }
}

String supportTopicLabel(AppLocalizations l10n, SupportTopic topic) => switch (topic) {
  SupportTopic.bug => l10n.topicBug,
  SupportTopic.account => l10n.topicAccount,
  SupportTopic.myShop => l10n.topicMyShop,
  SupportTopic.idea => l10n.topicIdea,
  SupportTopic.other => l10n.topicOther,
};

/// Admin: messages from users, newest first.
class SupportInboxScreen extends StatelessWidget {
  const SupportInboxScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.inboxTitle)),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final messages = state.supportInbox;
          final reports = state.shopReports;
          if (messages.isEmpty && reports.isEmpty) {
            return Center(
              child: Text(l10n.inboxEmpty, style: TextStyle(color: context.palette.inkMuted)),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(Insets.lg),
            children: [
              if (reports.isNotEmpty) ...[
                SectionLabel(l10n.inboxShopReports),
                for (final group in state.reportedShops) ...[
                  _ReportedShopRow(state: state, shopId: group.shopId, reports: group.reports),
                  const SizedBox(height: Insets.sm),
                ],
                const SizedBox(height: Insets.lg),
              ],
              if (messages.isNotEmpty) SectionLabel(l10n.inboxMessages),
              for (final m in messages) ...[
                _MessageCard(state: state, message: m),
                const SizedBox(height: Insets.md),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.state, required this.message});

  final AppState state;
  final SupportMessage message;

  Future<void> _delete(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.inboxDeleteTitle),
        content: Text(l10n.inboxDeleteBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await saveWithFeedback(context, () => state.deleteSupport(message.id), failed: l10n.sendFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = message;
    final contact = m.contact;
    final isEmail = contact.contains('@') && !contact.contains(' ');
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Tag(supportTopicLabel(l10n, m.topic), icon: Icons.label_outline_rounded),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: Text(
                  formatAgo(l10n, m.createdAt, state.now),
                  textAlign: TextAlign.end,
                  style: TextStyle(color: context.palette.inkFaint, fontSize: 12.5),
                ),
              ),
              IconButton(
                tooltip: l10n.inboxDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _delete(context),
              ),
            ],
          ),
          const SizedBox(height: Insets.sm),
          SelectableText(m.text, style: const TextStyle(height: 1.4)),
          const SizedBox(height: Insets.sm),
          Text(
            [m.role, m.device, 'v${m.appVersion}'].where((t) => t.isNotEmpty).join(' · '),
            style: TextStyle(color: context.palette.inkMuted, fontSize: 12.5),
          ),
          if (contact.isNotEmpty) ...[
            const SizedBox(height: Insets.sm),
            if (isEmail)
              Link(
                uri: Uri(scheme: 'mailto', path: contact, query: 'subject=MachiNow'),
                builder: (context, open) => OutlinedButton.icon(
                  onPressed: open,
                  icon: const Icon(Icons.reply_rounded),
                  label: Text(l10n.inboxReply(contact)),
                ),
              )
            else
              SelectableText(contact, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ],
      ),
    );
  }
}

/// One reported shop in the admin inbox: how many reports, the latest
/// reason and note. Opens the shop's reports and the moderation actions.
class _ReportedShopRow extends StatelessWidget {
  const _ReportedShopRow({required this.state, required this.shopId, required this.reports});

  final AppState state;
  final String shopId;
  final List<ShopReport> reports;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final shop = state.restaurantById(shopId);
    final latest = reports.first;
    final flagged = reports.length >= reportsToFlag;
    final warning = state.warningFor(shopId);
    final error = Theme.of(context).colorScheme.error;
    return Panel(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ReportedShopScreen(state: state, shopId: shopId),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.flag_rounded, color: flagged ? error : palette.inkFaint),
              const SizedBox(width: Insets.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop?.name ?? l10n.inboxUnknownShop,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      reportReasonLabel(l10n, latest.reason),
                      style: TextStyle(color: palette.inkMuted),
                    ),
                    if (latest.note.isNotEmpty)
                      Text(
                        latest.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: palette.ink, height: 1.35),
                      ),
                    const SizedBox(height: Insets.sm),
                    Wrap(
                      spacing: Insets.sm,
                      runSpacing: Insets.xs,
                      children: [
                        Tag(
                          l10n.modReportCount(reports.length),
                          color: flagged ? error : null,
                          background: flagged ? Theme.of(context).colorScheme.errorContainer : null,
                        ),
                        if (warning != null)
                          Tag(
                            l10n.modWarnedTimes(warning.count),
                            icon: Icons.warning_amber_rounded,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Insets.sm),
              Text(
                formatAgo(l10n, latest.createdAt, state.now),
                style: TextStyle(color: palette.inkFaint, fontSize: 12.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
