import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../l10n/app_localizations.dart';

String tagLabel(BuildContext context, String slug) {
  final id = Localizations.localeOf(context).languageCode == 'id';
  const en = {
    'school-life': 'School life',
    'society': 'Society',
    'technology': 'Technology',
    'environment': 'Environment',
    'club-news': 'Club news',
    'english': 'English',
    'b-indo': 'B.Indo',
  };
  const indonesia = {
    'school-life': 'Kehidupan sekolah',
    'society': 'Masyarakat',
    'technology': 'Teknologi',
    'environment': 'Lingkungan',
    'club-news': 'Berita klub',
    'english': 'English',
    'b-indo': 'B.Indo',
  };
  return (id ? indonesia : en)[slug] ?? slug;
}

class TagPicker extends StatelessWidget {
  const TagPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final bool enabled;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    Widget group(String title, List<String> tags) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final tag in tags)
              FilterChip(
                label: Text(tagLabel(context, tag)),
                selected: selected.contains(tag),
                onSelected: !enabled
                    ? null
                    : (active) {
                        final next = {...selected};
                        if (active) {
                          next.add(tag);
                        } else {
                          next.remove(tag);
                        }
                        onChanged(next);
                      },
              ),
          ],
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        group(l.topics, AppConfig.topicTags),
        const SizedBox(height: 12),
        group(l.languages, AppConfig.languageTags),
      ],
    );
  }
}

bool validTags(Set<String> tags) =>
    tags.length <= 6 &&
    tags.any(AppConfig.topicTags.contains) &&
    tags.any(AppConfig.languageTags.contains);

String stanceLabel(BuildContext context, String stance) {
  final l = AppLocalizations.of(context)!;
  return switch (stance) {
    'For' => l.text44,
    'Against' => l.text45,
    'Exploring' => l.text43,
    _ => stance,
  };
}
