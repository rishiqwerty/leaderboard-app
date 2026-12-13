import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/validation_result.dart';
import '../../ui/theme/monet_color_builder.dart';
import '../../ui/theme/varsity_cobalt_theme.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
import '../../ui/widgets/glass_app_bar.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isBusy = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settingsAsync = ref.watch(appSettingsProvider);
    final settings = settingsAsync.asData?.value;
    final currentTheme = settings?.themeMode ?? AppThemeMode.light;
    final currentAccent =
        settings?.accentPreset ?? AppAccentPreset.varsityCobalt;
    final currentDarkSurface =
        settings?.darkSurfaceStyle ?? AppDarkSurfaceStyle.slate;
    final currentBlur = settings?.glassBlurLevel ?? 0.75;
    final currentEdge = settings?.glassEdgeStyle ?? AppBarEdgeStyle.softBlur;
    final currentConfetti =
        settings?.confettiStyle ?? AppConfettiStyle.classicShower;
    final currentWinnerDesign =
        settings?.winnerDesign ?? AppWinnerDesign.trophyHero;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: 'Settings & backup',
        subtitle: 'Appearance & offline data safety',
        leading: GlassCircleButton(
          icon: Symbols.arrow_back,
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
      ),
      body: SoftHeaderScrollBlend(
        topBarBottomPx:
            MediaQuery.paddingOf(context).top + GlassAppBar.barHeight,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            VarsityCobaltSpacing.pageMargin,
            GlassAppBar.screenTopPadding(context),
            VarsityCobaltSpacing.pageMargin,
            VarsityCobaltSpacing.gutterXl,
          ),
        children: [
          Text(
            'Appearance',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
              border: Border.all(color: scheme.outlineVariant),
            ),
            padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme mode',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                SegmentedButton<AppThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: AppThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Symbols.light_mode, size: 16),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Symbols.dark_mode, size: 16),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Symbols.brightness_auto, size: 16),
                    ),
                  ],
                  selected: {currentTheme},
                  onSelectionChanged: (selection) {
                    ref.read(settingsRepositoryProvider).setThemeMode(selection.first);
                  },
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                Text(
                  'Color theme',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                MonetColorBuilder(
                  builder: (context, lightDynamic, darkDynamic) {
                    final monetScheme = isDark ? darkDynamic : lightDynamic;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: VarsityCobaltSpacing.gutterSm,
                          runSpacing: VarsityCobaltSpacing.gutterSm,
                          children: AppAccentPreset.values.map((preset) {
                            final selected = preset == currentAccent;
                            final isMonet = preset == AppAccentPreset.monet;
                            final swatch = VarsityCobaltTheme.accentPreviewColor(
                              preset,
                              isDark: isDark,
                              dynamicColor: monetScheme?.primary,
                            );
                            return ChoiceChip(
                              avatar: isMonet && monetScheme == null
                                  ? Icon(
                                      Symbols.auto_awesome,
                                      size: 15,
                                      color: selected
                                          ? scheme.onSecondaryContainer
                                          : scheme.primary,
                                    )
                                  : Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: swatch,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                              label: Text(preset.label),
                              selected: selected,
                              onSelected: (_) {
                                ref
                                    .read(settingsRepositoryProvider)
                                    .setAccentPreset(preset);
                              },
                            );
                          }).toList(),
                        ),
                        if (currentAccent == AppAccentPreset.monet) ...[
                          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                          Text(
                            monetScheme != null
                                ? 'Adapting to your Android Material You wallpaper palette.'
                                : 'Wallpaper colors apply on Android 12+; using Varsity Cobalt fallback here.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                Text(
                  'Dark mode background',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                Wrap(
                  spacing: VarsityCobaltSpacing.gutterSm,
                  runSpacing: VarsityCobaltSpacing.gutterSm,
                  children: AppDarkSurfaceStyle.values.map((style) {
                    return ChoiceChip(
                      label: Text(style.label),
                      selected: style == currentDarkSurface,
                      onSelected: (_) {
                        ref
                            .read(settingsRepositoryProvider)
                            .setDarkSurfaceStyle(style);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Glass & blur strength',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      '${(currentBlur * 100).round()}%',
                      style: VarsityCobaltTypography.monoSm.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: currentBlur,
                  min: 0.0,
                  max: 1.0,
                  divisions: 10,
                  onChanged: (value) {
                    ref
                        .read(settingsRepositoryProvider)
                        .setGlassBlurLevel(value);
                  },
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                Text(
                  'Top & bottom bar edge',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                SegmentedButton<AppBarEdgeStyle>(
                  segments: const [
                    ButtonSegment(
                      value: AppBarEdgeStyle.softBlur,
                      label: Text('Soft Blur'),
                      icon: Icon(Symbols.blur_on, size: 16),
                    ),
                    ButtonSegment(
                      value: AppBarEdgeStyle.lineBorder,
                      label: Text('Line Border'),
                      icon: Icon(Symbols.border_horizontal, size: 16),
                    ),
                  ],
                  selected: {currentEdge},
                  onSelectionChanged: (selection) {
                    ref
                        .read(settingsRepositoryProvider)
                        .setGlassEdgeStyle(selection.first);
                  },
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                Text(
                  'Confetti celebration style',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                Wrap(
                  spacing: VarsityCobaltSpacing.gutterSm,
                  runSpacing: VarsityCobaltSpacing.gutterSm,
                  children: AppConfettiStyle.values.map((style) {
                    return ChoiceChip(
                      label: Text(style.label),
                      selected: style == currentConfetti,
                      onSelected: (_) {
                        ref
                            .read(settingsRepositoryProvider)
                            .setConfettiStyle(style);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                Text(
                  'Winner announcement design',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                Wrap(
                  spacing: VarsityCobaltSpacing.gutterSm,
                  runSpacing: VarsityCobaltSpacing.gutterSm,
                  children: AppWinnerDesign.values.map((design) {
                    return ChoiceChip(
                      label: Text(design.label),
                      selected: design == currentWinnerDesign,
                      onSelected: (_) {
                        ref
                            .read(settingsRepositoryProvider)
                            .setWinnerDesign(design);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: VarsityCobaltSpacing.section),
          Text(
            'Local backup & restore',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
              border: Border.all(color: scheme.outlineVariant),
            ),
            padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'All players, tournaments, match scores, and settings live locally on this device. Uninstalling the app or clearing app storage deletes local data unless you export a backup file.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                FilledButton.icon(
                  onPressed: _isBusy ? null : _exportBackupFile,
                  icon: const Icon(Symbols.download, size: 18),
                  label: const Text('Export Local JSON Backup'),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                OutlinedButton.icon(
                  onPressed: _isBusy ? null : _copyBackupToClipboard,
                  icon: const Icon(Symbols.content_copy, size: 18),
                  label: const Text('Copy Backup JSON'),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                const Divider(),
                const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                OutlinedButton.icon(
                  onPressed: _isBusy ? null : _importBackupFromFile,
                  icon: const Icon(Symbols.upload_file, size: 18),
                  label: const Text('Restore from JSON File'),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                TextButton.icon(
                  onPressed: _isBusy ? null : _importBackupFromPaste,
                  icon: const Icon(Symbols.content_paste, size: 18),
                  label: const Text('Paste Backup JSON'),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Future<void> _exportBackupFile() async {
    setState(() => _isBusy = true);
    try {
      final jsonPayload = await ref.read(backupRepositoryProvider).exportToJson();
      final dir = await getTemporaryDirectory();
      final stamp = DateTime.now()
          .toUtc()
          .toIso8601String()
          .replaceAll(':', '-')
          .split('.')
          .first;
      final file = File(p.join(dir.path, 'points_table_backup_$stamp.json'));
      await file.writeAsString(jsonPayload);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
          subject: 'Points Table Local Backup',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _copyBackupToClipboard() async {
    setState(() => _isBusy = true);
    try {
      final jsonPayload = await ref.read(backupRepositoryProvider).exportToJson();
      await Clipboard.setData(ClipboardData(text: jsonPayload));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup JSON copied to clipboard.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Copy failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _importBackupFromFile() async {
    final pickedFiles = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (pickedFiles.isEmpty) return;

    final bytes = await pickedFiles.single.readAsBytes();
    final jsonText = utf8.decode(bytes);

    if (mounted) {
      await _confirmAndRestore(jsonText);
    }
  }

  Future<void> _importBackupFromPaste() async {
    final controller = TextEditingController();
    final pasted = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Paste backup JSON'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: '{"backupVersion": 1, ...}',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (pasted != null && pasted.trim().isNotEmpty && mounted) {
      await _confirmAndRestore(pasted.trim());
    }
  }

  Future<void> _confirmAndRestore(String jsonPayload) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Replace local data?'),
        content: const Text(
          'Restoring this backup will replace all current players, competitions, matches, and settings on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Restore Backup'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isBusy = true);
    try {
      final summary =
          await ref.read(backupRepositoryProvider).restoreFromJson(jsonPayload);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Restored ${summary.playersCount} players, ${summary.competitionsCount} competitions, and ${summary.matchesCount} matches.',
            ),
          ),
        );
      }
    } on DomainValidationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid backup: ${e.message}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }
}
