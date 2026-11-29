import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/shared_ui/button.dart';
import 'package:movie_app/core/shared_ui/custom_text_field.dart';
import 'package:movie_app/core/utils/app_toaster.dart';
import 'package:movie_app/core/utils/auth_error_mapper.dart';
import 'package:movie_app/core/utils/validation.dart';
import 'package:movie_app/l10n/app_localizations.dart';
import 'package:movie_app/ui/auth/forget_password/cubit/forget_password_cubit.dart';
import 'package:movie_app/ui/auth/forget_password/cubit/forget_password_states.dart';

class ForgetPasswordScreen extends StatefulWidget {
  static const String routeName = 'forget_password_screen';

  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  late final ForgetPasswordCubit _cubit;
  StreamSubscription<ForgetPasswordNavigationAction>? _navSub;

  @override
  void initState() {
    super.initState();
    _cubit = ForgetPasswordCubit();
    _navSub = _cubit.navigation.listen(_handleNavigation);
  }

  @override
  void dispose() {
    _navSub?.cancel();
    _cubit.close();
    _emailController.dispose();
    super.dispose();
  }

  void _handleNavigation(ForgetPasswordNavigationAction effect) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    switch (effect) {
      case ShowResetSuccessToast():
        AppToaster.showSuccess(l10n.passwordResetSent);
      case ShowResetErrorToast(:final error):
        AppToaster.showError(localizeAuthError(context, error));
    }
  }

  void _submitVerifyEmail() {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      _cubit.doAction(SendPasswordResetAction(_emailController.text.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.forgetPasswordTitle)),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 20,),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 12),
                  Center(
                    child: Image.asset('assets/forgot_password.png', width: 350, fit: BoxFit.contain,),
                  ),
                  SizedBox(height: 52),
                  CustomTextField(
                    controller: _emailController,
                    hintText: l10n.email,
                    prefixIcon: Icon(Icons.email_rounded),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submitVerifyEmail(),
                    validator: (value) =>
                        Validation.validateEmail(context, value),
                  ),
                  SizedBox(height: 24),
                  BlocBuilder<ForgetPasswordCubit, ForgetPasswordStates>(
                    builder: (context, state) {
                      return Button(text: l10n.verifyEmail,
                        isLoading: state.resetResource.isLoading,
                        isEnabled: !state.resetResource.isLoading,
                        onPressed: _submitVerifyEmail,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
