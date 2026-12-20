import 'package:flutter_bloc/flutter_bloc.dart';


import '../../../../core/core.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../widgets/settings_tile.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _authStateListener(BuildContext context, AuthState state) {
    if (state is AuthUnauthenticated) {
      context.go('/');
    } else if (state is AuthError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: _authStateListener,
      child: Scaffold(
        appBar: AppBar(title: Text(LocalizationKeys.settings)),
        body: ListView(
          children: [
            SettingsTile(
              icon: Icons.language,
              title: LocalizationKeys.changeLanguage,
              onTap: context.toggleLanguage,
            ),
            SettingsTile(
              icon: Icons.logout,
              title: LocalizationKeys.logout,
              onTap: () => _logoutBtnTapped(context),
            ),
            SettingsTile(
              icon: Icons.delete_forever,
              title: LocalizationKeys.deleteAccount,
              iconColor: Colors.red,
              textColor: Colors.red,
              onTap: () => _deleteAccountBtnTapped(context),
            ),
          ],
        ),
      ),
    );
  }

  void _logoutBtnTapped(BuildContext context) {
    context.openAdaptiveDialog(
      AdaptiveDialogOptions(
        imageType: AlertType.critical,
        confirmBackground: AppColors.red,
        cancelLabel: LocalizationKeys.cancel,
        confirmLabel: LocalizationKeys.logout,
        title: LocalizationKeys.logout,
        message: 'LocalizationKeys.logoutWarning',
        cancelBackground: Theme.of(context).primaryColor,
        onConfirmPressed: () {
          context.pop();
          AuthCubit.of(context).deleteAccount();
        },
      ),
    );
  }

  void _deleteAccountBtnTapped(BuildContext context) {
    context.openAdaptiveDialog(
      AdaptiveDialogOptions(
        imageType: AlertType.critical,
        confirmBackground: AppColors.red,
        cancelLabel: LocalizationKeys.cancel,
        confirmLabel: LocalizationKeys.delete,
        title: LocalizationKeys.deleteAccount,
        message: LocalizationKeys.deleteAccountWarning,
        cancelBackground: Theme.of(context).primaryColor,
        onConfirmPressed: () {
          context.pop();
          AuthCubit.of(context).deleteAccount();
        },
      ),
    );
  }
}
