import React, { useEffect, useState } from 'react';
import {
  Bell,
  CheckCircle2,
  ChevronDown,
  CircleHelp,
  ClipboardList,
  FileBarChart,
  FileText,
  GraduationCap,
  LayoutDashboard,
  LogOut,
  Menu,
  MessageSquare,
  PanelLeftClose,
  PanelLeftOpen,
  Settings,
  Users,
  X,
} from './lib/icons';
import { Link, Route, Router as WouterRouter, Switch, useLocation } from './lib/router';
import { AcademicDataProvider, useAcademicQueries } from './context/AcademicContext';
import { cx, NotFound } from './components/ui-primitives';
import { AccessibilityController } from './components/layout/AccessibilitySkipLink';
import { getTeacherSemesterById, teacherDemoSemesters } from './data/teacher-demo-data';
import {
  Login,
  ReportsPage,
  SettingsPage,
  StudentDetail,
} from './pages/replit-pages';
import { TeacherCommunicationPage } from './pages/teacher-extra-pages';
import {
  TeacherAlertsPage,
  TeacherClassActivitiesPage,
  TeacherClassDetailPage,
  TeacherClassesPage,
  TeacherDashboardPage,
  TeacherGradesPage,
  TeacherRollCallPage,
  TeacherStudentsPage,
} from './pages/teacher-portal-pages';
import {
  StudentDashboardPage,
  StudentDetailedAttendancePage,
  StudentGradesReportPage,
  StudentOnlineActivitiesPage,
  StudentSelfAssessmentPage,
  StudentSupportPage,
} from './pages/student-pages';

function RedirectRoute({ to }) {
  const [, setLocation] = useLocation();
  useEffect(() => {
    setLocation(to);
  }, [to, setLocation]);
  return null;
}

const teacherNavGroups = [
  {
    label: 'Visão geral',
    items: [{ href: '/dashboard', label: 'Dashboard', icon: LayoutDashboard }],
  },
  {
    label: 'Acompanhamento',
    items: [
      { href: '/alunos', label: 'Alunos', icon: Users },
      { href: '/turmas', label: 'Turmas', icon: GraduationCap },
      { href: '/atividades-aula', label: 'Atividades em Aula', icon: ClipboardList },
      { href: '/chamada', label: 'Chamada', icon: CheckCircle2 },
      { href: '/notas', label: 'Notas', icon: FileText },
    ],
  },
  {
    label: 'Gestão & Suporte',
    items: [
      { href: '/alertas', label: 'Alertas', icon: Bell, badge: 'alerts' },
      { href: '/comunicacao', label: 'Mural & Ajuda', icon: MessageSquare, badge: 'help' },
      { href: '/relatorios', label: 'Relatórios', icon: FileBarChart },
    ],
  },
];

const studentNavGroups = [
  {
    label: 'Portal do Aluno',
    items: [
      { href: '/aluno/painel', label: 'Meu Desempenho', icon: LayoutDashboard },
      { href: '/aluno/notas', label: 'Notas & Boletim', icon: FileText },
      { href: '/aluno/atividades', label: 'Atividades Online', icon: ClipboardList },
      { href: '/aluno/autoavaliacao', label: 'Autoavaliação', icon: CheckCircle2 },
      { href: '/aluno/ajuda', label: 'Mural & Pedir Ajuda', icon: CircleHelp },
    ],
  },
];

function Sidebar({ open, onClose, collapsed, onCollapse }) {
  const [location, setLocation] = useLocation();
  const { role, authenticatedUser, logout, teacherProfile, selectedSemesterId, helpRequests } =
    useAcademicQueries();

  const navGroups = role === 'student' ? studentNavGroups : teacherNavGroups;
  const currentSemester = getTeacherSemesterById(selectedSemesterId);
  const openAlertsCount = (currentSemester?.alerts || []).length;
  const pendingHelpCount = (helpRequests || []).filter((h) => h.status === 'Pendente').length;

  const studentFullName =
    authenticatedUser?.role === 'student' && authenticatedUser?.fullName?.trim()
      ? authenticatedUser.fullName.trim()
      : 'Aluno';
  const studentClassLabel =
    authenticatedUser?.role === 'student' && authenticatedUser?.className?.trim()
      ? authenticatedUser.className.trim()
      : 'Turma não informada';
  const teacherName =
    (authenticatedUser?.role === 'teacher' && authenticatedUser?.fullName?.trim()) ||
    teacherProfile?.name ||
    'Professor';

  const userName = role === 'student' ? studentFullName : teacherName;
  const userInitials = userName
    .split(' ')
    .filter(Boolean)
    .map((n) => n[0])
    .slice(0, 2)
    .join('')
    .toUpperCase();
  const userSubtitle =
    role === 'student' ? studentClassLabel : 'Professor · NEXA';

  return (
    <>
      <div
        onClick={onClose}
        className={cx(
          'fixed inset-0 z-30 bg-[#150a29]/40 backdrop-blur-sm transition-opacity lg:hidden',
          open ? 'opacity-100' : 'pointer-events-none opacity-0',
        )}
      />
      <aside
        className={cx(
          'fixed inset-y-0 left-0 z-40 flex w-[260px] flex-col bg-gradient-to-b from-[#1b0f36] via-[#2b1557] to-[#150a29] text-white shadow-xl transition-transform duration-300 lg:translate-x-0',
          open ? 'translate-x-0' : '-translate-x-full',
          collapsed && 'lg:w-[76px]',
        )}
      >
        <div
          className={cx(
            'flex h-[88px] items-center border-b border-white/10 px-5',
            collapsed && 'lg:justify-center lg:px-0',
          )}
        >
          <div className="flex items-center gap-3 overflow-hidden">
            <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-violet-300/20 bg-white/[0.08] shadow-[0_5px_18px_rgba(109,40,217,.35)]">
              <img src="/favicon.svg" alt="Logo NEXA" className="h-6 w-6 object-contain" />
            </span>
            {!collapsed && (
              <div className="min-w-0">
                <p className="font-[var(--app-font-serif)] text-[15px] font-bold tracking-tight">
                  Monitoramento
                </p>
                <p className="text-[10px] font-semibold uppercase tracking-[.14em] text-violet-200/75">
                  Acadêmico · NEXA
                </p>
              </div>
            )}
          </div>
          <button
            onClick={onClose}
            className="ml-auto rounded-lg p-2 text-violet-200 hover:bg-white/10 lg:hidden"
            data-testid="button-close-sidebar"
          >
            <X size={18} />
          </button>
        </div>

        <div className="flex-1 overflow-y-auto px-3 py-6 scrollbar-thin">
          <div
            className="mb-5 rounded-xl border border-violet-300/15 bg-white/[.06] p-3"
            data-testid="sidebar-user-identity"
          >
            <div className={cx('flex items-center gap-3', collapsed && 'lg:justify-center')}>
              <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-violet-100 text-xs font-bold text-violet-900">
                {userInitials}
              </span>
              {!collapsed && (
                <div className="min-w-0">
                  <p className="truncate text-xs font-bold text-white" data-testid="sidebar-user-name">
                    {userName}
                  </p>
                  <p className="truncate pt-0.5 text-[10px] text-violet-200/80" data-testid="sidebar-user-subtitle">
                    {userSubtitle}
                  </p>
                </div>
              )}
            </div>
          </div>

          {navGroups.map((group) => (
            <div key={group.label} className="mb-6">
              <p
                className={cx(
                  'mb-2 px-3 text-[10px] font-bold uppercase tracking-[.15em] text-violet-200/60',
                  collapsed && 'lg:hidden',
                )}
              >
                {group.label}
              </p>
              {group.items.map((item) => {
                const active =
                  location === item.href ||
                  (item.href === '/alunos' && location.startsWith('/alunos/')) ||
                  (item.href === '/turmas' && location.startsWith('/turmas/')) ||
                  (item.href === '/aluno/notas' && location === '/aluno/frequencia-detalhada');
                const badgeCount =
                  item.badge === 'alerts'
                    ? openAlertsCount
                    : item.badge === 'help'
                      ? pendingHelpCount
                      : 0;
                return (
                  <Link
                    href={item.href}
                    onClick={onClose}
                    key={item.href}
                    className={cx(
                      'mb-1 flex items-center gap-3 rounded-xl px-3 py-2.5 text-[13px] font-semibold transition-colors',
                      active
                        ? 'bg-[#6d28d9] text-white shadow-[0_4px_14px_rgba(109,40,217,.4)]'
                        : 'text-violet-100/80 hover:bg-white/[.08] hover:text-white',
                      collapsed && 'lg:justify-center lg:px-0',
                    )}
                    data-testid={`link-nav-${item.label.toLowerCase().replaceAll(' ', '-')}`}
                  >
                    <item.icon size={17} strokeWidth={active ? 2.4 : 1.8} />
                    {!collapsed && <span className="truncate">{item.label}</span>}
                    {badgeCount > 0 && !collapsed && (
                      <span className="ml-auto rounded-md bg-red-400/20 px-1.5 py-0.5 text-[10px] font-bold text-red-200">
                        {badgeCount}
                      </span>
                    )}
                  </Link>
                );
              })}
            </div>
          ))}
        </div>

        <div className="border-t border-white/10 p-3 space-y-1">
          {role === 'teacher' && (
            <Link
              href="/configuracoes"
              onClick={onClose}
              className={cx(
                'flex items-center gap-3 rounded-xl px-3 py-2.5 text-[13px] font-semibold transition-colors',
                location === '/configuracoes'
                  ? 'bg-[#6d28d9] text-white shadow-sm'
                  : 'text-violet-100/80 hover:bg-white/[.08] hover:text-white',
                collapsed && 'lg:justify-center lg:px-0',
              )}
              data-testid="link-nav-configuracoes"
            >
              <Settings size={17} />
              {!collapsed && 'Configurações'}
            </Link>
          )}
          <button
            type="button"
            onClick={() => {
              onClose();
              logout();
              setLocation('/');
            }}
            className={cx(
              'flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-[13px] font-semibold text-violet-100/80 hover:bg-white/[.08] hover:text-white cursor-pointer',
              collapsed && 'lg:justify-center lg:px-0',
            )}
            data-testid="button-logout-sidebar"
          >
            <LogOut size={17} />
            {!collapsed && 'Sair / Tela de Login'}
          </button>
          <button
            type="button"
            onClick={onCollapse}
            className="hidden w-full items-center gap-3 rounded-xl px-3 py-2.5 text-[13px] font-semibold text-violet-200/70 hover:bg-white/[.08] hover:text-white lg:flex cursor-pointer"
            data-testid="button-collapse-sidebar"
          >
            {collapsed ? <PanelLeftOpen size={17} /> : <PanelLeftClose size={17} />}
            {!collapsed && 'Recolher menu'}
          </button>
        </div>
      </aside>
    </>
  );
}

function AppShell() {
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [collapsed, setCollapsed] = useState(false);
  const [location, setLocation] = useLocation();
  const { role, authenticatedUser, teacherProfile, selectedSemesterId, setSelectedSemesterId } =
    useAcademicQueries();

  const allNavItems = [...teacherNavGroups, ...studentNavGroups].flatMap((group) => group.items);
  const current = allNavItems.find(
    (item) =>
      item.href === location || (item.href === '/alunos' && location.startsWith('/alunos/')),
  );

  const studentFullName =
    authenticatedUser?.role === 'student' && authenticatedUser?.fullName?.trim()
      ? authenticatedUser.fullName.trim()
      : 'Aluno';
  const studentClassLabel =
    authenticatedUser?.role === 'student' && authenticatedUser?.className?.trim()
      ? authenticatedUser.className.trim()
      : 'Turma não informada';
  const teacherName =
    (authenticatedUser?.role === 'teacher' && authenticatedUser?.fullName?.trim()) ||
    teacherProfile?.name ||
    'Professor';

  const userName = role === 'student' ? studentFullName : teacherName;
  const userInitials = userName
    .split(' ')
    .filter(Boolean)
    .map((n) => n[0])
    .slice(0, 2)
    .join('')
    .toUpperCase();
  const userRoleLabel = role === 'student' ? studentClassLabel : 'Professor · NEXA';

  return (
    <div className="min-h-[100dvh] bg-[#f8f6fc]">
      <AccessibilityController role={role} />
      <Sidebar
        open={sidebarOpen}
        onClose={() => setSidebarOpen(false)}
        collapsed={collapsed}
        onCollapse={() => setCollapsed(!collapsed)}
      />
      <div
        className={cx(
          'min-h-[100dvh] transition-[padding] duration-300 lg:pl-[260px]',
          collapsed && 'lg:pl-[76px]',
        )}
      >
        <header className="sticky top-0 z-20 flex h-[72px] items-center justify-between border-b border-violet-200/70 bg-[#f8f6fc]/90 px-4 backdrop-blur-md md:px-8">
          <div className="flex items-center gap-3">
            <button
              onClick={() => setSidebarOpen(true)}
              className="rounded-xl p-2 text-slate-600 hover:bg-white lg:hidden"
              data-testid="button-open-sidebar"
            >
              <Menu size={20} />
            </button>
            <div className="hidden items-center gap-2 text-xs text-slate-500 sm:flex">
              <span>Monitoramento acadêmico</span>
              <span>/</span>
              <strong className="font-semibold text-violet-900">
                {current?.label ||
                  (location === '/aluno/frequencia-detalhada'
                    ? 'Frequência Detalhada'
                    : location.startsWith('/turmas/')
                      ? 'Detalhes da Turma'
                      : location.startsWith('/alunos/')
                        ? 'Perfil do aluno'
                        : location === '/configuracoes'
                          ? 'Configurações'
                          : 'Página')}
              </strong>
            </div>
          </div>

          <div className="flex items-center gap-2.5">
            {role === 'teacher' && (
              <div className="flex items-center gap-2 rounded-xl border border-violet-200 bg-white px-2.5 py-1.5">
                <span className="hidden text-[10px] font-bold uppercase tracking-wider text-violet-700 sm:inline">
                  Semestre
                </span>
                <select
                  value={selectedSemesterId}
                  onChange={(e) => setSelectedSemesterId(e.target.value)}
                  className="bg-transparent text-xs font-bold text-slate-800 outline-none cursor-pointer"
                  aria-label="Selecionar semestre letivo"
                  data-testid="select-global-semester"
                >
                  {teacherDemoSemesters.map((s) => (
                    <option key={s.id} value={s.id}>
                      {s.label} · {s.status}
                    </option>
                  ))}
                </select>
              </div>
            )}
            <button
              onClick={() =>
                setLocation(role === 'student' ? '/aluno/ajuda' : '/alertas')
              }
              className="relative rounded-xl p-2.5 text-slate-500 hover:bg-white hover:text-violet-700 cursor-pointer"
              data-testid="button-header-notifications"
            >
              <Bell size={18} />
              <span className="absolute right-2 top-2 h-1.5 w-1.5 rounded-full bg-red-500 ring-2 ring-[#f8f6fc]" />
            </button>

            <div className="hidden h-7 w-px bg-violet-200/80 sm:block" />

            <button
              onClick={() =>
                setLocation(role === 'student' ? '/aluno/painel' : '/configuracoes')
              }
              className="flex items-center gap-2 rounded-xl p-1.5 pr-2 hover:bg-white cursor-pointer"
              data-testid="button-header-profile"
            >
              <span className="flex h-8 w-8 items-center justify-center rounded-full bg-violet-100 text-[11px] font-bold text-violet-800">
                {userInitials}
              </span>
              <span className="hidden text-left sm:block">
                <strong className="block text-xs text-slate-800">{userName}</strong>
                <small className="text-[10px] text-slate-500">{userRoleLabel}</small>
              </span>
              <ChevronDown size={14} className="hidden text-slate-400 sm:block" />
            </button>
          </div>
        </header>

        <div id="conteudo-principal" tabIndex={-1} className="mx-auto max-w-[1500px] px-4 py-7 md:px-8 md:py-9 outline-none">
          {role === 'student' && !location.startsWith('/aluno/') ? (
            <RedirectRoute to="/aluno/painel" />
          ) : role === 'teacher' && location.startsWith('/aluno/') ? (
            <RedirectRoute to="/dashboard" />
          ) : (
            <Switch>
              {/* Visão do Professor (Protótipo aprovado integrado) */}
              <Route path="/dashboard" component={TeacherDashboardPage} />
              <Route path="/alunos/:id" component={StudentDetail} />
              <Route path="/alunos" component={TeacherStudentsPage} />
              <Route path="/turmas/:id" component={TeacherClassDetailPage} />
              <Route path="/turmas" component={TeacherClassesPage} />
              <Route path="/atividades-aula" component={TeacherClassActivitiesPage} />
              <Route path="/chamada" component={TeacherRollCallPage} />
              <Route path="/notas" component={TeacherGradesPage} />
              <Route path="/alertas" component={TeacherAlertsPage} />
              <Route path="/comunicacao" component={TeacherCommunicationPage} />
              <Route path="/relatorios" component={ReportsPage} />
              <Route path="/configuracoes" component={SettingsPage} />

              {/* Redirecionamento seguro de rotas legadas removidas/renomeadas (sem 404 confuso) */}
              <Route path="/disciplinas" component={() => <RedirectRoute to="/turmas" />} />
              <Route path="/desempenho" component={() => <RedirectRoute to="/turmas" />} />
              <Route path="/oficina" component={() => <RedirectRoute to="/atividades-aula" />} />
              <Route path="/frequencia" component={() => <RedirectRoute to="/chamada" />} />

              {/* Visão do Aluno */}
              <Route path="/aluno/painel" component={StudentDashboardPage} />
              <Route path="/aluno/notas" component={StudentGradesReportPage} />
              <Route path="/aluno/frequencia-detalhada" component={StudentDetailedAttendancePage} />
              <Route path="/aluno/atividades" component={StudentOnlineActivitiesPage} />
              <Route path="/aluno/autoavaliacao" component={StudentSelfAssessmentPage} />
              <Route path="/aluno/ajuda" component={StudentSupportPage} />

              <Route component={NotFound} />
            </Switch>
          )}
        </div>
      </div>
    </div>
  );
}

function AppContent() {
  const [location] = useLocation();
  if (location === '/' || location === '/login') {
    return <Login />;
  }
  return <AppShell />;
}

export default function App() {
  return (
    <AcademicDataProvider>
      <WouterRouter>
        <AppContent />
      </WouterRouter>
    </AcademicDataProvider>
  );
}
