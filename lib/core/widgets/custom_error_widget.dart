import 'package:flutter/material.dart';
import 'package:smart_table_app/core/extensions/context_extensions.dart';
import 'package:smart_table_app/core/utils/exceptions.dart';

import 'app_button.dart';

class CustomErrorWidget extends StatelessWidget {
  const CustomErrorWidget({
    super.key,
    required this.onTap,
    this.error,
    this.fallbackMessage,
    this.guidance,
    this.compact = false,
    this.foregroundColor,
  });

  final VoidCallback? onTap;
  final Object? error;
  final String? fallbackMessage;
  final String? guidance;
  final bool compact;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final failure = error;
    final message = failure is String
        ? failure
        : exceptionHandler(context: context, exception: failure) ??
            fallbackMessage ??
            context.locale.errorMessage;
    final iconSize = compact ? 56.0 : 132.0;
    final retryLabel = context.locale.tryAgain;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(compact ? 8 : 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              requestErrorKind(failure).asset,
              width: iconSize,
              height: iconSize,
              excludeFromSemantics: true,
            ),
            SizedBox(height: compact ? 4 : 8),
            Text(
              guidance == null ? message : '$guidance\n$message',
              textAlign: TextAlign.center,
              style: TextStyle(color: foregroundColor),
            ),
            if (onTap != null)
              if (compact)
                TextButton(onPressed: onTap, child: Text(retryLabel))
              else ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: 180,
                  child: AppButton(
                    onPressed: onTap,
                    child: Text(
                      retryLabel,
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodyLarge!.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}
