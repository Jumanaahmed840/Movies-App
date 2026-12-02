import 'package:flutter/material.dart';
import 'package:movie_app/core/shared_ui/button.dart';
import 'package:movie_app/core/utils/avatar_assets.dart';
import 'package:movie_app/l10n/app_localizations.dart';
import 'package:movie_app/models/user_model.dart';

class ProfileHeader extends StatelessWidget {
  final UserModel user;
  final int watchListCount;
  final int historyCount;
  final int selectedTabIndex;
  final bool isSigningOut;
  final VoidCallback onEditProfile;
  final VoidCallback onExit;
  final ValueChanged<int> onTabSelected;

  const ProfileHeader({
    super.key,
    required this.user,
    required this.watchListCount,
    required this.historyCount,
    required this.selectedTabIndex,
    required this.isSigningOut,
    required this.onEditProfile,
    required this.onExit,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      color: colorScheme.surface.withValues(alpha: 0.72),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(20, 20, 20, 0),
              child: Column(
                children: [
                  _ProfileIdentityRow(user: user, watchListCount: watchListCount, historyCount: historyCount,),
                  SizedBox(height: 22),
                  _ProfileActionButtons(isSigningOut: isSigningOut, onEditProfile: onEditProfile, onExit: onExit,),
                ],
              ),
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _ProfileTabItem(
                    icon: Icons.format_list_bulleted_rounded,
                    label: l10n.watchList,
                    isSelected: selectedTabIndex == 0,
                    onTap: () => onTabSelected(0),
                  ),
                ),
                Expanded(
                  child: _ProfileTabItem(
                    icon: Icons.folder_rounded,
                    label: l10n.history,
                    isSelected: selectedTabIndex == 1,
                    onTap: () => onTabSelected(1),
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

class _ProfileIdentityRow extends StatelessWidget {
  final UserModel user;
  final int watchListCount;
  final int historyCount;

  const _ProfileIdentityRow({
    required this.user,
    required this.watchListCount,
    required this.historyCount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final displayName = user.name.isNotEmpty ? user.name : user.email;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 132,
          child: Column(
            children: [
              ClipOval(
                child: Image.asset(AvatarAssets.pathFor(user.avatarIndex), width: 112, height: 112, fit: BoxFit.cover,),
              ),
               SizedBox(height: 12),
              Text(
                displayName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
         SizedBox(width: 12),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ProfileStatColumn(count: watchListCount, label: l10n.wishList),
              _ProfileStatColumn(count: historyCount, label: l10n.history),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileStatColumn extends StatelessWidget {
  final int count;
  final String label;

  const _ProfileStatColumn({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$count',
          style: textTheme.headlineMedium?.copyWith(
            fontSize: 34,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 10),
        Text(
          label,
          style: textTheme.titleMedium?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ProfileActionButtons extends StatelessWidget {
  final bool isSigningOut;
  final VoidCallback onEditProfile;
  final VoidCallback onExit;

  const _ProfileActionButtons({
    required this.isSigningOut,
    required this.onEditProfile,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Button(
            text: l10n.editProfile,
            isEnabled: !isSigningOut,
            onPressed: onEditProfile,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          flex: 1,
          child: Button(
            text: l10n.exit,
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
            trailingIcon: Icon(Icons.exit_to_app_rounded, size: 22),
            isLoading: isSigningOut,
            onPressed: onExit,
          ),
        ),
      ],
    );
  }
}

class _ProfileTabItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProfileTabItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 56),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 6),
              Icon(icon, color: colorScheme.primary, size: 30),
              SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyLarge?.copyWith(fontSize: 17),
              ),
              SizedBox(height: 10),
              AnimatedContainer(
                duration: Duration(milliseconds: 200),
                height: 3,
                width: double.infinity,
                color: isSelected ? colorScheme.primary : Colors.transparent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
