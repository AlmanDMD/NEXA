import React, { useEffect, useState } from 'react';
import {
  AlertTriangle,
  BookOpen,
  CalendarDays,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  CircleHelp,
  ClipboardList,
  Download,
  Send,
  TrendingUp,
} from '../lib/icons';
import { Link, useLocation } from '../lib/router';
import { useAcademicQueries } from '../context/AcademicContext';
import {
  cx,
  fmt,
  OutlineButton,
  PageHeader,
  PriorityBadge,
  StatusBadge,
} from '../components/ui-primitives';
import {
  DEMO_DATA_BADGE_LABEL,
  computeOverallStudentDemoSummary,
  computeSubjectAttendance,
  studentDemoOnlineActivities,
  studentDemoSelfAssessments,
  studentDemoSubjects,
} from '../data/student-demo-data';

function DemoDataBadge() {
  return (
    <span
      className="inline-flex items-center gap-1.5 rounded-full border border-violet-200 bg-violet-50 px-2.5 py-1 text-[11px] font-semibold text-violet-700"
      data-testid="badge-demo-data"
    >
      <span className="h-1.5 w-1.5 rounded-full bg-violet-500" />
      {DEMO_DATA_BADGE_LABEL}
    </span>
  );
}

function resolveStudentIdentity(authenticatedUser) {
  const fullName =
    authenticatedUser?.role === 'student' && authenticatedUser?.fullName?.trim()
      ? authenticatedUser.fullName.trim()
      : '';
  const firstName = fullName ? fullName.split(/\s+/)[0] : '';
  const classLabel =
    authenticatedUser?.role === 'student' && authenticatedUser?.className?.trim()
      ? authenticatedUser.className.trim()
      : 'Turma não informada';

  return {
    fullName: fullName || 'Aluno',
    firstName,
    greetingTitle: firstName ? `Olá, ${firstName}.` : 'Olá, aluno.',
    classLabel,
    registration: authenticatedUser?.registrationNumber || 'ALU-NEXA-001',
  };
}

function readSessionFlag(key) {
  try {
    if (typeof window === 'undefined' || !window.sessionStorage) return null;
    const val = window.sessionStorage.getItem(key);
    window.sessionStorage.removeItem(key);
    return val;
  } catch {
    return null;
  }
}

function writeSessionFlag(key, value) {
  try {
    if (typeof window !== 'undefined' && window.sessionStorage) {
      window.sessionStorage.setItem(key, value);
    }
  } catch {
    // Ignora indisponibilidade de sessionStorage
  }
}

export function StudentDashboardPage() {
  const [, setLocation] = useLocation();
  const { authenticatedUser } = useAcademicQueries();
  const identity = resolveStudentIdentity(authenticatedUser);

  const summary = computeOverallStudentDemoSummary(studentDemoSubjects);
  const pendingActivities = studentDemoOnlineActivities.filter((a) => a.status === 'Pendente');
  const nextSelfAssessment = studentDemoSelfAssessments[0] || null;

  const openFrequencyInGrades = () => {
    writeSessionFlag('nexa_focus_frequency', '1');
    setLocation('/aluno/notas');
  };

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Portal do Estudante · ${identity.classLabel}`}
        title={identity.greetingTitle}
        description="Acompanhe seus indicadores acadêmicos, acesse seu boletim, suas atividades online e sua autoavaliação reflexiva."
        actions={
          <div className="flex flex-wrap items-center gap-2.5">
            <DemoDataBadge />
            <Link
              href="/aluno/ajuda"
              className="inline-flex h-10 items-center justify-center gap-2 rounded-xl bg-[#6d28d9] px-3.5 text-sm font-semibold text-white shadow-[0_6px_18px_rgba(109,40,217,0.22)] transition-colors hover:bg-[#5b21b6]"
            >
              <CircleHelp size={15} />
              Pedir ajuda ao professor
            </Link>
          </div>
        }
      />

      {summary.overallAttendance !== null && summary.overallAttendance < 75 && (
        <div className="mb-5 flex items-start gap-3 rounded-2xl border border-red-200 bg-red-50 p-4 text-xs text-red-900">
          <AlertTriangle size={18} className="mt-0.5 shrink-0 text-red-600" />
          <div>
            <strong className="block text-sm font-bold text-red-800">
              Atenção Regimental: Frequência abaixo de 75% ({summary.overallAttendance}%)
            </strong>
            <p className="mt-1 leading-5">
              Sua assiduidade está abaixo do limite mínimo regimental de 75% exigido para aprovação. Procure seu professor ou envie uma justificativa na aba de suporte.
            </p>
          </div>
        </div>
      )}

      {/* 4 Cards Interativos (Atalhos diretos para as telas do Portal do Aluno) */}
      <div className="mb-6 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <button
          type="button"
          onClick={() => setLocation('/aluno/notas')}
          className="group flex flex-col justify-between rounded-2xl border border-violet-200/80 bg-white p-5 text-left shadow-[0_2px_10px_rgba(109,40,217,.04)] transition-all duration-200 hover:-translate-y-0.5 hover:border-violet-500 hover:shadow-[0_12px_24px_rgba(109,40,217,.12)] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-600 cursor-pointer"
          data-testid="card-student-average"
        >
          <div>
            <div className="flex items-start justify-between gap-3">
              <p className="text-[11px] font-bold uppercase tracking-[.08em] text-slate-500">
                Minha Média Geral
              </p>
              <span className="rounded-xl bg-emerald-50 p-2 text-emerald-700">
                <TrendingUp size={18} />
              </span>
            </div>
            <p className="mt-3 font-[var(--app-font-serif)] text-[30px] font-bold tracking-tight text-slate-900">
              {summary.overallAverage !== null ? fmt(summary.overallAverage) : '—'}
            </p>
            <p className="mt-2 text-xs font-semibold text-emerald-700">
              {summary.overallAverage !== null
                ? summary.overallAverage >= 7
                  ? 'Acima da meta institucional (7,0)'
                  : 'Em faixa de atenção pedagógica'
                : 'Nenhum dado disponível'}
            </p>
          </div>
          <div className="mt-4 flex items-center justify-between border-t border-violet-100 pt-3 text-xs font-bold text-violet-700 group-hover:text-violet-900">
            <span>Abrir Notas &amp; Boletim</span>
            <ChevronRight size={15} />
          </div>
        </button>

        <button
          type="button"
          onClick={openFrequencyInGrades}
          className="group flex flex-col justify-between rounded-2xl border border-violet-200/80 bg-white p-5 text-left shadow-[0_2px_10px_rgba(109,40,217,.04)] transition-all duration-200 hover:-translate-y-0.5 hover:border-violet-500 hover:shadow-[0_12px_24px_rgba(109,40,217,.12)] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-600 cursor-pointer"
          data-testid="card-student-attendance"
        >
          <div>
            <div className="flex items-start justify-between gap-3">
              <p className="text-[11px] font-bold uppercase tracking-[.08em] text-slate-500">
                Minha Frequência
              </p>
              <span className="rounded-xl bg-violet-50 p-2 text-violet-700">
                <CalendarDays size={18} />
              </span>
            </div>
            <p className="mt-3 font-[var(--app-font-serif)] text-[30px] font-bold tracking-tight text-slate-900">
              {summary.overallAttendance !== null ? `${summary.overallAttendance}%` : '—'}
            </p>
            <p
              className={cx(
                'mt-2 text-xs font-semibold',
                summary.overallAttendance !== null && summary.overallAttendance < 75
                  ? 'text-red-700'
                  : 'text-emerald-700',
              )}
            >
              {summary.overallAttendance !== null
                ? summary.overallAttendance >= 75
                  ? 'Regular · Mínimo exigido: 75%'
                  : 'Abaixo do mínimo de 75%'
                : 'Aguardando registros'}
            </p>
          </div>
          <div className="mt-4 flex items-center justify-between border-t border-violet-100 pt-3 text-xs font-bold text-violet-700 group-hover:text-violet-900">
            <span>Ver Frequência no Boletim</span>
            <ChevronRight size={15} />
          </div>
        </button>

        <button
          type="button"
          onClick={() => setLocation('/aluno/atividades')}
          className="group flex flex-col justify-between rounded-2xl border border-violet-200/80 bg-white p-5 text-left shadow-[0_2px_10px_rgba(109,40,217,.04)] transition-all duration-200 hover:-translate-y-0.5 hover:border-violet-500 hover:shadow-[0_12px_24px_rgba(109,40,217,.12)] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-600 cursor-pointer"
          data-testid="card-student-activities"
        >
          <div>
            <div className="flex items-start justify-between gap-3">
              <p className="text-[11px] font-bold uppercase tracking-[.08em] text-slate-500">
                Atividades Online
              </p>
              <span className="rounded-xl bg-violet-50 p-2 text-violet-700">
                <ClipboardList size={18} />
              </span>
            </div>
            <p className="mt-3 font-[var(--app-font-serif)] text-[26px] font-bold tracking-tight text-slate-900">
              {studentDemoOnlineActivities.length > 0
                ? `${pendingActivities.length} pendente${pendingActivities.length === 1 ? '' : 's'}`
                : 'Nenhuma'}
            </p>
            <p className="mt-2 text-xs text-slate-600">
              {studentDemoOnlineActivities.length > 0
                ? `${studentDemoOnlineActivities.length} atividades nas suas disciplinas`
                : 'Não há atividades online disponíveis no momento.'}
            </p>
          </div>
          <div className="mt-4 flex items-center justify-between border-t border-violet-100 pt-3 text-xs font-bold text-violet-700 group-hover:text-violet-900">
            <span>Acessar Atividades Online</span>
            <ChevronRight size={15} />
          </div>
        </button>

        <button
          type="button"
          onClick={() => setLocation('/aluno/autoavaliacao')}
          className="group flex flex-col justify-between rounded-2xl border border-violet-200/80 bg-white p-5 text-left shadow-[0_2px_10px_rgba(109,40,217,.04)] transition-all duration-200 hover:-translate-y-0.5 hover:border-violet-500 hover:shadow-[0_12px_24px_rgba(109,40,217,.12)] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-600 cursor-pointer"
          data-testid="card-student-self-assessment"
        >
          <div>
            <div className="flex items-start justify-between gap-3">
              <p className="text-[11px] font-bold uppercase tracking-[.08em] text-slate-500">
                Autoavaliação
              </p>
              <span className="rounded-xl bg-violet-50 p-2 text-violet-700">
                <CheckCircle2 size={18} />
              </span>
            </div>
            <p className="mt-3 font-[var(--app-font-serif)] text-[24px] font-bold tracking-tight text-slate-900">
              {nextSelfAssessment ? 'Disponível' : 'Indisponível'}
            </p>
            <p className="mt-2 text-xs font-semibold text-violet-700">
              {nextSelfAssessment
                ? `${nextSelfAssessment.subject} · Prazo ${nextSelfAssessment.dueDate}`
                : 'Nenhuma autoavaliação disponível no momento.'}
            </p>
          </div>
          <div className="mt-4 flex items-center justify-between border-t border-violet-100 pt-3 text-xs font-bold text-violet-700 group-hover:text-violet-900">
            <span>{nextSelfAssessment ? 'Iniciar Autoavaliação' : 'Ver Autoavaliação'}</span>
            <ChevronRight size={15} />
          </div>
        </button>
      </div>

      {/* Painéis Inferiores: Atividades Online + Autoavaliação */}
      <div className="grid gap-5 xl:grid-cols-[1.15fr_.85fr]">
        <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <div className="mb-4 flex items-center justify-between">
            <div>
              <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-800">
                Atividades Online
              </h2>
              <p className="mt-1 text-xs text-slate-500">
                Entregas digitais propostas nas suas disciplinas
              </p>
            </div>
            <Link href="/aluno/atividades" className="text-xs font-bold text-violet-700 hover:text-violet-900">
              Ver todas
            </Link>
          </div>

          {studentDemoOnlineActivities.length === 0 ? (
            <div className="rounded-xl border border-dashed border-violet-200 bg-violet-50/40 p-6 text-center text-xs text-slate-500">
              Não há atividades online disponíveis no momento.
            </div>
          ) : (
            <div className="space-y-3">
              {studentDemoOnlineActivities.slice(0, 3).map((act) => (
                <div
                  key={act.id}
                  className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-violet-100 bg-violet-50/40 p-3.5"
                >
                  <div className="min-w-0 flex-1">
                    <strong className="block truncate text-xs font-bold text-slate-800">
                      {act.title}
                    </strong>
                    <p className="mt-0.5 text-[11px] text-slate-500">
                      {act.subject} · {act.teacher} · Prazo: {act.dueDate}
                    </p>
                  </div>
                  <StatusBadge status={act.status === 'Entregue' ? 'Concluída' : 'Pendente'} />
                </div>
              ))}
            </div>
          )}
        </section>

        <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <div className="mb-4 flex items-center justify-between">
            <div>
              <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-800">
                Autoavaliação
              </h2>
              <p className="mt-1 text-xs text-slate-500">
                Acompanhamento reflexivo da sua evolução acadêmica
              </p>
            </div>
            <Link href="/aluno/autoavaliacao" className="text-xs font-bold text-violet-700 hover:text-violet-900">
              Abrir
            </Link>
          </div>

          {!nextSelfAssessment ? (
            <div className="rounded-xl border border-dashed border-violet-200 bg-violet-50/40 p-6 text-center text-xs text-slate-500">
              Nenhuma autoavaliação disponível no momento.
            </div>
          ) : (
            <div className="rounded-xl border border-violet-200/80 bg-violet-50/50 p-4">
              <span className="inline-flex rounded-full bg-violet-100 px-2.5 py-1 text-[11px] font-bold text-violet-800">
                Disponível para preenchimento
              </span>
              <h3 className="mt-2.5 text-sm font-bold text-slate-900">
                {nextSelfAssessment.title}
              </h3>
              <p className="mt-1 text-xs text-slate-600">
                Disciplina: <strong>{nextSelfAssessment.subject}</strong> · Prazo até{' '}
                <strong>{nextSelfAssessment.dueDate}</strong>
              </p>
              <Link
                href="/aluno/autoavaliacao"
                className="mt-4 inline-flex h-9 items-center gap-1.5 rounded-xl bg-[#6d28d9] px-3.5 text-xs font-bold text-white shadow-xs transition-colors hover:bg-[#5b21b6]"
              >
                Iniciar autoavaliação
                <ChevronRight size={14} />
              </Link>
            </div>
          )}
        </section>
      </div>
    </main>
  );
}

export function StudentGradesReportPage() {
  const [, setLocation] = useLocation();
  const { authenticatedUser } = useAcademicQueries();
  const identity = resolveStudentIdentity(authenticatedUser);
  const [downloaded, setDownloaded] = useState(false);
  const [highlightFrequency, setHighlightFrequency] = useState(false);

  const summary = computeOverallStudentDemoSummary(studentDemoSubjects);

  useEffect(() => {
    if (readSessionFlag('nexa_focus_frequency') === '1') {
      setHighlightFrequency(true);
      const el = document.getElementById('sec-frequencia');
      if (el) {
        el.scrollIntoView({ behavior: 'smooth', block: 'center' });
      }
      const timer = window.setTimeout(() => setHighlightFrequency(false), 2600);
      return () => window.clearTimeout(timer);
    }
    return undefined;
  }, []);

  const openDetailedAttendance = (subjectId) => {
    if (subjectId) {
      writeSessionFlag('nexa_selected_subject_id', subjectId);
    }
    setLocation('/aluno/frequencia-detalhada');
  };

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Boletim Escolar · ${identity.classLabel}`}
        title="Minhas Notas, Frequência e Boletim"
        description="Consulte suas notas detalhadas por disciplina, seu controle regimental de presença e o histórico cronológico de aulas."
        actions={
          <div className="flex flex-wrap items-center gap-2.5">
            <DemoDataBadge />
            <OutlineButton
              icon={Download}
              tone="primary"
              onClick={() => {
                setDownloaded(true);
                window.setTimeout(() => setDownloaded(false), 3000);
              }}
              testId="button-export-student-report"
            >
              Baixar boletim individual
            </OutlineButton>
          </div>
        }
      />

      {downloaded && (
        <div className="mb-5 flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm font-semibold text-emerald-800">
          <CheckCircle2 size={17} />
          Boletim individual de {identity.fullName} (Matrícula #{identity.registration}) preparado com sucesso.
        </div>
      )}

      {/* Seção de Frequência + Novo Card "Ver frequência detalhada por disciplina" */}
      <section
        id="sec-frequencia"
        className={cx(
          'mb-6 rounded-2xl border bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)] transition-all',
          highlightFrequency
            ? 'border-violet-600 ring-4 ring-violet-500/15'
            : 'border-violet-200/70',
        )}
      >
        <div className="flex flex-col justify-between gap-4 md:flex-row md:items-center">
          <div>
            <span className="text-[11px] font-bold uppercase tracking-wider text-violet-700">
              Controle Regimental de Frequência (Mínimo 75% de presença)
            </span>
            <h2 className="mt-1 font-[var(--app-font-serif)] text-lg font-bold text-slate-800">
              Frequência Geral Acumulada:{' '}
              {summary.overallAttendance !== null ? `${summary.overallAttendance}%` : '—'}
            </h2>
            <p className="mt-0.5 text-xs text-slate-500">
              {summary.overallAttendance !== null
                ? summary.overallAttendance >= 75
                  ? 'Você está dentro do índice regimental exigido para aprovação nas unidades curriculares.'
                  : 'Atenção: frequência abaixo de 75%. Procure a orientação docente para plano de reposição.'
                : 'Aguardando registros de presença.'}
            </p>
          </div>
          <StatusBadge status={summary.overallStatus} />
        </div>

        <div className="relative mt-4 h-3 w-full overflow-hidden rounded-full bg-violet-100">
          <div
            className={cx(
              'h-full rounded-full transition-all',
              (summary.overallAttendance ?? 0) < 75
                ? 'bg-red-500'
                : (summary.overallAttendance ?? 0) < 82
                  ? 'bg-amber-400'
                  : 'bg-emerald-500',
            )}
            style={{ width: `${summary.overallAttendance ?? 0}%` }}
          />
        </div>
        <div className="mt-1.5 flex justify-between text-[10px] font-semibold text-slate-400">
          <span>0%</span>
          <span className="text-red-600">Limite mínimo regimental: 75%</span>
          <span>100%</span>
        </div>

        <button
          type="button"
          onClick={() => openDetailedAttendance(studentDemoSubjects[0]?.id)}
          className="mt-5 flex w-full flex-col justify-between gap-3 rounded-xl border border-violet-300/90 bg-gradient-to-r from-violet-50 to-[#faf8ff] p-4 text-left transition-all hover:border-violet-600 hover:bg-violet-100/70 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-600 sm:flex-row sm:items-center cursor-pointer"
          data-testid="button-detailed-attendance"
        >
          <div className="flex items-start gap-3">
            <span className="rounded-xl bg-[#6d28d9] p-2.5 text-white shadow-xs">
              <CalendarDays size={18} />
            </span>
            <div>
              <strong className="block text-sm font-bold text-[#2b1557]">
                Ver frequência detalhada por disciplina
              </strong>
              <span className="mt-0.5 block text-xs text-violet-800/80">
                Consulte o histórico cronológico aula por aula (presenças, faltas, aulas futuras e registros pendentes).
              </span>
            </div>
          </div>
          <span className="inline-flex shrink-0 items-center gap-1.5 self-start rounded-xl bg-[#6d28d9] px-3.5 py-2 text-xs font-bold text-white shadow-xs sm:self-center">
            Abrir histórico
            <ChevronRight size={14} />
          </span>
        </button>
      </section>

      {/* Tabela de Notas & Faltas por Disciplina */}
      <div className="overflow-hidden rounded-2xl border border-violet-200/70 bg-white shadow-[0_2px_10px_rgba(109,40,217,.04)]">
        <div className="overflow-x-auto">
          <table className="w-full min-w-[780px] text-left">
            <thead className="border-b border-violet-100 bg-violet-50/50">
              <tr>
                {[
                  'Disciplina',
                  'AV1 (Teórica)',
                  'AV2 (Projeto)',
                  'Atividade Prática',
                  'Média Final',
                  'Frequência',
                  'Faltas',
                  'Situação',
                  'Histórico',
                ].map((head) => (
                  <th
                    key={head}
                    className="px-4 py-3.5 text-[10px] font-bold uppercase tracking-[.09em] text-slate-500"
                  >
                    {head}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody className="divide-y divide-violet-100/70">
              {studentDemoSubjects.map((sub) => {
                const att = computeSubjectAttendance(sub);
                return (
                  <tr key={sub.id} className="hover:bg-violet-50/30">
                    <td className="px-4 py-4">
                      <div className="flex items-center gap-3">
                        <span className="rounded-lg bg-violet-50 p-2 text-violet-700">
                          <BookOpen size={15} />
                        </span>
                        <div>
                          <strong className="block text-sm text-slate-800">{sub.name}</strong>
                          <small className="text-[11px] text-slate-500">{sub.teacher}</small>
                        </div>
                      </div>
                    </td>
                    <td className="px-4 py-4 text-sm text-slate-600">{fmt(sub.av1)}</td>
                    <td className="px-4 py-4 text-sm text-slate-600">{fmt(sub.av2)}</td>
                    <td className="px-4 py-4 text-sm text-slate-600">{fmt(sub.pratica)}</td>
                    <td className="px-4 py-4 text-sm font-bold text-slate-800">{fmt(sub.average)}</td>
                    <td className="px-4 py-4">
                      <span
                        className={cx(
                          'text-sm font-bold',
                          att.percentage !== null && att.percentage < 75
                            ? 'text-red-600'
                            : 'text-slate-700',
                        )}
                      >
                        {att.percentage !== null ? `${att.percentage}%` : '—'}
                      </span>
                    </td>
                    <td className="px-4 py-4 text-xs text-slate-500">
                      {att.absences} de {att.totalRecorded} aulas
                    </td>
                    <td className="px-4 py-4">
                      <StatusBadge status={att.status} />
                    </td>
                    <td className="px-4 py-4">
                      <button
                        type="button"
                        onClick={() => openDetailedAttendance(sub.id)}
                        className="inline-flex items-center gap-1 rounded-lg border border-violet-200 bg-white px-2.5 py-1.5 text-xs font-bold text-violet-700 hover:bg-violet-50 cursor-pointer"
                      >
                        Ver datas
                        <ChevronRight size={13} />
                      </button>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>
    </main>
  );
}

function LessonStatusBadge({ status }) {
  if (status === 'PRESENCA') {
    return (
      <span className="inline-flex items-center gap-1.5 rounded-full bg-emerald-50 px-2.5 py-1 text-[11px] font-bold text-emerald-700">
        <span className="h-1.5 w-1.5 rounded-full bg-emerald-600" />
        Presença
      </span>
    );
  }
  if (status === 'FALTA') {
    return (
      <span className="inline-flex items-center gap-1.5 rounded-full bg-red-50 px-2.5 py-1 text-[11px] font-bold text-red-700">
        <span className="h-1.5 w-1.5 rounded-full bg-red-600" />
        Falta
      </span>
    );
  }
  if (status === 'FUTURA') {
    return (
      <span className="inline-flex items-center gap-1.5 rounded-full bg-violet-50 px-2.5 py-1 text-[11px] font-bold text-violet-700">
        <span className="h-1.5 w-1.5 rounded-full bg-violet-500" />
        Aula futura
      </span>
    );
  }
  return (
    <span className="inline-flex items-center gap-1.5 rounded-full bg-slate-100 px-2.5 py-1 text-[11px] font-bold text-slate-600">
      <span className="h-1.5 w-1.5 rounded-full bg-slate-400" />
      Sem registro
    </span>
  );
}

export function StudentDetailedAttendancePage() {
  const { authenticatedUser } = useAcademicQueries();
  const identity = resolveStudentIdentity(authenticatedUser);

  const [selectedSubjectId, setSelectedSubjectId] = useState(
    () => readSessionFlag('nexa_selected_subject_id') || studentDemoSubjects[0]?.id || '',
  );
  const [selectedMonth, setSelectedMonth] = useState('ALL');
  const [sortDesc, setSortDesc] = useState(true);

  const subject =
    studentDemoSubjects.find((s) => s.id === selectedSubjectId) || studentDemoSubjects[0];
  const stats = computeSubjectAttendance(subject);
  const months = [...new Set((subject?.lessons || []).map((l) => l.month))];

  const filteredLessons = (
    selectedMonth === 'ALL'
      ? [...(subject?.lessons || [])]
      : (subject?.lessons || []).filter((l) => l.month === selectedMonth)
  ).sort((a, b) => (sortDesc ? b.iso.localeCompare(a.iso) : a.iso.localeCompare(b.iso)));

  const groupedByMonth = [];
  for (const lesson of filteredLessons) {
    let bucket = groupedByMonth.find((g) => g.month === lesson.month);
    if (!bucket) {
      bucket = { month: lesson.month, items: [] };
      groupedByMonth.push(bucket);
    }
    bucket.items.push(lesson);
  }

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Frequência Detalhada · ${identity.classLabel}`}
        title="Histórico de Presenças por Disciplina"
        description="Consulte o registro cronológico de cada aula efetivamente realizada, sem confundir aulas futuras ou pendentes de lançamento com faltas."
        actions={
          <div className="flex flex-wrap items-center gap-2.5">
            <DemoDataBadge />
            <Link
              href="/aluno/notas"
              className="inline-flex h-10 items-center gap-1.5 rounded-xl border border-violet-200 bg-white px-3.5 text-sm font-semibold text-violet-800 hover:bg-violet-50"
            >
              <ChevronLeft size={16} />
              Voltar para Minhas Notas
            </Link>
          </div>
        }
      />

      {/* Seleção de Disciplina + Resumo Calculado */}
      <section className="mb-6 rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
        <p className="text-[11px] font-bold uppercase tracking-[.14em] text-violet-700">
          Selecione a disciplina
        </p>
        <div className="mt-3 flex flex-wrap gap-2">
          {studentDemoSubjects.map((sub) => (
            <button
              key={sub.id}
              type="button"
              onClick={() => {
                setSelectedSubjectId(sub.id);
                setSelectedMonth('ALL');
              }}
              className={cx(
                'rounded-xl border px-3.5 py-2 text-xs font-bold transition-all cursor-pointer',
                sub.id === subject?.id
                  ? 'border-[#6d28d9] bg-[#6d28d9] text-white shadow-xs'
                  : 'border-violet-200 bg-white text-slate-600 hover:border-violet-400 hover:text-violet-800',
              )}
              data-testid={`tab-attendance-subject-${sub.id}`}
            >
              {sub.name}
            </button>
          ))}
        </div>

        {subject && (
          <>
            <div className="mt-5 flex flex-wrap items-start justify-between gap-3 border-t border-violet-100 pt-5">
              <div>
                <h2 className="font-[var(--app-font-serif)] text-xl font-bold text-slate-900">
                  {subject.name}
                </h2>
                <p className="mt-1 text-xs text-slate-500">
                  Professor responsável: <strong className="text-slate-700">{subject.teacher}</strong>
                </p>
              </div>
              <StatusBadge status={stats.status} />
            </div>

            <div className="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
              <div className="rounded-xl border border-violet-100 bg-violet-50/40 p-4">
                <span className="block text-[10px] font-bold uppercase tracking-wider text-slate-500">
                  Frequência Atual
                </span>
                <strong
                  className={cx(
                    'mt-1.5 block font-[var(--app-font-serif)] text-2xl font-bold',
                    stats.percentage !== null && stats.percentage < 75
                      ? 'text-red-600'
                      : 'text-emerald-700',
                  )}
                >
                  {stats.percentage !== null ? `${stats.percentage}%` : '—'}
                </strong>
              </div>
              <div className="rounded-xl border border-violet-100 bg-violet-50/40 p-4">
                <span className="block text-[10px] font-bold uppercase tracking-wider text-slate-500">
                  Aulas Registradas
                </span>
                <strong className="mt-1.5 block font-[var(--app-font-serif)] text-2xl font-bold text-slate-800">
                  {stats.totalRecorded}
                </strong>
              </div>
              <div className="rounded-xl border border-violet-100 bg-violet-50/40 p-4">
                <span className="block text-[10px] font-bold uppercase tracking-wider text-slate-500">
                  Presenças
                </span>
                <strong className="mt-1.5 block font-[var(--app-font-serif)] text-2xl font-bold text-emerald-700">
                  {stats.presences}
                </strong>
              </div>
              <div className="rounded-xl border border-violet-100 bg-violet-50/40 p-4">
                <span className="block text-[10px] font-bold uppercase tracking-wider text-slate-500">
                  Faltas
                </span>
                <strong
                  className={cx(
                    'mt-1.5 block font-[var(--app-font-serif)] text-2xl font-bold',
                    stats.absences > 0 ? 'text-red-600' : 'text-slate-800',
                  )}
                >
                  {stats.absences}
                </strong>
              </div>
            </div>
          </>
        )}
      </section>

      {/* Histórico Cronológico Agrupado por Mês */}
      <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-800">
              Histórico Cronológico de Aulas
            </h2>
            <p className="mt-1 text-xs text-slate-500">
              Apenas dias letivos efetivamente registrados na disciplina. Aulas futuras e sem registro não entram no cálculo.
            </p>
          </div>
          <div className="flex flex-wrap items-center gap-2">
            <select
              value={selectedMonth}
              onChange={(e) => setSelectedMonth(e.target.value)}
              className="h-9 rounded-xl border border-violet-200 bg-white px-3 text-xs font-semibold text-slate-700 outline-none focus:border-violet-500"
              aria-label="Filtrar por mês"
            >
              <option value="ALL">Todos os meses</option>
              {months.map((m) => (
                <option key={m} value={m}>
                  {m}
                </option>
              ))}
            </select>
            <button
              type="button"
              onClick={() => setSortDesc((prev) => !prev)}
              className="h-9 rounded-xl border border-violet-200 bg-white px-3 text-xs font-bold text-violet-800 hover:bg-violet-50 cursor-pointer"
            >
              {sortDesc ? '↓ Mais recente primeiro' : '↑ Mais antiga primeiro'}
            </button>
          </div>
        </div>

        <div className="mt-4 flex flex-wrap gap-2">
          <LessonStatusBadge status="PRESENCA" />
          <LessonStatusBadge status="FALTA" />
          <LessonStatusBadge status="FUTURA" />
          <LessonStatusBadge status="SEM_REGISTRO" />
        </div>

        {groupedByMonth.length === 0 ? (
          <div className="mt-5 rounded-xl border border-dashed border-violet-200 bg-violet-50/40 p-8 text-center text-xs text-slate-500">
            Nenhuma aula registrada para o período selecionado.
          </div>
        ) : (
          <div className="mt-5 space-y-6">
            {groupedByMonth.map((group) => (
              <div key={group.month}>
                <div className="mb-2 flex items-center justify-between border-b border-violet-100 pb-2 text-xs font-bold uppercase tracking-wider text-violet-800">
                  <span>{group.month}</span>
                  <span className="text-slate-400">
                    {group.items.length} aula{group.items.length === 1 ? '' : 's'}
                  </span>
                </div>
                <div className="overflow-x-auto">
                  <table className="w-full text-left text-sm">
                    <thead className="bg-violet-50/40 text-[10px] font-bold uppercase tracking-wider text-slate-500">
                      <tr>
                        <th className="w-36 px-4 py-2.5">Data</th>
                        <th className="px-4 py-2.5">Dia da semana</th>
                        <th className="w-44 px-4 py-2.5">Situação</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-violet-100/70">
                      {group.items.map((lesson) => (
                        <tr
                          key={lesson.iso}
                          className={cx(
                            lesson.status === 'FALTA'
                              ? 'bg-red-50/60'
                              : 'hover:bg-violet-50/30',
                          )}
                        >
                          <td className="px-4 py-3 font-bold text-slate-800">{lesson.date}</td>
                          <td className="px-4 py-3 text-slate-600">{lesson.weekday}</td>
                          <td className="px-4 py-3">
                            <LessonStatusBadge status={lesson.status} />
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            ))}
          </div>
        )}
      </section>
    </main>
  );
}

export function StudentOnlineActivitiesPage() {
  const { authenticatedUser } = useAcademicQueries();
  const identity = resolveStudentIdentity(authenticatedUser);
  const [activities, setActivities] = useState(studentDemoOnlineActivities);
  const [feedbackBanner, setFeedbackBanner] = useState('');

  const pendingCount = activities.filter((a) => a.status === 'Pendente').length;

  const markAsSubmitted = (activity) => {
    setActivities((prev) =>
      prev.map((item) =>
        item.id === activity.id ? { ...item, status: 'Entregue' } : item,
      ),
    );
    setFeedbackBanner(`Entrega registrada em demonstração para "${activity.title}".`);
    window.setTimeout(() => setFeedbackBanner(''), 3200);
  };

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Atividades Digitais · ${identity.classLabel}`}
        title="Atividades Online"
        description="Acompanhe as atividades propostas pelos professores nas disciplinas em que você está matriculado."
        actions={
          <div className="flex flex-wrap items-center gap-2.5">
            <DemoDataBadge />
            <Link
              href="/aluno/painel"
              className="inline-flex h-10 items-center gap-1.5 rounded-xl border border-violet-200 bg-white px-3.5 text-sm font-semibold text-violet-800 hover:bg-violet-50"
            >
              <ChevronLeft size={16} />
              Voltar ao Dashboard
            </Link>
          </div>
        }
      />

      {feedbackBanner && (
        <div className="mb-5 flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm font-semibold text-emerald-800">
          <CheckCircle2 size={17} />
          {feedbackBanner}
        </div>
      )}

      <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
        <div className="mb-4 flex flex-wrap items-center justify-between gap-2">
          <div>
            <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-800">
              Atividades Disponíveis
            </h2>
            <p className="mt-1 text-xs text-slate-500">
              {pendingCount > 0
                ? `Você possui ${pendingCount} atividade${pendingCount === 1 ? '' : 's'} pendente${pendingCount === 1 ? '' : 's'} de entrega.`
                : 'Todas as atividades listadas estão concluídas.'}
            </p>
          </div>
        </div>

        {activities.length === 0 ? (
          <div className="rounded-xl border border-dashed border-violet-200 bg-violet-50/40 p-8 text-center text-sm text-slate-500">
            Não há atividades online disponíveis no momento.
          </div>
        ) : (
          <div className="space-y-3">
            {activities.map((act) => (
              <div
                key={act.id}
                className="flex flex-col justify-between gap-4 rounded-xl border border-violet-100 bg-violet-50/40 p-4 md:flex-row md:items-center"
              >
                <div className="min-w-0 flex-1">
                  <span className="inline-flex rounded-full bg-violet-100 px-2.5 py-0.5 text-[11px] font-bold text-violet-800">
                    {act.subject}
                  </span>
                  <h3 className="mt-2 text-sm font-bold text-slate-900">{act.title}</h3>
                  <p className="mt-1 text-xs leading-5 text-slate-600">{act.description}</p>
                  <p className="mt-2 text-[11px] text-slate-500">
                    <strong>Responsável:</strong> {act.teacher} · <strong>Prazo de entrega:</strong>{' '}
                    {act.dueDate}
                  </p>
                </div>
                <div className="flex shrink-0 items-center gap-3">
                  <StatusBadge status={act.status === 'Entregue' ? 'Concluída' : 'Pendente'} />
                  {act.status === 'Pendente' ? (
                    <button
                      type="button"
                      onClick={() => markAsSubmitted(act)}
                      className="inline-flex h-9 items-center gap-1.5 rounded-xl bg-[#6d28d9] px-3.5 text-xs font-bold text-white shadow-xs hover:bg-[#5b21b6] cursor-pointer"
                    >
                      Realizar atividade
                    </button>
                  ) : (
                    <span className="text-xs font-semibold text-emerald-700">Entregue</span>
                  )}
                </div>
              </div>
            ))}
          </div>
        )}
      </section>
    </main>
  );
}

export function StudentSelfAssessmentPage() {
  const { authenticatedUser } = useAcademicQueries();
  const identity = resolveStudentIdentity(authenticatedUser);
  const activeForm = studentDemoSelfAssessments[0] || null;

  const [levels, setLevels] = useState(() => {
    const map = {};
    for (const comp of activeForm?.competencies || []) {
      map[comp.id] = comp.initialLevel;
    }
    return map;
  });
  const [reflection, setReflection] = useState('');
  const [savedToast, setSavedToast] = useState(false);

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow={`Reflexão Acadêmica · ${identity.classLabel}`}
        title="Autoavaliação"
        description="Avalie sua própria evolução nas competências das suas disciplinas de forma transparente e reflexiva."
        actions={
          <div className="flex flex-wrap items-center gap-2.5">
            <DemoDataBadge />
            {activeForm && (
              <OutlineButton
                icon={CheckCircle2}
                tone="primary"
                onClick={() => {
                  setSavedToast(true);
                  window.setTimeout(() => setSavedToast(false), 3000);
                }}
                testId="button-save-self-assessment"
              >
                Enviar autoavaliação
              </OutlineButton>
            )}
          </div>
        }
      />

      {savedToast && (
        <div className="mb-5 flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm font-semibold text-emerald-800">
          <CheckCircle2 size={17} />
          Autoavaliação registrada com sucesso! Sua reflexão acadêmica foi salva nesta demonstração.
        </div>
      )}

      {!activeForm ? (
        <section className="rounded-2xl border border-violet-200/70 bg-white p-8 text-center shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <p className="text-sm font-semibold text-slate-600">
            Nenhuma autoavaliação disponível no momento.
          </p>
          <p className="mt-1 text-xs text-slate-500">
            Quando um professor disponibilizar um formulário para sua turma, ele aparecerá aqui.
          </p>
        </section>
      ) : (
        <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <div className="mb-5 flex flex-wrap items-start justify-between gap-3 border-b border-violet-100 pb-4">
            <div>
              <span className="inline-flex rounded-full bg-violet-100 px-2.5 py-1 text-[11px] font-bold text-violet-800">
                Disponível · Prazo até {activeForm.dueDate}
              </span>
              <h2 className="mt-2 font-[var(--app-font-serif)] text-xl font-bold text-slate-900">
                {activeForm.title}
              </h2>
              <p className="mt-1 text-xs text-slate-500">
                Disciplina: <strong className="text-slate-700">{activeForm.subject}</strong> ·{' '}
                {activeForm.teacher}
              </p>
            </div>
          </div>

          <div className="space-y-4">
            {activeForm.competencies.map((comp) => (
              <div
                key={comp.id}
                className="rounded-xl border border-violet-100 bg-violet-50/40 p-4"
              >
                <span className="rounded-md bg-violet-100 px-2 py-0.5 text-[10px] font-bold uppercase tracking-wider text-violet-800">
                  {comp.category}
                </span>
                <h3 className="mt-2 text-sm font-bold text-slate-900">{comp.name}</h3>
                <p className="mt-1 text-xs leading-5 text-slate-600">{comp.description}</p>

                <div className="mt-3 flex flex-wrap items-center justify-between gap-3">
                  <span className="text-xs font-bold text-slate-700">
                    Meu nível de domínio (1 a 5):
                  </span>
                  <div className="flex items-center gap-1.5">
                    {[1, 2, 3, 4, 5].map((lvl) => (
                      <button
                        key={lvl}
                        type="button"
                        onClick={() => setLevels((prev) => ({ ...prev, [comp.id]: lvl }))}
                        className={cx(
                          'flex h-8 w-9 items-center justify-center rounded-lg border text-xs font-bold transition-colors cursor-pointer',
                          levels[comp.id] === lvl
                            ? 'border-[#6d28d9] bg-[#6d28d9] text-white'
                            : 'border-violet-200 bg-white text-slate-600 hover:bg-violet-50',
                        )}
                        data-testid={`btn-self-level-${comp.id}-${lvl}`}
                      >
                        {lvl}
                      </button>
                    ))}
                  </div>
                </div>
              </div>
            ))}
          </div>

          <div className="mt-5">
            <label className="block text-xs font-bold text-slate-700">
              Reflexão pessoal sobre sua evolução na disciplina (opcional)
              <textarea
                rows={3}
                value={reflection}
                onChange={(e) => setReflection(e.target.value)}
                placeholder="Descreva seus principais avanços e pontos em que gostaria de apoio docente..."
                className="mt-2 w-full rounded-xl border border-violet-200 bg-white p-3 text-sm font-normal text-slate-700 outline-none focus:border-violet-500"
              />
            </label>
          </div>
        </section>
      )}
    </main>
  );
}

export function StudentSupportPage() {
  const { authenticatedUser, activeStudent, helpRequests, submitHelpRequest, wallPosts } =
    useAcademicQueries();
  const identity = resolveStudentIdentity(authenticatedUser);
  const [subject, setSubject] = useState(studentDemoSubjects[0]?.name || 'Fundamentos de Eletricidade');
  const [bench, setBench] = useState('');
  const [urgency, setUrgency] = useState('Média');
  const [question, setQuestion] = useState('');
  const [sentBanner, setSentBanner] = useState(false);

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!question.trim()) return;
    submitHelpRequest({
      studentId: activeStudent.id,
      studentName: identity.fullName,
      className: identity.classLabel,
      subject,
      bench: bench.trim() || 'Online / Sala de aula',
      urgency,
      question: question.trim(),
    });
    setQuestion('');
    setSentBanner(true);
    window.setTimeout(() => setSentBanner(false), 3000);
  };

  return (
    <main className="animate-rise">
      <PageHeader
        eyebrow="Canal Direto Aluno · Professor"
        title="Mural & Pedir Ajuda"
        description="Envie dúvidas técnicas de forma confidencial e acompanhe os comunicados publicados pelos seus professores."
      />

      {sentBanner && (
        <div className="mb-5 flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm font-semibold text-emerald-800">
          <CheckCircle2 size={17} />
          Sua solicitação de ajuda foi enviada para o professor! Acompanhe o retorno abaixo.
        </div>
      )}

      <div className="grid gap-5 xl:grid-cols-[1fr_1fr]">
        <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
          <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-800">
            Solicitar apoio do professor
          </h2>
          <p className="mt-1 text-xs text-slate-500">
            Informe sua disciplina e dúvida para que o docente possa orientar você.
          </p>

          <form onSubmit={handleSubmit} className="mt-5 space-y-4">
            <label className="block text-xs font-bold text-slate-700">
              Disciplina
              <select
                value={subject}
                onChange={(e) => setSubject(e.target.value)}
                className="mt-1.5 h-10 w-full rounded-xl border border-violet-200 bg-white px-3 text-sm font-normal outline-none focus:border-violet-500"
              >
                {studentDemoSubjects.map((s) => (
                  <option key={s.id} value={s.name}>
                    {s.name}
                  </option>
                ))}
              </select>
            </label>

            <div className="grid gap-3 sm:grid-cols-2">
              <label className="block text-xs font-bold text-slate-700">
                Local / Referência
                <input
                  value={bench}
                  onChange={(e) => setBench(e.target.value)}
                  placeholder="Ex: Lab 02 ou Atividade Online"
                  className="mt-1.5 h-10 w-full rounded-xl border border-violet-200 px-3 text-sm font-normal outline-none focus:border-violet-500"
                />
              </label>
              <label className="block text-xs font-bold text-slate-700">
                Prioridade
                <select
                  value={urgency}
                  onChange={(e) => setUrgency(e.target.value)}
                  className="mt-1.5 h-10 w-full rounded-xl border border-violet-200 bg-white px-3 text-sm font-normal outline-none focus:border-violet-500"
                >
                  <option>Baixa</option>
                  <option>Média</option>
                  <option>Alta</option>
                </select>
              </label>
            </div>

            <label className="block text-xs font-bold text-slate-700">
              Descreva sua dúvida ou dificuldade
              <textarea
                required
                rows={4}
                value={question}
                onChange={(e) => setQuestion(e.target.value)}
                placeholder="Explique em qual etapa da atividade você precisa de ajuda..."
                className="mt-1.5 w-full rounded-xl border border-violet-200 p-3 text-sm font-normal outline-none focus:border-violet-500"
              />
            </label>

            <button
              type="submit"
              className="inline-flex h-10 w-full items-center justify-center gap-2 rounded-xl bg-[#6d28d9] px-4 text-sm font-bold text-white hover:bg-[#5b21b6] cursor-pointer"
              data-testid="button-send-help-request"
            >
              <Send size={15} />
              Enviar solicitação ao professor
            </button>
          </form>
        </section>

        <div className="space-y-5">
          <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
            <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-800">
              Meus chamados e respostas docentes
            </h2>
            <p className="mt-1 text-xs text-slate-500">
              Histórico de dúvidas enviadas por {identity.fullName}
            </p>

            <div className="mt-4 space-y-3">
              {helpRequests.map((req) => (
                <div key={req.id} className="rounded-xl border border-violet-100 bg-violet-50/40 p-3.5">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <div className="flex items-center gap-2">
                      <strong className="text-xs text-slate-800">{req.subject}</strong>
                      <PriorityBadge priority={req.urgency} />
                      <StatusBadge status={req.status} />
                    </div>
                    <span className="text-[11px] text-slate-400">{req.createdAt}</span>
                  </div>
                  <p className="mt-2 text-xs text-slate-600">&ldquo;{req.question}&rdquo;</p>
                  {req.reply && (
                    <div className="mt-2.5 rounded-lg border border-emerald-100 bg-emerald-50 p-2.5 text-xs text-emerald-900">
                      <strong>Resposta do Professor:</strong> {req.reply}
                    </div>
                  )}
                </div>
              ))}
            </div>
          </section>

          <section className="rounded-2xl border border-violet-200/70 bg-white p-5 shadow-[0_2px_10px_rgba(109,40,217,.04)]">
            <h2 className="font-[var(--app-font-serif)] text-lg font-bold text-slate-800">
              Mural de avisos da turma
            </h2>
            <div className="mt-4 space-y-3">
              {wallPosts.map((post) => (
                <div key={post.id} className="rounded-xl border border-violet-100 bg-violet-50/40 p-3.5">
                  <div className="flex items-center justify-between text-[11px]">
                    <span className="font-bold text-violet-700">
                      {post.tag} · {post.targetClass}
                    </span>
                    <span className="text-slate-400">{post.date}</span>
                  </div>
                  <strong className="mt-1 block text-xs font-bold text-slate-800">{post.title}</strong>
                  <p className="mt-1 text-xs leading-5 text-slate-600">{post.content}</p>
                </div>
              ))}
            </div>
          </section>
        </div>
      </div>
    </main>
  );
}
