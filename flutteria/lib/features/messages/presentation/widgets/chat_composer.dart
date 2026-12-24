import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/message_rules.dart';
import '../providers/messages_providers.dart';

/// Zone de saisie : emoji rapides (MSG-13), champ ≤ 1000 caractères, envoi.
///
/// En cas d'échec (hors ligne, MSG-15), le texte reste dans le champ et une
/// ligne « Message non envoyé · Réessayer » s'affiche. Compte suspendu :
/// la saisie est remplacée par le message traduit.
class ChatComposer extends ConsumerStatefulWidget {
  const ChatComposer({super.key, required this.conversationId, required this.desktop});

  final String conversationId;
  final bool desktop;

  @override
  ConsumerState<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends ConsumerState<ChatComposer> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  /// Desktop : la rangée d'emoji s'ouvre avec le bouton 🙂 (état local).
  bool _emojiOpen = false;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send(MessageDraft draft) async {
    final sender = ref.read(chatSenderProvider(widget.conversationId).notifier);
    final ok = await sender.send(draft);
    // On ne vide le champ qu'une fois le message parti (MSG-15).
    if (ok && draft.text != null && draft.text == _controller.text.trim()) _controller.clear();
  }

  void _submitText() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _send(MessageDraft.text(text));
    _focus.requestFocus();
  }

  void _sendEmoji(String emoji) {
    if (_emojiOpen) setState(() => _emojiOpen = false);
    _send(MessageDraft.text(emoji));
  }

  @override
  Widget build(BuildContext context) {
    final suspended = ref.watch(currentUserProvider.select((u) => u.value?.isSuspended ?? false));
    if (suspended) return const _SuspendedNotice();
    final showEmojis = !widget.desktop || _emojiOpen;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.bg,
        border: widget.desktop ? null : Border(top: BorderSide(color: context.colors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 4, 12, widget.desktop ? 16 : 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SendErrorLine(conversationId: widget.conversationId, onRetry: _retry),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                child: showEmojis ? _EmojiRow(onTap: _sendEmoji) : const SizedBox(width: double.infinity),
              ),
              _InputRow(
                controller: _controller,
                focusNode: _focus,
                desktop: widget.desktop,
                onSubmit: _submitText,
                onToggleEmoji: () => setState(() => _emojiOpen = !_emojiOpen),
                onHeart: () => _sendEmoji('❤️'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _retry() {
    final failed = ref.read(chatSenderProvider(widget.conversationId).notifier).lastFailed;
    if (failed != null) _send(failed);
  }
}

class _EmojiRow extends StatelessWidget {
  const _EmojiRow({required this.onTap});

  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (final e in quickEmojis)
          IconButton(
            tooltip: context.l10n.chatSendEmoji(e),
            onPressed: () => onTap(e),
            icon: Text(e, style: const TextStyle(fontSize: 22)),
          ),
      ],
    );
  }
}

/// Champ + bouton d'envoi. Le bouton n'est actif qu'avec du texte : on
/// écoute le contrôleur avec un `ValueListenableBuilder` (seul ce bouton
/// se reconstruit à chaque frappe).
class _InputRow extends StatelessWidget {
  const _InputRow({
    required this.controller,
    required this.focusNode,
    required this.desktop,
    required this.onSubmit,
    required this.onToggleEmoji,
    required this.onHeart,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool desktop;
  final VoidCallback onSubmit;
  final VoidCallback onToggleEmoji;
  final VoidCallback onHeart;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      maxLength: maxMessageLength,
      minLines: 1,
      maxLines: 4,
      textInputAction: TextInputAction.send,
      onSubmitted: (_) => onSubmit(),
      // Compteur seulement près de la limite.
      buildCounter: (context, {required currentLength, required isFocused, required maxLength}) =>
          currentLength > 900 ? Text('$currentLength/$maxLength') : null,
      decoration: InputDecoration(
        hintText: l10n.chatPlaceholder,
        hintStyle: TextStyle(color: colors.muted),
        // Fond transparent comme la maquette (le thème remplit les champs par défaut).
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: desktop ? InputBorder.none : _pill(colors.line),
        enabledBorder: desktop ? InputBorder.none : _pill(colors.line),
        focusedBorder: desktop ? InputBorder.none : _pill(colors.muted),
      ),
    );
    final button = ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => desktop
          ? _DesktopSendButton(hasText: value.text.trim().isNotEmpty, onSend: onSubmit, onHeart: onHeart)
          : _RoundSendButton(enabled: value.text.trim().isNotEmpty, onSend: onSubmit),
    );
    if (!desktop) {
      return Row(children: [Expanded(child: field), const SizedBox(width: 8), button]);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          IconButton(tooltip: l10n.chatEmoji, onPressed: onToggleEmoji,
              icon: const Icon(Icons.sentiment_satisfied_alt_outlined)),
          Expanded(child: field),
          button,
        ],
      ),
    );
  }

  static OutlineInputBorder _pill(Color color) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide(color: color));
}

class _RoundSendButton extends StatelessWidget {
  const _RoundSendButton({required this.enabled, required this.onSend});

  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedOpacity(
      opacity: enabled ? 1 : 0.4,
      duration: const Duration(milliseconds: 150),
      child: IconButton.filled(
        tooltip: context.l10n.commonSend,
        style: IconButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          disabledBackgroundColor: colors.primary,
          disabledForegroundColor: colors.onPrimary,
          fixedSize: const Size(44, 44),
        ),
        onPressed: enabled ? onSend : null,
        icon: const Icon(Icons.send_rounded, size: 20),
      ),
    );
  }
}

/// Desktop : « Envoyer » quand il y a du texte, sinon le bouton cœur
/// (bascule animée, comme la maquette).
class _DesktopSendButton extends StatelessWidget {
  const _DesktopSendButton({required this.hasText, required this.onSend, required this.onHeart});

  final bool hasText;
  final VoidCallback onSend;
  final VoidCallback onHeart;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      child: hasText
          ? TextButton(
              key: const ValueKey('send'),
              onPressed: onSend,
              child: Text(context.l10n.commonSend, style: const TextStyle(fontWeight: FontWeight.w600)),
            )
          : IconButton(
              key: const ValueKey('heart'),
              tooltip: context.l10n.chatSendHeart,
              onPressed: onHeart,
              icon: const Icon(Icons.favorite_border),
            ),
    );
  }
}

/// Erreur du dernier envoi, avec Réessayer (MSG-15).
class _SendErrorLine extends ConsumerWidget {
  const _SendErrorLine({required this.conversationId, required this.onRetry});

  final String conversationId;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chatSenderProvider(conversationId));
    final error = state.error;
    if (error == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Row(
      children: [
        Icon(Icons.error_outline, size: 18, color: context.colors.like),
        const SizedBox(width: 6),
        Expanded(
          child: Text(l10n.chatSendFailed(failureMessage(l10n, error)),
              style: TextStyle(fontSize: 12.5, color: context.colors.like)),
        ),
        TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
      ],
    );
  }
}

class _SuspendedNotice extends StatelessWidget {
  const _SuspendedNotice();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        color: context.colors.surface2,
        child: Text(context.l10n.coreSuspendedBanner,
            textAlign: TextAlign.center, style: TextStyle(color: context.colors.muted)),
      ),
    );
  }
}
