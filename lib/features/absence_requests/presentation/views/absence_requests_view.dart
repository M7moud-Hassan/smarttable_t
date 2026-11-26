import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_table_app/core/constants/app_colors.dart';
import 'package:smart_table_app/core/extensions/context_extensions.dart';
import 'package:smart_table_app/core/utils/exceptions.dart';
import 'package:smart_table_app/core/widgets/custom_error_widget.dart';
import 'package:smart_table_app/core/widgets/loading_widget.dart';
import 'package:smart_table_app/core/widgets/status_filter_chips.dart';

import '../../data/models/absence_request.dart';
import '../../data/repositories/absence_request_repository.dart';
import 'absence_request_form_view.dart';

class AbsenceRequestsView extends ConsumerStatefulWidget {
  const AbsenceRequestsView({super.key});

  @override
  ConsumerState<AbsenceRequestsView> createState() =>
      _AbsenceRequestsViewState();
}

class _AbsenceRequestsViewState extends ConsumerState<AbsenceRequestsView> {
  AbsenceRequestStatus? _status;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale;
    final provider = absenceRequestsProvider(_status);
    final requests = ref.watch(provider);

    return Scaffold(
      appBar: AppBar(title: Text(locale.absenceRequests)),
      floatingActionButton: switch (requests.valueOrNull) {
        final data? when data.types.isNotEmpty => FloatingActionButton.extended(
            onPressed: () =>
                context.push(AbsenceRequestFormView(types: data.types)),
            icon: const Icon(Icons.add),
            label: Text(locale.newAbsenceRequest),
          ),
        _ => null,
      },
      body: SafeArea(
        child: Column(
          children: [
            StatusFilterChips<AbsenceRequestStatus?>(
              options: [
                (null, locale.allAbsenceStatuses),
                (AbsenceRequestStatus.pending, locale.absenceStatusPending),
                (AbsenceRequestStatus.approved, locale.absenceStatusApproved),
                (AbsenceRequestStatus.rejected, locale.absenceStatusRejected),
                (AbsenceRequestStatus.cancelled, locale.absenceStatusCancelled),
              ],
              selectedStatus: _status,
              onSelected: (status) {
                if (_status != status) setState(() => _status = status);
              },
            ),
            Expanded(
              child: requests.when(
                data: (data) => RefreshIndicator(
                  onRefresh: () async {
                    try {
                      ref.invalidate(provider);
                      await ref.read(provider.future);
                    } catch (_) {
                      // The provider exposes the failure through the error view.
                    }
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    children: [
                      if (data.requests.isEmpty)
                        Center(child: Text(locale.noAbsenceRequests)),
                      for (final request in data.requests)
                        Card(
                          child: ListTile(
                            title: Text(request.typeText),
                            subtitle: Text(MaterialLocalizations.of(context)
                                .formatMediumDate(request.date)),
                            trailing: _AbsenceStatusLabel(request),
                            onTap: () => context.push(
                              _AbsenceRequestDetailsView(
                                  id: request.id, types: data.types),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                loading: () => const LoadingWidget(),
                error: (error, _) => CustomErrorWidget(
                  error: _errorMessage(context, error),
                  onTap: () => ref.invalidate(provider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AbsenceRequestDetailsView extends ConsumerStatefulWidget {
  const _AbsenceRequestDetailsView({required this.id, required this.types});

  final int id;
  final List<AbsenceType> types;

  @override
  ConsumerState<_AbsenceRequestDetailsView> createState() =>
      _AbsenceRequestDetailsViewState();
}

class _AbsenceRequestDetailsViewState
    extends ConsumerState<_AbsenceRequestDetailsView> {
  bool _cancelling = false;

  Future<void> _cancel(AbsenceRequest request) async {
    if (_cancelling) return;
    final locale = context.locale;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(locale.cancelAbsenceRequest),
        content: Text(locale.confirmCancelAbsenceRequest),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(locale.back),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(locale.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _cancelling) return;
    setState(() => _cancelling = true);

    try {
      await ref.read(absenceRequestRepositoryProvider).cancel(request.id);
      if (!mounted) return;
      _refreshRequests();
      context.showSnackbarSuccess(locale.absenceRequestCancelled);
    } catch (error) {
      if (!mounted) return;
      final stale = error is AbsenceRequestException && error.isStale;
      if (stale) _refreshRequests();
      context.showSnackbarError(
        _errorMessage(context, error) ??
            (stale ? locale.absenceRequestChanged : locale.errorMessage),
      );
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  void _refreshRequests() {
    ref.invalidate(absenceRequestsProvider);
    ref.invalidate(absenceRequestProvider(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.locale;
    final provider = absenceRequestProvider(widget.id);
    final detail = ref.watch(provider);

    return PopScope(
      canPop: !_cancelling,
      child: Scaffold(
        appBar: AppBar(title: Text(locale.absenceRequestDetails)),
        body: SafeArea(
          child: detail.when(
            skipLoadingOnRefresh: false,
            data: (request) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(request.typeText),
                  subtitle: Text(MaterialLocalizations.of(context)
                      .formatMediumDate(request.date)),
                  trailing: _AbsenceStatusLabel(request),
                ),
                if (request.reason.isNotEmpty)
                  ListTile(
                      title: Text(locale.absenceReason),
                      subtitle: Text(request.reason)),
                if (request.managerNote.isNotEmpty)
                  ListTile(
                      title: Text(locale.absenceManagerNote),
                      subtitle: Text(request.managerNote)),
                if (request.editable) ...[
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _cancelling
                        ? null
                        : () => context.push(
                              AbsenceRequestFormView(
                                  request: request, types: widget.types),
                            ),
                    child: Text(locale.editAbsenceRequest),
                  ),
                  OutlinedButton(
                    onPressed: _cancelling ? null : () => _cancel(request),
                    child: Text(locale.cancelAbsenceRequest),
                  ),
                ],
                if (_cancelling) const LinearProgressIndicator(),
              ],
            ),
            loading: () => const LoadingWidget(),
            error: (error, _) => CustomErrorWidget(
              error: _errorMessage(context, error),
              onTap: () => ref.invalidate(provider),
            ),
          ),
        ),
      ),
    );
  }
}

class _AbsenceStatusLabel extends StatelessWidget {
  const _AbsenceStatusLabel(this.request);

  final AbsenceRequest request;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = switch (request.status) {
      AbsenceRequestStatus.pending => (
          AppColors.warning,
          AppColors.warningSurface
        ),
      AbsenceRequestStatus.approved => (
          AppColors.success,
          AppColors.successSurface
        ),
      AbsenceRequestStatus.rejected => (
          AppColors.error,
          AppColors.errorSurface
        ),
      _ => (AppColors.textSecondary, AppColors.surfaceMuted),
    };

    return Chip(
      label: Text(request.statusText, style: TextStyle(color: foreground)),
      backgroundColor: background,
      side: BorderSide.none,
    );
  }
}

String? _errorMessage(BuildContext context, Object error) => error is Exception
    ? exceptionHandler(context: context, exception: error)
    : null;
