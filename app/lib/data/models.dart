enum AppRole { superAdmin, schoolAdmin, teacher, student }

enum SchoolKind { community, private }

class Session {
  const Session({
    required this.userId,
    required this.name,
    required this.nameNe,
    required this.role,
    this.schoolId,
    this.schoolName = '',
    this.schoolNameNe = '',
    this.weeklyHolidays = const {DateTime.saturday},
  });

  final String userId;
  final String name;
  final String nameNe;
  final AppRole role;

  /// Null only for a super administrator.
  final String? schoolId;
  final String schoolName;
  final String schoolNameNe;

  /// Set by each school: Saturday only, or Saturday and Sunday.
  final Set<int> weeklyHolidays;

  String displayName(bool ne) => ne ? nameNe : name;
  String displaySchool(bool ne) => ne ? schoolNameNe : schoolName;
}

class RegistrationDraft {
  const RegistrationDraft({
    required this.kind,
    required this.nameEn,
    required this.nameNe,
    required this.iemisCode,
    required this.province,
    required this.district,
    required this.municipality,
    required this.ward,
    required this.headName,
    required this.phone,
    required this.password,
  });

  final SchoolKind kind;
  final String nameEn;
  final String nameNe;
  final String iemisCode;
  final String province;
  final String district;
  final String municipality;
  final int ward;
  final String headName;
  final String phone;
  final String password;
}

/// What a super administrator sees. It has no password.
class PendingRegistration {
  const PendingRegistration({
    required this.id,
    required this.kind,
    required this.nameEn,
    required this.nameNe,
    required this.iemisCode,
    required this.place,
    required this.headName,
    required this.phone,
  });

  final String id;
  final SchoolKind kind;
  final String nameEn;
  final String nameNe;
  final String iemisCode;
  final String place;
  final String headName;
  final String phone;
}

class ApprovedSchool {
  const ApprovedSchool({required this.schoolCode, required this.adminLoginId});

  final String schoolCode;
  final String adminLoginId;
}

enum PeriodState { finished, now, upcoming }

class ClassPeriod {
  const ClassPeriod({
    required this.startMinute,
    required this.endMinute,
    required this.subject,
    required this.subjectNe,
    required this.grade,
    required this.section,
    required this.room,
    this.hasPlan = false,
  });

  final int startMinute;
  final int endMinute;
  final String subject;
  final String subjectNe;
  final int grade;
  final String section;
  final String room;
  final bool hasPlan;

  PeriodState stateAt(DateTime time) {
    final minute = time.hour * 60 + time.minute;
    if (minute >= endMinute) return PeriodState.finished;
    return minute >= startMinute ? PeriodState.now : PeriodState.upcoming;
  }
}

class TeacherDashboard {
  const TeacherDashboard({
    required this.periods,
    required this.toReview,
    required this.openQuestions,
    required this.diaryFilled,
  });

  final List<ClassPeriod> periods;
  final int toReview;
  final int openQuestions;
  final bool diaryFilled;
}

class HomeworkSummary {
  const HomeworkSummary({
    required this.title,
    required this.titleNe,
    required this.subject,
    required this.subjectNe,
    required this.dueInDays,
  });

  final String title;
  final String titleNe;
  final String subject;
  final String subjectNe;
  final int dueInDays;
}

class LearningResource {
  const LearningResource({
    required this.title,
    required this.titleNe,
    required this.subject,
    required this.subjectNe,
    required this.sizeMb,
  });

  final String title;
  final String titleNe;
  final String subject;
  final String subjectNe;
  final int sizeMb;
}

class StudentDashboard {
  const StudentDashboard({
    required this.periods,
    required this.homework,
    required this.resources,
  });

  final List<ClassPeriod> periods;
  final List<HomeworkSummary> homework;
  final List<LearningResource> resources;
}

class SchoolDashboard {
  const SchoolDashboard({
    required this.students,
    required this.teachers,
    required this.sections,
    required this.consentMissing,
    required this.unassignedSubjects,
  });

  final int students;
  final int teachers;
  final int sections;
  final int consentMissing;
  final int unassignedSubjects;
}
