# Dicionário de dados — NEXA

> DOC-009 · Gerado a partir de prisma/schema.prisma. O schema declara 33 modelos e 18 enumerações. Revise este documento sempre que uma migration/schema for alterada.

## Convenções

- Os nomes físicos seguem snake_case por meio de @map e @@map.
- PK = chave primária; FK = chave estrangeira; UNIQUE = unicidade.
- Nullable = Sim indica campo opcional no schema; Não indica campo obrigatório.
- O tipo SQL indicado usa o tipo nativo @db quando declarado; caso contrário, é uma aproximação do mapeamento Prisma/PostgreSQL.
- Campos de relacionamento sem coluna própria não são repetidos como colunas escalares.

## SchemaMigration

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo SchemaMigration |
| version | VarChar(100) | Não | UNIQUE | — | Campo do modelo SchemaMigration |
| migrationName | VarChar(255) | Não | — | — | Campo do modelo SchemaMigration |
| checksumSha256 | VarChar(64) | Não | — | — | Campo do modelo SchemaMigration |
| executionTimeMs | INTEGER | Não | — | 0 | Campo do modelo SchemaMigration |
| appliedBy | VarChar(100) | Não | — | "docker-sql-runner" | Campo do modelo SchemaMigration |
| appliedAt | Timestamptz(6) | Não | — | now( | Campo do modelo SchemaMigration |

## User

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo User |
| email | VarChar(255) | Não | UNIQUE | — | Campo do modelo User |
| passwordHash | VarChar(255) | Não | — | — | Campo do modelo User |
| role | ROLE | Não | — | STUDENT | Campo do modelo User |
| isActive | BOOLEAN | Não | — | true | Campo do modelo User |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo User |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo User |

## UserProfile

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo UserProfile |
| userId | Uuid | Não | FK | — | User.id |
| fullName | VarChar(150) | Não | — | — | Campo do modelo UserProfile |
| registrationNumber | VarChar(50) | Não | UNIQUE | — | Campo do modelo UserProfile |
| phone | VarChar(25) | Sim | — | — | Campo do modelo UserProfile |
| avatarUrl | VarChar(500) | Sim | — | — | Campo do modelo UserProfile |
| bio | Text | Sim | — | — | Campo do modelo UserProfile |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo UserProfile |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo UserProfile |

## AuthSession

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo AuthSession |
| userId | Uuid | Não | FK | — | User.id |
| refreshTokenHash | VarChar(255) | Não | UNIQUE | — | Campo do modelo AuthSession |
| userAgent | VarChar(500) | Sim | — | — | Campo do modelo AuthSession |
| ipAddress | VarChar(45) | Sim | — | — | Campo do modelo AuthSession |
| expiresAt | Timestamptz(6) | Não | — | — | Campo do modelo AuthSession |
| isRevoked | BOOLEAN | Não | — | false | Campo do modelo AuthSession |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo AuthSession |

## AuditLog

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo AuditLog |
| userId | Uuid | Sim | FK | — | User.id |
| action | VarChar(100) | Não | — | — | Campo do modelo AuditLog |
| entity | VarChar(100) | Não | — | — | Campo do modelo AuditLog |
| entityId | VarChar(100) | Não | — | — | Campo do modelo AuditLog |
| oldValues | JsonB | Sim | — | — | Campo do modelo AuditLog |
| newValues | JsonB | Sim | — | — | Campo do modelo AuditLog |
| ipAddress | VarChar(45) | Sim | — | — | Campo do modelo AuditLog |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo AuditLog |

## Course

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo Course |
| code | VarChar(30) | Não | UNIQUE | — | Campo do modelo Course |
| name | VarChar(150) | Não | — | — | Campo do modelo Course |
| description | Text | Sim | — | — | Campo do modelo Course |
| totalHours | INTEGER | Não | — | — | Campo do modelo Course |
| isActive | BOOLEAN | Não | — | true | Campo do modelo Course |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo Course |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo Course |

## Class

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo Class |
| courseId | Uuid | Não | FK | — | Course.id |
| code | VarChar(40) | Não | — | — | Campo do modelo Class |
| period | VarChar(20) | Não | — | — | Campo do modelo Class |
| shift | SHIFT | Não | — | — | Campo do modelo Class |
| maxStudents | INTEGER | Não | — | 40 | Campo do modelo Class |
| status | CLASSSTATUS | Não | — | PLANNING | Campo do modelo Class |
| startDate | Date | Não | — | — | Campo do modelo Class |
| endDate | Date | Não | — | — | Campo do modelo Class |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo Class |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo Class |

## Subject

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo Subject |
| courseId | Uuid | Não | FK | — | Course.id |
| code | VarChar(50) | Não | — | — | Campo do modelo Subject |
| name | VarChar(150) | Não | — | — | Campo do modelo Subject |
| workloadHours | INTEGER | Não | — | — | Campo do modelo Subject |
| syllabus | Text | Sim | — | — | Campo do modelo Subject |
| isActive | BOOLEAN | Não | — | true | Campo do modelo Subject |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo Subject |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo Subject |

## LearningModule

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo LearningModule |
| subjectId | Uuid | Não | FK | — | Subject.id |
| title | VarChar(120) | Não | — | — | Campo do modelo LearningModule |
| orderIndex | INTEGER | Não | — | — | Campo do modelo LearningModule |
| description | Text | Sim | — | — | Campo do modelo LearningModule |
| practicalHours | INTEGER | Não | — | — | Campo do modelo LearningModule |
| moduleWeight | Decimal(4, 2) | Não | — | 1.00 | Campo do modelo LearningModule |
| passingScore | Decimal(4, 2) | Não | — | 6.00 | Campo do modelo LearningModule |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo LearningModule |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo LearningModule |

## Competency

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo Competency |
| code | VarChar(50) | Não | UNIQUE | — | Campo do modelo Competency |
| title | VarChar(150) | Não | — | — | Campo do modelo Competency |
| category | COMPETENCYCATEGORY | Não | — | — | Campo do modelo Competency |
| description | Text | Sim | — | — | Campo do modelo Competency |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo Competency |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo Competency |

## ModuleCompetency

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| moduleId | Uuid | Não | FK | — | LearningModule.id |
| competencyId | Uuid | Não | FK | — | Competency.id |
| weight | Decimal(3, 2) | Não | — | 1.00 | Campo do modelo ModuleCompetency |
| requiredLevel | INTEGER | Não | — | 3 | Campo do modelo ModuleCompetency |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo ModuleCompetency |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo ModuleCompetency |

## Enrollment

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo Enrollment |
| studentId | Uuid | Não | FK | — | User.id |
| classId | Uuid | Não | FK | — | Class.id |
| enrollmentDate | Date | Não | — | dbgenerated("CURRENT_DATE" | Campo do modelo Enrollment |
| status | ENROLLMENTSTATUS | Não | — | ACTIVE | Campo do modelo Enrollment |
| finalGrade | Decimal(4, 2) | Sim | — | — | Campo do modelo Enrollment |
| attendanceRate | Decimal(5, 2) | Sim | — | — | Campo do modelo Enrollment |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo Enrollment |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo Enrollment |

## TeacherAssignment

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo TeacherAssignment |
| teacherId | Uuid | Não | FK | — | User.id |
| classId | Uuid | Não | FK | — | Class.id |
| subjectId | Uuid | Não | FK | — | Subject.id |
| assignedAt | Timestamptz(6) | Não | — | now( | Campo do modelo TeacherAssignment |
| isMainTeacher | BOOLEAN | Não | — | true | Campo do modelo TeacherAssignment |

## ClassLesson

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo ClassLesson |
| classId | Uuid | Não | FK | — | Class.id |
| subjectId | Uuid | Não | FK | — | Subject.id |
| moduleId | Uuid | Sim | FK | — | LearningModule.id |
| teacherId | Uuid | Não | FK | — | User.id |
| lessonDate | Date | Não | — | — | Campo do modelo ClassLesson |
| workloadHours | INTEGER | Não | — | 4 | Campo do modelo ClassLesson |
| topicSummary | Text | Não | — | — | Campo do modelo ClassLesson |
| labEnvironment | VarChar(100) | Sim | — | — | Campo do modelo ClassLesson |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo ClassLesson |

## AttendanceRecord

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo AttendanceRecord |
| lessonId | Uuid | Não | FK | — | ClassLesson.id |
| enrollmentId | Uuid | Não | FK | — | Enrollment.id |
| studentId | Uuid | Não | FK | — | User.id |
| status | ATTENDANCESTATUS | Não | — | PRESENT | Campo do modelo AttendanceRecord |
| absentHours | INTEGER | Não | — | 0 | Campo do modelo AttendanceRecord |
| justificationNote | Text | Sim | — | — | Campo do modelo AttendanceRecord |
| recordedAt | Timestamptz(6) | Não | — | now( | Campo do modelo AttendanceRecord |

## PracticalTask

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo PracticalTask |
| moduleId | Uuid | Não | FK | — | LearningModule.id |
| classId | Uuid | Não | FK | — | Class.id |
| title | VarChar(150) | Não | — | — | Campo do modelo PracticalTask |
| description | Text | Sim | — | — | Campo do modelo PracticalTask |
| blueprintUrl | VarChar(500) | Sim | — | — | Campo do modelo PracticalTask |
| dueDate | Timestamptz(6) | Não | — | — | Campo do modelo PracticalTask |
| maxScore | Decimal(4, 2) | Não | — | 10.00 | Campo do modelo PracticalTask |
| isMandatory | BOOLEAN | Não | — | true | Campo do modelo PracticalTask |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo PracticalTask |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo PracticalTask |

## TaskCriterion

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo TaskCriterion |
| taskId | Uuid | Não | FK | — | PracticalTask.id |
| competencyId | Uuid | Não | FK | — | Competency.id |
| criterionName | VarChar(180) | Não | — | — | Campo do modelo TaskCriterion |
| weight | Decimal(3, 2) | Não | — | 1.00 | Campo do modelo TaskCriterion |
| minAcceptableLevel | INTEGER | Não | — | 3 | Campo do modelo TaskCriterion |

## TaskSubmission

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo TaskSubmission |
| taskId | Uuid | Não | FK | — | PracticalTask.id |
| studentId | Uuid | Não | FK | — | User.id |
| enrollmentId | Uuid | Não | FK | — | Enrollment.id |
| status | SUBMISSIONSTATUS | Não | — | PENDING | Campo do modelo TaskSubmission |
| completedAt | Timestamptz(6) | Sim | — | — | Campo do modelo TaskSubmission |
| evidenceUrl | VarChar(500) | Sim | — | — | Campo do modelo TaskSubmission |
| studentNotes | Text | Sim | — | — | Campo do modelo TaskSubmission |
| finalTaskScore | Decimal(4, 2) | Sim | — | — | Campo do modelo TaskSubmission |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo TaskSubmission |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo TaskSubmission |

## SubmissionEvaluation

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo SubmissionEvaluation |
| submissionId | Uuid | Não | FK | — | TaskSubmission.id |
| criterionId | Uuid | Não | FK | — | TaskCriterion.id |
| evaluatorId | Uuid | Não | FK | — | User.id |
| achievedLevel | INTEGER | Não | — | — | Campo do modelo SubmissionEvaluation |
| scoreAwarded | Decimal(4, 2) | Não | — | — | Campo do modelo SubmissionEvaluation |
| technicalFeedback | Text | Sim | — | — | Campo do modelo SubmissionEvaluation |
| evaluatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo SubmissionEvaluation |

## AcademicAssessment

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo AcademicAssessment |
| classId | Uuid | Não | FK | — | Class.id |
| subjectId | Uuid | Não | FK | — | Subject.id |
| moduleId | Uuid | Sim | FK | — | LearningModule.id |
| title | VarChar(150) | Não | — | — | Campo do modelo AcademicAssessment |
| assessmentType | ASSESSMENTTYPE | Não | — | — | Campo do modelo AcademicAssessment |
| weight | Decimal(3, 2) | Não | — | 1.00 | Campo do modelo AcademicAssessment |
| applicationDate | Date | Não | — | — | Campo do modelo AcademicAssessment |
| maxGrade | Decimal(4, 2) | Não | — | 10.00 | Campo do modelo AcademicAssessment |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo AcademicAssessment |

## StudentGrade

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo StudentGrade |
| assessmentId | Uuid | Não | FK | — | AcademicAssessment.id |
| enrollmentId | Uuid | Não | FK | — | Enrollment.id |
| studentId | Uuid | Não | FK | — | User.id |
| recordedBy | Uuid | Não | FK | — | User.id |
| gradeValue | Decimal(4, 2) | Não | — | — | Campo do modelo StudentGrade |
| recoveryGrade | Decimal(4, 2) | Sim | — | — | Campo do modelo StudentGrade |
| comments | Text | Sim | — | — | Campo do modelo StudentGrade |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo StudentGrade |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo StudentGrade |

## SelfAssessmentForm

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo SelfAssessmentForm |
| moduleId | Uuid | Não | FK | — | LearningModule.id |
| classId | Uuid | Não | FK | — | Class.id |
| title | VarChar(150) | Não | — | — | Campo do modelo SelfAssessmentForm |
| instructions | Text | Sim | — | — | Campo do modelo SelfAssessmentForm |
| opensAt | Timestamptz(6) | Não | — | — | Campo do modelo SelfAssessmentForm |
| closesAt | Timestamptz(6) | Não | — | — | Campo do modelo SelfAssessmentForm |
| isActive | BOOLEAN | Não | — | true | Campo do modelo SelfAssessmentForm |
| createdBy | Uuid | Não | FK | — | User.id |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo SelfAssessmentForm |

## StudentSelfAssessment

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo StudentSelfAssessment |
| formId | Uuid | Não | FK | — | SelfAssessmentForm.id |
| studentId | Uuid | Não | FK | — | User.id |
| competencyId | Uuid | Não | FK | — | Competency.id |
| perceivedLevel | INTEGER | Não | — | — | Campo do modelo StudentSelfAssessment |
| confidenceScore | INTEGER | Não | — | — | Campo do modelo StudentSelfAssessment |
| difficultyNotes | Text | Sim | — | — | Campo do modelo StudentSelfAssessment |
| submittedAt | Timestamptz(6) | Não | — | now( | Campo do modelo StudentSelfAssessment |

## SkillEvidence

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo SkillEvidence |
| studentId | Uuid | Não | FK | — | User.id |
| competencyId | Uuid | Não | FK | — | Competency.id |
| sourceSubmissionId | Uuid | Sim | FK | — | TaskSubmission.id |
| sourceAssessmentId | Uuid | Sim | FK | — | AcademicAssessment.id |
| verifiedLevel | Decimal(3, 2) | Não | — | — | Campo do modelo SkillEvidence |
| verifiedBy | Uuid | Não | FK | — | User.id |
| recordedAt | Timestamptz(6) | Não | — | now( | Campo do modelo SkillEvidence |

## AcademicAlert

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo AcademicAlert |
| studentId | Uuid | Não | FK | — | User.id |
| enrollmentId | Uuid | Não | FK | — | Enrollment.id |
| classId | Uuid | Não | FK | — | Class.id |
| moduleId | Uuid | Sim | FK | — | LearningModule.id |
| riskLevel | RISKLEVEL | Não | — | — | Campo do modelo AcademicAlert |
| alertCategory | ALERTCATEGORY | Não | — | — | Campo do modelo AcademicAlert |
| explainableReason | Text | Não | — | — | Campo do modelo AcademicAlert |
| metricSnapshot | JsonB | Não | — | — | Campo do modelo AcademicAlert |
| status | ALERTSTATUS | Não | — | ACTIVE | Campo do modelo AcademicAlert |
| resolvedBy | Uuid | Sim | FK | — | User.id |
| resolutionNotes | Text | Sim | — | — | Campo do modelo AcademicAlert |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo AcademicAlert |

## ExplainableDiagnostic

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo ExplainableDiagnostic |
| studentId | Uuid | Não | FK | — | User.id |
| classId | Uuid | Não | FK | — | Class.id |
| moduleId | Uuid | Não | FK | — | LearningModule.id |
| competencyId | Uuid | Sim | FK | — | Competency.id |
| selfPerceivedLevel | Decimal(3, 2) | Não | — | — | Campo do modelo ExplainableDiagnostic |
| teacherVerifiedLevel | Decimal(3, 2) | Não | — | — | Campo do modelo ExplainableDiagnostic |
| discrepancyGap | Decimal(3, 2) | Não | — | — | Campo do modelo ExplainableDiagnostic |
| diagnosticType | DIAGNOSTICTYPE | Não | — | — | Campo do modelo ExplainableDiagnostic |
| explanationText | Text | Não | — | — | Campo do modelo ExplainableDiagnostic |
| limitationsNote | Text | Não | — | — | Campo do modelo ExplainableDiagnostic |
| recommendedAction | Text | Não | — | — | Campo do modelo ExplainableDiagnostic |
| generatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo ExplainableDiagnostic |

## StudentMilestoneHistory

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo StudentMilestoneHistory |
| studentId | Uuid | Não | FK | — | User.id |
| enrollmentId | Uuid | Não | FK | — | Enrollment.id |
| moduleId | Uuid | Sim | FK | — | LearningModule.id |
| milestoneType | MILESTONETYPE | Não | — | — | Campo do modelo StudentMilestoneHistory |
| title | VarChar(150) | Não | — | — | Campo do modelo StudentMilestoneHistory |
| description | Text | Sim | — | — | Campo do modelo StudentMilestoneHistory |
| metadata | JsonB | Sim | — | — | Campo do modelo StudentMilestoneHistory |
| achievedAt | Timestamptz(6) | Não | — | now( | Campo do modelo StudentMilestoneHistory |

## ClassAnnouncement

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo ClassAnnouncement |
| classId | Uuid | Não | FK | — | Class.id |
| subjectId | Uuid | Sim | FK | — | Subject.id |
| authorId | Uuid | Não | FK | — | User.id |
| title | VarChar(150) | Não | — | — | Campo do modelo ClassAnnouncement |
| content | Text | Não | — | — | Campo do modelo ClassAnnouncement |
| priority | ANNOUNCEMENTPRIORITY | Não | — | NORMAL | Campo do modelo ClassAnnouncement |
| isPinned | BOOLEAN | Não | — | false | Campo do modelo ClassAnnouncement |
| publishedAt | Timestamptz(6) | Não | — | now( | Campo do modelo ClassAnnouncement |
| expiresAt | Timestamptz(6) | Sim | — | — | Campo do modelo ClassAnnouncement |

## HelpRequest

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo HelpRequest |
| studentId | Uuid | Não | FK | — | User.id |
| enrollmentId | Uuid | Não | FK | — | Enrollment.id |
| subjectId | Uuid | Não | FK | — | Subject.id |
| moduleId | Uuid | Sim | FK | — | LearningModule.id |
| assignedTeacherId | Uuid | Sim | FK | — | User.id |
| category | HELPREQUESTCATEGORY | Não | — | — | Campo do modelo HelpRequest |
| subjectTitle | VarChar(150) | Não | — | — | Campo do modelo HelpRequest |
| description | Text | Não | — | — | Campo do modelo HelpRequest |
| isConfidential | BOOLEAN | Não | — | true | Campo do modelo HelpRequest |
| status | HELPREQUESTSTATUS | Não | — | OPEN | Campo do modelo HelpRequest |
| resolutionSummary | Text | Sim | — | — | Campo do modelo HelpRequest |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo HelpRequest |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo HelpRequest |
| closedAt | Timestamptz(6) | Sim | — | — | Campo do modelo HelpRequest |

## PedagogicalNote

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo PedagogicalNote |
| studentId | Uuid | Não | FK | — | User.id |
| enrollmentId | Uuid | Não | FK | — | Enrollment.id |
| authorId | Uuid | Não | FK | — | User.id |
| visibilityScope | NOTEVISIBILITYSCOPE | Não | — | PRIVATE_AUTHOR | Campo do modelo PedagogicalNote |
| category | NOTECATEGORY | Não | — | — | Campo do modelo PedagogicalNote |
| noteContent | Text | Não | — | — | Campo do modelo PedagogicalNote |
| requiresFollowup | BOOLEAN | Não | — | false | Campo do modelo PedagogicalNote |
| followupDate | Date | Sim | — | — | Campo do modelo PedagogicalNote |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo PedagogicalNote |
| updatedAt | Timestamptz(6) | Não | — | now( | Campo do modelo PedagogicalNote |

## ChatMessage

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo ChatMessage |
| helpRequestId | Uuid | Não | FK | — | HelpRequest.id |
| senderId | Uuid | Não | FK | — | User.id |
| messageBody | Text | Não | — | — | Campo do modelo ChatMessage |
| isRead | BOOLEAN | Não | — | false | Campo do modelo ChatMessage |
| readAt | Timestamptz(6) | Sim | — | — | Campo do modelo ChatMessage |
| sentAt | Timestamptz(6) | Não | — | now( | Campo do modelo ChatMessage |

## GamificationBadge

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo GamificationBadge |
| code | VarChar(60) | Não | UNIQUE | — | Campo do modelo GamificationBadge |
| title | VarChar(120) | Não | — | — | Campo do modelo GamificationBadge |
| description | Text | Não | — | — | Campo do modelo GamificationBadge |
| criteriaExplanation | Text | Não | — | — | Campo do modelo GamificationBadge |
| iconName | VarChar(80) | Não | — | — | Campo do modelo GamificationBadge |
| xpReward | INTEGER | Não | — | 50 | Campo do modelo GamificationBadge |
| competencyId | Uuid | Sim | FK | — | Competency.id |
| isActive | BOOLEAN | Não | — | true | Campo do modelo GamificationBadge |
| createdAt | Timestamptz(6) | Não | — | now( | Campo do modelo GamificationBadge |

## StudentAchievement

| Coluna (Prisma) | Tipo SQL | Nulo? | Chave | Default | Referência / significado |
|---|---|---:|---|---|---|
| id | Uuid | Não | PK | dbgenerated("gen_random_uuid( | Campo do modelo StudentAchievement |
| studentId | Uuid | Não | FK | — | User.id |
| enrollmentId | Uuid | Não | FK | — | Enrollment.id |
| badgeId | Uuid | Não | FK | — | GamificationBadge.id |
| unlockedAt | Timestamptz(6) | Não | — | now( | Campo do modelo StudentAchievement |
| originReference | VarChar(150) | Não | — | — | Campo do modelo StudentAchievement |

## Enumerações

- **Role:** ADMIN, COORDINATOR, TEACHER, STUDENT.
- **EnrollmentStatus:** ACTIVE, COMPLETED, DROPPED, SUSPENDED.
- **RiskLevel:** LOW, MODERATE, HIGH, CRITICAL.
- **SubmissionStatus:** PENDING, SUBMITTED, EVALUATED, LATE.
- **HelpRequestStatus:** OPEN, IN_PROGRESS, RESOLVED, CLOSED.
- **Shift:** MORNING, AFTERNOON, NIGHT.
- **ClassStatus:** PLANNING, ACTIVE, COMPLETED, ARCHIVED.
- **CompetencyCategory:** TECHNICAL, SAFETY, PROCEDURAL.
- **AttendanceStatus:** PRESENT, ABSENT, LATE, JUSTIFIED.
- **AssessmentType:** EXAM, MICRO_EVALUATION, PROJECT.
- **AlertCategory:** ATTENDANCE, GRADE_DROP, PENDING_TASKS, SELF_EVAL_GAP.
- **AlertStatus:** ACTIVE, ACKNOWLEDGED, RESOLVED.
- **DiagnosticType:** ALIGNED, OVERCONFIDENCE_RISK, UNDERCONFIDENCE_SUPPORT, INSUFFICIENT_EVIDENCE.
- **MilestoneType:** MODULE_COMPLETED, SKILL_LEVEL_UP, PERFECT_ATTENDANCE, RECOVERY_ACHIEVED.
- **AnnouncementPriority:** NORMAL, IMPORTANT, URGENT.
- **HelpRequestCategory:** TECHNICAL_DOUBT, PRACTICAL_DIFFICULTY, PERSONAL_PEDAGOGICAL.
- **NoteVisibilityScope:** PRIVATE_AUTHOR, TEACHERS_AND_COORD, COORDINATION_ONLY.
- **NoteCategory:** INTERVENTION, MENTORING, BEHAVIORAL, ACCOMMODATION.

## Restrições e integridade

- Campos marcados como @id identificam unicamente cada registro.
- Campos @unique e @unique(map: ...) impõem unicidade no banco.
- Relações @relation definem chaves estrangeiras e políticas onDelete/onUpdate conforme declaradas no schema.
- Restrições compostas declaradas com @@unique e @@index devem ser conferidas diretamente no schema e nas migrations SQL.
- Valores default, escalas decimais e tipos enum devem ser preservados nas alterações de schema.

## Fonte de verdade

[prisma/schema.prisma](../../prisma/schema.prisma) e [migrations versionadas](../../prisma/migrations/). Este documento é uma referência legível, não substitui o schema nem as migrations executáveis.
