import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../domain/restaurant.dart';
import '../../domain/shop_post.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Owner side: post today's special to the Feed, and see live posts.
class PostPanel extends StatelessWidget {
  const PostPanel({super.key, required this.state, required this.restaurant});

  final AppState state;
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final posts = state.myLivePosts;
    final full = posts.length >= ShopPost.maxLivePerShop;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.dynamic_feed_rounded, color: context.palette.brand),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: Text(
                  l10n.postPanelTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
              ),
            ],
          ),
          const SizedBox(height: Insets.xs),
          Text(
            restaurant.isApproved ? l10n.postPanelBody : l10n.postPanelPending,
            style: TextStyle(color: context.palette.inkMuted, height: 1.35),
          ),
          for (final post in posts) _MyPost(state: state, post: post),
          const SizedBox(height: Insets.md),
          if (full)
            Text(
              l10n.postLimit(ShopPost.maxLivePerShop),
              style: TextStyle(color: context.palette.inkMuted, fontSize: 14),
            )
          else
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  fullscreenDialog: true,
                  builder: (_) => PostComposer(state: state),
                ),
              ),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.postNew),
            ),
        ],
      ),
    );
  }
}

class _MyPost extends StatelessWidget {
  const _MyPost({required this.state, required this.post});

  final AppState state;
  final ShopPost post;

  @override
  Widget build(BuildContext context) {
    final left = ShopPost.lifetime - state.now.difference(post.createdAt);
    final hours = left.inMinutes <= 60 ? 1 : (left.inMinutes / 60).ceil();
    return Padding(
      padding: const EdgeInsets.only(top: Insets.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.text, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  '${postKindLabel(context.l10n, post.kind)} · ${context.l10n.postHoursLeft(hours)}',
                  style: TextStyle(color: context.palette.inkMuted, fontSize: 14),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.l10n.postDelete,
            onPressed: () => state.deleteMyPost(post.id),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}

/// Full-screen form for a new post: kind, text and a photo (required).
class PostComposer extends StatefulWidget {
  const PostComposer({super.key, required this.state});

  final AppState state;

  @override
  State<PostComposer> createState() => _PostComposerState();
}

class _PostComposerState extends State<PostComposer> {
  final _text = TextEditingController();
  PostKind _kind = PostKind.special;
  Uint8List? _photo;
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final bytes = await widget.state.pickPhoto();
    if (bytes != null && mounted) setState(() => _photo = bytes);
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _sending = true);
    final problem = await widget.state.addMyPost(_kind, _text.text, photo: _photo);
    if (!mounted) return;
    setState(() => _sending = false);
    final message = switch (problem) {
      null => l10n.postSent,
      PostProblem.empty => l10n.postEmpty,
      PostProblem.tooLong => l10n.postTooLong,
      PostProblem.hasLink => l10n.postHasLink,
      PostProblem.noPhoto => l10n.postNeedsPhoto,
      PostProblem.photoTooBig => l10n.photoTooBig,
      PostProblem.tooMany => l10n.postLimit(ShopPost.maxLivePerShop),
      PostProblem.noShop => l10n.postNoShop,
      PostProblem.notApproved => l10n.postNotApproved,
      PostProblem.notSent => l10n.sendFailed,
    };
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    if (problem == null) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photo = _photo;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.postNew)),
      body: ListView(
        padding: const EdgeInsets.all(Insets.lg),
        children: [
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final kind in PostKind.values)
                ChoiceChip(
                  label: Text(postKindLabel(l10n, kind)),
                  selected: _kind == kind,
                  onSelected: (_) => setState(() => _kind = kind),
                ),
            ],
          ),
          const SizedBox(height: Insets.lg),
          TextField(
            controller: _text,
            maxLength: ShopPost.maxLength,
            maxLines: 4,
            minLines: 3,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.postHint),
          ),
          const SizedBox(height: Insets.md),
          _PhotoPicker(
            photo: photo,
            onPick: _pickPhoto,
            onRemove: () => setState(() => _photo = null),
          ),
          const SizedBox(height: Insets.xl),
          if (photo == null)
            Padding(
              padding: const EdgeInsets.only(bottom: Insets.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: context.palette.inkMuted),
                  const SizedBox(width: Insets.xs + 2),
                  Flexible(
                    child: Text(
                      l10n.postNeedsPhoto,
                      style: TextStyle(color: context.palette.inkMuted, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          FilledButton.icon(
            onPressed: _sending || photo == null ? null : _send,
            icon: const Icon(Icons.send_rounded),
            label: Text(l10n.postSend),
          ),
        ],
      ),
    );
  }
}

/// The post's photo: a big "add a photo" area until one is picked, then the
/// photo with change and remove buttons.
class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({required this.photo, required this.onPick, required this.onRemove});

  final Uint8List? photo;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final bytes = photo;
    if (bytes == null) {
      return Material(
        color: palette.brandSoft,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Corners.md),
          side: BorderSide(color: context.palette.brand.withValues(alpha: 0.45), width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPick,
          child: SizedBox(
            height: 180,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo_rounded, size: 36, color: context.palette.brand),
                const SizedBox(height: Insets.sm),
                Text(
                  l10n.postAddPhoto,
                  style: TextStyle(color: palette.brandDark, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.postPhotoRequired,
                  style: TextStyle(color: palette.inkMuted, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Corners.md),
              image: DecorationImage(image: MemoryImage(bytes), fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(height: Insets.sm),
        Wrap(
          spacing: Insets.sm,
          children: [
            OutlinedButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l10n.changePhoto),
            ),
            OutlinedButton.icon(
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded),
              label: Text(l10n.postRemovePhoto),
            ),
          ],
        ),
      ],
    );
  }
}
