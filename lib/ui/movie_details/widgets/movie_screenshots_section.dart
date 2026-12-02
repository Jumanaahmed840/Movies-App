import 'package:flutter/material.dart';
import 'package:movie_app/l10n/app_localizations.dart';

class MovieScreenshotsSection extends StatelessWidget {
  final List<String> screenshots;

  const MovieScreenshotsSection({
    super.key,
    required this.screenshots,
  });

  @override
  Widget build(BuildContext context) {
    if (screenshots.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.screenShots,
          style: theme.textTheme.titleLarge?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: screenshots.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 165,
                width: double.infinity,
                color: colorScheme.surface,
                child: Image.network(
                  screenshots[index],
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: colorScheme.onSurface.withValues(alpha: 0.4),
                      size: 36,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
