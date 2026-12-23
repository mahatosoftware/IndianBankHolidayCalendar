import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankholiday/l10n/app_localizations.dart';
import '../../domain/providers.dart';

class LanguageMenuButton extends ConsumerWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.watch(localeProvider);

    return PopupMenuButton<String>(
      tooltip: l10n.language,
      icon: const Icon(Icons.translate_rounded),
      onSelected: (code) {
        ref.read(localeProvider.notifier).setLocale(code);
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'en',
          child: Row(
            children: [
              Icon(
                Icons.check,
                size: 18,
                color: currentLocale.languageCode == 'en'
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
              ),
              const SizedBox(width: 8),
              Text(l10n.english),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'hi',
          child: Row(
            children: [
              Icon(
                Icons.check,
                size: 18,
                color: currentLocale.languageCode == 'hi'
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
              ),
              const SizedBox(width: 8),
              Text(l10n.hindi),
            ],
          ),
        ),
      ],
    );
  }
}
