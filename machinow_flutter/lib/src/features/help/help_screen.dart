import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../app_info.dart';
import '../../data/support_store.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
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
    final sent = await widget.state.sendSupport(_topic, _text.text, contact: _contact.text);
    if (!mounted) return;
    setState(() => _sending = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(sent ? l10n.helpSent : l10n.helpTooLong)));
    if (sent) navigator.pop();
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
    final messages = state.supportInbox;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.inboxTitle)),
      body: messages.isEmpty
          ? Center(
              child: Text(l10n.inboxEmpty, style: TextStyle(color: context.palette.inkMuted)),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(Insets.lg),
              itemCount: messages.length,
              separatorBuilder: (_, _) => const SizedBox(height: Insets.md),
              itemBuilder: (context, i) {
                final m = messages[i];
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
                        ],
                      ),
                      const SizedBox(height: Insets.sm),
                      Text(m.text, style: const TextStyle(height: 1.4)),
                      const SizedBox(height: Insets.sm),
                      Text(
                        [
                          if (m.contact.isNotEmpty) m.contact,
                          m.role,
                          m.device,
                          'v${m.appVersion}',
                        ].join(' · '),
                        style: TextStyle(color: context.palette.inkMuted, fontSize: 12.5),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
