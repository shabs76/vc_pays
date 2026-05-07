import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class InformationPopup extends StatelessWidget {
  final String title;
  final String message;
  final String buttonText;
  final Function()? onButtonPressed;
  final IconData icon;
  const InformationPopup(
      {super.key,
      this.title = "Info",
      required this.message,
      this.buttonText = "Okay",
      this.onButtonPressed,
      this.icon = Symbols.info_i_rounded});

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
            backgroundColor: Theme.of(context).colorScheme.secondary,
            child: Icon(
              icon,
              size: 30,
              color: Theme.of(context).colorScheme.onSecondary,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(
            height: 5,
          ),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(180),
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          ElevatedButton(
            onPressed: () {
              if (onButtonPressed != null) {
                onButtonPressed!();
              }
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              minimumSize: Size(50, 35),
            ),
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }
}

void openInformationPopup(BuildContext context,
    {String title = "Info",
    required String message,
    String buttonText = "Okay",
    Function()? onButtonPressed,
    IconData icon = Symbols.info_i_rounded}) {
  showDialog(
      context: context,
      builder: (context) => Dialog(
            child: InformationPopup(
                title: title,
                message: message,
                buttonText: buttonText,
                onButtonPressed: onButtonPressed,
                icon: icon),
          ));
}
