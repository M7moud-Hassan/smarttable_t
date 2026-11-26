import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_table_app/core/utils/exceptions.dart';
import 'package:smart_table_app/features/attendance_behavior/data/models/attendance_behavior_models.dart';
import 'package:smart_table_app/features/attendance_behavior/data/repositories/perseverance_repository.dart';

final attendanceBehaviorProvider = StateNotifierProvider.autoDispose<
    AttendanceBehaviorNotifier, AttendanceBehaviorState>((ref) {
  return AttendanceBehaviorNotifier(
    ref.read(perseveranceRepositoryProvider),
  );
});

class AttendanceBehaviorState {
  const AttendanceBehaviorState({
    this.filters,
    this.attendanceRoster,
    this.behaviorRoster,
    this.students = const [],
    this.behaviorNotes = const [],
    this.attendanceNoteCodes = const [],
    this.attendanceNoteDrafts = const {},
    this.selectedAttendanceIds = const {},
    this.selectedBehaviorIds = const {},
    this.selectedAttendanceStatus,
    this.selectedBehaviorNoteId,
    this.selectedClassId,
    this.selectedSession,
    this.selectedDate,
    this.loading = true,
    this.saving = false,
    this.errorMessage,
  });

  final PerseveranceFilters? filters;
  final AttendanceRosterData? attendanceRoster;
  final BehaviorRosterData? behaviorRoster;
  final List<AttendanceBehaviorStudent> students;
  final List<BehaviorNoteModel> behaviorNotes;
  final List<PerseveranceOption> attendanceNoteCodes;
  final Map<int, AttendanceNoteDraft> attendanceNoteDrafts;
  final Set<int> selectedAttendanceIds;
  final Set<int> selectedBehaviorIds;
  final AttendanceStatus? selectedAttendanceStatus;
  final int? selectedBehaviorNoteId;
  final int? selectedClassId;
  final String? selectedSession;
  final String? selectedDate;
  final bool loading;
  final bool saving;
  final String? errorMessage;

  AttendanceBehaviorState copyWith({
    PerseveranceFilters? filters,
    AttendanceRosterData? attendanceRoster,
    BehaviorRosterData? behaviorRoster,
    List<AttendanceBehaviorStudent>? students,
    List<BehaviorNoteModel>? behaviorNotes,
    List<PerseveranceOption>? attendanceNoteCodes,
    Map<int, AttendanceNoteDraft>? attendanceNoteDrafts,
    Set<int>? selectedAttendanceIds,
    Set<int>? selectedBehaviorIds,
    Object? selectedAttendanceStatus = _unchanged,
    Object? selectedBehaviorNoteId = _unchanged,
    int? selectedClassId,
    String? selectedSession,
    Object? selectedDate = _unchanged,
    bool? loading,
    bool? saving,
    Object? errorMessage = _unchanged,
  }) {
    return AttendanceBehaviorState(
      filters: filters ?? this.filters,
      attendanceRoster: attendanceRoster ?? this.attendanceRoster,
      behaviorRoster: behaviorRoster ?? this.behaviorRoster,
      students: students ?? this.students,
      behaviorNotes: behaviorNotes ?? this.behaviorNotes,
      attendanceNoteCodes: attendanceNoteCodes ?? this.attendanceNoteCodes,
      attendanceNoteDrafts: attendanceNoteDrafts ?? this.attendanceNoteDrafts,
      selectedAttendanceIds:
          selectedAttendanceIds ?? this.selectedAttendanceIds,
      selectedBehaviorIds: selectedBehaviorIds ?? this.selectedBehaviorIds,
      selectedAttendanceStatus: identical(selectedAttendanceStatus, _unchanged)
          ? this.selectedAttendanceStatus
          : selectedAttendanceStatus as AttendanceStatus?,
      selectedBehaviorNoteId: identical(selectedBehaviorNoteId, _unchanged)
          ? this.selectedBehaviorNoteId
          : selectedBehaviorNoteId as int?,
      selectedClassId: selectedClassId ?? this.selectedClassId,
      selectedSession: selectedSession ?? this.selectedSession,
      selectedDate: identical(selectedDate, _unchanged)
          ? this.selectedDate
          : selectedDate as String?,
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      errorMessage: identical(errorMessage, _unchanged)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}

const _unchanged = Object();

String _filterKey(String? value) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
  var normalized = (value ?? '').trim().toLowerCase();
  for (var index = 0; index < 10; index++) {
    normalized = normalized
        .replaceAll(arabicDigits[index], '$index')
        .replaceAll(persianDigits[index], '$index');
  }
  return normalized.replaceAll(RegExp(r'[\s\-_/\\–—]+'), '');
}

class AttendanceBehaviorNotifier
    extends StateNotifier<AttendanceBehaviorState> {
  AttendanceBehaviorNotifier(this._repository)
      : super(const AttendanceBehaviorState());

  final PerseveranceRepository _repository;
  int _contextRevision = 0;
  int _latestLoadRequest = 0;
  int? _requestedClassId;
  String? _requestedClassName;
  String? _requestedSession;
  String? _requestedSessionLabel;

  Future<void> load({
    int? initialClassId,
    String? initialClassName,
    String? initialSession,
    String? initialSessionLabel,
  }) async {
    _requestedClassId = initialClassId ?? _requestedClassId;
    _requestedClassName = initialClassName ?? _requestedClassName;
    _requestedSession = initialSession ?? _requestedSession;
    _requestedSessionLabel = initialSessionLabel ?? _requestedSessionLabel;
    final contextRevision = ++_contextRevision;
    state = state.copyWith(loading: true, saving: false, errorMessage: null);
    try {
      final filters = await _repository.getFilters();
      if (contextRevision != _contextRevision) return;

      final availableClasses =
          filters.classes.where((item) => item.id != null).toList();
      if (availableClasses.isEmpty || filters.sessions.isEmpty) {
        final behaviorNotes = await _repository.getBehaviorNotes();
        if (contextRevision != _contextRevision) return;
        state = state.copyWith(
          filters: filters,
          selectedAttendanceStatus: _initialAttendanceStatus(filters),
          students: const [],
          behaviorNotes: behaviorNotes,
          loading: false,
        );
        return;
      }

      final classId = _resolveClassId(
        availableClasses,
        initialClassId: _requestedClassId,
        initialClassName: _requestedClassName,
      );
      final session = _resolveSession(
        filters.sessions,
        initialSession: _requestedSession,
        initialSessionLabel: _requestedSessionLabel,
      );
      state = state.copyWith(
        filters: filters,
        selectedAttendanceStatus: _initialAttendanceStatus(filters),
        selectedClassId: classId,
        selectedSession: session,
      );
      await _loadData(
        classId: classId,
        session: session,
        date: state.selectedDate,
        contextRevision: contextRevision,
      );
    } catch (error) {
      if (contextRevision != _contextRevision) return;
      state = state.copyWith(
        loading: false,
        errorMessage: perseveranceErrorMessage(error),
      );
    }
  }

  int _resolveClassId(
    List<PerseveranceClassOption> classes, {
    int? initialClassId,
    String? initialClassName,
  }) {
    if (initialClassId != null &&
        classes.any((item) => item.id == initialClassId)) {
      return initialClassId;
    }

    final classNameKey = _filterKey(initialClassName);
    if (classNameKey.isNotEmpty) {
      for (final item in classes) {
        if (_filterKey(item.name) == classNameKey) return item.id!;
      }
    }

    if (classes.any((item) => item.id == state.selectedClassId)) {
      return state.selectedClassId!;
    }
    return classes.first.id!;
  }

  String _resolveSession(
    List<PerseveranceSessionOption> sessions, {
    String? initialSession,
    String? initialSessionLabel,
  }) {
    final sessionKey = _filterKey(initialSession);
    final labelKey = _filterKey(initialSessionLabel);
    for (final item in sessions) {
      if ((sessionKey.isNotEmpty && _filterKey(item.value) == sessionKey) ||
          (labelKey.isNotEmpty && _filterKey(item.label) == labelKey)) {
        return item.value;
      }
    }

    if (sessions.any((item) => item.value == state.selectedSession)) {
      return state.selectedSession!;
    }
    return sessions.first.value;
  }

  Future<void> changeContext({
    required int classId,
    required String session,
    String? date,
  }) async {
    final contextRevision = ++_contextRevision;
    final previousState = state;
    state = state.copyWith(
      selectedClassId: classId,
      selectedSession: session,
      selectedDate: date,
      selectedAttendanceIds: const {},
      selectedBehaviorIds: const {},
      attendanceNoteDrafts: const {},
      loading: true,
      saving: false,
      errorMessage: null,
    );
    try {
      await _loadData(
        classId: classId,
        session: session,
        date: date,
        contextRevision: contextRevision,
      );
    } catch (error) {
      if (contextRevision != _contextRevision) return;
      state = previousState.copyWith(
        loading: false,
        saving: false,
        errorMessage: perseveranceErrorMessage(error),
      );
      rethrow;
    }
  }

  Future<void> _loadData({
    required int classId,
    required String session,
    String? date,
    required int contextRevision,
  }) async {
    if (!_isCurrentContext(classId, session, contextRevision)) return;
    final loadRequest = ++_latestLoadRequest;
    late final List<dynamic> results;
    try {
      results = await Future.wait<dynamic>([
        _repository.getAttendanceRoster(
          classId: classId,
          session: session,
          date: date,
        ),
        _repository.getBehaviorRoster(
          classId: classId,
          session: session,
          date: date,
        ),
        _repository.getBehaviorNotes(),
        _repository
            .getAttendanceNoteCodes()
            .catchError((Object _) => <PerseveranceOption>[]),
      ]);
    } catch (_) {
      if (loadRequest != _latestLoadRequest ||
          !_isCurrentContext(classId, session, contextRevision)) {
        return;
      }
      rethrow;
    }
    final attendance = results[0] as AttendanceRosterData;
    final behavior = results[1] as BehaviorRosterData;
    final notes = results[2] as List<BehaviorNoteModel>;
    final attendanceNoteCodes = results[3] as List<PerseveranceOption>;
    if (loadRequest != _latestLoadRequest ||
        !_isCurrentContext(classId, session, contextRevision)) {
      return;
    }
    state = state.copyWith(
      attendanceRoster: attendance,
      behaviorRoster: behavior,
      students: _mergeStudents(attendance, behavior),
      behaviorNotes: notes,
      attendanceNoteCodes: attendanceNoteCodes.isNotEmpty
          ? attendanceNoteCodes
          : state.filters?.noteCodes ?? const [],
      selectedDate: attendance.date,
      selectedBehaviorNoteId: notes.any(
        (note) => note.id == state.selectedBehaviorNoteId,
      )
          ? state.selectedBehaviorNoteId
          : notes.isEmpty
              ? null
              : notes.first.id,
      loading: false,
      saving: false,
      errorMessage: null,
    );
  }

  bool _isCurrentContext(int classId, String session, int contextRevision) =>
      contextRevision == _contextRevision &&
      classId == state.selectedClassId &&
      session == state.selectedSession;

  List<AttendanceBehaviorStudent> _mergeStudents(
    AttendanceRosterData attendance,
    BehaviorRosterData behavior,
  ) {
    final behaviorStudents = {
      for (final student in behavior.students) student.studentId: student,
    };
    return attendance.students.map((student) {
      final behaviorStudent = behaviorStudents[student.id];
      return AttendanceBehaviorStudent(
        id: student.id,
        name: student.name,
        numberStudent: student.numberStudent,
        classId: attendance.classId,
        className: attendance.className,
        attendanceStatus: student.attendanceStatus,
        attendanceRecordId: student.attendanceRecordId,
        canModifyAttendance: attendance.isEditable,
        attendanceNote: student.attendanceNote,
        attendanceNoteCode: student.attendanceNoteCode,
        attendanceNoteCodeLabel: student.attendanceNoteCodeLabel,
        excuseStatus: student.excuseStatus,
        excuseStatusLabel: student.excuseStatusLabel,
        behaviorRecordId: behaviorStudent?.recordId,
        teacherCanModifyBehavior: behaviorStudent?.teacherCanModify ?? false,
        behaviorNoteIds:
            behaviorStudent?.notes.map((note) => note.id).toList() ?? const [],
        additionalBehaviorNotes: behaviorStudent?.additionalNotes ?? '',
        totalBehaviorPoints: behaviorStudent?.totalPoints ?? 0,
        proceduresCount: behaviorStudent == null
            ? student.proceduresCount
            : behaviorStudent.proceduresCount,
      );
    }).toList(growable: false);
  }

  void toggleAttendanceStudent(int studentId) {
    if (state.saving || _studentById(studentId)?.canModifyAttendance != true) {
      return;
    }
    final selected = {...state.selectedAttendanceIds};
    selected.contains(studentId)
        ? selected.remove(studentId)
        : selected.add(studentId);
    state = state.copyWith(selectedAttendanceIds: selected);
  }

  void toggleAllAttendanceStudents(bool selected) {
    if (state.saving) return;
    state = state.copyWith(
      selectedAttendanceIds: selected
          ? state.students
              .where((student) => student.canModifyAttendance)
              .map((student) => student.id)
              .toSet()
          : {},
    );
  }

  void setAttendanceStatus(AttendanceStatus status) {
    if (!_isAttendanceStatusAllowed(status)) return;
    if (status == state.selectedAttendanceStatus) return;
    state = state.copyWith(
      selectedAttendanceStatus: status,
      attendanceNoteDrafts: {
        for (final entry in state.attendanceNoteDrafts.entries)
          entry.key: AttendanceNoteDraft(note: entry.value.note),
      },
    );
  }

  void setAttendanceNoteDraft(int studentId, AttendanceNoteDraft draft) {
    state = state.copyWith(attendanceNoteDrafts: {
      ...state.attendanceNoteDrafts,
      studentId: draft,
    });
  }

  void setAttendanceNoteCode({
    required int studentId,
    required String? noteCode,
    String note = '',
    bool isCustom = false,
  }) {
    setAttendanceNoteDraft(
        studentId,
        AttendanceNoteDraft(
          note: note,
          noteCode: noteCode,
          isCustom: isCustom,
          excuseStatus: state.attendanceNoteDrafts[studentId]?.excuseStatus,
        ));
  }

  void setAttendanceNoteText({required int studentId, required String note}) {
    final previous = state.attendanceNoteDrafts[studentId];
    setAttendanceNoteDraft(
        studentId,
        AttendanceNoteDraft(
          note: note,
          noteCode: previous?.noteCode,
          excuseStatus: previous?.excuseStatus,
          isCustom: true,
        ));
  }

  Future<void> saveAttendance() async {
    final classId = state.selectedClassId;
    final session = state.selectedSession;
    final date = state.selectedDate;
    final contextRevision = _contextRevision;
    final studentIds = state.selectedAttendanceIds
        .where((id) => _studentById(id)?.canModifyAttendance == true)
        .toList(growable: false);
    final status = state.selectedAttendanceStatus;
    final attendanceNoteDrafts = state.attendanceNoteDrafts;
    if (state.saving ||
        classId == null ||
        session == null ||
        status == null ||
        !_isAttendanceStatusAllowed(status) ||
        studentIds.isEmpty) {
      return;
    }
    state = state.copyWith(saving: true, errorMessage: null);
    try {
      await _repository.saveAttendance(
        classId: classId,
        session: session,
        studentIds: studentIds,
        status: status,
        notes: {
          for (final studentId in studentIds)
            if (attendanceNoteDrafts[studentId] != null)
              studentId: attendanceNoteDrafts[studentId]!,
        },
        date: date,
      );
      if (contextRevision != _contextRevision) return;
      state = state.copyWith(
        selectedAttendanceIds: const {},
        attendanceNoteDrafts: {
          for (final entry in attendanceNoteDrafts.entries)
            if (!studentIds.contains(entry.key)) entry.key: entry.value,
        },
      );
      await _loadData(
        classId: classId,
        session: session,
        date: date,
        contextRevision: contextRevision,
      );
    } catch (error) {
      if (contextRevision != _contextRevision) rethrow;
      state = state.copyWith(
        saving: false,
        errorMessage: perseveranceErrorMessage(error),
      );
      rethrow;
    }
  }

  Future<void> updateStudentAttendance({
    required int studentId,
    required AttendanceStatus status,
    AttendanceNoteDraft? note,
  }) async {
    final classId = state.selectedClassId;
    final session = state.selectedSession;
    final date = state.selectedDate;
    final contextRevision = _contextRevision;
    if (state.saving ||
        _studentById(studentId)?.canModifyAttendance != true ||
        classId == null ||
        session == null ||
        !_isAttendanceStatusAllowed(status)) {
      return;
    }
    state = state.copyWith(saving: true, errorMessage: null);
    try {
      await _repository.saveAttendance(
        classId: classId,
        session: session,
        studentIds: [studentId],
        status: status,
        notes: {if (note != null) studentId: note},
        date: date,
      );
      if (contextRevision != _contextRevision) return;
      await _loadData(
        classId: classId,
        session: session,
        date: date,
        contextRevision: contextRevision,
      );
    } catch (error) {
      if (contextRevision != _contextRevision) rethrow;
      state = state.copyWith(
        saving: false,
        errorMessage: perseveranceErrorMessage(error),
      );
      rethrow;
    }
  }

  void toggleBehaviorStudent(int studentId) {
    if (state.loading || state.saving) return;
    final student = _studentById(studentId);
    if (student == null) return;
    final selected = {...state.selectedBehaviorIds};
    selected.contains(studentId)
        ? selected.remove(studentId)
        : selected.add(studentId);
    state = state.copyWith(selectedBehaviorIds: selected);
  }

  void toggleAllBehaviorStudents(bool selected) {
    if (state.loading || state.saving) return;
    final assignableStudentIds =
        state.students.map((student) => student.id).toSet();
    state = state.copyWith(
      selectedBehaviorIds: selected ? assignableStudentIds : {},
    );
  }

  void selectBehaviorNote(int noteId) {
    if (state.loading || state.saving) return;
    state = state.copyWith(selectedBehaviorNoteId: noteId);
  }

  Future<void> saveBehaviorAssignment() async {
    final classId = state.selectedClassId;
    final session = state.selectedSession;
    final date = state.selectedDate;
    final contextRevision = _contextRevision;
    final noteId = state.selectedBehaviorNoteId;
    if (state.loading ||
        state.saving ||
        classId == null ||
        session == null ||
        noteId == null ||
        !state.behaviorNotes.any((note) => note.id == noteId) ||
        state.selectedBehaviorIds.isEmpty) {
      return;
    }
    final assignments = <int, List<int>>{};
    for (final student in state.students) {
      if (!state.selectedBehaviorIds.contains(student.id)) continue;
      assignments[student.id] = {...student.behaviorNoteIds, noteId}.toList();
    }
    if (assignments.isEmpty) return;
    state = state.copyWith(saving: true, errorMessage: null);
    try {
      await _repository.saveBehavior(
        classId: classId,
        session: session,
        studentNoteIds: assignments,
        date: date,
      );
      if (contextRevision != _contextRevision) return;
      state = state.copyWith(selectedBehaviorIds: const {});
      await _loadData(
        classId: classId,
        session: session,
        date: date,
        contextRevision: contextRevision,
      );
    } catch (error) {
      if (contextRevision != _contextRevision) rethrow;
      state = state.copyWith(
        saving: false,
        errorMessage: perseveranceErrorMessage(error),
      );
      rethrow;
    }
  }

  Future<void> assignBehaviorNote({
    required Iterable<int> studentIds,
    required int noteId,
  }) async {
    if (state.loading || state.saving) return;
    final classId = state.selectedClassId;
    final session = state.selectedSession;
    final date = state.selectedDate;
    final contextRevision = _contextRevision;
    if (classId == null || session == null) return;
    if (!state.behaviorNotes.any((note) => note.id == noteId)) return;

    final requestedIds = studentIds.toSet();
    final assignments = <int, List<int>>{};
    for (final student in state.students) {
      if (!requestedIds.contains(student.id)) {
        continue;
      }
      assignments[student.id] = {...student.behaviorNoteIds, noteId}.toList();
    }
    if (assignments.isEmpty) {
      throw ServerException('لا يوجد طلاب محددون لإضافة الملاحظة');
    }

    state = state.copyWith(saving: true, errorMessage: null);
    try {
      await _repository.saveBehavior(
        classId: classId,
        session: session,
        studentNoteIds: assignments,
        date: date,
      );
      if (contextRevision != _contextRevision) return;
      await _loadData(
        classId: classId,
        session: session,
        date: date,
        contextRevision: contextRevision,
      );
    } catch (error) {
      if (contextRevision != _contextRevision) rethrow;
      state = state.copyWith(
        saving: false,
        errorMessage: perseveranceErrorMessage(error),
      );
      rethrow;
    }
  }

  Future<void> updateStudentBehavior({
    required int studentId,
    required List<int> noteIds,
  }) async {
    if (state.loading || state.saving) return;
    final student = _studentById(studentId);
    if (student == null ||
        student.behaviorRecordId == null ||
        !student.teacherCanModifyBehavior) {
      throw ServerException('لا يمكنك تعديل هذه الملاحظة');
    }
    if (noteIds.isEmpty) return;
    await _changeBehaviorRecord(
      studentId: studentId,
      noteIds: noteIds,
    );
  }

  Future<void> deleteStudentBehaviorRecord(int studentId) async {
    if (state.loading || state.saving) return;
    final student = _studentById(studentId);
    final recordId = student?.behaviorRecordId;
    final classId = state.selectedClassId;
    final session = state.selectedSession;
    final date = state.selectedDate;
    final contextRevision = _contextRevision;
    if (student == null ||
        recordId == null ||
        !student.teacherCanModifyBehavior ||
        classId == null ||
        session == null) {
      throw ServerException('لا يمكنك حذف هذه الملاحظة');
    }
    state = state.copyWith(saving: true, errorMessage: null);
    try {
      await _repository.deleteBehaviorRecord(recordId);
      if (contextRevision != _contextRevision) return;
      await _loadData(
        classId: classId,
        session: session,
        date: date,
        contextRevision: contextRevision,
      );
    } catch (error) {
      if (contextRevision != _contextRevision) rethrow;
      state = state.copyWith(
        saving: false,
        errorMessage: perseveranceErrorMessage(error),
      );
      rethrow;
    }
  }

  AttendanceBehaviorStudent? _studentById(int studentId) {
    for (final student in state.students) {
      if (student.id == studentId) return student;
    }
    return null;
  }

  AttendanceStatus? _initialAttendanceStatus(PerseveranceFilters filters) {
    final allowedStatuses = filters.allowedAttendanceStates
        .map((option) => AttendanceStatus.tryFromApi(option.value)!)
        .toList(growable: false);
    final selectedStatus = state.selectedAttendanceStatus;
    if (selectedStatus != null && allowedStatuses.contains(selectedStatus)) {
      return selectedStatus;
    }
    return allowedStatuses.isEmpty ? null : allowedStatuses.first;
  }

  bool _isAttendanceStatusAllowed(AttendanceStatus status) {
    if (status == AttendanceStatus.notRecorded) return false;
    return state.filters?.allowedAttendanceStates.any(
          (option) => AttendanceStatus.tryFromApi(option.value) == status,
        ) ??
        false;
  }

  Future<void> _changeBehaviorRecord({
    required int studentId,
    required List<int> noteIds,
  }) async {
    final classId = state.selectedClassId;
    final session = state.selectedSession;
    if (classId == null || session == null) return;
    final date = state.selectedDate;
    final contextRevision = _contextRevision;
    state = state.copyWith(saving: true, errorMessage: null);
    try {
      await _repository.saveBehavior(
        classId: classId,
        session: session,
        studentNoteIds: {studentId: noteIds},
        date: date,
      );
      if (contextRevision != _contextRevision) return;
      await _loadData(
        classId: classId,
        session: session,
        date: date,
        contextRevision: contextRevision,
      );
    } catch (error) {
      if (contextRevision != _contextRevision) rethrow;
      state = state.copyWith(
        saving: false,
        errorMessage: perseveranceErrorMessage(error),
      );
      rethrow;
    }
  }

  Future<void> createBehaviorNote(BehaviorNoteModel note) async {
    await _repository.createBehaviorNote(note);
    await refreshBehaviorNotes();
  }

  Future<void> updateBehaviorNote(BehaviorNoteModel note) async {
    await _repository.updateBehaviorNote(note);
    await refreshBehaviorNotes();
  }

  Future<void> deleteBehaviorNote(int noteId) async {
    await _repository.deleteBehaviorNote(noteId);
    await refreshBehaviorNotes();
  }

  Future<void> refreshBehaviorNotes() async {
    final notes = await _repository.getBehaviorNotes();
    state = state.copyWith(
      behaviorNotes: notes,
      selectedBehaviorNoteId: notes.any(
        (note) => note.id == state.selectedBehaviorNoteId,
      )
          ? state.selectedBehaviorNoteId
          : notes.isEmpty
              ? null
              : notes.first.id,
    );
  }
}

class StudentPeriodQuery {
  const StudentPeriodQuery(this.studentId, this.period);

  final int studentId;
  final String period;

  @override
  bool operator ==(Object other) =>
      other is StudentPeriodQuery &&
      studentId == other.studentId &&
      period == other.period;

  @override
  int get hashCode => Object.hash(studentId, period);
}

final studentAttendanceHistoryProvider = FutureProvider.autoDispose
    .family<StudentAttendanceHistory, StudentPeriodQuery>((ref, query) {
  return ref.read(perseveranceRepositoryProvider).getStudentAttendance(
        studentId: query.studentId,
        period: query.period,
      );
});

final studentBehaviorHistoryProvider = FutureProvider.autoDispose
    .family<StudentBehaviorHistory, StudentPeriodQuery>((ref, query) {
  return ref.read(perseveranceRepositoryProvider).getStudentBehavior(
        studentId: query.studentId,
        period: query.period,
      );
});

final studentProceduresProvider = FutureProvider.autoDispose
    .family<List<StudentProcedureModel>, StudentPeriodQuery>((ref, query) {
  return ref.read(perseveranceRepositoryProvider).getProcedures(
        studentId: query.studentId,
        period: query.period,
      );
});

final procedureTypesProvider =
    FutureProvider.autoDispose<List<PerseveranceOption>>((ref) {
  return ref.read(perseveranceRepositoryProvider).getProcedureTypes();
});

final attendanceReportQueryProvider =
    StateProvider.autoDispose<ReportQuery>((ref) => const ReportQuery());

final behaviorReportQueryProvider =
    StateProvider.autoDispose<ReportQuery>((ref) => const ReportQuery());

final attendanceReportProvider =
    FutureProvider.autoDispose<AttendanceReportData>((ref) {
  final query = ref.watch(attendanceReportQueryProvider);
  return ref.read(perseveranceRepositoryProvider).getAttendanceReport(query);
});

final behaviorReportProvider =
    FutureProvider.autoDispose<BehaviorReportData>((ref) {
  final query = ref.watch(behaviorReportQueryProvider);
  return ref.read(perseveranceRepositoryProvider).getBehaviorReport(query);
});

final reportOptionsProvider = FutureProvider.autoDispose<ReportOptions>((ref) {
  return ref.read(perseveranceRepositoryProvider).getReportOptions();
});

typedef ReportStudentsQuery = ({int classId, String? session});

final reportStudentsProvider = FutureProvider.autoDispose
    .family<List<AttendanceBehaviorStudent>, ReportStudentsQuery>(
        (ref, query) async {
  final repository = ref.read(perseveranceRepositoryProvider);
  final filters = await repository.getFilters();
  if (filters.sessions.isEmpty) {
    throw ServerException('لا توجد حصص متاحة لتحميل الطلاب');
  }
  final session = filters.sessions.any((item) => item.value == query.session)
      ? query.session!
      : filters.sessions.first.value;
  final roster = await repository.getAttendanceRoster(
    classId: query.classId,
    session: session,
  );
  return roster.students;
});

String perseveranceErrorMessage(Object error) {
  if (error is ServerException &&
      error.message != null &&
      error.message!.trim().isNotEmpty) {
    return error.message!;
  }
  return 'تعذر تحميل البيانات، حاول مرة أخرى';
}
