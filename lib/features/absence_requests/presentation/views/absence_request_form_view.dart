import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_table_app/core/extensions/context_extensions.dart';
import 'package:smart_table_app/core/utils/exceptions.dart';
import 'package:smart_table_app/core/widgets/app_button.dart';
import 'package:smart_table_app/core/widgets/sliding_dropdown.dart';

import '../../data/models/absence_request.dart';
import '../../data/repositories/absence_request_repository.dart';

class AbsenceRequestFormView extends ConsumerStatefulWidget {
  const AbsenceRequestFormView({super.key, required this.types, this.request});

  final List<AbsenceType> types;
  final AbsenceRequest? request;

  @override
  ConsumerState<AbsenceRequestFormView> createState() =>
      _AbsenceRequestFormViewState();
}

class _AbsenceRequestFormViewState
    extends ConsumerState<AbsenceRequestFormView> {
  final _form = GlobalKey<FormState>();
  late final _reason = TextEditingController(text: widget.request?.reason);
  late DateTime _date =
      widget.request?.date ?? DateUtils.dateOnly(DateTime.now());
  final _typeField = GlobalKey<FormFieldState<String>>();
  bool _saving = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final requestedDate = widget.request?.date;
    final firstDate = requestedDate != null && requestedDate.isBefore(today)
        ? requestedDate
        : today;
    final date = await showDatePicker(
      context: context,
      initialDate:
          _date.isBefore(today) && !DateUtils.isSameDay(_date, requestedDate)
              ? today
              : _date,
      firstDate: firstDate,
      lastDate: DateTime(9999, 12, 31),
      selectableDayPredicate: (day) =>
          !day.isBefore(today) || DateUtils.isSameDay(day, requestedDate),
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  Future<void> _save() async {
    if (_saving || _form.currentState?.validate() != true) return;
    final type = _typeField.currentState?.value;
    if (type == null) return;
    final draft = AbsenceRequestDraft(
      date: _date,
      type: type,
      reason: _reason.text,
    );
    final previous = widget.request;
    if (draft.toJson(previous: previous).isEmpty) {
      Navigator.pop(context);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ref.read(absenceRequestRepositoryProvider).save(
            draft,
            previous: previous,
          );
      if (!mounted) return;
      _refreshRequests();
      context.showSnackbarSuccess(
        previous == null
            ? context.locale.absenceRequestSubmitted
            : context.locale.absenceRequestUpdated,
      );
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      final message = error is Exception
          ? exceptionHandler(context: context, exception: error)
          : null;
      if (error is AbsenceRequestException &&
          error.isStale &&
          previous != null) {
        _refreshRequests();
        context
            .showSnackbarError(message ?? context.locale.absenceRequestChanged);
        Navigator.pop(context);
      } else {
        context.showSnackbarError(
          message ?? context.locale.errorMessage,
          illustration: requestErrorKind(error).asset,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _refreshRequests() {
    ref.invalidate(absenceRequestsProvider);
    if (widget.request case final request?) {
      ref.invalidate(absenceRequestProvider(request.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.locale;
    final request = widget.request;
    final types = [
      ...widget.types,
      if (request != null &&
          !widget.types.any((type) => type.value == request.type))
        AbsenceType(value: request.type, text: request.typeText),
    ];

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(request == null
              ? locale.newAbsenceRequest
              : locale.editAbsenceRequest),
        ),
        body: SafeArea(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                OutlinedButton.icon(
                  onPressed: _saving ? null : _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                      '${locale.date} · ${MaterialLocalizations.of(context).formatMediumDate(_date)}'),
                ),
                const SizedBox(height: 16),
                Text(locale.absenceType, style: context.textTheme.titleSmall),
                const SizedBox(height: 8),
                FormField<String>(
                  key: _typeField,
                  initialValue: request?.type,
                  validator: (value) =>
                      value == null ? locale.requiredFieldValidation : null,
                  builder: (field) => SlidingDropdown<String>(
                    value: field.value,
                    hint: Text(locale.selectAbsenceType),
                    decoration: InputDecoration(errorText: field.errorText),
                    items: [
                      for (final type in types)
                        DropdownMenuItem(
                          value: type.value,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(type.text),
                        ),
                    ],
                    onChanged: _saving ? null : field.didChange,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _reason,
                  enabled: !_saving,
                  maxLength: 255,
                  minLines: 3,
                  maxLines: 5,
                  decoration:
                      InputDecoration(labelText: locale.absenceReasonOptional),
                ),
                const SizedBox(height: 12),
                AppButton(
                  onPressed: _saving ? null : _save,
                  child: Text(request == null
                      ? locale.submitAbsenceRequest
                      : locale.saveAbsenceRequest),
                ),
                if (_saving) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
