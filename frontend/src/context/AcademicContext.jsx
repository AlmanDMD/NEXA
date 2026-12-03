import React, { createContext, useContext, useMemo, useState } from 'react';
import {
  academicAlerts,
  academicClasses,
  academicDashboard,
  academicStudents,
  academicSubjects,
  getAcademicStudentProfile,
  initialAttendanceMap,
  initialHelpRequests,
  initialPracticalActivities,
  initialSelfAssessmentCompetencies,
  initialStudentBadges,
  initialWallPosts,
  initialWorkshopModules,
} from '../data/academic-data';
import { loginInstitutionalApi, registerInstitutionalApi } from '../services/api';
import { initialTeacherSentNotices } from '../data/teacher-demo-data';

const AcademicDataContext = createContext(null);

function slugifyNameToEmail(fullName) {
  const parts = String(fullName || '')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z\s]/g, '')
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  if (parts.length === 0) return 'usuario@nexa.edu.br';
  if (parts.length === 1) return `${parts[0]}@nexa.edu.br`;
  return `${parts[0]}.${parts[parts.length - 1]}@nexa.edu.br`;
}

function buildInstitutionalDirectory() {
  const defaultInstitutionalAccounts = [
    {
      id: 'inst-default-student',
      studentId: academicStudents[0]?.id || 's-01',
      name: 'Aluno Institucional NEXA',
      email: 'aluno@nexa.edu.br',
      role: 'student',
      registration: 'ALU-NEXA-001',
      className: academicStudents[0]?.className || 'Eletrotécnica 2A',
      status: 'ACTIVE',
      password: 'Aluno@2026',
    },
    {
      id: 'inst-default-teacher',
      name: 'Professor Institucional NEXA',
      email: 'professor@nexa.edu.br',
      role: 'teacher',
      registration: 'DOC-NEXA-001',
      status: 'ACTIVE',
      password: 'Professor@2026',
    },
  ];

  const teacherRecords = [
    {
      id: 'inst-t-01',
      name: 'Mariana Costa',
      email: 'mariana.costa@nexa.edu.br',
      role: 'teacher',
      registration: 'DOC-2024-001',
      status: 'ACTIVE',
      password: 'Nexa@2026',
    },
    ...academicSubjects.map((subject, idx) => ({
      id: `inst-t-${idx + 2}`,
      name: subject.teacher,
      email: slugifyNameToEmail(subject.teacher),
      role: 'teacher',
      registration: `DOC-2024-${String(idx + 2).padStart(3, '0')}`,
      status: 'ACTIVE',
      password: 'Nexa@2026',
    })),
  ];

  const studentRecords = academicStudents.map((student) => ({
    id: `inst-${student.id}`,
    studentId: student.id,
    name: student.name,
    email: slugifyNameToEmail(student.name),
    role: 'student',
    registration: student.registration,
    className: student.className,
    status: 'ACTIVE',
    password: 'Nexa@2026',
  }));

  const uniqueByEmail = new Map();
  for (const record of [...defaultInstitutionalAccounts, ...teacherRecords, ...studentRecords]) {
    if (!uniqueByEmail.has(record.email)) {
      uniqueByEmail.set(record.email, record);
    }
  }
  return Array.from(uniqueByEmail.values());
}

const AUTH_STORAGE_KEY = 'nexa_authenticated_user';

function loadStoredAuthUser() {
  try {
    if (typeof window === 'undefined' || !window.sessionStorage) return null;
    const raw = window.sessionStorage.getItem(AUTH_STORAGE_KEY);
    return raw ? JSON.parse(raw) : null;
  } catch {
    return null;
  }
}

export function AcademicDataProvider({ children }) {
  const [authenticatedUser, setAuthenticatedUser] = useState(() => loadStoredAuthUser());
  const [role, setRole] = useState(() => loadStoredAuthUser()?.role || 'student'); // 'teacher' | 'student'
  const [teacherProfile, setTeacherProfile] = useState(() => {
    const stored = loadStoredAuthUser();
    if (stored?.role === 'teacher') {
      return { name: stored.fullName || 'Professor', email: stored.email || '' };
    }
    return {
      name: 'Professor',
      email: 'professor@nexa.edu.br',
    };
  });

  const persistAuthUser = (nextUser) => {
    setAuthenticatedUser(nextUser);
    try {
      if (typeof window !== 'undefined' && window.sessionStorage) {
        if (nextUser) {
          window.sessionStorage.setItem(AUTH_STORAGE_KEY, JSON.stringify(nextUser));
        } else {
          window.sessionStorage.removeItem(AUTH_STORAGE_KEY);
        }
      }
    } catch {
      // Ignora indisponibilidade de sessionStorage
    }
  };

  const logout = () => {
    persistAuthUser(null);
  };
  const [institutionalDirectory, setInstitutionalDirectory] = useState(() =>
    buildInstitutionalDirectory(),
  );
  const [activeStudentId, setActiveStudentId] = useState('s-01');
  const [studentsList, setStudentsList] = useState(academicStudents);
  const [classesList, setClassesList] = useState(academicClasses);
  const [subjectsList, setSubjectsList] = useState(academicSubjects);
  const [alertsList, setAlertsList] = useState(academicAlerts);
  const [customHistoryMap, setCustomHistoryMap] = useState({});
  const [attendanceMap, setAttendanceMap] = useState(initialAttendanceMap);
  const [workshopModules] = useState(initialWorkshopModules);
  const [practicalActivities, setPracticalActivities] = useState(initialPracticalActivities);
  const [helpRequests, setHelpRequests] = useState(initialHelpRequests);
  const [wallPosts, setWallPosts] = useState(initialWallPosts);
  const [competencies, setCompetencies] = useState(initialSelfAssessmentCompetencies);
  const [badges] = useState(initialStudentBadges);
  const [selectedSemesterId, setSelectedSemesterId] = useState('2026.2');
  const [teacherSentNotices, setTeacherSentNotices] = useState(initialTeacherSentNotices);

  const addTeacherSentNotice = ({ recipient, subject }) => {
    setTeacherSentNotices((prev) => [
      {
        id: `n-${Date.now()}`,
        date: 'Hoje · agora',
        recipient,
        subject,
        status: 'Enviado',
      },
      ...prev,
    ]);
  };

  const toggleAlertFollow = (id) => {
    setAlertsList((prev) =>
      prev.map((item) => (item.id === id ? { ...item, followed: !item.followed } : item)),
    );
  };

  const addStudent = ({ name, registration, className, course, average = 7.5, attendance = 92 }) => {
    const numAvg = Number(average) || 7.5;
    const numAtt = Number(attendance) || 92;
    const status = numAvg < 5.5 || numAtt < 75 ? 'Crítico' : numAvg < 7 || numAtt < 85 ? 'Atenção' : 'Regular';
    const newStudent = {
      id: `s-${Date.now()}`,
      name,
      registration: registration || `2024.${Math.floor(1000 + Math.random() * 9000)}`,
      className,
      course: course || `Técnico em ${className.split(' ')[0]}`,
      average: numAvg,
      attendance: numAtt,
      status,
      updatedAt: 'Agora mesmo',
    };
    setStudentsList((prev) => [newStudent, ...prev]);
    return newStudent;
  };

  const addClassGroup = ({ name, course, students = 30 }) => {
    const newClass = {
      id: `c-${Date.now()}`,
      name,
      course,
      students: Number(students) || 30,
      average: 7.5,
      attendance: 90,
      attentionCount: 2,
      status: 'Em andamento',
    };
    setClassesList((prev) => [newClass, ...prev]);
  };

  const addSubject = ({ name, teacher, classes }) => {
    const newSubject = {
      id: `d-${Date.now()}`,
      name,
      teacher: teacher || 'Prof. Mariana Costa',
      classes: classes || 'Eletrotécnica 2A',
      average: 7.6,
      attendance: 91,
      attentionCount: 2,
    };
    setSubjectsList((prev) => [newSubject, ...prev]);
  };

  const addStudentHistory = (studentId, { title, detail, author = 'Prof. Mariana Costa' }) => {
    const entry = {
      date: 'Hoje',
      author,
      title,
      detail,
    };
    setCustomHistoryMap((prev) => ({
      ...prev,
      [studentId]: [entry, ...(prev[studentId] || [])],
    }));
  };

  const getStudentProfileById = (studentId) => {
    const found = studentsList.find((s) => s.id === studentId) || studentsList[0];
    if (!found) return null;
    return getAcademicStudentProfile(found, customHistoryMap);
  };

  const setStudentAttendanceStatus = (studentId, statusChar) => {
    setAttendanceMap((prev) => ({
      ...prev,
      [studentId]: statusChar,
    }));
  };

  const markAllPresentInClass = (className) => {
    setAttendanceMap((prev) => {
      const next = { ...prev };
      studentsList
        .filter((s) => !className || className === 'Todas' || s.className === className)
        .forEach((s) => {
          next[s.id] = 'P';
        });
      return next;
    });
  };

  const togglePracticalCompletion = (activityId, studentId) => {
    setPracticalActivities((prev) =>
      prev.map((act) => {
        if (act.id !== activityId) return act;
        const exists = act.completedStudentIds.includes(studentId);
        return {
          ...act,
          completedStudentIds: exists
            ? act.completedStudentIds.filter((id) => id !== studentId)
            : [...act.completedStudentIds, studentId],
        };
      }),
    );
  };

  const addPracticalActivity = ({ title, className, criteria, dueDate, moduleId = 'm-01' }) => {
    const newAct = {
      id: `pa-${Date.now()}`,
      moduleId,
      className,
      title,
      criteria,
      dueDate: dueDate || 'Hoje · Oficina SENAI',
      maxScore: 10,
      completedStudentIds: [],
    };
    setPracticalActivities((prev) => [newAct, ...prev]);
  };

  const submitHelpRequest = ({ subject, bench, urgency, question }) => {
    const activeStudent = studentsList.find((s) => s.id === activeStudentId) || studentsList[0];
    const newReq = {
      id: `hr-${Date.now()}`,
      studentId: activeStudent.id,
      studentName: activeStudent.name,
      className: activeStudent.className,
      subject,
      bench: bench || 'Bancada 01',
      urgency: urgency || 'Média',
      status: 'Pendente',
      createdAt: 'Agora mesmo',
      question,
      reply: '',
    };
    setHelpRequests((prev) => [newReq, ...prev]);
  };

  const replyHelpRequest = (requestId, replyText) => {
    setHelpRequests((prev) =>
      prev.map((req) =>
        req.id === requestId
          ? {
              ...req,
              status: 'Respondido',
              reply: replyText,
            }
          : req,
      ),
    );
  };

  const addWallPost = ({ title, content, targetClass = 'Todas as turmas', tag = 'Aviso' }) => {
    const newPost = {
      id: `wp-${Date.now()}`,
      author: 'Prof. Mariana Costa',
      role: 'Docente SENAI',
      targetClass,
      title,
      content,
      date: 'Agora mesmo',
      tag,
    };
    setWallPosts((prev) => [newPost, ...prev]);
  };

  const updateCompetencySelfLevel = (compId, level) => {
    setCompetencies((prev) =>
      prev.map((c) => (c.id === compId ? { ...c, studentLevel: level } : c)),
    );
  };

  const registerAccount = async ({ email, password, confirmPassword, accountRole }) => {
    const cleanEmail = (email || '').trim().toLowerCase();
    const cleanPassword = password || '';
    const cleanConfirm = confirmPassword || '';

    if (!cleanEmail || !cleanEmail.includes('@')) {
      return { ok: false, error: 'Informe um e-mail institucional válido.' };
    }
    if (cleanPassword.length < 8) {
      return { ok: false, error: 'A senha institucional deve conter pelo menos 8 caracteres.' };
    }
    if (cleanPassword !== cleanConfirm) {
      return { ok: false, error: 'A confirmação de senha não confere com a senha informada.' };
    }

    // 1. Tenta validação oficial no back-end FastAPI quando disponível
    try {
      const apiUser = await registerInstitutionalApi({
        email: cleanEmail,
        password: cleanPassword,
        confirmPassword: cleanConfirm,
        role: accountRole,
      });
      const resolvedRole = apiUser.role === 'TEACHER' ? 'teacher' : 'student';
      return {
        ok: true,
        role: resolvedRole,
        user: {
          name: apiUser.profile?.full_name || cleanEmail,
          email: apiUser.email,
          role: resolvedRole,
        },
      };
    } catch (err) {
      if (err && typeof err.status === 'number') {
        return { ok: false, error: err.message };
      }
    }

    // 2. Fallback para validação rigorosa contra a base institucional local (sem criar registros arbitrários)
    const institutionalRecord = institutionalDirectory.find((rec) => rec.email === cleanEmail);
    if (!institutionalRecord) {
      return {
        ok: false,
        error: 'E-mail institucional não encontrado na base de dados da instituição.',
      };
    }

    if (institutionalRecord.status !== 'ACTIVE') {
      return {
        ok: false,
        error: 'Conta institucional inativa. Procure a secretaria acadêmica.',
      };
    }

    if (institutionalRecord.role !== accountRole) {
      return {
        ok: false,
        error: 'As credenciais informadas não correspondem ao perfil selecionado.',
      };
    }

    setInstitutionalDirectory((prev) =>
      prev.map((rec) =>
        rec.email === cleanEmail ? { ...rec, password: cleanPassword } : rec,
      ),
    );

    return {
      ok: true,
      role: institutionalRecord.role,
      user: institutionalRecord,
    };
  };

  const loginWithCredentials = async ({ email, password, accountRole }) => {
    const cleanEmail = (email || '').trim().toLowerCase();
    const cleanPassword = password || '';

    if (!cleanEmail || !cleanPassword) {
      return { ok: false, error: 'Informe seu e-mail institucional e senha.' };
    }

    // 1. Tenta autenticação oficial no back-end FastAPI (validação de perfil no servidor)
    try {
      const tokenPayload = await loginInstitutionalApi({
        email: cleanEmail,
        password: cleanPassword,
        expectedRole: accountRole,
      });
      const serverRole = tokenPayload.user?.role === 'TEACHER' ? 'teacher' : 'student';
      const resolvedFullName = (tokenPayload.user?.profile?.full_name || '').trim();
      const resolvedClassName = (tokenPayload.user?.profile?.class_name || '').trim();
      const sessionUser = {
        id: tokenPayload.user?.id || null,
        email: tokenPayload.user?.email || cleanEmail,
        role: serverRole,
        fullName: resolvedFullName,
        registrationNumber: tokenPayload.user?.profile?.registration_number || '',
        className: resolvedClassName,
      };
      setRole(serverRole);
      persistAuthUser(sessionUser);
      if (serverRole === 'teacher') {
        setTeacherProfile({
          name: resolvedFullName || 'Professor',
          email: sessionUser.email,
        });
      }
      return { ok: true, role: serverRole, user: tokenPayload.user };
    } catch (err) {
      if (err && typeof err.status === 'number') {
        return { ok: false, error: err.message };
      }
    }

    // 2. Fallback para validação rigorosa contra a base institucional local
    const matched = institutionalDirectory.find((acc) => acc.email === cleanEmail);
    if (!matched || matched.password !== cleanPassword || matched.status !== 'ACTIVE') {
      return {
        ok: false,
        error: 'Credenciais inválidas. Verifique seu e-mail institucional e senha.',
      };
    }

    if (matched.role !== accountRole) {
      return {
        ok: false,
        error: 'As credenciais informadas não correspondem ao perfil selecionado.',
      };
    }

    setRole(matched.role);
    persistAuthUser({
      id: matched.id,
      email: matched.email,
      role: matched.role,
      fullName: matched.name || '',
      registrationNumber: matched.registration || '',
      className: matched.className || '',
    });
    if (matched.role === 'student' && matched.studentId) {
      setActiveStudentId(matched.studentId);
    } else if (matched.role === 'teacher') {
      setTeacherProfile({ name: matched.name, email: matched.email });
    }
    return { ok: true, role: matched.role, user: matched };
  };

  const activeStudent = useMemo(
    () => studentsList.find((s) => s.id === activeStudentId) || studentsList[0],
    [studentsList, activeStudentId],
  );

  const value = useMemo(
    () => ({
      role,
      setRole,
      authenticatedUser,
      logout,
      teacherProfile,
      setTeacherProfile,
      institutionalDirectory,
      registerAccount,
      loginWithCredentials,
      activeStudentId,
      setActiveStudentId,
      activeStudent,
      dashboard: {
        data: {
          ...academicDashboard,
          totalStudents: studentsList.length > 12 ? 154 + (studentsList.length - 12) : 154,
        },
        isPending: false,
        isError: false,
      },
      students: { data: studentsList, isPending: false, isError: false },
      classes: { data: classesList, isPending: false, isError: false },
      subjects: { data: subjectsList, isPending: false, isError: false },
      alerts: { data: alertsList, isPending: false, isError: false },
      toggleAlertFollow,
      addStudent,
      addClassGroup,
      addSubject,
      addStudentHistory,
      getStudentProfileById,
      attendanceMap,
      setStudentAttendanceStatus,
      markAllPresentInClass,
      workshopModules,
      practicalActivities,
      togglePracticalCompletion,
      addPracticalActivity,
      helpRequests,
      submitHelpRequest,
      replyHelpRequest,
      wallPosts,
      addWallPost,
      competencies,
      updateCompetencySelfLevel,
      badges,
      selectedSemesterId,
      setSelectedSemesterId,
      teacherSentNotices,
      addTeacherSentNotice,
    }),
    [
      role,
      authenticatedUser,
      teacherProfile,
      institutionalDirectory,
      activeStudentId,
      activeStudent,
      studentsList,
      classesList,
      subjectsList,
      alertsList,
      customHistoryMap,
      attendanceMap,
      workshopModules,
      practicalActivities,
      helpRequests,
      wallPosts,
      competencies,
      badges,
      selectedSemesterId,
      teacherSentNotices,
    ],
  );

  return <AcademicDataContext.Provider value={value}>{children}</AcademicDataContext.Provider>;
}

export function useAcademicQueries() {
  const queries = useContext(AcademicDataContext);
  if (!queries) {
    throw new Error('AcademicDataProvider não foi configurado.');
  }
  return queries;
}

