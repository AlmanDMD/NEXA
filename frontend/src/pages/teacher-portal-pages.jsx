import React, { useEffect, useState } from 'react';
import {
  AlertTriangle,
  CalendarDays,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  ClipboardList,
  Search,
  Send,
  TrendingUp,
  Users,
  X,
} from '../lib/icons';
import { Link, useLocation } from '../lib/router';
import { useAcademicQueries } from '../context/AcademicContext';
import { cx, fmt, PageHeader, PriorityBadge, StatusBadge } from '../components/ui-primitives';
import {
  TEACHER_DEMO_BADGE_LABEL,
  getTeacherSemesterById,
  summarizeTeacherSemester,
  teacherDemoSemesters,
} from '../data/teacher-demo-data';

function TeacherDemoBadge() {
  return (
    <span
      className="inline-flex items-center gap-1.5 rounded-full border border-violet-200 bg-violet-50 px-2.5 py-1 text-[11px] font-semibold text-violet-700"
      data-testid="badge-teacher-demo-data"
    >
      <span className="h-1.5 w-1.5 rounded-full bg-violet-500" />
      {TEACHER_DEMO_BADGE_LABEL}
    </span>
  );
}

function ReadonlySemesterBanner({ semester, onReturnActive }) {
  if (!semester || semester.statusKey === 'active') return null;
  return (
    <div className="mb-5 flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-violet-200 bg-violet-50/70 px-4 py-3 text-xs font-semibold text-violet-900">
      <span>
        Você está visualizando o semestre <strong>{semester.label} ({semester.status})</strong> em modo de consulta.
      </span>
      <button
        type="button"
        onClick={onReturnActive}
        className="rounded-xl border border-violet-300 bg-white px-3 py-1.5 text-xs font-bold text-violet-800 hover:bg-violet-100 cursor-pointer"
      >
        Voltar para 2026.2 (Em andamento)
      </button>
    </div>
  );
}

function formatTeacherGreeting(authenticatedUser, teacherProfile) {
  const rawName =
    (authenticatedUser?.role === 'teacher' && authenticatedUser?.fullName?.trim()) ||
    teacherProfile?.name ||
    '';
  const firstWord = rawName.split(/\s+/).filter(Boolean)[0] || '';
  if (!firstWord || firstWord.toLowerCase() === 'professor' || firstWord.toLowerCase() === 'prof.') {
    return 'Bom dia, Professor.';
  }
  return `Bom dia, Prof. ${firstWord}.`;
}

export function TeacherDashboardPage() {
  const [, setLocation] = useLocation();
  const { authenticatedUser, teacherProfile, selectedSemesterId, setSelectedSemesterId } =
    useAcademicQueries();

  const semester = getTeacherSemesterById(selectedSemesterId);
  const summary = summarizeTeacherSemester(semester);
  const greeting = formatTeacherGreeting(authenticatedUser, teacherProfile);

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Visão geral · Professor · Semestre ${semester.label}`}
        title={greeting}
        description="Acompanhe seus semestres letivos, indicadores consolidados das turmas e sinais que pedem atenção pedagógica."
        actions={<TeacherDemoBadge />}
      />

      <ReadonlySemesterBanner
        semester={semester}
        onReturnActive={() => setSelectedSemesterId('2026.2')}
      />

      {/* Seção Semestres Letivos (Filtro Global) */}
      <section className="mb-6 rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
        <div className="mb-4 flex flex-wrap items-center justify-between gap-2">
          <div>
            <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-900">
              Semestres Letivos
            </h2>
            <p className="mt-0.5 text-xs text-slate-500">
              Selecione um período para filtrar globalmente turmas, alunos, atividades e indicadores.
            </p>
          </div>
          <span className="rounded-full bg-violet-100 px-3 py-1 text-[11px] font-bold text-violet-800">
            Filtro ativo: {semester.label}
          </span>
        </div>

        <div className="grid gap-4 md:grid-cols-3">
          {teacherDemoSemesters.map((sem) => {
            const st = summarizeTeacherSemester(sem);
            const isSelected = sem.id === selectedSemesterId;
            return (
              <button
                key={sem.id}
                type="button"
                onClick={() => setSelectedSemesterId(sem.id)}
                className={cx(
                  'rounded-2xl border p-4 text-left transition-all cursor-pointer focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-600',
                  isSelected
                    ? 'border-[#6d28d9] bg-gradient-to-br from-[#faf8ff] to-[#f3e8ff] shadow-[0_8px_22px_rgba(109,40,217,.14)]'
                    : 'border-violet-200/70 bg-white hover:-translate-y-0.5 hover:border-violet-400',
                )}
                data-testid={`card-semester-${sem.id}`}
              >
                <div className="flex items-center justify-between gap-2">
                  <strong className="font-[var(--app-font-serif)] text-lg font-bold text-slate-900">
                    {sem.label}
                  </strong>
                  <span
                    className={cx(
                      'rounded-full px-2.5 py-0.5 text-[11px] font-bold',
                      sem.statusKey === 'active'
                        ? 'bg-[#6d28d9] text-white'
                        : sem.statusKey === 'closed'
                          ? 'bg-slate-100 text-slate-600'
                          : 'bg-violet-100 text-violet-800',
                    )}
                  >
                    {sem.status}
                  </span>
                </div>
                <div className="mt-3 grid grid-cols-2 gap-y-1.5 text-xs text-slate-600">
                  <span>
                    Turmas: <strong className="text-slate-900">{st.classCount}</strong>
                  </span>
                  <span>
                    Alunos: <strong className="text-slate-900">{st.studentCount}</strong>
                  </span>
                  <span>
                    Média:{' '}
                    <strong className="text-slate-900">
                      {st.avg !== null ? fmt(st.avg) : '—'}
                    </strong>
                  </span>
                  <span>
                    Frequência:{' '}
                    <strong className="text-slate-900">
                      {st.att !== null ? `${st.att}%` : '—'}
                    </strong>
                  </span>
                </div>
              </button>
            );
          })}
        </div>
      </section>

      {/* KPIs Consolidados */}
      <div className="mb-6 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <div className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <div className="flex items-start justify-between">
            <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500">
              Turmas no semestre
            </span>
            <span className="rounded-xl bg-violet-50 p-2 text-violet-700">
              <Users size={17} />
            </span>
          </div>
          <p className="mt-2 font-[var(--app-font-serif)] text-3xl font-bold text-slate-900">
            {summary.classCount}
          </p>
          <p className="mt-1.5 text-xs font-semibold text-emerald-700">
            {summary.studentCount} estudantes vinculados
          </p>
        </div>

        <div className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <div className="flex items-start justify-between">
            <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500">
              Média geral
            </span>
            <span className="rounded-xl bg-emerald-50 p-2 text-emerald-700">
              <TrendingUp size={17} />
            </span>
          </div>
          <p className="mt-2 font-[var(--app-font-serif)] text-3xl font-bold text-slate-900">
            {summary.avg !== null ? fmt(summary.avg) : '—'}
          </p>
          <p className="mt-1.5 text-xs font-semibold text-emerald-700">
            {summary.avg !== null ? 'Meta institucional: 7,0' : 'Sem avaliações lançadas'}
          </p>
        </div>

        <div className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <div className="flex items-start justify-between">
            <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500">
              Frequência média
            </span>
            <span className="rounded-xl bg-violet-50 p-2 text-violet-700">
              <CalendarDays size={17} />
            </span>
          </div>
          <p className="mt-2 font-[var(--app-font-serif)] text-3xl font-bold text-slate-900">
            {summary.att !== null ? `${summary.att}%` : '—'}
          </p>
          <p className="mt-1.5 text-xs font-semibold text-emerald-700">
            {summary.att !== null ? 'Limite regimental: 75%' : 'Sem registros de chamada'}
          </p>
        </div>

        <div className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <div className="flex items-start justify-between">
            <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500">
              Pedem atenção
            </span>
            <span className="rounded-xl bg-amber-50 p-2 text-amber-700">
              <AlertTriangle size={17} />
            </span>
          </div>
          <p className="mt-2 font-[var(--app-font-serif)] text-3xl font-bold text-slate-900">
            {summary.attentionCount}
          </p>
          <p className="mt-1.5 text-xs font-semibold text-amber-700">
            {summary.criticalCount} caso{summary.criticalCount === 1 ? '' : 's'} crítico
            {summary.criticalCount === 1 ? '' : 's'}
          </p>
        </div>
      </div>

      {/* Turmas em foco + Alertas prioritários */}
      <div className="grid gap-5 xl:grid-cols-2">
        <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <div className="mb-4 flex items-center justify-between">
            <div>
              <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-900">
                Turmas em {semester.label}
              </h2>
              <p className="mt-0.5 text-xs text-slate-500">
                Clique em uma turma para abrir alunos, desempenho e frequência
              </p>
            </div>
            <Link href="/turmas" className="text-xs font-bold text-violet-700 hover:text-violet-900">
              Ver todas
            </Link>
          </div>

          {semester.classes.length === 0 ? (
            <div className="rounded-xl border border-dashed border-violet-200 bg-violet-50/40 p-6 text-center text-xs text-slate-500">
              Nenhuma turma vinculada a este semestre.
            </div>
          ) : (
            <div className="space-y-3">
              {semester.classes.map((cls) => (
                <button
                  key={cls.id}
                  type="button"
                  onClick={() => setLocation(`/turmas/${cls.id}`)}
                  className="flex w-full items-center justify-between gap-3 rounded-xl border border-violet-100 bg-violet-50/40 p-3.5 text-left transition-all hover:border-violet-400 hover:bg-violet-50 cursor-pointer"
                >
                  <div>
                    <strong className="block text-sm font-bold text-slate-900">{cls.name}</strong>
                    <span className="text-xs text-slate-500">
                      {cls.course} · {cls.students.length} alunos
                    </span>
                  </div>
                  <div className="text-right">
                    <strong className="block text-xs font-bold text-violet-800">
                      Média {fmt(cls.average)}
                    </strong>
                    <span className="text-[11px] font-semibold text-emerald-700">
                      {cls.attendance}% freq.
                    </span>
                  </div>
                </button>
              ))}
            </div>
          )}
        </section>

        <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <div className="mb-4 flex items-center justify-between">
            <div>
              <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-900">
                Alertas prioritários
              </h2>
              <p className="mt-0.5 text-xs text-slate-500">
                Sinais recentes que pedem envio de aviso ou orientação
              </p>
            </div>
            <Link
              href="/alertas"
              className="text-xs font-bold text-violet-700 hover:text-violet-900"
              data-testid="link-view-alerts"
            >
              Gerenciar
            </Link>
          </div>

          {semester.alerts.length === 0 ? (
            <div className="rounded-xl border border-dashed border-violet-200 bg-violet-50/40 p-6 text-center text-xs text-slate-500">
              Nenhum alerta ativo neste semestre.
            </div>
          ) : (
            <div className="space-y-3">
              {semester.alerts.slice(0, 3).map((alert) => (
                <div
                  key={alert.id}
                  className="flex items-center justify-between gap-3 rounded-xl border border-violet-100 bg-violet-50/40 p-3.5"
                >
                  <div className="min-w-0 flex-1">
                    <strong className="block truncate text-xs font-bold text-slate-900">
                      {alert.studentName}
                    </strong>
                    <p className="mt-0.5 truncate text-[11px] text-slate-600">
                      {alert.className} · {alert.detail}
                    </p>
                  </div>
                  <PriorityBadge priority={alert.priority} />
                </div>
              ))}
            </div>
          )}
        </section>
      </div>
    </main>
  );
}

export function TeacherStudentsPage() {
  const { selectedSemesterId, setSelectedSemesterId } = useAcademicQueries();
  const semester = getTeacherSemesterById(selectedSemesterId);
  const summary = summarizeTeacherSemester(semester);

  const [search, setSearch] = useState('');
  const [classFilter, setClassFilter] = useState('ALL');
  const [statusFilter, setStatusFilter] = useState('ALL');

  const filtered = summary.allStudents.filter((s) => {
    const matchClass = classFilter === 'ALL' || s.className === classFilter;
    const matchStatus = statusFilter === 'ALL' || s.status === statusFilter;
    const matchQuery = `${s.name} ${s.reg} ${s.className}`
      .toLowerCase()
      .includes(search.toLowerCase());
    return matchClass && matchStatus && matchQuery;
  });

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Acompanhamento · Semestre ${semester.label}`}
        title="Alunos"
        description="Consulte o percurso acadêmico dos estudantes vinculados às suas turmas. O cadastro institucional de alunos é gerido pela secretaria."
        actions={<TeacherDemoBadge />}
      />

      <ReadonlySemesterBanner
        semester={semester}
        onReturnActive={() => setSelectedSemesterId('2026.2')}
      />

      <div className="mb-5 flex flex-col gap-3 rounded-2xl border border-violet-200/70 bg-white p-3.5 shadow-[0_2px_10px_rgba(109,40,217,.04)] md:flex-row">
        <div className="relative flex-1">
          <Search size={16} className="absolute left-3 top-3 text-slate-400" />
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Buscar por nome, matrícula ou turma"
            className="h-10 w-full rounded-xl border border-violet-200 bg-violet-50/30 pl-9 pr-3 text-sm text-slate-700 outline-none focus:border-violet-500 focus:bg-white"
            data-testid="input-search-students"
          />
        </div>
        <div className="flex flex-wrap gap-2">
          <select
            value={classFilter}
            onChange={(e) => setClassFilter(e.target.value)}
            className="h-10 rounded-xl border border-violet-200 bg-white px-3 text-sm text-slate-600 outline-none focus:border-violet-500"
          >
            <option value="ALL">Todas as turmas</option>
            {semester.classes.map((c) => (
              <option key={c.id} value={c.name}>
                {c.name}
              </option>
            ))}
          </select>
          <select
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
            className="h-10 rounded-xl border border-violet-200 bg-white px-3 text-sm text-slate-600 outline-none focus:border-violet-500"
            data-testid="select-student-status"
          >
            <option value="ALL">Todas as situações</option>
            <option value="Regular">Regular</option>
            <option value="Atenção">Atenção</option>
            <option value="Crítico">Crítico</option>
          </select>
        </div>
      </div>

      <div className="overflow-hidden rounded-2xl border border-violet-200/70 bg-white shadow-[0_2px_10px_rgba(109,40,217,.04)]">
        {filtered.length === 0 ? (
          <div className="p-8 text-center text-sm text-slate-500">
            Nenhum estudante encontrado para os filtros selecionados.
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full min-w-[720px] text-left">
              <thead className="border-b border-violet-100 bg-violet-50/50">
                <tr>
                  {['Aluno', 'Matrícula', 'Turma', 'Média', 'Frequência', 'Situação'].map((head) => (
                    <th
                      key={head}
                      className="px-5 py-3 text-[10px] font-bold uppercase tracking-[.09em] text-slate-500"
                    >
                      {head}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody className="divide-y divide-violet-100/70">
                {filtered.map((student) => (
                  <tr key={student.id} className="hover:bg-violet-50/30">
                    <td className="px-5 py-4 font-bold text-slate-800">{student.name}</td>
                    <td className="px-5 py-4 text-xs text-slate-500">#{student.reg}</td>
                    <td className="px-5 py-4 text-xs text-slate-600">{student.className}</td>
                    <td className="px-5 py-4 text-sm font-bold text-slate-800">
                      {fmt(student.avg)}
                    </td>
                    <td className="px-5 py-4 text-sm font-semibold text-slate-700">
                      {student.att}%
                    </td>
                    <td className="px-5 py-4">
                      <StatusBadge status={student.status} />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </main>
  );
}

export function TeacherClassesPage() {
  const [, setLocation] = useLocation();
  const { selectedSemesterId, setSelectedSemesterId } = useAcademicQueries();
  const semester = getTeacherSemesterById(selectedSemesterId);

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Gestão de Turmas · Semestre ${semester.label}`}
        title="Turmas"
        description="Selecione uma turma para visualizar alunos, disciplinas vinculadas, indicadores de desempenho, frequência e atividades."
        actions={<TeacherDemoBadge />}
      />

      <ReadonlySemesterBanner
        semester={semester}
        onReturnActive={() => setSelectedSemesterId('2026.2')}
      />

      {semester.classes.length === 0 ? (
        <div className="rounded-2xl border border-violet-200/70 bg-white p-8 text-center text-sm text-slate-500 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          Nenhuma turma cadastrada para este semestre.
        </div>
      ) : (
        <div className="grid gap-5 md:grid-cols-2 xl:grid-cols-3">
          {semester.classes.map((cls) => (
            <button
              key={cls.id}
              type="button"
              onClick={() => setLocation(`/turmas/${cls.id}`)}
              className="group flex flex-col justify-between rounded-2xl border border-violet-200/80 bg-white p-5 text-left shadow-[0_2px_10px_rgba(109,40,217,.04)] transition-all duration-200 hover:-translate-y-0.5 hover:border-[#6d28d9] hover:shadow-[0_14px_28px_rgba(109,40,217,.12)] active:scale-[0.99] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-600 cursor-pointer"
              data-testid={`card-class-${cls.id}`}
            >
              <div>
                <div className="flex items-center justify-between gap-2">
                  <span className="rounded-full bg-violet-100 px-2.5 py-0.5 text-[11px] font-bold text-violet-800">
                    {cls.semester}
                  </span>
                  <span
                    className={cx(
                      'rounded-full px-2.5 py-0.5 text-[11px] font-bold',
                      cls.attendance >= 75
                        ? 'bg-emerald-50 text-emerald-700'
                        : 'bg-red-50 text-red-700',
                    )}
                  >
                    {cls.attendance}% freq.
                  </span>
                </div>
                <h2 className="mt-3 font-[var(--app-font-serif)] text-xl font-bold text-slate-900">
                  {cls.name}
                </h2>
                <p className="mt-0.5 text-xs text-slate-500">{cls.course}</p>
                <div className="mt-3 flex flex-wrap gap-1.5">
                  {cls.subjects.map((sub) => (
                    <span
                      key={sub}
                      className="rounded-md bg-slate-100 px-2 py-0.5 text-[10px] font-semibold text-slate-600"
                    >
                      {sub}
                    </span>
                  ))}
                </div>
                <div className="mt-4 grid grid-cols-2 gap-2 text-xs text-slate-600">
                  <span>
                    Alunos: <strong className="text-slate-900">{cls.students.length}</strong>
                  </span>
                  <span>
                    Média: <strong className="text-slate-900">{fmt(cls.average)}</strong>
                  </span>
                </div>
              </div>
              <div className="mt-4 flex items-center justify-between border-t border-violet-100 pt-3 text-xs font-bold text-violet-700 group-hover:text-violet-900">
                <span>Ver desempenho e alunos</span>
                <ChevronRight size={15} />
              </div>
            </button>
          ))}
        </div>
      )}
    </main>
  );
}

export function TeacherClassDetailPage({ params }) {
  const { selectedSemesterId, teacherSentNotices } = useAcademicQueries();
  const semester = getTeacherSemesterById(selectedSemesterId);
  const allClasses = teacherDemoSemesters.flatMap((s) => s.classes);
  const turma =
    semester.classes.find((c) => c.id === params?.id) ||
    allClasses.find((c) => c.id === params?.id) ||
    semester.classes[0];

  if (!turma) {
    return (
      <main className="animate-rise">
        <PageHeader
          eyebrow="Turmas"
          title="Turma não encontrada"
          actions={
            <Link
              href="/turmas"
              className="inline-flex h-10 items-center gap-1.5 rounded-xl border border-violet-200 bg-white px-3.5 text-sm font-semibold text-violet-800 hover:bg-violet-50"
            >
              <ChevronLeft size={16} />
              Voltar para Turmas
            </Link>
          }
        />
      </main>
    );
  }

  const classNotices = teacherSentNotices.filter((n) => n.recipient.includes(turma.name));

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Detalhe da Turma · ${turma.semester} · ${turma.course}`}
        title={turma.name}
        description="Visão unificada de alunos, disciplinas vinculadas, indicadores de desempenho, frequência e atividades."
        actions={
          <div className="flex flex-wrap items-center gap-2.5">
            <TeacherDemoBadge />
            <Link
              href="/turmas"
              className="inline-flex h-10 items-center gap-1.5 rounded-xl border border-violet-200 bg-white px-3.5 text-sm font-semibold text-violet-800 hover:bg-violet-50"
            >
              <ChevronLeft size={16} />
              Voltar para Turmas
            </Link>
          </div>
        }
      />

      <div className="mb-5 flex flex-wrap items-center gap-2 rounded-2xl border border-violet-200/70 bg-white p-4 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
        <strong className="text-xs text-slate-600">Disciplinas vinculadas:</strong>
        {turma.subjects.map((sub) => (
          <span
            key={sub}
            className="rounded-full bg-violet-100 px-3 py-1 text-xs font-bold text-violet-800"
          >
            {sub}
          </span>
        ))}
      </div>

      <div className="mb-6 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <div className="rounded-2xl border border-violet-200/70 bg-white p-5">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500">
            Alunos na turma
          </span>
          <p className="mt-2 font-[var(--app-font-serif)] text-3xl font-bold text-slate-900">
            {turma.students.length}
          </p>
        </div>
        <div className="rounded-2xl border border-violet-200/70 bg-white p-5">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500">
            Média da turma
          </span>
          <p className="mt-2 font-[var(--app-font-serif)] text-3xl font-bold text-slate-900">
            {fmt(turma.average)}
          </p>
        </div>
        <div className="rounded-2xl border border-violet-200/70 bg-white p-5">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500">
            Frequência média
          </span>
          <p className="mt-2 font-[var(--app-font-serif)] text-3xl font-bold text-emerald-700">
            {turma.attendance}%
          </p>
        </div>
        <div className="rounded-2xl border border-violet-200/70 bg-white p-5">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500">
            Atividades vinculadas
          </span>
          <p className="mt-2 font-[var(--app-font-serif)] text-3xl font-bold text-slate-900">
            {turma.activities.length}
          </p>
        </div>
      </div>

      {/* Desempenho integrado à Turma */}
      <div className="mb-6 grid gap-5 xl:grid-cols-2">
        <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-900">
            Distribuição de Notas (Desempenho)
          </h2>
          <p className="mt-0.5 text-xs text-slate-500">Percentual de estudantes por faixa de média</p>
          <div className="mt-4 space-y-3.5">
            {turma.distribution.map((band, idx) => (
              <div key={band.label}>
                <div className="mb-1 flex justify-between text-xs">
                  <span className="font-bold text-slate-700">{band.label}</span>
                  <span className="text-slate-600">
                    {band.count} aluno(s) · <strong>{band.pct}%</strong>
                  </span>
                </div>
                <div className="h-2 overflow-hidden rounded-full bg-violet-100">
                  <div
                    className={cx(
                      'h-full rounded-full',
                      idx === 0
                        ? 'bg-emerald-500'
                        : idx === 1
                          ? 'bg-[#6d28d9]'
                          : idx === 2
                            ? 'bg-amber-400'
                            : 'bg-red-500',
                    )}
                    style={{ width: `${band.pct}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        </section>

        <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-900">
            Evolução Mensal da Média
          </h2>
          <p className="mt-0.5 text-xs text-slate-500">Trajetória consolidada da turma no semestre</p>
          <div className="mt-5 flex h-44 items-end justify-between gap-3 px-2">
            {turma.monthlyEvolution.map((pt) => (
              <div key={pt.m} className="flex flex-1 flex-col items-center gap-1.5">
                <span className="text-[11px] font-bold text-violet-900">{fmt(pt.avg)}</span>
                <div
                  className="w-full max-w-[44px] rounded-t-xl bg-gradient-to-t from-[#4c1d95] to-[#7c3aed]"
                  style={{ height: `${Math.round((pt.avg / 10) * 115)}px` }}
                />
                <span className="text-[11px] font-semibold text-slate-500">{pt.m}</span>
              </div>
            ))}
          </div>
        </section>
      </div>

      {/* Lista de Alunos da Turma */}
      <section className="mb-6 overflow-hidden rounded-2xl border border-violet-200/70 bg-white shadow-[0_2px_10px_rgba(109,40,217,.04)]">
        <div className="border-b border-violet-100 px-5 py-4">
          <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-900">
            Alunos da Turma
          </h2>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full min-w-[640px] text-left">
            <thead className="bg-violet-50/50 text-[10px] font-bold uppercase tracking-wider text-slate-500">
              <tr>
                <th className="px-5 py-3">Estudante</th>
                <th className="px-5 py-3">Matrícula</th>
                <th className="px-5 py-3">Média</th>
                <th className="px-5 py-3">Frequência</th>
                <th className="px-5 py-3">Situação</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-violet-100/70">
              {turma.students.map((s) => (
                <tr key={s.id} className="hover:bg-violet-50/30">
                  <td className="px-5 py-3.5 font-bold text-slate-800">{s.name}</td>
                  <td className="px-5 py-3.5 text-xs text-slate-500">#{s.reg}</td>
                  <td className="px-5 py-3.5 font-bold text-slate-800">{fmt(s.avg)}</td>
                  <td className="px-5 py-3.5 font-semibold text-slate-700">{s.att}%</td>
                  <td className="px-5 py-3.5">
                    <StatusBadge status={s.status} />
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      <div className="grid gap-5 xl:grid-cols-2">
        <section className="rounded-2xl border border-violet-200/70 bg-white p-5">
          <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-900">
            Atividades da Turma
          </h2>
          {turma.activities.length === 0 ? (
            <div className="mt-4 rounded-xl border border-dashed border-violet-200 bg-violet-50/40 p-6 text-center text-xs text-slate-500">
              Nenhuma atividade cadastrada para esta turma.
            </div>
          ) : (
            <div className="mt-4 space-y-3">
              {turma.activities.map((act) => (
                <div
                  key={act.id}
                  className="flex items-center justify-between gap-3 rounded-xl border border-violet-100 bg-violet-50/40 p-3.5"
                >
                  <div>
                    <strong className="block text-xs font-bold text-slate-800">{act.title}</strong>
                    <span className="text-[11px] text-slate-500">
                      {act.subject} · Prazo: {act.due}
                    </span>
                  </div>
                  <StatusBadge status={act.status} />
                </div>
              ))}
            </div>
          )}
        </section>

        <section className="rounded-2xl border border-violet-200/70 bg-white p-5">
          <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-900">
            Avisos Enviados para esta Turma
          </h2>
          {classNotices.length === 0 ? (
            <div className="mt-4 rounded-xl border border-dashed border-violet-200 bg-violet-50/40 p-6 text-center text-xs text-slate-500">
              Nenhum aviso enviado para esta turma até o momento.
            </div>
          ) : (
            <div className="mt-4 space-y-3">
              {classNotices.map((n) => (
                <div
                  key={n.id}
                  className="rounded-xl border border-violet-100 bg-violet-50/40 p-3.5"
                >
                  <strong className="block text-xs font-bold text-slate-800">{n.subject}</strong>
                  <span className="mt-0.5 block text-[11px] text-slate-500">
                    {n.recipient} · {n.date}
                  </span>
                </div>
              ))}
            </div>
          )}
        </section>
      </div>
    </main>
  );
}

export function TeacherClassActivitiesPage() {
  const { selectedSemesterId, setSelectedSemesterId } = useAcademicQueries();
  const semester = getTeacherSemesterById(selectedSemesterId);
  const [simulateEmptyDay, setSimulateEmptyDay] = useState(false);

  const list = simulateEmptyDay ? [] : semester.todayActivities;

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Planejamento Diário · Semestre ${semester.label}`}
        title="Atividades em Aula"
        description="Visualize rapidamente as atividades previstas para o dia em cada turma e disciplina."
        actions={
          <div className="flex flex-wrap items-center gap-2.5">
            <TeacherDemoBadge />
            <button
              type="button"
              onClick={() => setSimulateEmptyDay((prev) => !prev)}
              className="inline-flex h-10 items-center gap-2 rounded-xl border border-violet-200 bg-white px-3.5 text-xs font-bold text-violet-800 hover:bg-violet-50 cursor-pointer"
            >
              {simulateEmptyDay ? 'Mostrar dia com atividades' : 'Simular dia sem atividades'}
            </button>
          </div>
        }
      />

      <ReadonlySemesterBanner
        semester={semester}
        onReturnActive={() => setSelectedSemesterId('2026.2')}
      />

      <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
        <div className="mb-4 flex flex-wrap items-center justify-between gap-2">
          <div>
            <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-900">
              Atividades de Hoje
            </h2>
            <p className="mt-0.5 text-xs text-slate-500">Agenda docente consolidada do dia</p>
          </div>
          <span className="rounded-full bg-violet-100 px-3 py-1 text-xs font-bold text-violet-800">
            {list.length} atividade{list.length === 1 ? '' : 's'} prevista
            {list.length === 1 ? '' : 's'}
          </span>
        </div>

        {list.length === 0 ? (
          <div className="rounded-xl border border-dashed border-violet-200 bg-violet-50/40 p-8 text-center">
            <p className="text-sm font-bold text-slate-700">Nenhuma atividade prevista para hoje.</p>
            <p className="mt-1 text-xs text-slate-500">
              Quando houver atividades agendadas no calendário letivo das suas turmas, elas aparecerão aqui com horário e status.
            </p>
          </div>
        ) : (
          <div className="space-y-3">
            {list.map((item) => (
              <div
                key={item.id}
                className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-violet-100 bg-violet-50/40 p-4"
              >
                <div>
                  <div className="mb-1.5 flex flex-wrap items-center gap-2">
                    <span className="rounded-full bg-violet-100 px-2.5 py-0.5 text-[11px] font-bold text-violet-800">
                      {item.className}
                    </span>
                    <span className="rounded-full bg-slate-100 px-2.5 py-0.5 text-[11px] font-semibold text-slate-600">
                      {item.subject}
                    </span>
                    <span className="text-xs font-bold text-violet-900">{item.time}</span>
                  </div>
                  <strong className="text-sm font-bold text-slate-900">{item.title}</strong>
                </div>
                <StatusBadge
                  status={
                    item.status === 'Concluída'
                      ? 'Concluída'
                      : item.status === 'Em andamento'
                        ? 'Em andamento'
                        : 'Pendente'
                  }
                />
              </div>
            ))}
          </div>
        )}
      </section>
    </main>
  );
}

export function TeacherRollCallPage() {
  const { selectedSemesterId, setSelectedSemesterId } = useAcademicQueries();
  const semester = getTeacherSemesterById(selectedSemesterId);
  const isReadonly = semester.statusKey !== 'active';

  const [classId, setClassId] = useState(semester.classes[0]?.id || '');
  const turma = semester.classes.find((c) => c.id === classId) || semester.classes[0];
  const [subject, setSubject] = useState(turma?.subjects[0] || '');
  const [date, setDate] = useState('2026-12-03');
  const [marks, setMarks] = useState({});
  const [feedback, setFeedback] = useState(null);

  useEffect(() => {
    const firstClass = semester.classes[0];
    setClassId(firstClass?.id || '');
    setSubject(firstClass?.subjects[0] || '');
    setMarks({});
    setFeedback(null);
  }, [selectedSemesterId]);

  const students = turma?.students || [];
  const presentCount = students.filter((s) => marks[s.id] === 'P').length;
  const absentCount = students.filter((s) => marks[s.id] === 'A').length;
  const pendingCount = students.length - presentCount - absentCount;

  const markAllPresent = () => {
    const next = {};
    for (const s of students) next[s.id] = 'P';
    setMarks(next);
    setFeedback(null);
  };

  const handleSave = () => {
    if (!turma) return;
    if (pendingCount > 0) {
      setFeedback({
        type: 'error',
        text: `Faltam ${pendingCount} aluno(s) sem marcação explícita. Marque Presente ou Ausente para todos antes de salvar.`,
      });
      return;
    }
    setFeedback({
      type: 'ok',
      text: `Chamada registrada em demonstração para ${turma.name} (${subject} · ${date}): ${presentCount} presente(s) e ${absentCount} ausente(s).`,
    });
  };

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Registro de Presença · Semestre ${semester.label}`}
        title="Chamada"
        description="Selecione turma, disciplina e data para registrar presença. Cada estudante precisa de marcação explícita (Presente ou Ausente) antes do envio."
        actions={<TeacherDemoBadge />}
      />

      <ReadonlySemesterBanner
        semester={semester}
        onReturnActive={() => setSelectedSemesterId('2026.2')}
      />

      {feedback && (
        <div
          role="status"
          className={cx(
            'mb-5 flex items-center gap-2 rounded-xl border px-4 py-3 text-sm font-semibold',
            feedback.type === 'error'
              ? 'border-red-200 bg-red-50 text-red-800'
              : 'border-emerald-200 bg-emerald-50 text-emerald-800',
          )}
        >
          <CheckCircle2 size={17} />
          <span>{feedback.text}</span>
        </div>
      )}

      {!turma ? (
        <div className="rounded-2xl border border-violet-200/70 bg-white p-8 text-center text-sm text-slate-500">
          Nenhuma turma disponível para chamada neste semestre.
        </div>
      ) : (
        <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <div className="mb-5 flex flex-wrap items-center gap-3">
            <select
              value={turma.id}
              onChange={(e) => {
                const nextClass = semester.classes.find((c) => c.id === e.target.value);
                setClassId(e.target.value);
                setSubject(nextClass?.subjects[0] || '');
                setMarks({});
                setFeedback(null);
              }}
              className="h-10 rounded-xl border border-violet-200 bg-white px-3 text-sm font-semibold text-slate-700 outline-none focus:border-violet-500"
              data-testid="select-workshop-class"
            >
              {semester.classes.map((c) => (
                <option key={c.id} value={c.id}>
                  Turma: {c.name}
                </option>
              ))}
            </select>

            <select
              value={subject}
              onChange={(e) => setSubject(e.target.value)}
              className="h-10 rounded-xl border border-violet-200 bg-white px-3 text-sm font-semibold text-slate-700 outline-none focus:border-violet-500"
            >
              {turma.subjects.map((sub) => (
                <option key={sub} value={sub}>
                  Disciplina: {sub}
                </option>
              ))}
            </select>

            <input
              type="date"
              value={date}
              onChange={(e) => setDate(e.target.value)}
              className="h-10 rounded-xl border border-violet-200 bg-white px-3 text-sm font-semibold text-slate-700 outline-none focus:border-violet-500"
            />

            <button
              type="button"
              disabled={isReadonly}
              onClick={markAllPresent}
              className="inline-flex h-10 items-center gap-1.5 rounded-xl border border-violet-200 bg-white px-3.5 text-xs font-bold text-violet-800 hover:bg-violet-50 disabled:opacity-45 cursor-pointer"
              data-testid="button-mark-all-present"
            >
              <CheckCircle2 size={15} />
              Marcar todos como presentes
            </button>
          </div>

          <div className="mb-5 grid gap-3 sm:grid-cols-3">
            <div className="rounded-xl border border-violet-100 bg-violet-50/40 p-4">
              <span className="text-[10px] font-bold uppercase tracking-wider text-slate-500">
                Presentes
              </span>
              <strong className="mt-1 block font-[var(--app-font-serif)] text-2xl font-bold text-emerald-700">
                {presentCount}
              </strong>
            </div>
            <div className="rounded-xl border border-violet-100 bg-violet-50/40 p-4">
              <span className="text-[10px] font-bold uppercase tracking-wider text-slate-500">
                Ausentes
              </span>
              <strong className="mt-1 block font-[var(--app-font-serif)] text-2xl font-bold text-red-600">
                {absentCount}
              </strong>
            </div>
            <div className="rounded-xl border border-violet-100 bg-violet-50/40 p-4">
              <span className="text-[10px] font-bold uppercase tracking-wider text-slate-500">
                Sem marcação (obrigatório)
              </span>
              <strong
                className={cx(
                  'mt-1 block font-[var(--app-font-serif)] text-2xl font-bold',
                  pendingCount > 0 ? 'text-amber-600' : 'text-emerald-700',
                )}
              >
                {pendingCount}
              </strong>
            </div>
          </div>

          <div className="space-y-2.5">
            {students.map((s) => {
              const mark = marks[s.id];
              return (
                <div
                  key={s.id}
                  className={cx(
                    'flex flex-wrap items-center justify-between gap-3 rounded-xl border p-3.5',
                    !mark
                      ? 'border-amber-300/80 bg-amber-50/40'
                      : 'border-violet-100 bg-white',
                  )}
                >
                  <div>
                    <strong className="block text-sm font-bold text-slate-900">{s.name}</strong>
                    <span className="text-xs text-slate-500">
                      Matrícula #{s.reg} · Frequência acumulada: {s.att}%
                    </span>
                  </div>
                  <div className="flex gap-2">
                    <button
                      type="button"
                      disabled={isReadonly}
                      onClick={() => {
                        setMarks((prev) => ({ ...prev, [s.id]: 'P' }));
                        setFeedback(null);
                      }}
                      className={cx(
                        'h-9 rounded-xl border px-3.5 text-xs font-bold transition-colors cursor-pointer',
                        mark === 'P'
                          ? 'border-emerald-600 bg-emerald-600 text-white'
                          : 'border-violet-200 bg-white text-slate-600 hover:border-violet-400',
                      )}
                    >
                      Presente
                    </button>
                    <button
                      type="button"
                      disabled={isReadonly}
                      onClick={() => {
                        setMarks((prev) => ({ ...prev, [s.id]: 'A' }));
                        setFeedback(null);
                      }}
                      className={cx(
                        'h-9 rounded-xl border px-3.5 text-xs font-bold transition-colors cursor-pointer',
                        mark === 'A'
                          ? 'border-red-600 bg-red-600 text-white'
                          : 'border-violet-200 bg-white text-slate-600 hover:border-violet-400',
                      )}
                    >
                      Ausente
                    </button>
                  </div>
                </div>
              );
            })}
          </div>

          <div className="mt-5 flex flex-wrap items-center justify-between gap-3 border-t border-violet-100 pt-4">
            <span className="text-xs text-slate-500">
              {pendingCount > 0
                ? `Marque os ${pendingCount} aluno(s) pendente(s) para liberar o envio.`
                : 'Todos os alunos possuem marcação explícita. Pronto para salvar.'}
            </span>
            <button
              type="button"
              disabled={isReadonly || pendingCount > 0}
              onClick={handleSave}
              className="inline-flex h-10 items-center gap-2 rounded-xl bg-[#6d28d9] px-4 text-sm font-bold text-white shadow-xs hover:bg-[#5b21b6] disabled:cursor-not-allowed disabled:opacity-45 cursor-pointer"
              data-testid="button-save-roll-call"
            >
              Salvar chamada ({presentCount}P / {absentCount}A)
            </button>
          </div>
        </section>
      )}
    </main>
  );
}

export function TeacherGradesPage() {
  const { selectedSemesterId, setSelectedSemesterId } = useAcademicQueries();
  const semester = getTeacherSemesterById(selectedSemesterId);
  const isReadonly = semester.statusKey !== 'active';

  const [classId, setClassId] = useState(semester.classes[0]?.id || '');
  const turma = semester.classes.find((c) => c.id === classId) || semester.classes[0];
  const [subject, setSubject] = useState(turma?.subjects[0] || '');
  const [gradesStore, setGradesStore] = useState({});
  const [feedback, setFeedback] = useState(null);

  useEffect(() => {
    const firstClass = semester.classes[0];
    setClassId(firstClass?.id || '');
    setSubject(firstClass?.subjects[0] || '');
    setFeedback(null);
  }, [selectedSemesterId]);

  const students = turma?.students || [];
  const storeKey = `${turma?.id || ''}::${subject}`;

  const getRow = (student) => {
    const existing = gradesStore[storeKey]?.[student.id];
    if (existing) return existing;
    const base = Number(student.avg || 7.0);
    return {
      av1: String(Math.max(0, Math.min(10, Number((base - 0.2).toFixed(1))))),
      av2: String(Math.max(0, Math.min(10, Number((base + 0.2).toFixed(1))))),
      prat: String(Math.max(0, Math.min(10, Number(base.toFixed(1))))),
    };
  };

  const updateField = (studentId, field, value) => {
    const student = students.find((s) => s.id === studentId);
    const current = student ? getRow(student) : { av1: '', av2: '', prat: '' };
    setGradesStore((prev) => ({
      ...prev,
      [storeKey]: {
        ...(prev[storeKey] || {}),
        [studentId]: { ...current, [field]: value },
      },
    }));
    setFeedback(null);
  };

  const computed = students.map((student) => {
    const row = getRow(student);
    const nums = [row.av1, row.av2, row.prat].map((v) => (v === '' ? Number.NaN : Number(v)));
    const valid = nums.every((n) => !Number.isNaN(n) && n >= 0 && n <= 10);
    const avg = valid ? (nums[0] + nums[1] + nums[2]) / 3 : null;
    const status = avg === null ? 'Crítico' : avg < 5.5 ? 'Crítico' : avg < 7 ? 'Atenção' : 'Regular';
    return { student, row, avg, status, valid };
  });

  const validAvgs = computed.filter((c) => c.avg !== null).map((c) => c.avg);
  const classAvg = validAvgs.length
    ? validAvgs.reduce((acc, v) => acc + v, 0) / validAvgs.length
    : null;
  const aboveMeta = computed.filter((c) => c.avg !== null && c.avg >= 7).length;
  const belowMeta = computed.filter((c) => c.avg !== null && c.avg < 7).length;

  const handleSaveGrades = () => {
    if (!turma) return;
    const invalid = computed.find((c) => !c.valid);
    if (invalid) {
      setFeedback({
        type: 'error',
        text: `Nota inválida para ${invalid.student.name}. Informe valores entre 0,0 e 10,0 em todas as avaliações.`,
      });
      return;
    }
    setFeedback({
      type: 'ok',
      text: `Notas salvas em demonstração para ${turma.name} — ${subject} (${students.length} aluno(s) atualizados).`,
    });
  };

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Lançamento de Notas · Semestre ${semester.label}`}
        title="Notas por Matéria"
        description="Selecione a turma e a matéria que você leciona para lançar ou ajustar AV1, AV2 e Atividade Prática (escala 0,0 a 10,0)."
        actions={<TeacherDemoBadge />}
      />

      <ReadonlySemesterBanner
        semester={semester}
        onReturnActive={() => setSelectedSemesterId('2026.2')}
      />

      {feedback && (
        <div
          role="status"
          className={cx(
            'mb-5 flex items-center gap-2 rounded-xl border px-4 py-3 text-sm font-semibold',
            feedback.type === 'error'
              ? 'border-red-200 bg-red-50 text-red-800'
              : 'border-emerald-200 bg-emerald-50 text-emerald-800',
          )}
        >
          <CheckCircle2 size={17} />
          <span>{feedback.text}</span>
        </div>
      )}

      {!turma ? (
        <div className="rounded-2xl border border-violet-200/70 bg-white p-8 text-center text-sm text-slate-500">
          Nenhuma turma disponível para lançamento de notas neste semestre.
        </div>
      ) : (
        <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <div className="mb-5 flex flex-wrap gap-3">
            <select
              value={turma.id}
              onChange={(e) => {
                const nextClass = semester.classes.find((c) => c.id === e.target.value);
                setClassId(e.target.value);
                setSubject(nextClass?.subjects[0] || '');
                setFeedback(null);
              }}
              className="h-10 rounded-xl border border-violet-200 bg-white px-3 text-sm font-semibold text-slate-700 outline-none focus:border-violet-500"
            >
              {semester.classes.map((c) => (
                <option key={c.id} value={c.id}>
                  Turma: {c.name}
                </option>
              ))}
            </select>

            <select
              value={subject}
              onChange={(e) => {
                setSubject(e.target.value);
                setFeedback(null);
              }}
              className="h-10 rounded-xl border border-violet-200 bg-white px-3 text-sm font-semibold text-slate-700 outline-none focus:border-violet-500"
            >
              {turma.subjects.map((sub) => (
                <option key={sub} value={sub}>
                  Matéria: {sub}
                </option>
              ))}
            </select>
          </div>

          <div className="mb-5 grid gap-3 sm:grid-cols-3">
            <div className="rounded-xl border border-violet-100 bg-violet-50/40 p-4">
              <span className="text-[10px] font-bold uppercase tracking-wider text-slate-500">
                Média da turma na matéria
              </span>
              <strong className="mt-1 block font-[var(--app-font-serif)] text-2xl font-bold text-violet-900">
                {classAvg !== null ? fmt(classAvg) : '—'}
              </strong>
            </div>
            <div className="rounded-xl border border-violet-100 bg-violet-50/40 p-4">
              <span className="text-[10px] font-bold uppercase tracking-wider text-slate-500">
                Acima da meta (≥ 7,0)
              </span>
              <strong className="mt-1 block font-[var(--app-font-serif)] text-2xl font-bold text-emerald-700">
                {aboveMeta}
              </strong>
            </div>
            <div className="rounded-xl border border-violet-100 bg-violet-50/40 p-4">
              <span className="text-[10px] font-bold uppercase tracking-wider text-slate-500">
                Em atenção / crítico (&lt; 7,0)
              </span>
              <strong className="mt-1 block font-[var(--app-font-serif)] text-2xl font-bold text-amber-600">
                {belowMeta}
              </strong>
            </div>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full min-w-[680px] text-left">
              <thead className="border-b border-violet-100 bg-violet-50/50 text-[10px] font-bold uppercase tracking-wider text-slate-500">
                <tr>
                  <th className="px-4 py-3">Estudante</th>
                  <th className="w-28 px-4 py-3">AV1 (0–10)</th>
                  <th className="w-28 px-4 py-3">AV2 (0–10)</th>
                  <th className="w-28 px-4 py-3">Prática (0–10)</th>
                  <th className="w-24 px-4 py-3">Média</th>
                  <th className="w-28 px-4 py-3">Situação</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-violet-100/70">
                {computed.map(({ student, row, avg, status }) => (
                  <tr key={student.id} className="hover:bg-violet-50/20">
                    <td className="px-4 py-3">
                      <strong className="block text-sm font-bold text-slate-800">
                        {student.name}
                      </strong>
                      <small className="text-[11px] text-slate-500">#{student.reg}</small>
                    </td>
                    {['av1', 'av2', 'prat'].map((field) => (
                      <td key={field} className="px-4 py-3">
                        <input
                          type="number"
                          min="0"
                          max="10"
                          step="0.1"
                          disabled={isReadonly}
                          value={row[field]}
                          onChange={(e) => updateField(student.id, field, e.target.value)}
                          className="h-9 w-22 rounded-lg border border-violet-200 bg-white px-2.5 text-sm font-bold text-slate-800 outline-none focus:border-violet-500 disabled:bg-slate-50"
                        />
                      </td>
                    ))}
                    <td className="px-4 py-3 font-bold text-slate-900">
                      {avg !== null ? fmt(avg) : '—'}
                    </td>
                    <td className="px-4 py-3">
                      <StatusBadge status={status} />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <div className="mt-5 flex flex-wrap items-center justify-between gap-3 border-t border-violet-100 pt-4">
            <span className="text-xs text-slate-500">
              As médias são recalculadas automaticamente conforme você ajusta os campos.
            </span>
            <button
              type="button"
              disabled={isReadonly}
              onClick={handleSaveGrades}
              className="inline-flex h-10 items-center gap-2 rounded-xl bg-[#6d28d9] px-4 text-sm font-bold text-white shadow-xs hover:bg-[#5b21b6] disabled:opacity-45 cursor-pointer"
              data-testid="button-save-grades"
            >
              <ClipboardList size={15} />
              Salvar notas da matéria
            </button>
          </div>
        </section>
      )}
    </main>
  );
}

export function TeacherAlertsPage() {
  const {
    selectedSemesterId,
    setSelectedSemesterId,
    teacherSentNotices,
    addTeacherSentNotice,
  } = useAcademicQueries();
  const semester = getTeacherSemesterById(selectedSemesterId);

  const [classFilter, setClassFilter] = useState('ALL');
  const [typeFilter, setTypeFilter] = useState('ALL');
  const [modalAlert, setModalAlert] = useState(null);
  const [targetType, setTargetType] = useState('student');
  const [subject, setSubject] = useState('');
  const [message, setMessage] = useState('');
  const [sentBanner, setSentBanner] = useState('');

  const filtered = semester.alerts.filter((a) => {
    const matchClass = classFilter === 'ALL' || a.className === classFilter;
    const matchType = typeFilter === 'ALL' || a.type === typeFilter;
    return matchClass && matchType;
  });

  const openModal = (alert) => {
    setModalAlert(alert);
    setTargetType('student');
    setSubject(`Acompanhamento de ${alert.type} — ${alert.className}`);
    setMessage(
      `Olá! Identificamos um ponto de atenção referente a ${alert.type.toLowerCase()} (${alert.detail}). Procure o professor para alinharmos o plano de apoio.`,
    );
  };

  const resolvedRecipient = modalAlert
    ? targetType === 'class'
      ? `Turma inteira · ${modalAlert.className}`
      : `${modalAlert.studentName} (${modalAlert.className})`
    : '';

  const handleSendNotice = (e) => {
    e.preventDefault();
    if (!subject.trim() || !message.trim() || !modalAlert) return;
    addTeacherSentNotice({
      recipient: resolvedRecipient,
      subject: subject.trim(),
    });
    setModalAlert(null);
    setSentBanner(`Aviso registrado em demonstração para "${resolvedRecipient}".`);
    window.setTimeout(() => setSentBanner(''), 3200);
  };

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Triagem & Comunicação · Semestre ${semester.label}`}
        title="Alertas"
        description="Filtre sinais de risco por turma e tipo, envie avisos diretos ao estudante ou à turma inteira e acompanhe o histórico."
        actions={<TeacherDemoBadge />}
      />

      <ReadonlySemesterBanner
        semester={semester}
        onReturnActive={() => setSelectedSemesterId('2026.2')}
      />

      {sentBanner && (
        <div className="mb-5 flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm font-semibold text-emerald-800">
          <CheckCircle2 size={17} />
          {sentBanner}
        </div>
      )}

      <section className="mb-6 rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
        <div className="mb-4 flex flex-wrap gap-3">
          <select
            value={classFilter}
            onChange={(e) => setClassFilter(e.target.value)}
            className="h-10 rounded-xl border border-violet-200 bg-white px-3 text-sm text-slate-700 outline-none focus:border-violet-500"
          >
            <option value="ALL">Todas as turmas</option>
            {semester.classes.map((c) => (
              <option key={c.id} value={c.name}>
                {c.name}
              </option>
            ))}
          </select>
          <select
            value={typeFilter}
            onChange={(e) => setTypeFilter(e.target.value)}
            className="h-10 rounded-xl border border-violet-200 bg-white px-3 text-sm text-slate-700 outline-none focus:border-violet-500"
          >
            <option value="ALL">Todos os tipos</option>
            <option value="Frequência">Frequência</option>
            <option value="Desempenho">Desempenho</option>
          </select>
        </div>

        {filtered.length === 0 ? (
          <div className="rounded-xl border border-dashed border-violet-200 bg-violet-50/40 p-8 text-center text-sm text-slate-500">
            Nenhum alerta encontrado para os filtros selecionados.
          </div>
        ) : (
          <div className="space-y-3">
            {filtered.map((alert) => (
              <div
                key={alert.id}
                className={cx(
                  'flex flex-wrap items-center justify-between gap-4 rounded-xl border p-4',
                  alert.priority === 'Alta'
                    ? 'border-red-200 bg-red-50/35'
                    : 'border-violet-100 bg-violet-50/40',
                )}
              >
                <div className="min-w-0 flex-1">
                  <div className="mb-1.5 flex flex-wrap items-center gap-2">
                    <PriorityBadge priority={alert.priority} />
                    <span className="rounded-full bg-slate-100 px-2.5 py-0.5 text-[11px] font-semibold text-slate-600">
                      {alert.type}
                    </span>
                    <span className="rounded-full bg-violet-100 px-2.5 py-0.5 text-[11px] font-bold text-violet-800">
                      {alert.className}
                    </span>
                  </div>
                  <strong className="block text-sm font-bold text-slate-900">
                    {alert.studentName}
                  </strong>
                  <p className="mt-0.5 text-xs text-slate-600">{alert.detail}</p>
                </div>
                <button
                  type="button"
                  onClick={() => openModal(alert)}
                  className="inline-flex h-10 shrink-0 items-center gap-2 rounded-xl bg-[#6d28d9] px-4 text-xs font-bold text-white shadow-xs hover:bg-[#5b21b6] cursor-pointer"
                  data-testid={`button-send-notice-${alert.id}`}
                >
                  <Send size={14} />
                  Enviar aviso
                </button>
              </div>
            ))}
          </div>
        )}
      </section>

      {/* Histórico de Avisos Enviados */}
      <section className="overflow-hidden rounded-2xl border border-violet-200/70 bg-white shadow-[0_2px_10px_rgba(109,40,217,.04)]">
        <div className="border-b border-violet-100 px-5 py-4">
          <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-900">
            Histórico de Avisos Enviados
          </h2>
          <p className="mt-0.5 text-xs text-slate-500">
            Registro cronológico das mensagens enviadas a estudantes e turmas
          </p>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full min-w-[640px] text-left">
            <thead className="bg-violet-50/50 text-[10px] font-bold uppercase tracking-wider text-slate-500">
              <tr>
                <th className="px-5 py-3">Data / Hora</th>
                <th className="px-5 py-3">Destinatário</th>
                <th className="px-5 py-3">Assunto</th>
                <th className="px-5 py-3">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-violet-100/70">
              {teacherSentNotices.map((item) => (
                <tr key={item.id} className="hover:bg-violet-50/20">
                  <td className="px-5 py-3.5 text-xs font-bold text-slate-700">{item.date}</td>
                  <td className="px-5 py-3.5 text-xs text-slate-700">{item.recipient}</td>
                  <td className="px-5 py-3.5 text-xs font-semibold text-slate-800">
                    {item.subject}
                  </td>
                  <td className="px-5 py-3.5">
                    <span className="inline-flex items-center gap-1 rounded-full bg-emerald-50 px-2.5 py-0.5 text-[11px] font-bold text-emerald-700">
                      <CheckCircle2 size={12} />
                      {item.status}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      {/* Modal Enviar Aviso */}
      {modalAlert && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-[#150a29]/55 p-4 backdrop-blur-xs"
          onClick={(e) => {
            if (e.target === e.currentTarget) setModalAlert(null);
          }}
        >
          <div
            role="dialog"
            aria-modal="true"
            className="w-full max-w-lg rounded-2xl border border-violet-200 bg-white p-6 shadow-2xl"
          >
            <div className="flex items-start justify-between gap-3">
              <div>
                <p className="text-[11px] font-bold uppercase tracking-wider text-violet-700">
                  Comunicação Docente · Alertas
                </p>
                <h3 className="mt-1 font-[var(--app-font-serif)] text-xl font-bold text-slate-900">
                  Enviar aviso
                </h3>
              </div>
              <button
                type="button"
                onClick={() => setModalAlert(null)}
                className="rounded-lg p-1.5 text-slate-400 hover:bg-violet-50 hover:text-violet-700 cursor-pointer"
                aria-label="Fechar modal"
              >
                <X size={18} />
              </button>
            </div>

            <form onSubmit={handleSendNotice} className="mt-4 space-y-3.5">
              <label className="block text-xs font-bold text-slate-700">
                Tipo de destinatário
                <select
                  value={targetType}
                  onChange={(e) => setTargetType(e.target.value)}
                  className="mt-1.5 h-10 w-full rounded-xl border border-violet-200 bg-white px-3 text-sm font-normal outline-none focus:border-violet-500"
                >
                  <option value="student">Aluno específico</option>
                  <option value="class">Turma inteira</option>
                </select>
              </label>

              <label className="block text-xs font-bold text-slate-700">
                Destinatário selecionado
                <input
                  readOnly
                  value={resolvedRecipient}
                  className="mt-1.5 h-10 w-full rounded-xl border border-violet-100 bg-violet-50/50 px-3 text-sm font-semibold text-violet-900"
                />
              </label>

              <label className="block text-xs font-bold text-slate-700">
                Assunto
                <input
                  required
                  value={subject}
                  onChange={(e) => setSubject(e.target.value)}
                  className="mt-1.5 h-10 w-full rounded-xl border border-violet-200 px-3 text-sm font-normal outline-none focus:border-violet-500"
                />
              </label>

              <label className="block text-xs font-bold text-slate-700">
                Mensagem
                <textarea
                  required
                  rows={4}
                  value={message}
                  onChange={(e) => setMessage(e.target.value)}
                  className="mt-1.5 w-full rounded-xl border border-violet-200 p-3 text-sm font-normal outline-none focus:border-violet-500"
                />
              </label>

              <div className="flex justify-end gap-2 pt-2">
                <button
                  type="button"
                  onClick={() => setModalAlert(null)}
                  className="h-10 rounded-xl border border-violet-200 bg-white px-4 text-xs font-bold text-slate-600 hover:bg-violet-50 cursor-pointer"
                >
                  Cancelar
                </button>
                <button
                  type="submit"
                  className="inline-flex h-10 items-center gap-2 rounded-xl bg-[#6d28d9] px-4 text-xs font-bold text-white hover:bg-[#5b21b6] cursor-pointer"
                >
                  <Send size={14} />
                  Confirmar e enviar aviso
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </main>
  );
}
