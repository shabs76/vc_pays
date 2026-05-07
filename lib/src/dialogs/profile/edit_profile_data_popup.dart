import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:walls_schedules_pay/src/api/auth_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/inputs.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';
import 'package:walls_schedules_pay/src/riverpod/user_data_pods.dart';

class EditProfileDataPopup extends ConsumerStatefulWidget {
  final UserDataModel user;
  const EditProfileDataPopup({super.key, required this.user});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _EditProfileDataPopupState();
}

class _EditProfileDataPopupState extends ConsumerState<EditProfileDataPopup> {
  // data to be updated email, fname, lname
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _fnameController = TextEditingController();
  final TextEditingController _lnameController = TextEditingController();

  final FocusNode _emailFocus = FocusNode();
  final FocusNode _fnameFocus = FocusNode();
  final FocusNode _lnameFocus = FocusNode();

  bool _isLoading = false;
  String? _error;

  bool _validate() {
    setState(() {
      _error = null;
    });
    if (_emailController.text.isEmpty) {
      setState(() {
        _error = "Email is required";
      });
      _emailFocus.requestFocus();
      return false;
    }
    if (_fnameController.text.isEmpty) {
      setState(() {
        _error = "First name is required";
      });
      _fnameFocus.requestFocus();
      return false;
    }
    if (_lnameController.text.isEmpty) {
      setState(() {
        _error = "Last name is required";
      });
      _lnameFocus.requestFocus();
      return false;
    }
    return true;
  }

  Future<void> _updateProfileData() async {
    if (!_validate()) return;
    setState(() {
      _isLoading = true;
    });
    try {
      //update user data
      AuthApi api = AuthApi();
      UserDataUpdateModel updateData = UserDataUpdateModel(
        email: _emailController.text,
        fname: _fnameController.text,
        lname: _lnameController.text,
        phone: widget.user.phone,
        roleId: widget.user.roleId,
      );
      await api.userDataUpdate(userData: updateData);
      //update riverpod data
      final userData = await api.getLogedInUser();
      if (mounted) {
        ref.read(UserDataPods.userDataProvider.notifier).setUserData(userData);
        Navigator.of(context).pop();
        openInformationPopup(
          context,
          message: "Profile data updated successfully",
        );
      }
    } catch (e) {
      setState(() {
        _error = "Failed to update profile data";
      });
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.user.email;
    _fnameController.text = widget.user.fname;
    _lnameController.text = widget.user.lname;
  }

  @override
  void dispose() {
    super.dispose();
    _emailController.dispose();
    _fnameController.dispose();
    _lnameController.dispose();
    _emailFocus.dispose();
    _fnameFocus.dispose();
    _lnameFocus.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Padding(
        padding: EdgeInsets.all(10),
        child: Column(
          spacing: 10,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Edit Profile Data",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            GenTextInput(
              label: "Email",
              hint: "Enter email",
              controller: _emailController,
              focus: _emailFocus,
            ),
            GenTextInput(
              label: "First Name",
              hint: "Enter first name",
              controller: _fnameController,
              focus: _fnameFocus,
            ),
            GenTextInput(
              label: "Last Name",
              hint: "Enter last name",
              controller: _lnameController,
              focus: _lnameFocus,
            ),
            if (_error != null)
              Text(
                _error!,
                maxLines: 3,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onError,
                ),
              ),
            ElevatedButton(
              onPressed: () {
                if (!_isLoading) {
                  _updateProfileData();
                }
              },
              child:
                  _isLoading
                      ? SizedBox.square(
                        dimension: 34,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      )
                      : Text("Update"),
            ),
          ],
        ),
      ),
    );
  }
}

void openEditProfileDataPopup(BuildContext context, UserDataModel user) {
  showDialog(
    context: context,
    builder: (context) => Dialog(child: EditProfileDataPopup(user: user)),
  );
}
