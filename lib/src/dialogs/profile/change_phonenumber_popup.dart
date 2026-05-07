import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:walls_schedules_pay/src/api/auth_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/inputs.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';
import 'package:walls_schedules_pay/src/riverpod/user_data_pods.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class ChangePhonenumberPopup extends ConsumerStatefulWidget {
  final UserDataModel user;
  const ChangePhonenumberPopup({super.key, required this.user});

  @override
  ConsumerState<ChangePhonenumberPopup> createState() =>
      _ChangePhonenumberPopupState();
}

class _ChangePhonenumberPopupState
    extends ConsumerState<ChangePhonenumberPopup> {
  final TextEditingController _newPhonenumber = TextEditingController();
  final FocusNode _newPhonenumberFocus = FocusNode();
  bool _isLoading = false;
  String? _error;

  bool _validate() {
    setState(() {
      _error = null;
    });
    if (_newPhonenumber.text.isEmpty) {
      setState(() {
        _error = "Phonenumber cannot be empty";
      });
      _newPhonenumberFocus.requestFocus();
      return false;
    } else if (!isValidPhoneNumber(_newPhonenumber.text)) {
      setState(() {
        _error = "Invalid phone number";
      });

      _newPhonenumberFocus.requestFocus();
      return false;
    }
    return true;
  }

  Future<void> _changePhonenumberProcess() async {
    if (!_validate()) return;
    setState(() {
      _isLoading = true;
    });
    try {
      AuthApi api = AuthApi();
      UserDataUpdateModel updateData = UserDataUpdateModel(
        email: widget.user.email,
        fname: widget.user.fname,
        lname: widget.user.lname,
        phone: "255${_newPhonenumber.text.substring(1)}",
        roleId: widget.user.roleId,
      );
      await api.userDataUpdate(userData: updateData);
      // pull updated data
      final userData = await api.getLogedInUser();
      if (mounted) {
        ref.read(UserDataPods.userDataProvider.notifier).setUserData(userData);
        Navigator.of(context).pop();
        openInformationPopup(
          context,
          message: "Phone number changed successfully",
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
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
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Change Phone Number",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            Text(
              "Current Phone: ${widget.user.phone}",
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface.withAlpha(180),
              ),
            ),
            GenTextInput(
              label: "New phone number",
              hint: "Enter new phone number",
              controller: _newPhonenumber,
              focus: _newPhonenumberFocus,
              isPassword: false,
              prefix: Icon(Icons.phone_android),
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.onError),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () {
                    if (!_isLoading) {
                      _changePhonenumberProcess();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(70, 35),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                  child:
                      _isLoading
                          ? SizedBox.square(
                            dimension: 30,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          )
                          : Text("Change"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void openPhonenumberPopup(BuildContext context, UserDataModel user) {
  showDialog(
    context: context,
    useRootNavigator: true,
    builder: (context) {
      return Dialog(child: ChangePhonenumberPopup(user: user));
    },
  );
}
