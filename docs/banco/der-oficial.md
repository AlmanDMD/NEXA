# Diagrama Entidade-Relacionamento — NEXA

> DOC-008 · Modelo extraído de prisma/schema.prisma. São representados os 33 modelos persistentes identificados no schema. As relações e cardinalidades devem ser revistas após qualquer migration.

~~~mermaid
erDiagram
  SchemaMigration {
    Uuid id PK
    VarChar version UK
    VarChar migrationName
    VarChar checksumSha256
    INTEGER executionTimeMs
    VarChar appliedBy
    Timestamptz appliedAt
  }
  User {
    Uuid id PK
    VarChar email UK
    VarChar passwordHash
    ROLE role
    BOOLEAN isActive
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  UserProfile {
    Uuid id PK
    Uuid userId FK
    VarChar fullName
    VarChar registrationNumber UK
    VarChar phone
    VarChar avatarUrl
    Text bio
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  AuthSession {
    Uuid id PK
    Uuid userId FK
    VarChar refreshTokenHash UK
    VarChar userAgent
    VarChar ipAddress
    Timestamptz expiresAt
    BOOLEAN isRevoked
    Timestamptz createdAt
  }
  AuditLog {
    Uuid id PK
    Uuid userId FK
    VarChar action
    VarChar entity
    VarChar entityId
    JsonB oldValues
    JsonB newValues
    VarChar ipAddress
    Timestamptz createdAt
  }
  Course {
    Uuid id PK
    VarChar code UK
    VarChar name
    Text description
    INTEGER totalHours
    BOOLEAN isActive
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  Class {
    Uuid id PK
    Uuid courseId FK
    VarChar code
    VarChar period
    SHIFT shift
    INTEGER maxStudents
    CLASSSTATUS status
    Date startDate
    Date endDate
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  Subject {
    Uuid id PK
    Uuid courseId FK
    VarChar code
    VarChar name
    INTEGER workloadHours
    Text syllabus
    BOOLEAN isActive
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  LearningModule {
    Uuid id PK
    Uuid subjectId FK
    VarChar title
    INTEGER orderIndex
    Text description
    INTEGER practicalHours
    Decimal moduleWeight
    Decimal passingScore
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  Competency {
    Uuid id PK
    VarChar code UK
    VarChar title
    COMPETENCYCATEGORY category
    Text description
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  ModuleCompetency {
    Uuid moduleId FK
    Uuid competencyId FK
    Decimal weight
    INTEGER requiredLevel
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  Enrollment {
    Uuid id PK
    Uuid studentId FK
    Uuid classId FK
    Date enrollmentDate
    ENROLLMENTSTATUS status
    Decimal finalGrade
    Decimal attendanceRate
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  TeacherAssignment {
    Uuid id PK
    Uuid teacherId FK
    Uuid classId FK
    Uuid subjectId FK
    Timestamptz assignedAt
    BOOLEAN isMainTeacher
  }
  ClassLesson {
    Uuid id PK
    Uuid classId FK
    Uuid subjectId FK
    Uuid moduleId FK
    Uuid teacherId FK
    Date lessonDate
    INTEGER workloadHours
    Text topicSummary
    VarChar labEnvironment
    Timestamptz createdAt
  }
  AttendanceRecord {
    Uuid id PK
    Uuid lessonId FK
    Uuid enrollmentId FK
    Uuid studentId FK
    ATTENDANCESTATUS status
    INTEGER absentHours
    Text justificationNote
    Timestamptz recordedAt
  }
  PracticalTask {
    Uuid id PK
    Uuid moduleId FK
    Uuid classId FK
    VarChar title
    Text description
    VarChar blueprintUrl
    Timestamptz dueDate
    Decimal maxScore
    BOOLEAN isMandatory
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  TaskCriterion {
    Uuid id PK
    Uuid taskId FK
    Uuid competencyId FK
    VarChar criterionName
    Decimal weight
    INTEGER minAcceptableLevel
  }
  TaskSubmission {
    Uuid id PK
    Uuid taskId FK
    Uuid studentId FK
    Uuid enrollmentId FK
    SUBMISSIONSTATUS status
    Timestamptz completedAt
    VarChar evidenceUrl
    Text studentNotes
    Decimal finalTaskScore
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  SubmissionEvaluation {
    Uuid id PK
    Uuid submissionId FK
    Uuid criterionId FK
    Uuid evaluatorId FK
    INTEGER achievedLevel
    Decimal scoreAwarded
    Text technicalFeedback
    Timestamptz evaluatedAt
  }
  AcademicAssessment {
    Uuid id PK
    Uuid classId FK
    Uuid subjectId FK
    Uuid moduleId FK
    VarChar title
    ASSESSMENTTYPE assessmentType
    Decimal weight
    Date applicationDate
    Decimal maxGrade
    Timestamptz createdAt
  }
  StudentGrade {
    Uuid id PK
    Uuid assessmentId FK
    Uuid enrollmentId FK
    Uuid studentId FK
    Uuid recordedBy FK
    Decimal gradeValue
    Decimal recoveryGrade
    Text comments
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  SelfAssessmentForm {
    Uuid id PK
    Uuid moduleId FK
    Uuid classId FK
    VarChar title
    Text instructions
    Timestamptz opensAt
    Timestamptz closesAt
    BOOLEAN isActive
    Uuid createdBy FK
    Timestamptz createdAt
  }
  StudentSelfAssessment {
    Uuid id PK
    Uuid formId FK
    Uuid studentId FK
    Uuid competencyId FK
    INTEGER perceivedLevel
    INTEGER confidenceScore
    Text difficultyNotes
    Timestamptz submittedAt
  }
  SkillEvidence {
    Uuid id PK
    Uuid studentId FK
    Uuid competencyId FK
    Uuid sourceSubmissionId FK
    Uuid sourceAssessmentId FK
    Decimal verifiedLevel
    Uuid verifiedBy FK
    Timestamptz recordedAt
  }
  AcademicAlert {
    Uuid id PK
    Uuid studentId FK
    Uuid enrollmentId FK
    Uuid classId FK
    Uuid moduleId FK
    RISKLEVEL riskLevel
    ALERTCATEGORY alertCategory
    Text explainableReason
    JsonB metricSnapshot
    ALERTSTATUS status
    Uuid resolvedBy FK
    Text resolutionNotes
    Timestamptz createdAt
  }
  ExplainableDiagnostic {
    Uuid id PK
    Uuid studentId FK
    Uuid classId FK
    Uuid moduleId FK
    Uuid competencyId FK
    Decimal selfPerceivedLevel
    Decimal teacherVerifiedLevel
    Decimal discrepancyGap
    DIAGNOSTICTYPE diagnosticType
    Text explanationText
    Text limitationsNote
    Text recommendedAction
    Timestamptz generatedAt
  }
  StudentMilestoneHistory {
    Uuid id PK
    Uuid studentId FK
    Uuid enrollmentId FK
    Uuid moduleId FK
    MILESTONETYPE milestoneType
    VarChar title
    Text description
    JsonB metadata
    Timestamptz achievedAt
  }
  ClassAnnouncement {
    Uuid id PK
    Uuid classId FK
    Uuid subjectId FK
    Uuid authorId FK
    VarChar title
    Text content
    ANNOUNCEMENTPRIORITY priority
    BOOLEAN isPinned
    Timestamptz publishedAt
    Timestamptz expiresAt
  }
  HelpRequest {
    Uuid id PK
    Uuid studentId FK
    Uuid enrollmentId FK
    Uuid subjectId FK
    Uuid moduleId FK
    Uuid assignedTeacherId FK
    HELPREQUESTCATEGORY category
    VarChar subjectTitle
    Text description
    BOOLEAN isConfidential
    HELPREQUESTSTATUS status
    Text resolutionSummary
    Timestamptz createdAt
    Timestamptz updatedAt
    Timestamptz closedAt
  }
  PedagogicalNote {
    Uuid id PK
    Uuid studentId FK
    Uuid enrollmentId FK
    Uuid authorId FK
    NOTEVISIBILITYSCOPE visibilityScope
    NOTECATEGORY category
    Text noteContent
    BOOLEAN requiresFollowup
    Date followupDate
    Timestamptz createdAt
    Timestamptz updatedAt
  }
  ChatMessage {
    Uuid id PK
    Uuid helpRequestId FK
    Uuid senderId FK
    Text messageBody
    BOOLEAN isRead
    Timestamptz readAt
    Timestamptz sentAt
  }
  GamificationBadge {
    Uuid id PK
    VarChar code UK
    VarChar title
    Text description
    Text criteriaExplanation
    VarChar iconName
    INTEGER xpReward
    Uuid competencyId FK
    BOOLEAN isActive
    Timestamptz createdAt
  }
  StudentAchievement {
    Uuid id PK
    Uuid studentId FK
    Uuid enrollmentId FK
    Uuid badgeId FK
    Timestamptz unlockedAt
    VarChar originReference
  }
  User ||--o{ UserProfile : "userId"
  User ||--o{ AuthSession : "userId"
  User o|--o{ AuditLog : "userId"
  Course ||--o{ Class : "courseId"
  Course ||--o{ Subject : "courseId"
  Subject ||--o{ LearningModule : "subjectId"
  LearningModule ||--o{ ModuleCompetency : "moduleId"
  Competency ||--o{ ModuleCompetency : "competencyId"
  User ||--o{ Enrollment : "studentId"
  Class ||--o{ Enrollment : "classId"
  User ||--o{ TeacherAssignment : "teacherId"
  Class ||--o{ TeacherAssignment : "classId"
  Subject ||--o{ TeacherAssignment : "subjectId"
  Class ||--o{ ClassLesson : "classId"
  Subject ||--o{ ClassLesson : "subjectId"
  LearningModule o|--o{ ClassLesson : "moduleId"
  User ||--o{ ClassLesson : "teacherId"
  ClassLesson ||--o{ AttendanceRecord : "lessonId"
  Enrollment ||--o{ AttendanceRecord : "enrollmentId"
  User ||--o{ AttendanceRecord : "studentId"
  LearningModule ||--o{ PracticalTask : "moduleId"
  Class ||--o{ PracticalTask : "classId"
  PracticalTask ||--o{ TaskCriterion : "taskId"
  Competency ||--o{ TaskCriterion : "competencyId"
  PracticalTask ||--o{ TaskSubmission : "taskId"
  User ||--o{ TaskSubmission : "studentId"
  Enrollment ||--o{ TaskSubmission : "enrollmentId"
  TaskSubmission ||--o{ SubmissionEvaluation : "submissionId"
  TaskCriterion ||--o{ SubmissionEvaluation : "criterionId"
  User ||--o{ SubmissionEvaluation : "evaluatorId"
  Class ||--o{ AcademicAssessment : "classId"
  Subject ||--o{ AcademicAssessment : "subjectId"
  LearningModule o|--o{ AcademicAssessment : "moduleId"
  AcademicAssessment ||--o{ StudentGrade : "assessmentId"
  Enrollment ||--o{ StudentGrade : "enrollmentId"
  User ||--o{ StudentGrade : "studentId"
  User ||--o{ StudentGrade : "recordedBy"
  LearningModule ||--o{ SelfAssessmentForm : "moduleId"
  Class ||--o{ SelfAssessmentForm : "classId"
  User ||--o{ SelfAssessmentForm : "createdBy"
  SelfAssessmentForm ||--o{ StudentSelfAssessment : "formId"
  User ||--o{ StudentSelfAssessment : "studentId"
  Competency ||--o{ StudentSelfAssessment : "competencyId"
  User ||--o{ SkillEvidence : "studentId"
  Competency ||--o{ SkillEvidence : "competencyId"
  TaskSubmission o|--o{ SkillEvidence : "sourceSubmissionId"
  AcademicAssessment o|--o{ SkillEvidence : "sourceAssessmentId"
  User ||--o{ SkillEvidence : "verifiedBy"
  User ||--o{ AcademicAlert : "studentId"
  Enrollment ||--o{ AcademicAlert : "enrollmentId"
  Class ||--o{ AcademicAlert : "classId"
  LearningModule o|--o{ AcademicAlert : "moduleId"
  User o|--o{ AcademicAlert : "resolvedBy"
  User ||--o{ ExplainableDiagnostic : "studentId"
  Class ||--o{ ExplainableDiagnostic : "classId"
  LearningModule ||--o{ ExplainableDiagnostic : "moduleId"
  Competency o|--o{ ExplainableDiagnostic : "competencyId"
  User ||--o{ StudentMilestoneHistory : "studentId"
  Enrollment ||--o{ StudentMilestoneHistory : "enrollmentId"
  LearningModule o|--o{ StudentMilestoneHistory : "moduleId"
  Class ||--o{ ClassAnnouncement : "classId"
  Subject o|--o{ ClassAnnouncement : "subjectId"
  User ||--o{ ClassAnnouncement : "authorId"
  User ||--o{ HelpRequest : "studentId"
  Enrollment ||--o{ HelpRequest : "enrollmentId"
  Subject ||--o{ HelpRequest : "subjectId"
  LearningModule o|--o{ HelpRequest : "moduleId"
  User o|--o{ HelpRequest : "assignedTeacherId"
  User ||--o{ PedagogicalNote : "studentId"
  Enrollment ||--o{ PedagogicalNote : "enrollmentId"
  User ||--o{ PedagogicalNote : "authorId"
  HelpRequest ||--o{ ChatMessage : "helpRequestId"
  User ||--o{ ChatMessage : "senderId"
  Competency o|--o{ GamificationBadge : "competencyId"
  User ||--o{ StudentAchievement : "studentId"
  Enrollment ||--o{ StudentAchievement : "enrollmentId"
  GamificationBadge ||--o{ StudentAchievement : "badgeId"
~~~

## Leitura do modelo

- **Identidade e acesso:** User, UserProfile, AuthSession, AuditLog e SchemaMigration.
- **Estrutura acadêmica:** Course, Class, Subject, LearningModule, Competency, ModuleCompetency, Enrollment e TeacherAssignment.
- **Diário e avaliação:** ClassLesson, AttendanceRecord, PracticalTask, TaskCriterion, TaskSubmission, SubmissionEvaluation, AcademicAssessment e StudentGrade.
- **Diagnóstico e acompanhamento:** SelfAssessmentForm, SelfAssessmentQuestion, StudentSelfAssessment, SkillEvidence, AcademicAlert, ExplainableDiagnostic e StudentMilestoneHistory.
- **Comunicação e privacidade:** ClassAnnouncement, HelpRequest, ChatMessage e PedagogicalNote.
- **Gamificação:** GamificationBadge e StudentAchievement.

## Regras de modelagem

- IDs são UUIDs no schema atual.
- Tabelas de associação, como ModuleCompetency, conectam entidades por chaves estrangeiras compostas/relacionadas.
- Políticas de exclusão (CASCADE, RESTRICT e SET NULL) devem ser verificadas na definição @relation e nas migrations.
- O diagrama não substitui as constraints e índices definidos no banco.

## Fonte de verdade

[prisma/schema.prisma](../../prisma/schema.prisma) · [migrations](../../prisma/migrations/).
