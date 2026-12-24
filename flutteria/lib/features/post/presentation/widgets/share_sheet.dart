import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/adaptive_sheet.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/share_links.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/network_media.dart';
import '../../../../data/providers.dart';
import '../providers/post_providers.dart';
import 'share_targets.dart';

/// Feuille « Partager » d'un post ou d'un spot (SHARE-06, SHARE-07) :
/// envoi dans une conversation, ou partage externe avec le lien profond
/// `https://hainu.fr/spotshare/post/<id>` (`/spot/<id>`).
Future<void> openShareSheet(BuildContext context, {String? postId, String? spotId}) {
  assert((postId == null) != (spotId == null), 'un post OU un spot');
  return showAdaptiveSheet<void>(context, builder: (_) => ShareSheet(postId: postId, spotId: spotId));
}

/// Texte partagé : « `titre tronqué à 80` — `lien` » (SHARE-02, SHARE-07).
String shareText(String title, String url) {
  final t = title.trim();
  final short = t.length > 80 ? '${t.substring(0, 80).trimRight()}…' : t;
  return short.isEmpty ? url : '$short — $url';
}

/// Ce qui est partagé : titre, vignette et lien.
class ShareTarget {
  const ShareTarget({required this.title, required this.url, this.thumbnailUrl});

  final String title;
  final String url;
  final String? thumbnailUrl;
}

class ShareSheet extends ConsumerWidget {
  const ShareSheet({super.key, this.postId, this.spotId});

  final String? postId;
  final String? spotId;

  ShareTarget _target(WidgetRef ref) {
    if (postId != null) {
      final post = ref.watch(postByIdProvider(postId!));
      return ShareTarget(title: post?.caption ?? '', url: postShareUrl(postId!), thumbnailUrl: post?.thumbnailUrl);
    }
    final spot = ref.watch(spotsByIdProvider)[spotId];
    return ShareTarget(title: spot?.title ?? '', url: spotShareUrl(spotId!), thumbnailUrl: spot?.coverUrl);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = _target(ref);
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.shareTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _Preview(target: target),
          const SizedBox(height: 16),
          Text(l10n.shareSendTo, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ShareTargetsRow(postId: postId, spotId: spotId),
          Divider(height: 28, color: context.colors.line),
          _ExternalRow(target: target),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.target});

  final ShareTarget target;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: colors.surface, border: Border.all(color: colors.line), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox.square(dimension: 48, child: NetworkMedia(url: target.thumbnailUrl)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(target.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(target.url, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: colors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Copier le lien · WhatsApp · E-mail · Plus… (feuille native du système).
class _ExternalRow extends StatelessWidget {
  const _ExternalRow({required this.target});

  final ShareTarget target;

  Future<void> _copy(BuildContext context) async {
    final l10n = context.l10n;
    await Clipboard.setData(ClipboardData(text: target.url));
    if (context.mounted) showInfoSnackBar(context, l10n.feedLinkCopied);
  }

  Future<void> _open(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = shareText(target.title, target.url);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _RoundAction(icon: Icons.link, label: l10n.shareCopyLink, onTap: () => _copy(context)),
        _RoundAction(
          icon: Icons.chat_outlined,
          label: l10n.shareWhatsapp,
          onTap: () => _open(Uri.https('wa.me', '/', {'text': text})),
        ),
        _RoundAction(
          icon: Icons.mail_outline,
          label: l10n.shareEmail,
          onTap: () => _open(Uri(scheme: 'mailto', query: 'subject=${Uri.encodeComponent(target.title)}&body=${Uri.encodeComponent(text)}')),
        ),
        _RoundAction(
          icon: Icons.ios_share,
          label: l10n.shareMore,
          onTap: () => SharePlus.instance.share(ShareParams(text: text, subject: target.title)),
        ),
      ],
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            CircleAvatar(radius: 28, backgroundColor: context.colors.surface2, child: Icon(icon, color: context.colors.fg)),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
