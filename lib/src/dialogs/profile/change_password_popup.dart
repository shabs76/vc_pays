import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/api/auth_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/inputs.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';

class ChangePasswordPopup extends StatefulWidget {
  const ChangePasswordPopup({super.key});

  @override
  State<ChangePasswordPopup> createState() => _ChangePasswordPopupState();
}

class _ChangePasswordPopupState extends State<ChangePasswordPopup> {
  final TextEditingController _oldPassword = TextEditingController();
  final TextEditingController _newPassword = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();

  final FocusNode _oldPasswordFocus = FocusNode();
  final FocusNode _newPasswordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  bool _isLoading = false;
  String? _error;

  bool _validate() {
    setState(() {
      _error = null;
    });
    if (_oldPassword.text.isEmpty) {
      setState(() {
        _error = "Old password is required";
      });
      _oldPasswordFocus.requestFocus();
      return false;
    }
    if (_newPassword.text.isEmpty) {
      setState(() {
        _error = "New password is required";
      });
      _newPasswordFocus.requestFocus();
      return false;
    }
    if (_confirmPassword.text.isEmpty) {
      setState(() {
        _error = "Confirm password is required";
      });
      _confirmPasswordFocus.requestFocus();
      return false;
    }
    if (_newPassword.text != _confirmPassword.text) {
      setState(() {
        _error = "Passwords do not match";
      });
      _confirmPasswordFocus.requestFocus();
      return false;
    }
    return true;
  }

  void _changePasswordProcess() async {
    if (!_validate()) return;
    setState(() {
      _isLoading = true;
    });
    try {
      AuthApi api = AuthApi();
      await api.changePassword(
        oldPassword: _oldPassword.text,
        newPassword: _newPassword.text,
      );
      if (mounted) {
        Navigator.of(context).pop();
        openInformationPopup(
          context,
          message: "Password changed successfully",
          icon: Symbols.done_all_rounded,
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
  void dispose() {
    super.dispose();
    _oldPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    _oldPasswordFocus.dispose();
    _newPasswordFocus.dispose();
    _confirmPasswordFocus.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            Text(
              "Change Password",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            GenTextInput(
              label: "Old Password",
              hint: "Enter old password",
              controller: _oldPassword,
              focus: _oldPasswordFocus,
              isPassword: true,
            ),
            GenTextInput(
              label: "New Password",
              hint: "Enter new password",
              controller: _newPassword,
              focus: _newPasswordFocus,
              isPassword: true,
            ),
            GenTextInput(
              label: "Confirm Password",
              hint: "Confirm new password",
              controller: _confirmPassword,
              focus: _confirmPasswordFocus,
              isPassword: true,
            ),
            if (_error != null)
              Text(
                _error!,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onError,
                  fontSize: 12,
                ),
              ),
            ElevatedButton(
              onPressed: () {
                if (!_isLoading) {
                  _changePasswordProcess();
                }
              },
              child:
                  _isLoading
                      ? SizedBox.square(
                        dimension: 35,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      )
                      : Text("Submit"),
            ),
          ],
        ),
      ),
    );
  }
}

void openChangePasswordPopup(BuildContext context) {
  showDialog(
    context: context,
    useRootNavigator: true,
    builder: (context) => Dialog(child: ChangePasswordPopup()),
  );
}
