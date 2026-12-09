import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_table_app/core/constants/constants.dart';
import 'package:smart_table_app/core/extensions/extensions.dart';

import 'package:smart_table_app/features/class_timing/providers/class_timing_notifer.dart';
import 'package:smart_table_app/features/home/presentation/views/home_view.dart';
import '../../../core/service/firebase_messaging_service.dart';
import '../../auth/data/repositories/auth_repo.dart';
import '../../notifications/presentation/views/notifications_view.dart';
import '../../profile/presentation/views/profile_view.dart';
import '../../profile/providers/profile_provider.dart';
import '../data/models/layout_model.dart';
import '../widgets/main_bottom_navigation_bar.dart';

class MainLayoutView extends ConsumerStatefulWidget {
  const MainLayoutView({super.key, this.requestFcm = false});
  final bool requestFcm;
  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MainLayoutViewState();
}

class _MainLayoutViewState extends ConsumerState<MainLayoutView> {
  List<LayoutModel> bottomTabs = [];
  // late TeacherScheduleManager _scheduleManager;
  final FirebaseMessagingService _notificationService =
      FirebaseMessagingService();

  @override
  void initState() {
    super.initState();
    ref.read(classTimingProvider);
    unawaited(_initializeNotifications());
  }

  Future<void> _initializeNotifications() async {
    try {
      await _notificationService.initNotifications(ref);
    } on Exception catch (error) {
      debugPrint('Notification setup failed: ${error.runtimeType}');
      return;
    }
    if (!mounted) return;

    try {
      if (widget.requestFcm) {
        await ref.read(authRepoProvider).updateFcm();
        return;
      }

      final profile = await ref.read(profileProvider.future);
      if (mounted && (profile.fcmToken?.isEmpty ?? true)) {
        await ref.read(authRepoProvider).updateFcm();
      }
    } on Exception catch (error) {
      debugPrint('Notification registration failed: ${error.runtimeType}');
    }
  }

  @override
  void didChangeDependencies() {
    bottomTabs = [
      LayoutModel(
          title: context.locale.notifications,
          activeIcon: SvgAssets.bell,
          inActiveIcon: SvgAssets.bell,
          page: const NotificationsView(),
          pageTitle: context.locale.notifications),
      LayoutModel(
          title: context.locale.home,
          activeIcon: SvgAssets.home,
          inActiveIcon: SvgAssets.home,
          page: const HomeView(),
          pageTitle: context.locale.home),
      LayoutModel(
          title: context.locale.myProfile,
          activeIcon: SvgAssets.profile,
          inActiveIcon: SvgAssets.profile,
          page: const ProfileView(),
          pageTitle: context.locale.myProfile),
    ];
    super.didChangeDependencies();
  }

  int currentIndex = 1;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: currentIndex == 1
          ? null
          : AppBar(
              centerTitle: true,
              backgroundColor: Colors.white,
              title: Text(bottomTabs[currentIndex].title),
            ),
      body: bottomTabs[currentIndex].page,
      bottomNavigationBar: MainBottomNavigationBar(
        tabs: bottomTabs,
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}
