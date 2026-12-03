/**
 * Camada isolada de dados sintéticos de demonstração do Portal do Professor (NEXA · PI II).
 *
 * Objetivo:
 * - Centralizar em um único módulo os dados de demonstração do Dashboard do Professor,
 *   separados da lógica de interface, facilitando substituição futura por dados reais do Supabase.
 * - Nenhuma informação deste módulo contém dados pessoais reais ou credenciais,
 *   e nenhuma gravação de demonstração é enviada ao banco de produção.
 */

export const TEACHER_DEMO_BADGE_LABEL = 'Dados de demonstração';

export const teacherDemoSemesters = [
  {
    id: '2026.2',
    label: '2026.2',
    status: 'Em andamento',
    statusKey: 'active',
    classes: [
      {
        id: 't-eletro-2a',
        name: 'Eletrotécnica 2A',
        course: 'Técnico em Eletrotécnica',
        semester: '2026.2',
        subjects: ['Fundamentos de Eletricidade', 'Instalações Elétricas', 'Segurança do Trabalho'],
        average: 8.1,
        attendance: 92,
        distribution: [
          { label: '8,0 a 10,0', count: 16, pct: 50 },
          { label: '6,0 a 7,9', count: 11, pct: 34 },
          { label: '4,0 a 5,9', count: 4, pct: 13 },
          { label: 'Abaixo de 4,0', count: 1, pct: 3 },
        ],
        monthlyEvolution: [
          { m: 'Ago', avg: 7.4 },
          { m: 'Set', avg: 7.6 },
          { m: 'Out', avg: 7.8 },
          { m: 'Nov', avg: 8.0 },
          { m: 'Dez', avg: 8.1 },
        ],
        activities: [
          {
            id: 'act-e1',
            title: 'Lista de Exercícios — Circuitos Trifásicos',
            subject: 'Fundamentos de Eletricidade',
            due: '05/12/2026',
            status: 'Em andamento',
          },
          {
            id: 'act-e2',
            title: 'Relatório Digital — Diagrama Unifilar',
            subject: 'Instalações Elétricas',
            due: '01/12/2026',
            status: 'Concluída',
          },
        ],
        students: [
          { id: 's-01', name: 'Ana Luísa Ribeiro', reg: '2026.0187', avg: 8.9, att: 96, status: 'Regular' },
          { id: 's-02', name: 'Elisa Nogueira Costa', reg: '2026.0165', avg: 8.1, att: 91, status: 'Regular' },
          { id: 's-03', name: 'Lucas Ferreira Lima', reg: '2026.0209', avg: 6.4, att: 84, status: 'Atenção' },
          { id: 's-04', name: 'Rafael Mendes Souza', reg: '2026.0244', avg: 5.2, att: 71, status: 'Crítico' },
        ],
      },
      {
        id: 't-info-1a',
        name: 'Informática 1A',
        course: 'Técnico em Informática',
        semester: '2026.2',
        subjects: ['Lógica de Programação', 'Banco de Dados', 'Redes de Computadores'],
        average: 7.2,
        attendance: 84,
        distribution: [
          { label: '8,0 a 10,0', count: 11, pct: 37 },
          { label: '6,0 a 7,9', count: 10, pct: 33 },
          { label: '4,0 a 5,9', count: 6, pct: 20 },
          { label: 'Abaixo de 4,0', count: 3, pct: 10 },
        ],
        monthlyEvolution: [
          { m: 'Ago', avg: 6.5 },
          { m: 'Set', avg: 6.8 },
          { m: 'Out', avg: 6.9 },
          { m: 'Nov', avg: 7.1 },
          { m: 'Dez', avg: 7.2 },
        ],
        activities: [
          {
            id: 'act-i1',
            title: 'Modelagem 3FN — Estudo de Caso',
            subject: 'Banco de Dados',
            due: '06/12/2026',
            status: 'Em andamento',
          },
        ],
        students: [
          { id: 's-05', name: 'Daniel Souza Martins', reg: '2026.0302', avg: 5.4, att: 72, status: 'Crítico' },
          { id: 's-06', name: 'Henrique Oliveira Lima', reg: '2026.0348', avg: 6.5, att: 79, status: 'Atenção' },
          { id: 's-07', name: 'Camila Ferreira Dias', reg: '2026.0098', avg: 9.1, att: 98, status: 'Regular' },
          { id: 's-08', name: 'Mateus Gomes Rocha', reg: '2026.0367', avg: 4.8, att: 68, status: 'Crítico' },
        ],
      },
      {
        id: 't-mec-1b',
        name: 'Mecânica 1B',
        course: 'Técnico em Mecânica',
        semester: '2026.2',
        subjects: ['Metrologia Dimensional', 'Desenho Técnico', 'Processos de Usinagem'],
        average: 7.6,
        attendance: 88,
        distribution: [
          { label: '8,0 a 10,0', count: 13, pct: 46 },
          { label: '6,0 a 7,9', count: 9, pct: 32 },
          { label: '4,0 a 5,9', count: 4, pct: 14 },
          { label: 'Abaixo de 4,0', count: 2, pct: 8 },
        ],
        monthlyEvolution: [
          { m: 'Ago', avg: 7.0 },
          { m: 'Set', avg: 7.1 },
          { m: 'Out', avg: 7.3 },
          { m: 'Nov', avg: 7.5 },
          { m: 'Dez', avg: 7.6 },
        ],
        activities: [
          {
            id: 'act-m1',
            title: 'Leitura de Micrômetro — Roteiro Prático',
            subject: 'Metrologia Dimensional',
            due: '04/12/2026',
            status: 'Em andamento',
          },
        ],
        students: [
          { id: 's-09', name: 'Bruno Henrique Alves', reg: '2026.0214', avg: 6.1, att: 82, status: 'Atenção' },
          { id: 's-10', name: 'Felipe Andrade Lima', reg: '2026.0241', avg: 7.4, att: 88, status: 'Regular' },
          { id: 's-11', name: 'Isabela Carvalho', reg: '2026.0112', avg: 8.6, att: 95, status: 'Regular' },
        ],
      },
    ],
    todayActivities: [
      {
        id: 'ta-1',
        className: 'Eletrotécnica 2A',
        subject: 'Fundamentos de Eletricidade',
        title: 'Correção comentada: Circuitos Trifásicos',
        time: '08:00 – 09:40',
        status: 'Em andamento',
      },
      {
        id: 'ta-2',
        className: 'Informática 1A',
        subject: 'Banco de Dados',
        title: 'Prática guiada de Consultas SQL e Views',
        time: '10:00 – 11:40',
        status: 'Prevista',
      },
      {
        id: 'ta-3',
        className: 'Mecânica 1B',
        subject: 'Metrologia Dimensional',
        title: 'Conferência de tolerâncias em paquímetro',
        time: '14:00 – 15:40',
        status: 'Concluída',
      },
    ],
    alerts: [
      {
        id: 'al-1',
        studentName: 'Mateus Gomes Rocha',
        className: 'Informática 1A',
        type: 'Frequência',
        priority: 'Alta',
        detail: 'Frequência acumulada de 68% (abaixo do mínimo de 75%) e média 4,8.',
      },
      {
        id: 'al-2',
        studentName: 'Rafael Mendes Souza',
        className: 'Eletrotécnica 2A',
        type: 'Frequência',
        priority: 'Alta',
        detail: 'Frequência em 71% nas últimas 3 semanas; risco de reprovação por falta.',
      },
      {
        id: 'al-3',
        studentName: 'Daniel Souza Martins',
        className: 'Informática 1A',
        type: 'Desempenho',
        priority: 'Alta',
        detail: 'Queda de média para 5,4 na avaliação de Banco de Dados.',
      },
      {
        id: 'al-4',
        studentName: 'Bruno Henrique Alves',
        className: 'Mecânica 1B',
        type: 'Desempenho',
        priority: 'Média',
        detail: 'Média parcial 6,1 — abaixo da meta institucional de 7,0.',
      },
      {
        id: 'al-5',
        studentName: 'Lucas Ferreira Lima',
        className: 'Eletrotécnica 2A',
        type: 'Desempenho',
        priority: 'Baixa',
        detail: 'Oscilação nas entregas práticas de Fundamentos de Eletricidade.',
      },
    ],
  },
  {
    id: '2026.1',
    label: '2026.1',
    status: 'Encerrado',
    statusKey: 'closed',
    classes: [
      {
        id: 't-eletro-1a-prev',
        name: 'Eletrotécnica 1A',
        course: 'Técnico em Eletrotécnica',
        semester: '2026.1',
        subjects: ['Eletricidade Básica', 'Desenho Elétrico'],
        average: 8.3,
        attendance: 94,
        distribution: [
          { label: '8,0 a 10,0', count: 19, pct: 63 },
          { label: '6,0 a 7,9', count: 9, pct: 30 },
          { label: '4,0 a 5,9', count: 2, pct: 7 },
          { label: 'Abaixo de 4,0', count: 0, pct: 0 },
        ],
        monthlyEvolution: [
          { m: 'Fev', avg: 7.8 },
          { m: 'Mar', avg: 8.0 },
          { m: 'Abr', avg: 8.1 },
          { m: 'Mai', avg: 8.2 },
          { m: 'Jun', avg: 8.3 },
        ],
        activities: [
          {
            id: 'act-p1',
            title: 'Avaliação Final — Circuitos CC',
            subject: 'Eletricidade Básica',
            due: '20/06/2026',
            status: 'Concluída',
          },
        ],
        students: [
          { id: 's-p1', name: 'Ana Luísa Ribeiro', reg: '2026.0187', avg: 8.7, att: 97, status: 'Regular' },
          { id: 's-p2', name: 'Giovana Martins Reis', reg: '2026.0159', avg: 8.2, att: 93, status: 'Regular' },
        ],
      },
      {
        id: 't-adm-2a-prev',
        name: 'Administração 2A',
        course: 'Técnico em Administração',
        semester: '2026.1',
        subjects: ['Gestão de Processos', 'Indicadores Organizacionais'],
        average: 7.9,
        attendance: 91,
        distribution: [
          { label: '8,0 a 10,0', count: 15, pct: 50 },
          { label: '6,0 a 7,9', count: 12, pct: 40 },
          { label: '4,0 a 5,9', count: 3, pct: 10 },
          { label: 'Abaixo de 4,0', count: 0, pct: 0 },
        ],
        monthlyEvolution: [
          { m: 'Fev', avg: 7.3 },
          { m: 'Mar', avg: 7.5 },
          { m: 'Abr', avg: 7.6 },
          { m: 'Mai', avg: 7.8 },
          { m: 'Jun', avg: 7.9 },
        ],
        activities: [],
        students: [
          { id: 's-p3', name: 'Larissa Alves Pinto', reg: '2026.0281', avg: 9.1, att: 96, status: 'Regular' },
          { id: 's-p4', name: 'João Victor Mendes', reg: '2026.0183', avg: 6.7, att: 86, status: 'Atenção' },
        ],
      },
    ],
    todayActivities: [],
    alerts: [],
  },
  {
    id: '2027.1',
    label: '2027.1',
    status: 'Futuro',
    statusKey: 'future',
    classes: [],
    todayActivities: [],
    alerts: [],
  },
];

export const initialTeacherSentNotices = [
  {
    id: 'n-1',
    date: '02/12/2026 · 14:20',
    recipient: 'Mateus Gomes Rocha (Informática 1A)',
    subject: 'Plano de reposição de faltas',
    status: 'Enviado',
  },
  {
    id: 'n-2',
    date: '01/12/2026 · 09:45',
    recipient: 'Turma inteira · Eletrotécnica 2A',
    subject: 'Lembrete de entrega: Circuitos Trifásicos',
    status: 'Enviado',
  },
];

export function getTeacherSemesterById(semesterId) {
  return teacherDemoSemesters.find((s) => s.id === semesterId) || teacherDemoSemesters[0];
}

export function summarizeTeacherSemester(semester) {
  const classes = semester?.classes || [];
  const allStudents = classes.flatMap((c) =>
    c.students.map((s) => ({ ...s, classId: c.id, className: c.name })),
  );
  const avg = classes.length
    ? Number((classes.reduce((acc, c) => acc + c.average, 0) / classes.length).toFixed(1))
    : null;
  const att = classes.length
    ? Math.round(classes.reduce((acc, c) => acc + c.attendance, 0) / classes.length)
    : null;
  const attentionCount = allStudents.filter((s) => s.status !== 'Regular').length;
  const criticalCount = allStudents.filter((s) => s.status === 'Crítico').length;

  return {
    classCount: classes.length,
    studentCount: allStudents.length,
    avg,
    att,
    attentionCount,
    criticalCount,
    allStudents,
  };
}
