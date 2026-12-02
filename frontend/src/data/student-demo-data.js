/**
 * Camada isolada de dados sintéticos de demonstração do Portal do Aluno (NEXA · PI II).
 *
 * Objetivo:
 * - Centralizar em um único módulo os dados demonstrativos necessários para a
 *   apresentação acadêmica (sem misturar com credenciais ou dados pessoais reais).
 * - Permitir substituição futura por respostas da API (/api/v1/dashboard/student/me,
 *   /api/v1/students/{id}/attendance/history e /api/v1/classes/{id}/self-assessments/forms)
 *   sem reescrever os componentes de interface.
 * - Nenhuma informação deste módulo é gravada no banco de dados de produção.
 */

export const DEMO_DATA_BADGE_LABEL = 'Dados de demonstração';

export const studentDemoSubjects = [
  {
    id: 'demo-sub-01',
    name: 'Fundamentos de Eletricidade',
    teacher: 'Prof. Mariana Costa',
    av1: 8.6,
    av2: 9.1,
    pratica: 9.0,
    average: 8.9,
    lessons: [
      { iso: '2026-03-06', date: '06/03', month: 'Março 2026', weekday: 'Sexta-feira', status: 'PRESENCA' },
      { iso: '2026-03-13', date: '13/03', month: 'Março 2026', weekday: 'Sexta-feira', status: 'FALTA' },
      { iso: '2026-03-20', date: '20/03', month: 'Março 2026', weekday: 'Sexta-feira', status: 'PRESENCA' },
      { iso: '2026-03-27', date: '27/03', month: 'Março 2026', weekday: 'Sexta-feira', status: 'PRESENCA' },
      { iso: '2026-04-10', date: '10/04', month: 'Abril 2026', weekday: 'Sexta-feira', status: 'PRESENCA' },
      { iso: '2026-04-17', date: '17/04', month: 'Abril 2026', weekday: 'Sexta-feira', status: 'SEM_REGISTRO' },
      { iso: '2026-04-24', date: '24/04', month: 'Abril 2026', weekday: 'Sexta-feira', status: 'FUTURA' },
    ],
  },
  {
    id: 'demo-sub-02',
    name: 'Matemática Aplicada',
    teacher: 'Prof. Ricardo Almeida',
    av1: 8.3,
    av2: 8.8,
    pratica: 8.7,
    average: 8.6,
    lessons: [
      { iso: '2026-03-04', date: '04/03', month: 'Março 2026', weekday: 'Quarta-feira', status: 'PRESENCA' },
      { iso: '2026-03-11', date: '11/03', month: 'Março 2026', weekday: 'Quarta-feira', status: 'PRESENCA' },
      { iso: '2026-03-18', date: '18/03', month: 'Março 2026', weekday: 'Quarta-feira', status: 'FALTA' },
      { iso: '2026-03-25', date: '25/03', month: 'Março 2026', weekday: 'Quarta-feira', status: 'PRESENCA' },
      { iso: '2026-04-08', date: '08/04', month: 'Abril 2026', weekday: 'Quarta-feira', status: 'PRESENCA' },
      { iso: '2026-04-15', date: '15/04', month: 'Abril 2026', weekday: 'Quarta-feira', status: 'FUTURA' },
    ],
  },
  {
    id: 'demo-sub-03',
    name: 'Instalações Elétricas',
    teacher: 'Prof. Carlos Eduardo',
    av1: 7.9,
    av2: 8.4,
    pratica: 8.3,
    average: 8.2,
    lessons: [
      { iso: '2026-03-03', date: '03/03', month: 'Março 2026', weekday: 'Terça-feira', status: 'PRESENCA' },
      { iso: '2026-03-10', date: '10/03', month: 'Março 2026', weekday: 'Terça-feira', status: 'PRESENCA' },
      { iso: '2026-03-17', date: '17/03', month: 'Março 2026', weekday: 'Terça-feira', status: 'PRESENCA' },
      { iso: '2026-03-24', date: '24/03', month: 'Março 2026', weekday: 'Terça-feira', status: 'PRESENCA' },
      { iso: '2026-04-07', date: '07/04', month: 'Abril 2026', weekday: 'Terça-feira', status: 'SEM_REGISTRO' },
    ],
  },
  {
    id: 'demo-sub-04',
    name: 'Segurança do Trabalho',
    teacher: 'Prof. Fernanda Lima',
    av1: 7.5,
    av2: 8.0,
    pratica: 7.9,
    average: 7.8,
    lessons: [
      { iso: '2026-03-05', date: '05/03', month: 'Março 2026', weekday: 'Quinta-feira', status: 'PRESENCA' },
      { iso: '2026-03-12', date: '12/03', month: 'Março 2026', weekday: 'Quinta-feira', status: 'PRESENCA' },
      { iso: '2026-03-19', date: '19/03', month: 'Março 2026', weekday: 'Quinta-feira', status: 'PRESENCA' },
      { iso: '2026-03-26', date: '26/03', month: 'Março 2026', weekday: 'Quinta-feira', status: 'PRESENCA' },
      { iso: '2026-04-09', date: '09/04', month: 'Abril 2026', weekday: 'Quinta-feira', status: 'FUTURA' },
    ],
  },
];

export const studentDemoOnlineActivities = [
  {
    id: 'demo-act-01',
    title: 'Lista de Exercícios — Circuitos Trifásicos',
    description: 'Resolver os 6 exercícios de dimensionamento de carga e enviar o arquivo com os cálculos passo a passo.',
    subject: 'Fundamentos de Eletricidade',
    teacher: 'Prof. Mariana Costa',
    dueDate: '05/12/2026',
    status: 'Pendente',
  },
  {
    id: 'demo-act-02',
    title: 'Estudo de Caso — Equações Aplicadas a Cargas',
    description: 'Analisar a planilha de potência aparente e responder às questões conceituais na plataforma.',
    subject: 'Matemática Aplicada',
    teacher: 'Prof. Ricardo Almeida',
    dueDate: '08/12/2026',
    status: 'Pendente',
  },
  {
    id: 'demo-act-03',
    title: 'Relatório Digital — Leitura de Diagrama Unifilar',
    description: 'Preencher a tabela de identificação de disjuntores e circuitos conforme roteiro da disciplina.',
    subject: 'Instalações Elétricas',
    teacher: 'Prof. Carlos Eduardo',
    dueDate: '01/12/2026',
    status: 'Entregue',
  },
];

export const studentDemoSelfAssessments = [
  {
    id: 'demo-sa-01',
    title: 'Autoavaliação Reflexiva — Ciclo 2026.2',
    subject: 'Fundamentos de Eletricidade',
    teacher: 'Prof. Mariana Costa',
    dueDate: '08/12/2026',
    status: 'Disponível',
    competencies: [
      {
        id: 'demo-comp-01',
        category: 'Técnica',
        name: 'Interpretação de Diagramas Elétricos',
        description: 'Capacidade de ler esquemas unifilares e multifilares com precisão.',
        initialLevel: 4,
      },
      {
        id: 'demo-comp-02',
        category: 'Segurança',
        name: 'Procedimentos Operacionais e NR-10',
        description: 'Aplicação consistente dos procedimentos de bloqueio, teste e medição segura.',
        initialLevel: 3,
      },
      {
        id: 'demo-comp-03',
        category: 'Analítica',
        name: 'Resolução de Problemas e Diagnóstico',
        description: 'Autonomia para identificar causas de falhas e propor correções fundamentadas.',
        initialLevel: 4,
      },
    ],
  },
];

/**
 * Calcula frequência de uma disciplina utilizando exclusivamente aulas
 * efetivamente registradas (PRESENCA / FALTA), ignorando aulas futuras e
 * aulas sem lançamento para nunca distorcer o indicador.
 */
export function computeSubjectAttendance(subject) {
  const lessons = subject?.lessons || [];
  const recorded = lessons.filter((l) => l.status === 'PRESENCA' || l.status === 'FALTA');
  const presences = recorded.filter((l) => l.status === 'PRESENCA').length;
  const absences = recorded.filter((l) => l.status === 'FALTA').length;
  const percentage = recorded.length > 0 ? Math.round((presences / recorded.length) * 100) : null;
  const status =
    percentage === null
      ? 'Sem registros'
      : percentage < 75
        ? 'Crítico'
        : percentage < 82
          ? 'Atenção'
          : 'Regular';

  return {
    totalRecorded: recorded.length,
    presences,
    absences,
    percentage,
    status,
  };
}

export function computeOverallStudentDemoSummary(subjects = studentDemoSubjects) {
  if (!subjects.length) {
    return { overallAverage: null, overallAttendance: null, overallStatus: 'Sem registros' };
  }
  const avgSum = subjects.reduce((acc, s) => acc + Number(s.average || 0), 0);
  const overallAverage = Number((avgSum / subjects.length).toFixed(1));

  let totalRecorded = 0;
  let totalPresences = 0;
  for (const sub of subjects) {
    const st = computeSubjectAttendance(sub);
    totalRecorded += st.totalRecorded;
    totalPresences += st.presences;
  }
  const overallAttendance = totalRecorded > 0 ? Math.round((totalPresences / totalRecorded) * 100) : null;
  const overallStatus =
    overallAttendance !== null && overallAttendance < 75
      ? 'Crítico'
      : overallAverage < 7
        ? 'Atenção'
        : 'Regular';

  return { overallAverage, overallAttendance, overallStatus };
}
