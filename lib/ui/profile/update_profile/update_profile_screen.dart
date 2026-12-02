import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/shared_ui/button.dart';
import 'package:movie_app/core/shared_ui/custom_text_field.dart';
import 'package:movie_app/core/utils/app_toaster.dart';
import 'package:movie_app/core/utils/auth_error_mapper.dart';
import 'package:movie_app/core/utils/avatar_assets.dart';
import 'package:movie_app/core/utils/validation.dart';
import 'package:movie_app/l10n/app_localizations.dart';
import 'package:movie_app/models/user_model.dart';
import 'package:movie_app/ui/auth/login/login_screen.dart';
import 'package:movie_app/ui/profile/update_profile/cubit/update_profile_cubit.dart';
import 'package:movie_app/ui/profile/update_profile/cubit/update_profile_states.dart';
import 'package:movie_app/ui/profile/update_profile/widgets/avatar_picker_sheet.dart';

class UpdateProfileScreen extends StatefulWidget {
  static const String routeName = 'update_profile_screen';

  final UserModel user;
  final UpdateProfileCubit? cubit;

  const UpdateProfileScreen({super.key, required this.user, this.cubit});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final UpdateProfileCubit _cubit;
  late final bool _ownsCubit;
  StreamSubscription<UpdateProfileNavigationAction>? _navSub;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _phoneController = TextEditingController(text: widget.user.phone);
    _ownsCubit = widget.cubit == null;
    _cubit =
        widget.cubit ??
        UpdateProfileCubit(initialAvatarIndex: widget.user.avatarIndex);
    _navSub = _cubit.navigation.listen(_handleNavigation);
  }

  @override
  void dispose() {
    _navSub?.cancel();
    if (_ownsCubit) {
      _cubit.close();
    }
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _handleNavigation(UpdateProfileNavigationAction effect) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    switch (effect) {
      case PopWithUpdatedUser(:final user):
        Navigator.pop(context, user);
      case NavigateToLoginAfterDelete():
        Navigator.pushNamedAndRemoveUntil(
          context,
          LoginScreen.routeName,
          (_) => false,
        );
      case ShowProfileUpdatedToast():
        AppToaster.showSuccess(l10n.profileUpdatedSuccessfully);
      case ShowResetPasswordSentToast():
        AppToaster.showSuccess(l10n.passwordResetSent);
      case ShowAccountDeletedToast():
        AppToaster.showSuccess(l10n.accountDeletedSuccessfully);
      case ShowUpdateProfileErrorToast(:final error):
        AppToaster.showError(localizeAuthError(context, error));
    }
  }

  void _openAvatarPicker() {
    FocusScope.of(context).unfocus();
    AvatarPickerSheet.show(
      context,
      selectedIndex: _cubit.state.selectedAvatarIndex,
    ).then((selectedIndex) {
      if (!mounted || selectedIndex == null) return;
      _cubit.doAction(SelectProfileAvatarAction(selectedIndex));
    });
  }

  void _submitUpdate() {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      _cubit.doAction(
        UpdateProfileDataAction(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
        ),
      );
    }
  }

  void _sendResetPassword() {
    FocusScope.of(context).unfocus();
    _cubit.doAction(SendResetPasswordAction());
  }

  void _confirmDeleteAccount() {
    FocusScope.of(context).unfocus();
    _showDeleteConfirmDialog(context).then((confirmed) {
      if (!mounted || confirmed != true) return;
      _cubit.doAction(DeleteAccountAction());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.pickAvatar)),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(16, 20, 16, 24),
                  sliver: SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _EditableAvatarHeader(onTap: _openAvatarPicker),
                         SizedBox(height: 32),
                        _UpdateProfileFields(
                          nameController: _nameController,
                          phoneController: _phoneController,
                          onSubmitted: _submitUpdate,
                        ),
                         SizedBox(height: 12),
                        _ResetPasswordLink(onPressed: _sendResetPassword),
                         Spacer(),
                         SizedBox(height: 24),
                        _UpdateProfileActionButtons(
                          onDeleteAccount: _confirmDeleteAccount,
                          onUpdateData: _submitUpdate,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditableAvatarHeader extends StatelessWidget {
  final VoidCallback onTap;

  const _EditableAvatarHeader({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: BlocSelector<UpdateProfileCubit, UpdateProfileStates, int>(
        selector: (state) => state.selectedAvatarIndex,
        builder: (context, avatarIndex) {
          return Semantics(
            button: true,
            label: l10n.pickAvatar,
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: ClipOval(
                child: Image.asset(
                  AvatarAssets.pathFor(avatarIndex),
                  width: 150,
                  height: 150,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _UpdateProfileFields extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final VoidCallback onSubmitted;

  const _UpdateProfileFields({
    required this.nameController,
    required this.phoneController,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        CustomTextField(
          controller: nameController,
          hintText: l10n.name,
          prefixIcon: const Icon(Icons.person_rounded),
          textInputAction: TextInputAction.next,
          validator: (value) => Validation.validateName(context, value),
        ),
        const SizedBox(height: 18),
        CustomTextField(
          controller: phoneController,
          hintText: l10n.phoneNumber,
          prefixIcon: const Icon(Icons.phone_rounded),
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
          ],
          onFieldSubmitted: (_) => onSubmitted(),
          validator: (value) =>
              Validation.validateOptionalPhone(context, value),
        ),
      ],
    );
  }
}

class _ResetPasswordLink extends StatelessWidget {
  final VoidCallback onPressed;

  const _ResetPasswordLink({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: BlocBuilder<UpdateProfileCubit, UpdateProfileStates>(
        builder: (context, state) {
          final isLoading = state.resetPasswordResource.isLoading;
          return TextButton(
            onPressed: state.isAnyLoading ? null : onPressed,
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.onSurface,
              padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
              minimumSize: const Size(48, 48),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.resetPassword,
                  style: textTheme.bodyLarge?.copyWith(fontSize: 19),
                ),
                if (isLoading) ...[
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _UpdateProfileActionButtons extends StatelessWidget {
  final VoidCallback onDeleteAccount;
  final VoidCallback onUpdateData;

  const _UpdateProfileActionButtons({
    required this.onDeleteAccount,
    required this.onUpdateData,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<UpdateProfileCubit, UpdateProfileStates>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Button(
              text: l10n.deleteAccount,
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
              isLoading: state.deleteResource.isLoading,
              isEnabled: !state.isAnyLoading,
              onPressed: onDeleteAccount,
            ),
            const SizedBox(height: 16),
            Button(
              text: l10n.updateData,
              isLoading: state.updateResource.isLoading,
              isEnabled: !state.isAnyLoading,
              onPressed: onUpdateData,
            ),
          ],
        );
      },
    );
  }
}

Future<bool?> _showDeleteConfirmDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final colorScheme = Theme.of(context).colorScheme;

  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: colorScheme.surface,
        title: Text(l10n.deleteAccountConfirmTitle),
        content: Text(l10n.deleteAccountConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: colorScheme.error),
            child: Text(l10n.delete),
          ),
        ],
      );
    },
  );
}
