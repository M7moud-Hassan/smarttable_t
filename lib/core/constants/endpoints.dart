class Endpoints {
  static const String baseUrl = 'https://www.smartble.net/';
  static const String appVersion = 'common/app-version/';

  static const String login = 'teacher-mobile/v2/auth/login/';
  static const String logout = 'teacher-mobile/v2/auth/logout/';
  static const String register = 'teacher-mobile/v2/auth/register/';
  static const String checkCode = 'teacher-mobile/v2/auth/check-code/';
  static const String registerByCode = 'teacher-mobile/v2/auth/register-by-code/';
  static const String registerByPhone = 'teacher-mobile/v2/register-by-phone/';
  static const String checkPhone = 'teacher-mobile/v2/check-phone/';
  static const String verifyPhone = 'teacher-mobile/v2/verify-phone-code/';
  static const String resetPassword = 'teacher-mobile/v2/auth/reset-password/';
  static const String changePassword =
      'teacher-mobile/v2/auth/change-password/';
  static const String updateFcmToken =
      'teacher-mobile/v2/auth/update-fcm-token/';
  static const String deleteMyAccount =
      'teacher-mobile/v2/auth/delete-my-account/';
  static const String homeMenus = 'teacher-mobile/v2/app_features/menus/';
  static const String masterTable = 'teacher-mobile/v2/master-table/';
  static const String teacherTable = 'teacher-mobile/v2/teacher-table/';
  static const String lessonAchievements =
      'teacher-mobile/v2/lesson-achievements/';
  static String lessonAchievement(int achievementId) =>
      'teacher-mobile/v2/lesson-achievements/$achievementId/';
  static const String absenceRequests = 'teacher-mobile/v2/absence-requests/';
  static String absenceRequest(int requestId) => '$absenceRequests$requestId/';
  static const String waitingClasses = 'teacher-mobile/v2/waiting-classes/';
  static String confirmWaitingClass(int waitingClassId) =>
      '$waitingClasses$waitingClassId/confirm/';
  static String secureClassSubstitutes(int cellNumber) =>
      'teacher-mobile/v2/secure-class/lessons/$cellNumber/substitutes/';
  static const String secureClassRequests =
      'teacher-mobile/v2/secure-class/requests/';
  static String secureClassRequest(int requestId) =>
      'teacher-mobile/v2/secure-class/requests/$requestId/';
  static String secureClassRequestRespond(int requestId) =>
      'teacher-mobile/v2/secure-class/requests/$requestId/respond/';
  static const String days = 'teacher-mobile/v2/days/';
  static const String notifications = 'teacher-mobile/v2/notifications/';
  static const String deleteNotifications =
      'teacher-mobile/v2/delete-notification/';
  static const String teacherNotes = 'teacher-mobile/v2/followers/notes/';
  static const String profile = 'teacher-mobile/v2/auth/me/';
  static const String profilePhoto = 'teacher-mobile/v2/photo/';
  static const String deleteProfilePhoto = 'teacher-mobile/v2/photo/delete/';
  static const String getProfilePhoto = 'teacher-mobile/v2/photo/me/';
  static const String signature = 'teacher-mobile/v2/signature/';
  static const String deleteSignature = 'teacher-mobile/v2/signature/delete/';
  static const String getSignature = 'teacher-mobile/v2/signature/me/';
  static const String circulars = 'teacher-mobile/v2/followers/circulars/';
  static String circularSign(int circularId) =>
      'teacher-mobile/v2/followers/circulars/$circularId/sign/';
  static const String classVisits = 'teacher-mobile/v2/followers/class-visits/';
  static const String healthCases =
      'teacher-mobile/v2/followers/health-conditions/';
  static const String dailyTasks = 'teacher-mobile/v2/daily-tasks/';
  static const String dutyRoster = 'teacher-mobile/v2/duty-roster/';
  static const String socialCases =
      'teacher-mobile/v2/followers/social-status/';
  static const String aboutUs =
      'https://www.smartble.net/api/about-page-content/';
  static const String weekPlan = 'teacher-mobile/v2/followers/week-plan/';
  static const String weekInfo = 'teacher-mobile/v2/followers/week-info/';
  static const String contactUs = 'teacher-mobile/v2/contact-us/';
  static const String examHalls = 'teacher-mobile/v2/exam-hall-groups/';
  static const String classTiming = 'teacher-mobile/v2/classes-timing/';
  static const String performanceEvidence = 'api/notes/evidence/';
  static const String performanceEvidenceCategories =
      'api/notes/evidence-categories/';
  static const String wishes = 'teacher-mobile/v2/wishes/';
  static const String wishClassrooms = 'teacher-mobile/v2/wishes/classrooms/';
  static String wishClassroomCourses(int classroomId) =>
      'teacher-mobile/v2/wishes/classrooms/$classroomId/courses/';
  static String wish(int wishId) => 'teacher-mobile/v2/wishes/$wishId/';
  static const String administrativeProcedures =
      'teacher-mobile/v2/followers/administrative-procedures/';
  static const String noteAccountabilityProcedureType = 'note_accountability';
  static String administrativeProcedure(String procedureType, int id) =>
      'teacher-mobile/v2/followers/administrative-procedures/'
      '$procedureType/$id/';
  static String noteAccountabilityProcedure(int id) =>
      administrativeProcedure(noteAccountabilityProcedureType, id);

  static const String perseveranceAttendance =
      'teacher-mobile/v2/perseverance/attendance/';
  static const String perseveranceAttendanceNoteCodes =
      'teacher-mobile/v2/perseverance/attendance/note-codes/';
  static String perseveranceStudentAttendance(int studentId) =>
      'teacher-mobile/v2/perseverance/attendance/students/$studentId/';
  static const String perseveranceBehavior =
      'teacher-mobile/v2/perseverance/behavior/';
  static String perseveranceBehaviorRecord(int recordId) =>
      'teacher-mobile/v2/perseverance/behavior/records/$recordId/';
  static const String perseveranceBehaviorNotes =
      'teacher-mobile/v2/perseverance/behavior/notes/';
  static String perseveranceBehaviorNote(int noteId) =>
      'teacher-mobile/v2/perseverance/behavior/notes/$noteId/';
  static String perseveranceStudentBehavior(int studentId) =>
      'teacher-mobile/v2/perseverance/behavior/students/$studentId/';
  static const String perseveranceFilters =
      'teacher-mobile/v2/perseverance/filters/';
  static const String perseveranceProcedures =
      'teacher-mobile/v2/perseverance/procedures/';
  static const String perseveranceProcedureTypes =
      'teacher-mobile/v2/perseverance/procedures/types/';
  static const String perseveranceAttendanceReport =
      'teacher-mobile/v2/perseverance/reports/attendance/';
  static const String perseveranceBehaviorReport =
      'teacher-mobile/v2/perseverance/reports/behavior/';
  static const String perseveranceReportExport =
      'teacher-mobile/v2/perseverance/reports/export/';
  static const String perseveranceReportOptions =
      'teacher-mobile/v2/perseverance/reports/options/';
  static const String sessionToolsPresentStudents =
      'teacher-mobile/v2/session-tools/present-students/';
  static const String sessionToolsQuickQuestionGame =
      'teacher-mobile/v2/session-tools/quick-question/game/';
  static const String sessionToolsQuickQuestionScore =
      'teacher-mobile/v2/session-tools/quick-question/game/score/';
  static const String sessionToolsQuickQuestionFinish =
      'teacher-mobile/v2/session-tools/quick-question/game/finish/';
  static const String sessionToolsQuickQuestion =
      'teacher-mobile/v2/session-tools/quick-question/';
  static const String sessionToolsQuickQuestionRate =
      'teacher-mobile/v2/session-tools/quick-question/rate/';
  static const String sessionToolsRandomPick =
      'teacher-mobile/v2/session-tools/random-pick/';
  static const String sessionToolsSeats =
      'teacher-mobile/v2/session-tools/seats/';
  static const String sessionToolsSummary =
      'teacher-mobile/v2/session-tools/summary/';
}
