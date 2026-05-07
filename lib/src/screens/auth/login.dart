// import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/api/auth_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/inputs.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';
import 'package:walls_schedules_pay/src/constants/screen_routes.dart';
import 'package:walls_schedules_pay/src/riverpod/user_data_pods.dart';
// import 'package:walls_schedules_pay/src/screens/splash/init_processese/get_all_company_employees.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailFocus = FocusNode();
  final _emailController = TextEditingController();
  final _passFocus = FocusNode();
  final _passController = TextEditingController();
  String? _errorText;
  bool _isLoading = false;

  bool _validateInputs() {
    setState(() {
      _errorText = null;
    });
    if (_emailController.text.isEmpty || !isValidEmail(_emailController.text)) {
      _emailFocus.requestFocus();
      _errorText = "Please enter a valid email";
      return false;
    } else if (_passController.text.isEmpty) {
      _passFocus.requestFocus();
      _errorText = "Password is required";
      return false;
    }
    return true;
  }

  Future<void> _loginUser() async {
    if (!_validateInputs()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      AuthApi authApi = AuthApi();
      final loginData = await authApi.login(
        email: _emailController.text,
        password: _passController.text,
      );
      if (mounted) {
        ref
            .read(UserDataPods.loginDataProvider.notifier)
            .setLoginData(loginData);
      }
      // now go and fetch the user data
      final userData = await authApi.getLogedInUser();
      if (mounted) {
        ref.read(UserDataPods.userDataProvider.notifier).setUserData(userData);
        // get all project employees
        // try {
        //   GetAllCompanyEmployees.instance.loopGetAllEmployees();
        // } catch (e) {
        //   dev.log("Error fetching employees: $e");
        // }
        // send user to main screen
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
          WallsScreenRoutes.mainScreen,
          (Route r) => true,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorText = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
    _emailFocus.dispose();
    _emailController.dispose();
    _passFocus.dispose();
    _passController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Colors.black12,
        body: Stack(
          children: [
            SizedBox.expand(
              child: Image.asset(
                ImageAssets.logo,
                fit: BoxFit.cover,
                opacity: AlwaysStoppedAnimation(0.2),
              ),
            ),
            Positioned(
              bottom: 50,
              left: 15,
              child: Container(
                width: MediaQuery.of(context).size.width - 30,
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline.withAlpha(100),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.shadow,
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Login",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    SizedBox(height: 20),
                    WallsInputs.genTextInput(
                      context: context,
                      hint: "user@walls.co.tz",
                      label: "Email",
                      controller: _emailController,
                      focus: _emailFocus,
                      prefix: Icon(Symbols.email_rounded),
                    ),
                    SizedBox(height: 15),
                    WallsInputs.genTextInput(
                      context: context,
                      hint: "password",
                      label: "Password",
                      controller: _passController,
                      focus: _passFocus,
                      isPassword: true,
                      prefix: Icon(Symbols.lock_rounded),
                    ),
                    SizedBox(height: 20),
                    if (_errorText != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              _errorText!,
                              maxLines: 3,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onError,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                    ],
                    ElevatedButton.icon(
                      onPressed: () {
                        _loginUser();
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.maxFinite, 45),
                      ),
                      label:
                          _isLoading
                              ? SizedBox.square(
                                dimension: 40,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary,
                                ),
                              )
                              : Text("Login"),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
