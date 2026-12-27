import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'common.dart';

/// A shop's round picture. With [ring], a terracotta ring around it, like an
/// Instagram story: it means the shop posted something today.
class ShopAvatar extends StatelessWidget {
  const ShopAvatar({
    super.key,
    required this.shopId,
    required this.cuisines,
    this.photo,
    this.size = 40,
    this.ring = false,
    this.seen = false,
    this.onTap,
    this.semanticLabel,
  });

  /// Decides the colour of the cloth.
  final String shopId;
  final List<String> cuisines;
  final Uint8List? photo;
  final double size;
  final bool ring;

  /// Every story was watched: the ring turns grey, like Instagram.
  final bool seen;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final inner = ring ? size - 8 : size;
    final picture = SizedBox.square(
      dimension: inner,
      child: RestaurantCover(
        shopId: shopId,
        cuisines: cuisines,
        photo: photo,
        pictureSize: inner * 0.86,
        borderRadius: BorderRadius.circular(inner),
      ),
    );
    Widget avatar = ring
        ? Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(2.5),
            decoration: seen
                ? BoxDecoration(shape: BoxShape.circle, color: context.palette.line)
                : BoxDecoration(shape: BoxShape.circle, color: context.palette.brand),
            child: Container(
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(shape: BoxShape.circle, color: context.palette.canvas),
              child: picture,
            ),
          )
        : picture;
    final tap = onTap;
    if (tap != null) {
      avatar = Semantics(
        button: true,
        label: semanticLabel,
        child: GestureDetector(onTap: tap, behavior: HitTestBehavior.opaque, child: avatar),
      );
    }
    return avatar;
  }
}
