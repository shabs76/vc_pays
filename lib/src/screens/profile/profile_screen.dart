import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/api/auth_api.dart';
import 'package:walls_schedules_pay/src/constants/screen_routes.dart';
import 'package:walls_schedules_pay/src/dialogs/profile/change_password_popup.dart';
import 'package:walls_schedules_pay/src/dialogs/profile/change_phonenumber_popup.dart';
import 'package:walls_schedules_pay/src/dialogs/profile/edit_profile_data_popup.dart';
import 'package:walls_schedules_pay/src/local_store/pref_store/user_information.dart';
import 'package:walls_schedules_pay/src/riverpod/user_data_pods.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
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
    // logout from the server
    try {
      AuthApi api = AuthApi();
      await api.logout();
    } catch (e) {
      debugPrint("Failed to logout from the server: $e");
    }
    if (mounted) {
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushNamedAndRemoveUntil(WallsScreenRoutes.login, (Route r) => true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(UserDataPods.userDataProvider);
    return Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body:
          user == null
              ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("You need to login."),
                    ElevatedButton(
                      onPressed: () {
                        if (!_isLoading) {
                          _logoutUserProcess();
                        }
                      },
                      child:
                          _isLoading
                              ? SizedBox.square(
                                dimension: 34,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                ),
                              )
                              : Text("Login"),
                    ),
                  ],
                ),
              )
              : ListView(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor:
                            Theme.of(context).colorScheme.secondary,
                        child: Icon(
                          Icons.person_outline,
                          size: 40,
                          color: Theme.of(context).colorScheme.onSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "${user.fname} ${user.lname}",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    "@${user.email}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withAlpha(180),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          if (!_isLoading) {
                            _logoutUserProcess();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(70, 35),
                          backgroundColor:
                              Theme.of(context).colorScheme.onError,
                        ),
                        child:
                            _isLoading
                                ? SizedBox.square(
                                  dimension: 30,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    color:
                                        Theme.of(context).colorScheme.onPrimary,
                                  ),
                                )
                                : Text("Logout"),
                      ),
                    ],
                  ),
                  SizedBox(height: 30),
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Row(
                          spacing: 7,
                          children: [
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  text: "Phone number: ",
                                  style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: user.phone,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w300,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface.withAlpha(150),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                openPhonenumberPopup(context, user);
                              },
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size(35, 35),
                                shape: CircleBorder(),
                                padding: EdgeInsets.zero,
                                iconSize: 24,
                              ),
                              child: Icon(
                                Icons.swap_horizontal_circle_outlined,
                              ),
                            ),
                          ],
                        ),
                        Divider(
                          color: Theme.of(
                            context,
                          ).colorScheme.outlineVariant.withAlpha(80),
                        ),
                        SizedBox(),
                        Row(
                          children: [
                            Expanded(child: Text("Edit Profile")),
                            ElevatedButton.icon(
                              onPressed: () {
                                openEditProfileDataPopup(context, user);
                              },
                              iconAlignment: IconAlignment.end,
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size(50, 30),
                                padding: EdgeInsets.symmetric(horizontal: 5),
                              ),
                              label: Text("Edit"),
                              icon: Icon(Symbols.draw_rounded),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            openChangePasswordPopup(context);
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(double.maxFinite, 40),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                            iconSize: 20,
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary,
                            iconColor:
                                Theme.of(context).colorScheme.onSecondary,
                            foregroundColor:
                                Theme.of(context).colorScheme.onSecondary,
                          ),
                          child: Row(
                            children: [
                              Expanded(child: Text("Change password")),
                              Icon(Symbols.lock_reset_rounded),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
    );
  }
}
