import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';

class _UserDataNotifier extends Notifier<UserDataModel?> {
  UserDataModel? _userData;

  @override
  UserDataModel? build() {
    return _userData;
  }

  void setUserData(UserDataModel userData) {
    state = userData;
  }

  void clearUserData() {
    state = null;
  }
}

class _LoginDataNotifier extends Notifier<LoginDataModel?> {
  LoginDataModel? _loginData;

  @override
  LoginDataModel? build() {
    return _loginData;
  }

  void setLoginData(LoginDataModel loginData) {
    state = loginData;
  }

  void clearLoginData() {
    state = null;
  }
}

class UserDataPods {
  static final userDataProvider =
      NotifierProvider<_UserDataNotifier, UserDataModel?>(() {
        return _UserDataNotifier();
      });

  static final loginDataProvider =
      NotifierProvider<_LoginDataNotifier, LoginDataModel?>(() {
        return _LoginDataNotifier();
      });
}
