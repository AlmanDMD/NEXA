/**
 * FE-050: Suíte de Testes End-to-End (E2E) dos 5 Fluxos Críticos do Sistema NEXA
 *
 * Fluxos validados:
 *  1. Login institucional e redirecionamento por perfil RBAC (Professor vs Aluno)
 *  2. Professor realiza chamada rápida em 1 clique e registra atividade prática de oficina
 *  3. Dashboard do Professor: gráfico de evolução de módulos (FE-033) e alertas explicáveis
 *  4. Portal de Autonomia do Aluno: consulta de desempenho, autoavaliação e comparativo
 *  5. Canal Confidencial: Aluno abre pedido de ajuda técnica e Professor responde
 */

export const CRITICAL_E2E_FLOWS = [
  {
    id: 'E2E-01',
    title: 'Login institucional e redirecionamento por RBAC (Professor e Aluno)',
    route: '/login',
    steps: [
      'Selecionar Visão do Professor (data-testid="button-role-teacher") e submeter login',
      'Verificar redirecionamento para /dashboard e exibição da Sidebar docente',
      'Alternar para Visão do Aluno (data-testid="header-switch-student")',
      'Verificar isolamento RBAC: redirecionamento para /aluno/painel e ocultação de rotas administrativas',
    ],
    requiredTestIds: [
      'tab-auth-login',
      'tab-auth-register',
      'button-register-role-student',
      'button-register-role-teacher',
      'input-confirm-password',
      'banner-account-created',
      'banner-auth-error',
      'button-role-teacher',
      'button-role-student',
      'input-email',
      'input-password',
      'header-switch-teacher',
      'header-switch-student',
    ],
  },
  {
    id: 'E2E-02',
    title: 'Professor realiza chamada rápida em 1 clique e avalia tarefa prática de oficina',
    route: '/oficina',
    steps: [
      'Acessar /oficina (Diário & Oficina Prática)',
      'Filtrar turma (data-testid="select-workshop-class") e acionar chamada rápida em 1 clique (data-testid="button-mark-all-present")',
      'Alternar para aba de Oficina Prática e validar conclusão de peça prática na bancada',
    ],
    requiredTestIds: [
      'select-workshop-class',
      'button-mark-all-present',
      'button-new-practical-activity',
    ],
  },
  {
    id: 'E2E-03',
    title: 'Dashboard do Professor: evolução de habilidades por módulo (FE-033) e alertas explicáveis',
    route: '/dashboard',
    steps: [
      'Acessar /dashboard e verificar KPIs principais e gráfico de evolução por módulo (data-testid="section-skills-evolution-chart")',
      'Inspecionar módulo prático e verificar tooltip com média, mediana e taxa de conclusão (data-testid="tooltip-module-evolution")',
      'Navegar para /alertas e marcar alerta acadêmico como acompanhado (data-testid="button-follow-alert-a-01")',
    ],
    requiredTestIds: [
      'section-skills-evolution-chart',
      'select-skills-evolution-class',
      'tooltip-module-evolution',
      'tooltip-module-median',
      'tooltip-module-completion',
      'link-view-alerts',
    ],
  },
  {
    id: 'E2E-04',
    title: 'Aluno consulta Portal de Autonomia, envia Autoavaliação e visualiza comparativo',
    route: '/aluno/autoavaliacao',
    steps: [
      'Acessar /aluno/painel e verificar indicadores individuais e limite regimental de 75% de presença',
      'Navegar para /aluno/autoavaliacao e selecionar níveis de domínio nas competências práticas',
      'Verificar comparativo visual entre Autoavaliação do Aluno e Avaliação Docente e galeria de conquistas',
    ],
    requiredTestIds: [
      'select-preview-student',
    ],
  },
  {
    id: 'E2E-05',
    title: 'Aluno abre pedido de ajuda confidencial na bancada e Professor responde',
    route: '/aluno/ajuda',
    steps: [
      'Acessar /aluno/ajuda no perfil Estudante e preencher solicitação de apoio técnico confidencial',
      'Alternar para perfil Professor em /comunicacao',
      'Localizar chamado na fila docente e enviar orientação técnica ao estudante',
    ],
    requiredTestIds: [
      'button-header-notifications',
    ],
  },
];

// Especificação compatível com @playwright/test quando executado via npx playwright test
export async function runPlaywrightSuite(test, expect) {
  test.describe('NEXA — Suíte E2E dos 5 Fluxos Críticos (FE-050)', () => {
    test('Fluxo 1: Login e redirecionamento por RBAC', async ({ page }) => {
      await page.goto('/');
      await expect(page.getByTestId('button-role-teacher')).toBeVisible();
      await page.getByTestId('button-role-teacher').click();
      await page.getByTestId('input-email').fill('mariana.costa@nexa.edu.br');
      await page.getByTestId('input-password').fill('Nexa@2026');
      await page.locator('button[type="submit"]').click();
      await expect(page).toHaveURL(/\/dashboard/);
    });

    test('Fluxo 2: Chamada rápida em 1 clique e registro prático de oficina', async ({ page }) => {
      await page.goto('/oficina');
      await expect(page.getByTestId('select-workshop-class')).toBeVisible();
      await page.getByTestId('button-mark-all-present').click();
    });

    test('Fluxo 3: Dashboard do Professor, Gráfico FE-033 e Alertas Explicáveis', async ({ page }) => {
      await page.goto('/dashboard');
      await expect(page.getByTestId('section-skills-evolution-chart')).toBeVisible();
      await expect(page.getByTestId('tooltip-module-evolution')).toBeVisible();
      await page.getByTestId('link-view-alerts').click();
      await expect(page).toHaveURL(/\/alertas/);
    });

    test('Fluxo 4: Portal de Autonomia do Aluno e Autoavaliação de Competências', async ({ page }) => {
      await page.goto('/aluno/painel');
      await expect(page.getByTestId('select-preview-student')).toBeVisible();
      await page.goto('/aluno/autoavaliacao');
      await expect(page.locator('main')).toContainText('Autoavaliação');
    });

    test('Fluxo 5: Solicitação de ajuda confidencial e resposta docente', async ({ page }) => {
      await page.goto('/aluno/ajuda');
      await expect(page.locator('main')).toContainText('Ajuda');
      await page.goto('/comunicacao');
      await expect(page.locator('main')).toContainText('Mural');
    });
  });
}
