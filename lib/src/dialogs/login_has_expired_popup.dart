import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';
import 'package:walls_schedules_pay/src/constants/screen_routes.dart';
import 'package:walls_schedules_pay/src/local_store/pref_store/user_information.dart';
import 'package:walls_schedules_pay/src/riverpod/user_data_pods.dart';

class LoginHasExpiredPopup extends ConsumerStatefulWidget {
  const LoginHasExpiredPopup({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _LoginHasExpiredPopupState();
}

class _LoginHasExpiredPopupState extends ConsumerState<LoginHasExpiredPopup> {
  bool _isLoading = false;
  _logoutUserProcess() async {
    // clear user data
    setState(() {
      _isLoading = true;
    });
    final userStore = UserInformationPrefStore.instance;
    await userStore.clearLoginInfo();
    await userStore.clearUserData();
    // clear riverpod data
    ref.read(UserDataPods.loginDataProvider.notifier).clearLoginData();
    ref.read(UserDataPods.userDataProvider.notifier).clearUserData();
    setState(() {
      _isLoading = false;
    });
    if (mounted) {
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushNamedAndRemoveUntil(WallsScreenRoutes.login, (Route r) => true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(ImageAssets.needLogin, width: 120),
          const SizedBox(height: 15),
          Text(
            "You need to login",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(
            "Sorry! your login has expired, please login again to continue",
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 7),
          ElevatedButton(
            onPressed: () {
              _logoutUserProcess();
            },
            style: ElevatedButton.styleFrom(minimumSize: Size(100, 40)),
            child:
                _isLoading
                    ? SizedBox.square(
                      dimension: 35,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    )
                    : Text("Okay"),
          ),
        ],
      ),
    );
  }
}

void openNotLoginErrorDialog({required BuildContext context}) {
  showDialog(
    context: context,
    // barrierDismissible: false,
    useRootNavigator: true,
    builder: (context) {
      return Dialog(child: LoginHasExpiredPopup());
    },
  );
}
