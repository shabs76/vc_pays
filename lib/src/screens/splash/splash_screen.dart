// import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';
import 'package:walls_schedules_pay/src/constants/screen_routes.dart';
import 'package:walls_schedules_pay/src/local_store/pref_store/user_information.dart';
import 'package:walls_schedules_pay/src/riverpod/user_data_pods.dart';
// import 'package:walls_schedules_pay/src/screens/splash/init_processese/get_all_company_employees.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  void checkLoginStatus() async {
    // check user local login data
    final userStore = UserInformationPrefStore.instance;
    final loginData = await userStore.getLoginInfo();
    if (loginData != null) {
      if (mounted) {
        ref
            .read(UserDataPods.loginDataProvider.notifier)
            .setLoginData(loginData);
      }

      // get user data
      final userData = await userStore.getUserData();

      if (userData == null) {
        userStore.clearLoginInfo();
        userStore.clearUserData();
        if (mounted) {
          Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
            WallsScreenRoutes.starter,
            (Route r) => true,
          );
        }
        return;
      }
      if (mounted) {
        ref.read(UserDataPods.userDataProvider.notifier).setUserData(userData);
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
          WallsScreenRoutes.mainScreen,
          (Route r) => true,
        );
      }

      // fetch all employees
      // try {
      //   await GetAllCompanyEmployees.instance.loopGetAllEmployees();
      // } catch (e) {
      //   dev.log("Error fetching employees: $e");
      // }
      return;
    }
    // clear user data if any
    userStore.clearLoginInfo();
    userStore.clearUserData();

    if (mounted) {
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushNamedAndRemoveUntil(WallsScreenRoutes.starter, (Route r) => true);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      checkLoginStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withAlpha(50),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 3,
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: SizedBox.square(
                      dimension: 75,
                      child: Image.asset(ImageAssets.logoDim),
                    ),
                  ),
                  Center(
                    child: Icon(
                      Symbols.attach_money_rounded,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            LoadingAnimationWidget.dotsTriangle(
              size: 30,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 15),
            Text(
              "Loading...",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
