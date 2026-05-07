import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

class WarningDenyAcceptyPopup extends ConsumerStatefulWidget {
  final String title;
  final String message;
  final String acceptText;
  final String denyText;
  final Function()? onAcceptPressed;
  final Function()? onDenyPressed;
  final IconData icon;
  const WarningDenyAcceptyPopup({
    super.key,
    this.title = "Warning",
    required this.message,
    this.acceptText = "Accept",
    this.denyText = "Cancel",
    this.onAcceptPressed,
    this.onDenyPressed,
    this.icon = Symbols.crisis_alert_rounded,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _WarningDenyAcceptyPopupState();
}

class _WarningDenyAcceptyPopupState
    extends ConsumerState<WarningDenyAcceptyPopup> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(10),
      child: Column(
        spacing: 5,
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Theme.of(context).colorScheme.error,
            child: Icon(
              widget.icon,
              size: 30,
              color: Theme.of(context).colorScheme.onError,
            ),
          ),
          Text(
            widget.title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 5),
          Text(
            widget.message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(180),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 15,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    if (widget.onDenyPressed != null) {
                      widget.onDenyPressed!();
                    }
                    Navigator.of(context).pop();
                  },
                  child: Text(widget.denyText),
                ),
              ),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    if (widget.onAcceptPressed != null) {
                      widget.onAcceptPressed!();
                    }
                  },
                  child: Text(widget.acceptText),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

openWarningDenyAcceptyPopup(
  BuildContext context, {
  required String message,
  String title = "Warning",
  String acceptText = "Accept",
  String denyText = "Cancel",
  Function()? onAcceptPressed,
  Function()? onDenyPressed,
  IconData icon = Symbols.crisis_alert_rounded,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return Dialog(
        child: WarningDenyAcceptyPopup(
          title: title,
          message: message,
          acceptText: acceptText,
          denyText: denyText,
          onAcceptPressed: onAcceptPressed,
          onDenyPressed: onDenyPressed,
          icon: icon,
        ),
      );
    },
  );
}
