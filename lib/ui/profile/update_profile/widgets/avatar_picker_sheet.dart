import 'package:flutter/material.dart';
import 'package:movie_app/core/utils/avatar_assets.dart';
import 'package:movie_app/l10n/app_localizations.dart';

class AvatarPickerSheet extends StatelessWidget {
  final int selectedIndex;

  const AvatarPickerSheet({super.key, required this.selectedIndex});

  static Future<int?> show(BuildContext context, {required int selectedIndex}) {
    final barrier = Theme.of(context).colorScheme.onPrimary
        .withValues(alpha: 0.72);
    return showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: barrier,
      isScrollControlled: true,
      builder: (_) => AvatarPickerSheet(selectedIndex: selectedIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
        child: Container(
          padding: EdgeInsetsDirectional.all(18),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: AvatarAssets.all.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemBuilder: (context, index) {
              return _AvatarGridTile(
                assetPath: AvatarAssets.all[index],
                isSelected: index == selectedIndex,
                semanticLabel: '${l10n.avatar} ${index + 1}',
                onTap: () => Navigator.pop(context, index),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AvatarGridTile extends StatelessWidget {
  final String assetPath;
  final bool isSelected;
  final String semanticLabel;
  final VoidCallback onTap;

  const _AvatarGridTile({
    required this.assetPath,
    required this.isSelected,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 180),
          padding: EdgeInsetsDirectional.all(8),
          decoration: BoxDecoration(
            color: isSelected
                ? primaryColor.withValues(alpha: 0.56)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: primaryColor, width: 1.2),
          ),
          child: ClipOval(child: Image.asset(assetPath, fit: BoxFit.cover)),
        ),
      ),
    );
  }
}
