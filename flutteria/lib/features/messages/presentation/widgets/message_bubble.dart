import 'package:material_ui/material_ui.dart';

import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/message_rules.dart';
import 'message_format.dart';
import 'shared_cards.dart';

/// Une ligne de la conversation : avatar (série d'un autre), nom de
/// l'expéditeur (groupe), bulle ou carte partagée, heure, puis « Vu ».
class MessageRow extends StatelessWidget {
  const MessageRow({
    super.key,
    required this.message,
    required this.mine,
    required this.sender,
    required this.showSender,
    required this.showAvatar,
    required this.showTime,
    this.seenLabel,
  });

  final Message message;
  final bool mine;
  final AppUser? sender;

  /// Nom de l'expéditeur au-dessus de la bulle (groupe, début de série).
  final bool showSender;
  final bool showAvatar;

  /// Heure sous la bulle (mobile) ; sur desktop elle est dans l'infobulle.
  final bool showTime;

  /// « Vu », « Vu par 2 » ou « Envoyé » sous mon dernier message (MSG-08).
  final String? seenLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final small = TextStyle(fontSize: 11, color: colors.muted);
    final body = Column(
      crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (showSender)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 2),
            child: Text(sender?.displayName ?? '', style: small),
          ),
        Tooltip(
          message: message.createdAt == null ? '' : clock(message.createdAt!),
          child: MessageContent(message: message, mine: mine),
        ),
        if (showTime && message.createdAt != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
            child: Text(clock(message.createdAt!), style: small),
          ),
        // « Envoyé » → « Vu » en fondu quand l'autre lit (MSG-08).
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: seenLabel == null
              ? const SizedBox.shrink()
              : Padding(
                  key: ValueKey(seenLabel),
                  padding: const EdgeInsets.only(top: 4, right: 4),
                  child: Text(seenLabel!, style: small),
                ),
        ),
      ],
    );
    return _AppearAnimation(
      animate: _isFresh(message),
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!mine) _SenderAvatar(sender: sender, visible: showAvatar),
            if (!mine) const SizedBox(width: 8),
            Flexible(child: body),
          ],
        ),
      ),
    );
  }

  /// Un message reçu ou envoyé il y a moins de 10 s glisse en apparaissant ;
  /// les anciens messages s'affichent directement.
  static bool _isFresh(Message m) =>
      m.createdAt != null && DateTime.now().difference(m.createdAt!).inSeconds.abs() < 10;
}

class _SenderAvatar extends StatelessWidget {
  const _SenderAvatar({required this.sender, required this.visible});

  final AppUser? sender;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible || sender == null) return const SizedBox(width: 28);
    final uid = sender!.uid;
    return AppAvatar(url: sender!.avatarUrl, size: 28, onTap: () => context.openUser(uid));
  }
}

/// Contenu d'un message : bulle de texte, grand emoji, ou carte partagée.
class MessageContent extends StatelessWidget {
  const MessageContent({super.key, required this.message, required this.mine});

  final Message message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return switch (message.kind) {
      MessageKind.spot => SharedSpotCard(spotId: message.spotId!),
      MessageKind.post => SharedPostCard(postId: message.postId!),
      MessageKind.text when isEmojiOnly(message.text ?? '') =>
        Text(message.text!, style: const TextStyle(fontSize: 36)),
      MessageKind.text => Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: mine ? colors.primary : colors.surface2,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(mine ? 20 : 6),
            bottomRight: Radius.circular(mine ? 6 : 20),
          ),
        ),
        child: Text(
          message.text ?? '',
          style: TextStyle(fontSize: 14.5, height: 1.3, color: mine ? colors.onPrimary : colors.fg),
        ),
      ),
    };
  }
}

/// Apparition d'un nouveau message : fondu + léger glissement vers le haut.
class _AppearAnimation extends StatelessWidget {
  const _AppearAnimation({required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!animate) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child),
      ),
    );
  }
}
