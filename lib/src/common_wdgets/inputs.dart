import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class WallsInputs {
  static Widget genTextInput({
    required BuildContext context,
    String? label,
    String? hint,
    Function? onChange,
    Widget? prefix,
    Widget? surfix,
    Function? sufixAction,
    bool isPassword = false,
    TextEditingController? controller,
    FocusNode? focus,
    Function? validator,
    TextInputType? keyboardType,
  }) {
    return GenTextInput(
      label: label,
      controller: controller,
      focus: focus,
      hint: hint,
      isPassword: isPassword,
      onChange: onChange,
      prefix: prefix,
      sufixAction: sufixAction,
      surfix: surfix,
      validator: validator,
      keyboardType: keyboardType,
    );
  }
}

class GenTextInput extends StatefulWidget {
  final String? label;
  final String? hint;
  final Function? onChange;
  final Widget? prefix;
  final Widget? surfix;
  final Function? sufixAction;
  final bool isPassword;
  final TextEditingController? controller;
  final FocusNode? focus;
  final Function? validator;
  final TextInputType? keyboardType;
  const GenTextInput({
    super.key,
    this.label,
    this.controller,
    this.focus,
    this.hint,
    this.isPassword = false,
    this.onChange,
    this.prefix,
    this.sufixAction,
    this.surfix,
    this.validator,
    this.keyboardType,
  });

  @override
  State<GenTextInput> createState() => _GenTextInputState();
}

class _GenTextInputState extends State<GenTextInput> {
  bool _isSHidingPass = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Text(
            widget.label!,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        if (widget.label != null)
          SizedBox(
            height: 6,
          ),
        TextFormField(
          validator: (value) {
            if (widget.validator == null) {
              return null;
            }
            return widget.validator!(value);
          },
          onChanged: (value) {
            if (widget.onChange != null) {
              widget.onChange!(value);
            }
          },
          keyboardType: TextInputType.text,
          focusNode: widget.focus,
          controller: widget.controller,
          obscureText: widget.isPassword ? _isSHidingPass : false,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.prefix,
            suffixIcon: widget.isPassword
                ? IconButton(
                    onPressed: () {
                      setState(() {
                        _isSHidingPass = !_isSHidingPass;
                      });
                    },
                    icon: Icon(
                      _isSHidingPass
                          ? Symbols.visibility_rounded
                          : Symbols.visibility_off_rounded,
                    ),
                  )
                : widget.surfix,
          ),
        ),
      ],
    );
  }
}
