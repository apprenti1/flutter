import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../domain/usecases/usecases.dart';
import '../providers/create_providers.dart';
import 'media_preview.dart';
import 'media_strip.dart';

/// Étape 1 : photos et vidéos (caméra, vidéo, galerie), ordre réglable, 10 au plus.
class StepMedia extends ConsumerWidget {
  const StepMedia({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(createPostProvider.select((s) => s.media.length));
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        context.isDesktop
            ? const SizedBox(height: 420, child: _BigPreview())
            : const AspectRatio(aspectRatio: 4 / 5, child: _BigPreview()),
        if (count > 1) const _OrderRow(),
        if (count > 0) const MediaStrip(removable: true),
        const _MediaIssueText(),
        const SizedBox(height: 8),
        const _PickButtons(),
      ],
    );
  }
}

/// Grand aperçu du média sélectionné, ou invitation à en ajouter.
class _BigPreview extends ConsumerWidget {
  const _BigPreview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(createPostProvider.select((s) => s.activeMedia));
    final count = ref.watch(createPostProvider.select((s) => s.media.length));
    final checking = ref.watch(createPostProvider.select((s) => s.checkingVideo));
    final colors = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: colors.surface2,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: active == null
                  ? const _EmptyPreview()
                  : DraftMediaView(
                      key: ValueKey('${active.id}-${active.annotatedBytes?.length}'),
                      media: active,
                      fit: context.isDesktop ? BoxFit.contain : BoxFit.cover,
                    ),
            ),
            if (count > 0) Positioned(top: 12, right: 12, child: _Pill(text: '$count/${MediaRules.maxItems}')),
            if (checking) const _CheckingOverlay(),
          ],
        ),
      ),
    );
  }
}

class _EmptyPreview extends StatelessWidget {
  const _EmptyPreview();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.photo_library_outlined, size: 56, color: colors.muted),
            const SizedBox(height: 8),
            Text(l10n.createAddMedia, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            Text(
              l10n.createAddMediaHint(MediaRules.maxItems, MediaRules.maxVideoSeconds),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: colors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
    child: Text(
      text,
      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}

class _CheckingOverlay extends StatelessWidget {
  const _CheckingOverlay();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black45,
    child: Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
          const SizedBox(width: 8),
          Text(
            context.l10n.createCheckingVideo,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}

/// « Ordre : … » + flèches ← → qui déplacent le média sélectionné.
class _OrderRow extends ConsumerWidget {
  const _OrderRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(createPostProvider.select((s) => s.activeIndex));
    final count = ref.watch(createPostProvider.select((s) => s.media.length));
    final notifier = ref.read(createPostProvider.notifier);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(l10n.createOrderHint, style: TextStyle(fontSize: 12.5, color: context.colors.muted)),
          ),
          IconButton(
            tooltip: l10n.createMoveLeft,
            onPressed: index > 0 ? () => notifier.moveActive(-1) : null,
            icon: const Icon(Icons.arrow_circle_left_outlined),
          ),
          IconButton(
            tooltip: l10n.createMoveRight,
            onPressed: index < count - 1 ? () => notifier.moveActive(1) : null,
            icon: const Icon(Icons.arrow_circle_right_outlined),
          ),
        ],
      ),
    );
  }
}

/// Message d'erreur des règles des médias (10 max, 60 s, 5 Mo / 50 Mo…).
class _MediaIssueText extends ConsumerWidget {
  const _MediaIssueText();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issue = ref.watch(createPostProvider.select((s) => s.mediaIssue));
    final colors = context.colors;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: issue == null
          ? const SizedBox(width: double.infinity, height: 4)
          : Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error, size: 15, color: colors.like),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(mediaIssueText(context, issue), style: TextStyle(fontSize: 12.5, color: colors.like)),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Texte traduit d'un problème de média.
String mediaIssueText(BuildContext context, MediaIssue issue) {
  final l10n = context.l10n;
  return switch (issue.code) {
    MediaIssueCode.tooMany => l10n.createErrorMaxMedia(MediaRules.maxItems),
    MediaIssueCode.videoTooLong => l10n.createErrorVideoLong(
      formatDuration(issue.duration ?? Duration.zero),
      MediaRules.maxVideoSeconds,
    ),
    MediaIssueCode.imageTooLarge => l10n.createErrorImageBig(MediaRules.maxImageBytes ~/ (1024 * 1024)),
    MediaIssueCode.videoTooLarge => l10n.createErrorVideoBig(MediaRules.maxVideoBytes ~/ (1024 * 1024)),
    MediaIssueCode.unreadable => l10n.createErrorVideoUnreadable(issue.fileName),
    MediaIssueCode.pickFailed => l10n.createErrorPick,
  };
}

/// Photo (caméra), Vidéo (caméra), Galerie (plusieurs fichiers).
class _PickButtons extends ConsumerWidget {
  const _PickButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final full = ref.watch(createPostProvider.select((s) => s.media.length >= MediaRules.maxItems));
    final notifier = ref.read(createPostProvider.notifier);
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _PickButton(
            icon: Icons.photo_camera_outlined,
            label: l10n.createPhoto,
            primary: true,
            onPressed: full ? null : notifier.takePhoto,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PickButton(
            icon: Icons.videocam_outlined,
            label: l10n.createVideo,
            onPressed: full ? null : notifier.recordVideo,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PickButton(
            icon: Icons.photo_library_outlined,
            label: l10n.createGallery,
            onPressed: full ? null : notifier.pickFromGallery,
          ),
        ),
      ],
    );
  }
}

class _PickButton extends StatelessWidget {
  const _PickButton({required this.icon, required this.label, required this.onPressed, this.primary = false});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label, overflow: TextOverflow.ellipsis),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        backgroundColor: primary ? colors.primary : colors.surface2,
        foregroundColor: primary ? colors.onPrimary : colors.fg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}
