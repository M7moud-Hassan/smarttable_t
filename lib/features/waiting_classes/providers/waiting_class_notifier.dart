import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_table_app/core/constants/endpoints.dart';
import 'package:smart_table_app/core/constants/keys_enums.dart';
import 'package:smart_table_app/core/service/api_service.dart';
import 'package:smart_table_app/core/utils/exceptions.dart';
import 'package:smart_table_app/features/waiting_classes/providers/waiting_class_provider.dart';

import '../../../core/models/models.dart';
import '../../../core/providers/providers.dart';
import '../../home/providers/home_menu_provider.dart';
import '../../school_table/providers/master_table_provider.dart';
import '../../school_table/providers/teacher_table_provider.dart';
import '../data/repositories/waiting_class_repo.dart';

class WaitingClassNotifier extends StateNotifier<bool> {
  WaitingClassNotifier(this._ref) : super(false);
  final Ref _ref;

  Future<bool> acceptWaitingClass(int waitingClassId,
      {bool fromTeacherTable = false}) async {
    if (state) return false;
    state = true;
    final ApiService apiService = _ref.read(apiServiceProvider);
    try {
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.loading());
      final response = await apiService.post(
        Endpoints.confirmWaitingClass(waitingClassId),
        const {},
      );
      final statusCode = response.statusCode;
      if (statusCode == 404) _refreshWaitingAssignments();
      if (statusCode == null ||
          statusCode < 200 ||
          statusCode >= 300 ||
          response.success != true) {
        throw ServerException(response.message);
      }
      _refreshWaitingAssignments();
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.success());
      return true;
    } on Exception catch (e) {
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.error(exception: e));
      return false;
    } finally {
      state = false;
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.loading(loading: false));
    }
  }

  void _refreshWaitingAssignments() {
    _ref.invalidate(teacherTableProvider);
    _ref.invalidate(masterTableProvider);
    _ref.invalidate(waitingClassProvider);
    _ref.invalidate(homeMenuProvider);
  }

  Future<bool> secureClassWithSubstitute(
    int cellNumber,
    int substituteId,
    String? note, {
    bool fromTeacherTable = false,
  }) async {
    if (state) return false;
    state = true;
    final repo = _ref.read(waitingClasessRepoProvider);
    try {
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.loading());
      await repo.createSecureClassRequest(cellNumber, substituteId, note);
      _ref.invalidate(teacherTableProvider);
      _ref.invalidate(waitingClassProvider);
      _ref.invalidate(secureClassRequestsProvider);
      _ref.invalidate(homeMenuProvider);
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.success());
      return true;
    } on Exception catch (e) {
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.error(exception: e));
      return false;
    } finally {
      state = false;
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.loading(loading: false));
    }
  }

  Future<bool> cancelSecureClassRequest(int requestId) async {
    if (state) return false;
    state = true;
    final repo = _ref.read(waitingClasessRepoProvider);
    try {
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.loading());
      final message = await repo.cancelSecureClassRequest(requestId);
      _ref.invalidate(secureClassRequestsProvider);
      _ref.invalidate(teacherTableProvider);
      _ref.invalidate(waitingClassProvider);
      _ref.invalidate(homeMenuProvider);
      _ref.read(requestResponseProvider.notifier).update(
            (state) => RequestResponseModel.success(
              message: message,
              actionOnDone: ActionOnDone.showSucessMessage,
            ),
          );
      return true;
    } on Exception catch (e) {
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.error(exception: e));
      return false;
    } finally {
      state = false;
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.loading(loading: false));
    }
  }

  Future<bool> respondToSecureClassRequest(
    int requestId, {
    required bool accepted,
    String? rejectionReason,
  }) async {
    if (state) return false;
    state = true;
    final repo = _ref.read(waitingClasessRepoProvider);
    try {
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.loading());
      final message = await repo.respondToSecureClassRequest(
        requestId,
        accepted: accepted,
        rejectionReason: rejectionReason,
      );
      _ref.invalidate(secureClassRequestsProvider);
      _ref.invalidate(teacherTableProvider);
      _ref.invalidate(waitingClassProvider);
      _ref.invalidate(homeMenuProvider);
      _ref.read(requestResponseProvider.notifier).update(
            (state) => RequestResponseModel.success(
              message: message ??
                  (accepted ? 'تمت الموافقة على الطلب' : 'تم رفض الطلب'),
              actionOnDone: ActionOnDone.showSucessMessage,
            ),
          );
      return true;
    } on Exception catch (e) {
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.error(exception: e));
      return false;
    } finally {
      state = false;
      _ref
          .read(requestResponseProvider.notifier)
          .update((state) => RequestResponseModel.loading(loading: false));
    }
  }
}

final waitingClassNotifierProvider =
    StateNotifierProvider<WaitingClassNotifier, bool>((ref) {
  return WaitingClassNotifier(ref);
});
