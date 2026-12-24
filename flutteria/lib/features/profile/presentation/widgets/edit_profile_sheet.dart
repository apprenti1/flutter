import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/errors/field_error_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/adaptive_sheet.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/validators.dart';
import '../providers/edit_profile_controller.dart';

/// Ouvre « Modifier le profil » (`openEditProfile` des maquettes).
Future<void> showEditProfileSheet(BuildContext context) {
  return showAdaptiveSheet<void>(context, builder: (_) => const EditProfileSheet());
}

/// Formulaire du profil : nom (≤ 50), bio (≤ 300), pseudo, photo (PROF-07).
/// Validation en temps réel ; « Enregistrer » est désactivé tant qu'il y a une erreur.
class EditProfileSheet extends ConsumerStatefulWidget {
  const EditProfileSheet({super.key});

  @override
  ConsumerState<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<EditProfileSheet> {
  // Les contrôleurs de texte vivent dans le State : il faut les libérer (dispose).
  late final AppUser? _user = ref.read(currentUserProvider).value;
  late final _name = TextEditingController(text: _user?.displayName ?? '');
  late final _bio = TextEditingController(text: _user?.bio ?? '');
  late final _handle = TextEditingController(text: _user?.handle ?? '');

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _handle.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final edit = ProfileEdit(
      displayName: _name.text.trim(),
      bio: _bio.text.trim(),
      handle: _handle.text,
      avatarUrl: ref.read(avatarUploadProvider).value,
    );
    final ok = await ref.read(editProfileProvider.notifier).save(edit);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      showInfoSnackBar(context, l10n.profileSaved);
    } else {
      final error = ref.read(editProfileProvider).error;
      // Un pseudo pris s'affiche sous le champ ; les autres erreurs en toast.
      if (error != null && error is! ConflictFailure) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      // Revalide à chaque frappe dans l'un des trois champs.
      listenable: Listenable.merge([_name, _bio, _handle]),
      builder: (context, _) {
        final nameError = fieldErrorMessage(l10n, ProfileValidators.displayName(_name.text));
        final bioError = fieldErrorMessage(l10n, ProfileValidators.bio(_bio.text));
        final handleError = fieldErrorMessage(l10n, ProfileValidators.handle(_handle.text));
        final valid = nameError == null && bioError == null && handleError == null;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _EditHeader(canSave: valid, onSave: _save),
              _AvatarPicker(currentUrl: _user?.avatarUrl),
              _CountedField(controller: _name, label: l10n.profileDisplayName, max: 50, error: nameError),
              _HandleField(controller: _handle, error: handleError),
              _CountedField(controller: _bio, label: l10n.profileBio, max: 300, error: bioError, lines: 3),
            ],
          ),
        );
      },
    );
  }
}

/// Annuler · titre · Enregistrer (avec un indicateur pendant l'envoi).
class _EditHeader extends ConsumerWidget {
  const _EditHeader({required this.canSave, required this.onSave});

  final bool canSave;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final saving = ref.watch(editProfileProvider).isLoading;
    final uploading = ref.watch(avatarUploadProvider).isLoading;
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
          Expanded(
            child: Text(l10n.profileEdit, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: saving
                ? const SizedBox.square(key: ValueKey('saving'), dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : TextButton(
                    key: const ValueKey('save'),
                    onPressed: canSave && !uploading ? onSave : null,
                    child: Text(l10n.commonSave, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Photo actuelle (ou la nouvelle) + « Modifier la photo » (galerie ou appareil photo).
class _AvatarPicker extends ConsumerWidget {
  const _AvatarPicker({required this.currentUrl});

  final String? currentUrl;

  Future<void> _pick(WidgetRef ref) async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (file == null) return;
    await ref.read(avatarUploadProvider.notifier).upload(await file.readAsBytes(), file.name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final upload = ref.watch(avatarUploadProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              AppAvatar(url: upload.value ?? currentUrl, size: 76, ring: true),
              if (upload.isLoading) const CircularProgressIndicator(),
            ],
          ),
          TextButton(
            onPressed: upload.isLoading ? null : () => _pick(ref),
            child: Text(upload.isLoading ? l10n.profileUploadingPhoto : l10n.profileChangePhoto),
          ),
          if (upload.hasError)
            Text(failureMessage(l10n, upload.error!), style: TextStyle(color: context.colors.like, fontSize: 12)),
        ],
      ),
    );
  }
}

/// Champ avec son libellé et un compteur « 12/50 » qui passe en rouge au-delà.
class _CountedField extends StatelessWidget {
  const _CountedField({
    required this.controller,
    required this.label,
    required this.max,
    required this.error,
    this.lines = 1,
  });

  final TextEditingController controller;
  final String label;
  final int max;
  final String? error;
  final int lines;

  @override
  Widget build(BuildContext context) {
    final length = controller.text.trim().runes.length;
    final over = length > max;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        minLines: lines,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: label,
          errorText: error,
          counterText: '$length/$max',
          counterStyle: TextStyle(color: over ? context.colors.like : context.colors.muted),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

/// Pseudo : vérifié en direct ; « déjà pris » vient de l'API (409, PROF-14).
class _HandleField extends ConsumerWidget {
  const _HandleField({required this.controller, required this.error});

  final TextEditingController controller;
  final String? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final taken = ref.watch(editProfileProvider.select((s) => s.error is ConflictFailure));
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        autocorrect: false,
        // Une nouvelle frappe efface l'erreur « déjà pris ».
        onChanged: (_) {
          if (taken) ref.invalidate(editProfileProvider);
        },
        decoration: InputDecoration(
          labelText: l10n.profileHandle,
          prefixText: '@',
          errorText: error ?? (taken ? l10n.profileHandleTaken : null),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
