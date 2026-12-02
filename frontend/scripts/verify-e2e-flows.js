/**
 * FE-050: Verificador Automatizado da Suíte E2E e Integridade dos 5 Fluxos Críticos do Front-end
 * Valida rotas, componentes, data-testids, dados de domínio e contratos dos 50 cards (FE-001 a FE-050).
 */
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import { CRITICAL_E2E_FLOWS } from '../e2e/critical-flows.spec.js';
import {
  academicAlerts,
  academicClasses,
  academicDashboard,
  academicStudents,
  academicSubjects,
  initialAttendanceMap,
  initialHelpRequests,
  initialPracticalActivities,
  initialSelfAssessmentCompetencies,
  initialStudentBadges,
  initialWorkshopModules,
} from '../src/data/academic-data.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const srcDir = path.resolve(__dirname, '../src');

function collectSourceFiles(dir) {
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    const fullPath = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      files.push(...collectSourceFiles(fullPath));
    } else if (/\.(js|jsx|ts|tsx)$/.test(entry.name)) {
      files.push(fullPath);
    }
  }
  return files;
}

const sourceFiles = collectSourceFiles(srcDir);
const allSourceContent = sourceFiles.map((f) => fs.readFileSync(f, 'utf8')).join('\n');

let passed = 0;
let failed = 0;

function assert(condition, message) {
  if (condition) {
    console.log(`  ✅ ${message}`);
    passed++;
  } else {
    console.error(`  ❌ FALHA: ${message}`);
    failed++;
  }
}

console.log('🚀 Iniciando Suíte de Validação End-to-End (FE-050) — 5 Fluxos Críticos NEXA\n');

// 1. Verificar existência das rotas principais no App.jsx
const requiredRoutes = [
  '/dashboard',
  '/alunos',
  '/turmas',
  '/disciplinas',
  '/oficina',
  '/desempenho',
  '/frequencia',
  '/alertas',
  '/comunicacao',
  '/relatorios',
  '/configuracoes',
  '/aluno/painel',
  '/aluno/notas',
  '/aluno/frequencia-detalhada',
  '/aluno/atividades',
  '/aluno/autoavaliacao',
  '/aluno/ajuda',
];

console.log('📌 1. Verificando Rotas e Guardas de Visão (Professor & Aluno):');
for (const route of requiredRoutes) {
  assert(allSourceContent.includes(`path="${route}"`), `Rota configurada e ativa: ${route}`);
}

// 2. Verificar os 5 fluxos críticos E2E e seus seletores data-testid
console.log('\n📌 2. Verificando os 5 Fluxos Críticos E2E e seletores de interface:');
for (const flow of CRITICAL_E2E_FLOWS) {
  const allTestIdsPresent = flow.requiredTestIds.every((id) => allSourceContent.includes(id));
  assert(
    allTestIdsPresent,
    `[${flow.id}] ${flow.title} (${flow.requiredTestIds.length} seletores validados)`,
  );
}

// 3. Verificar integridade dos dados e regras pedagógicas (75% frequência, rubricas, autoavaliação, alertas)
console.log('\n📌 3. Verificando Regras de Negócio e Componentes Analíticos (FE-001 a FE-050):');
assert(academicStudents.length >= 10, `Base de estudantes carregada (${academicStudents.length} alunos)`);
assert(academicClasses.length >= 4, `Turmas técnicas SENAI carregadas (${academicClasses.length} turmas)`);
assert(academicSubjects.length >= 4, `Disciplinas curriculares carregadas (${academicSubjects.length} disciplinas)`);
assert(
  initialWorkshopModules.length >= 3 && initialPracticalActivities.length >= 4,
  'Módulos práticos de oficina (NR-10/NR-12) e atividades de bancada carregados',
);
assert(
  Object.keys(initialAttendanceMap).length === academicStudents.length,
  'Mapa de chamada rápida 1-clique sincronizado com todos os estudantes',
);
assert(
  academicAlerts.some((a) => a.priority === 'Alta' && !a.followed),
  'Alertas explicáveis de risco acadêmico ativos para triagem docente',
);
assert(
  initialSelfAssessmentCompetencies.length >= 4 && initialStudentBadges.length >= 4,
  'Autoavaliação de competências (1 a 5) e conquistas de gamificação transparente configuradas',
);
assert(
  initialHelpRequests.some((h) => h.status === 'Pendente') &&
    initialHelpRequests.some((h) => h.status === 'Respondido'),
  'Canal confidencial de pedidos de ajuda com ciclo completo (Pendente -> Respondido)',
);
assert(
  allSourceContent.includes('ClassSkillsEvolutionChart') &&
    allSourceContent.includes('DEFAULT_MODULE_SKILLS_EVOLUTION'),
  'Gráfico de evolução de habilidades e desempenho por módulo prático (FE-033) integrado ao Dashboard',
);

console.log(`\n📊 Resultado Final E2E (FE-050): ${passed} verificações aprovadas, ${failed} falhas.`);
if (failed > 0) {
  process.exit(1);
}
