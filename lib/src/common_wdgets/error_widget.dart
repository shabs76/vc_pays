import 'package:flutter/material.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';

class WallsErrorWidget extends StatelessWidget {
  final Function? onRetry;
  final Widget? retryWidget;
  final String errorMessage;
  final double width;
  const WallsErrorWidget({
    super.key,
    required this.errorMessage,
    this.onRetry,
    this.retryWidget,
    this.width = 250,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Image.asset(ImageAssets.error, width: width * 0.7),
          Text(
            "Oops!",
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          Text(
            errorMessage,
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13),
          ),
          if (onRetry != null && retryWidget != null)
            ElevatedButton(
              onPressed: () {
                onRetry!();
              },
              child: retryWidget,
            ),
        ],
      ),
    );
  }
}
