import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';

import '../../generated/l10n/app_localizations.dart';
import '../constants/constants.dart';
import '../widgets/loading_widget.dart';

extension ContextExtensions<T> on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
  AppLocalizations get locale => AppLocalizations.of(this);

  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => Theme.of(this).textTheme;

  void push(Widget page) async {
    await Future.delayed(Duration.zero);
    await Navigator.of(this).push(
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }

  void canPush(Widget page) async {
    Navigator.of(this).push(
      CupertinoPageRoute(
        builder: (context) => page,
      ),
    );
  }

  /// This is to make the user not feel like navigating to new screen
  void pushWithoutTransition(Widget page) async {
    await Navigator.of(this).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  void pushAndRemoveWithoutTransition(Widget page) async {
    await Navigator.of(this).pushAndRemoveUntil(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => page,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        ),
        (route) => false);
  }

  void pushAndRemoveOthers(Widget page) async {
    await Future.delayed(Duration.zero);
    await Navigator.of(this).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => page,
      ),
      (route) => false,
    );
  }

  void pushReplacement(Widget page) async {
    await Future.delayed(Duration.zero);
    await Navigator.of(this).pushReplacement(
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }

  /// Pop the top-most route off the navigator that most tightly encloses the
  ///  given context.
  void pop([T? result]) => Navigator.pop(this, result);

  /// Pop all the routes until the root route is reached.
  void popToFirst() => Navigator.of(this).popUntil((route) => route.isFirst);
  void closeDrawer() => Scaffold.of(this).closeDrawer();

  Future<void> showLoadingOverlay() async {
    await showDialog(
      context: this,
      useRootNavigator: true,
      builder: (context) {
        return const LoadingWidget();
      },
      barrierDismissible: false,
    );
  }

  void showSnackbarError(String message, {String? illustration}) => _showSnackbar(
        message: message,
        backgroundColor: AppColors.error,
        icon: Icons.error_outline_rounded,
        illustration: illustration,
      );

  void showSnackbarSuccess(String message) => _showSnackbar(
        message: message,
        backgroundColor: AppColors.success,
        icon: Icons.check_circle_outline_rounded,
      );

  void showSnackbarInfo(String message) => _showSnackbar(
        message: message,
        backgroundColor: AppColors.secondryColor,
        icon: Icons.info_outline_rounded,
      );

  void showSnackbarWarning(String message) => _showSnackbar(
        message: message,
        backgroundColor: AppColors.warning,
        icon: Icons.warning_amber_rounded,
      );

  void _showSnackbar({
    required Color backgroundColor,
    required String message,
    required IconData icon,
    String? illustration,
  }) {
    final messenger = ScaffoldMessenger.of(this);
    // Replace earlier feedback so stale messages do not queue up.
    messenger.clearSnackBars();
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: illustration == null
                  ? Icon(icon, color: AppColors.surface, size: 22)
                  : Image.asset(illustration, width: 26, height: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                textAlign: TextAlign.start,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: AppColors.surface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<T?> showAlertDialog({
    bool barrierDismissible = true,
    required Widget child,
  }) {
    return showGeneralDialog(
      context: this,
      barrierDismissible: barrierDismissible,
      barrierLabel: 'نافذة تنبية',
      pageBuilder: (context, animation, secondaryAnimation) => ScaleTransition(
        scale: CurvedAnimation(
          parent: animation,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeIn,
        ),
        child: PopScope(
          canPop: barrierDismissible,
          child: Dialog(
            alignment: Alignment.center,
            insetAnimationCurve: Curves.easeInOut,
            child: Padding(
              padding: pgAllPadding24,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  double getResponsiveFontSize(double fontSize) {
    double screenWidth = MediaQuery.of(this).size.width;
    return screenWidth * (fontSize / 375); // 375 is the base width
  }
}
