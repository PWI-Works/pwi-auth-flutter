/// The PwiAuth library provides authentication functionalities for the PWI application.
library pwi_auth;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_login/flutter_login.dart';
import 'package:pwi_auth/pwi_auth.dart';

class LoginPage extends StatelessWidget {
  final PwiAuthBase auth;

  final String appTitle;
  final void Function(BuildContext context) onAuthenticated;

  const LoginPage({
    super.key,
    required this.appTitle,
    required this.onAuthenticated,
    required this.auth,
  });

  Future<String?> _runAuthAction(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> _signInWithCredentials(LoginData data) async {
    return _runAuthAction(
      () => auth.signIn(email: data.name, password: data.password),
    );
  }

  Future<String?> _signUp(SignupData data) async {
    if (data.name == null || data.password == null) {
      return Future.value('Invalid username or password');
    }

    return _runAuthAction(
      () => auth.signUp(
          email: data.name!,
          password: data.password!,
          firstName: data.additionalSignupData?["firstName"] ?? "Unknown",
          lastName: data.additionalSignupData?["lastName"] ?? "Unknown"),
    );
  }

  Future<String?> _signInWithMicrosoft() async {
    return _runAuthAction(auth.signInWithMicrosoft);
  }

  Future<String?> _recoverPassword(String email) async {
    return _runAuthAction(() => auth.sendPasswordResetEmail(email));
  }

  @override
  Widget build(BuildContext context) {
    final host = Uri.base.host;
    final isFirebasePrPreview =
        RegExp(r'^[a-z0-9-]+--pr-?\d+-[a-z0-9-]+\.web\.app$').hasMatch(host);
    final isWindowsDesktop =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
    final showSocialLogin = host.contains('pwiworks.app') ||
        host.contains('localhost') ||
        isFirebasePrPreview ||
        isWindowsDesktop;

    return FlutterLogin(
      title: appTitle,
      logo: const AssetImage(
          'packages/pwi_auth/assets/images/pwi-shield-white-space.png'),
      onLogin: _signInWithCredentials,
      onSignup: _signUp,
      additionalSignupFields: const [
        UserFormField(keyName: "firstName", displayName: "First Name"),
        UserFormField(keyName: "lastName", displayName: "Last Name"),
      ],
      messages: LoginMessages(
        passwordHint: "PWI Apps Password",
        recoverPasswordButton: "Reset Password",
        recoverPasswordIntro: "Enter your email to reset your password.",
        recoverPasswordDescription:
            'If you already have an account with us, we\'ll send you an email to reset your password.',
        providersTitleFirst: "or",
      ),
      theme: LoginTheme(
        providerButtonPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      loginProviders: showSocialLogin
          ? <LoginProvider>[
              LoginProvider(
                button: Buttons.microsoft,
                label: 'Sign in with Microsoft',
                callback: () => _signInWithMicrosoft(),
              ),
            ]
          : [],
      onSubmitAnimationCompleted: () => onAuthenticated(context),
      onRecoverPassword: _recoverPassword,
    );
  }
}
