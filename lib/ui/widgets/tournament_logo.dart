import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models/competition.dart';
import '../theme/varsity_cobalt_tokens.dart';

/// Selected tournament logo value (either predefined [logoKey] or local [customLogoPath]).
class TournamentLogoSelection {
  const TournamentLogoSelection({
    this.logoKey,
    this.customLogoPath,
  });

  final String? logoKey;
  final String? customLogoPath;

  bool get isEmpty =>
      (logoKey == null || logoKey!.trim().isEmpty) &&
      (customLogoPath == null || customLogoPath!.trim().isEmpty);
}

/// Copies a user-picked image into the app's persistent local storage so
/// temporary OS picker cache cleanup does not break tournament logos.
Future<String?> pickAndPersistTournamentLogo() async {
  final pickedFiles = await FilePicker.pickFiles(type: FileType.image);
  if (pickedFiles.isEmpty) return null;

  final picked = pickedFiles.first;
  final sourcePath = picked.path;

  try {
    final docsDir = await getApplicationDocumentsDirectory();
    final logosDir = Directory(p.join(docsDir.path, 'tournament_logos'));
    if (!await logosDir.exists()) {
      await logosDir.create(recursive: true);
    }
    final ext = (sourcePath != null && p.extension(sourcePath).isNotEmpty)
        ? p.extension(sourcePath)
        : '.png';
    final targetPath = p.join(
      logosDir.path,
      'logo_${DateTime.now().microsecondsSinceEpoch}$ext',
    );
    if (sourcePath != null && sourcePath.trim().isNotEmpty) {
      final sourceFile = File(sourcePath);
      if (await sourceFile.exists()) {
        final copied = await sourceFile.copy(targetPath);
        return copied.path;
      }
    }
    final bytes = await picked.readAsBytes();
    final savedFile = await File(targetPath).writeAsBytes(bytes);
    return savedFile.path;
  } catch (_) {
    return (sourcePath != null && sourcePath.trim().isNotEmpty)
        ? sourcePath
        : null;
  }
}

/// Displays a tournament's custom uploaded logo, predefined crest emblem,
/// or fallback sport icon inside a rounded Varsity Cobalt container.
class TournamentLogo extends StatelessWidget {
  const TournamentLogo({
    super.key,
    this.logoKey,
    this.customLogoPath,
    this.fallbackIcon = Symbols.emoji_events,
    this.size = 40,
    this.borderRadius,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
  });

  final String? logoKey;
  final String? customLogoPath;
  final IconData fallbackIcon;
  final double size;
  final double? borderRadius;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = borderRadius ?? (size <= 30 ? VarsityCobaltRadii.sm : VarsityCobaltRadii.md);

    Widget buildFallback() {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor ?? scheme.primaryContainer.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: borderColor ?? scheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        child: Icon(
          fallbackIcon,
          size: size * 0.54,
          color: iconColor ?? scheme.primary,
        ),
      );
    }

    final cleanCustomPath = customLogoPath?.trim();
    if (cleanCustomPath != null && cleanCustomPath.isNotEmpty) {
      final file = File(cleanCustomPath);
      if (file.existsSync()) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: borderColor ?? scheme.outlineVariant.withValues(alpha: 0.65),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: ClipRRect(
            borderRadius: BorderRadius.circular((radius - 1).clamp(0, radius)),
            child: Image.file(
              file,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => buildFallback(),
            ),
          ),
        );
      }
    }

    final preset = PredefinedTournamentLogo.findByKey(logoKey);
    if (preset != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: borderColor ?? scheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ClipRRect(
          borderRadius: BorderRadius.circular((radius - 1).clamp(0, radius)),
          child: Image.asset(
            preset.assetPath,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => buildFallback(),
          ),
        ),
      );
    }

    return buildFallback();
  }
}

/// Horizontal tournament logo selector embedded in tournament creation.
class TournamentLogoInlineSelector extends StatelessWidget {
  const TournamentLogoInlineSelector({
    super.key,
    required this.selectedLogoKey,
    required this.customLogoPath,
    required this.fallbackIcon,
    required this.onChanged,
  });

  final String? selectedLogoKey;
  final String? customLogoPath;
  final IconData fallbackIcon;
  final ValueChanged<TournamentLogoSelection> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasCustom = customLogoPath != null && customLogoPath!.trim().isNotEmpty;
    final isDefault = !hasCustom && PredefinedTournamentLogo.findByKey(selectedLogoKey) == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            TournamentLogo(
              logoKey: selectedLogoKey,
              customLogoPath: customLogoPath,
              fallbackIcon: fallbackIcon,
              size: 44,
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tournament logo (optional)',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    hasCustom
                        ? 'Custom image selected'
                        : (PredefinedTournamentLogo.findByKey(selectedLogoKey)?.label ??
                            'Pick a crest or upload an image'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final path = await pickAndPersistTournamentLogo();
                if (path != null) {
                  onChanged(TournamentLogoSelection(customLogoPath: path));
                }
              },
              icon: const Icon(Symbols.upload, size: 16),
              label: const Text('Upload'),
            ),
          ],
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterSm),
        SizedBox(
          height: 82,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _LogoChoiceTile(
                  label: 'Default',
                  selected: isDefault,
                  preview: TournamentLogo(
                    fallbackIcon: fallbackIcon,
                    size: 42,
                  ),
                  onTap: () => onChanged(const TournamentLogoSelection()),
                ),
                if (hasCustom)
                  _LogoChoiceTile(
                    label: 'Custom',
                    selected: true,
                    preview: TournamentLogo(
                      customLogoPath: customLogoPath,
                      fallbackIcon: fallbackIcon,
                      size: 42,
                    ),
                    onTap: () => onChanged(
                      TournamentLogoSelection(customLogoPath: customLogoPath),
                    ),
                  ),
                for (final preset in PredefinedTournamentLogo.presets)
                  _LogoChoiceTile(
                    label: preset.label,
                    selected: !hasCustom && selectedLogoKey == preset.key,
                    preview: TournamentLogo(
                      logoKey: preset.key,
                      fallbackIcon: fallbackIcon,
                      size: 42,
                    ),
                    onTap: () => onChanged(
                      TournamentLogoSelection(logoKey: preset.key),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Modal bottom sheet allowing users to pick or upload a tournament logo anytime.
class TournamentLogoPickerSheet extends StatefulWidget {
  const TournamentLogoPickerSheet({
    super.key,
    required this.tournamentName,
    this.initialLogoKey,
    this.initialCustomLogoPath,
    this.fallbackIcon = Symbols.emoji_events,
  });

  final String tournamentName;
  final String? initialLogoKey;
  final String? initialCustomLogoPath;
  final IconData fallbackIcon;

  static Future<TournamentLogoSelection?> show(
    BuildContext context, {
    required String tournamentName,
    String? initialLogoKey,
    String? initialCustomLogoPath,
    IconData fallbackIcon = Symbols.emoji_events,
  }) {
    return showModalBottomSheet<TournamentLogoSelection>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TournamentLogoPickerSheet(
        tournamentName: tournamentName,
        initialLogoKey: initialLogoKey,
        initialCustomLogoPath: initialCustomLogoPath,
        fallbackIcon: fallbackIcon,
      ),
    );
  }

  @override
  State<TournamentLogoPickerSheet> createState() =>
      _TournamentLogoPickerSheetState();
}

class _TournamentLogoPickerSheetState extends State<TournamentLogoPickerSheet> {
  late final String? _selectedLogoKey = widget.initialLogoKey;
  late final String? _customLogoPath = widget.initialCustomLogoPath;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasCustom =
        _customLogoPath != null && _customLogoPath.trim().isNotEmpty;
    final isDefault =
        !hasCustom && PredefinedTournamentLogo.findByKey(_selectedLogoKey) == null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          VarsityCobaltSpacing.pageMargin,
          VarsityCobaltSpacing.gutterXs,
          VarsityCobaltSpacing.pageMargin,
          VarsityCobaltSpacing.gutterLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                TournamentLogo(
                  logoKey: _selectedLogoKey,
                  customLogoPath: _customLogoPath,
                  fallbackIcon: widget.fallbackIcon,
                  size: 46,
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose tournament logo',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        widget.tournamentName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            OutlinedButton.icon(
              onPressed: () async {
                final navigator = Navigator.of(context);
                final pickedPath = await pickAndPersistTournamentLogo();
                if (pickedPath != null && mounted) {
                  navigator.pop(
                    TournamentLogoSelection(customLogoPath: pickedPath),
                  );
                }
              },
              icon: const Icon(Symbols.add_photo_alternate, size: 18),
              label: const Text('Upload custom logo from device'),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: VarsityCobaltSpacing.gutterSm,
              crossAxisSpacing: VarsityCobaltSpacing.gutterSm,
              childAspectRatio: 0.96,
              children: [
                _LogoGridTile(
                  label: 'Default',
                  selected: isDefault,
                  preview: TournamentLogo(
                    fallbackIcon: widget.fallbackIcon,
                    size: 48,
                  ),
                  onTap: () => Navigator.of(context).pop(
                    const TournamentLogoSelection(),
                  ),
                ),
                if (hasCustom)
                  _LogoGridTile(
                    label: 'Custom',
                    selected: true,
                    preview: TournamentLogo(
                      customLogoPath: _customLogoPath,
                      fallbackIcon: widget.fallbackIcon,
                      size: 48,
                    ),
                    onTap: () => Navigator.of(context).pop(
                      TournamentLogoSelection(customLogoPath: _customLogoPath),
                    ),
                  ),
                for (final preset in PredefinedTournamentLogo.presets)
                  _LogoGridTile(
                    label: preset.label,
                    selected: !hasCustom && _selectedLogoKey == preset.key,
                    preview: TournamentLogo(
                      logoKey: preset.key,
                      fallbackIcon: widget.fallbackIcon,
                      size: 48,
                    ),
                    onTap: () => Navigator.of(context).pop(
                      TournamentLogoSelection(logoKey: preset.key),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoChoiceTile extends StatelessWidget {
  const _LogoChoiceTile({
    required this.label,
    required this.selected,
    required this.preview,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Widget preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: VarsityCobaltSpacing.gutterSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        child: Container(
          width: 76,
          padding: const EdgeInsets.symmetric(
            horizontal: VarsityCobaltSpacing.gutterXs,
            vertical: VarsityCobaltSpacing.gutterXs,
          ),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer.withValues(alpha: 0.22)
                : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              preview,
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VarsityCobaltTypography.labelSm.copyWith(
                  fontSize: 10,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoGridTile extends StatelessWidget {
  const _LogoGridTile({
    required this.label,
    required this.selected,
    required this.preview,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Widget preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      child: AnimatedContainer(
        duration: VarsityCobaltMotion.stateChange,
        padding: const EdgeInsets.symmetric(
          horizontal: VarsityCobaltSpacing.gutterXs,
          vertical: VarsityCobaltSpacing.gutterSm,
        ),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.22)
              : scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  preview,
                  const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VarsityCobaltTypography.labelSm.copyWith(
                      color: selected ? scheme.primary : scheme.onSurface,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Positioned(
                top: 0,
                right: 0,
                child: Icon(
                  Symbols.check_circle,
                  size: 16,
                  fill: 1,
                  color: scheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
