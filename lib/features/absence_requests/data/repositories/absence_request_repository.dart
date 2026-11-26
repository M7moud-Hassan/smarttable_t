import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_table_app/core/constants/endpoints.dart';
import 'package:smart_table_app/core/models/response_model.dart';
import 'package:smart_table_app/core/providers/api_service_provider.dart';
import 'package:smart_table_app/core/service/api_service.dart';
import 'package:smart_table_app/core/utils/exceptions.dart';

import '../models/absence_request.dart';

final absenceRequestRepositoryProvider = Provider<AbsenceRequestRepository>(
  (ref) => AbsenceRequestRepository(ref.read(apiServiceProvider)),
);

final absenceRequestsProvider = FutureProvider.autoDispose
    .family<AbsenceRequestList, AbsenceRequestStatus?>((ref, status) {
  return ref.watch(absenceRequestRepositoryProvider).list(status);
});

final absenceRequestProvider =
    FutureProvider.autoDispose.family<AbsenceRequest, int>((ref, id) {
  return ref.watch(absenceRequestRepositoryProvider).get(id);
});

class AbsenceRequestException extends ServerException {
  AbsenceRequestException(super.message, this.statusCode);

  final int? statusCode;

  bool get isStale => statusCode == 404 || statusCode == 409;
}

class AbsenceRequestRepository {
  const AbsenceRequestRepository(this._api);

  final ApiService _api;

  Future<AbsenceRequestList> list(AbsenceRequestStatus? status) async {
    final response = await _api.get(
      Endpoints.absenceRequests,
      parameters: status == null ? null : {'status': status.name},
    );
    return AbsenceRequestList.fromJson(_getData(response));
  }

  Future<AbsenceRequest> get(int id) async {
    final response = await _api.get(Endpoints.absenceRequest(id));
    return AbsenceRequest.fromJson(_getData(response));
  }

  Future<void> save(AbsenceRequestDraft draft,
      {AbsenceRequest? previous}) async {
    final payload = draft.toJson(previous: previous);
    if (payload.isEmpty) return;
    final response = previous == null
        ? await _api.post(Endpoints.absenceRequests, payload)
        : await _api.patch(Endpoints.absenceRequest(previous.id), payload);
    _ensureSuccess(response);
  }

  Future<void> cancel(int id) async {
    final response = await _api.delete(Endpoints.absenceRequest(id));
    _ensureSuccess(response);
  }

  Map<String, dynamic> _getData(ResponseModel response) {
    _ensureSuccess(response);
    return response.data as Map<String, dynamic>;
  }

  void _ensureSuccess(ResponseModel response) {
    final status = response.statusCode;
    if (response.success != true ||
        status == null ||
        status < 200 ||
        status >= 300) {
      throw AbsenceRequestException(response.message, status);
    }
  }
}
