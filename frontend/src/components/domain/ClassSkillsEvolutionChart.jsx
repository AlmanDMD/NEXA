import React, { useState } from 'react';
import { BarChart3, CheckCircle2, Sparkles, TrendingUp } from '../../lib/icons';
import { cx, fmt } from '../ui-primitives';

export const DEFAULT_MODULE_SKILLS_EVOLUTION = [
  {
    id: 'mod-desenho',
    moduleName: 'Desenho Técnico',
    shortName: 'Desenho Téc.',
    className: 'Mecânica 1B',
    average: 8.2,
    median: 8.4,
    completionRate: 94,
    skillMastery: 86,
    attendanceRate: 93,
    highlight: 'Leitura de vistas ortogonais e cotagem ISO',
  },
  {
    id: 'mod-metrologia',
    moduleName: 'Metrologia Dimensional',
    shortName: 'Metrologia',
    className: 'Mecânica 1B',
    average: 7.4,
    median: 7.5,
    completionRate: 88,
    skillMastery: 78,
    attendanceRate: 89,
    highlight: 'Aferição com paquímetro milesimal e micrômetro',
  },
  {
    id: 'mod-tornearia',
    moduleName: 'Tornearia & Usinagem',
    shortName: 'Tornearia',
    className: 'Mecânica 1B',
    average: 6.9,
    median: 7.0,
    completionRate: 82,
    skillMastery: 74,
    attendanceRate: 86,
    highlight: 'Tolerância dimensional (±0,02 mm) e segurança NR-12',
  },
  {
    id: 'mod-comandos',
    moduleName: 'Comandos Elétricos',
    shortName: 'Comandos Elét.',
    className: 'Eletrotécnica 2A',
    average: 8.5,
    median: 8.6,
    completionRate: 96,
    skillMastery: 91,
    attendanceRate: 95,
    highlight: 'Partida direta/reversão e normas de proteção NR-10',
  },
  {
    id: 'mod-algoritmos',
    moduleName: 'Bancada de Algoritmos',
    shortName: 'Algoritmos',
    className: 'Informática 1A',
    average: 6.7,
    median: 6.8,
    completionRate: 80,
    skillMastery: 72,
    attendanceRate: 84,
    highlight: 'Estruturas de repetição e depuração de casos de teste',
  },
];

/**
 * FE-033: Gráfico de Evolução de Habilidades e Desempenho da Turma
 * Exibe comparativo visual interativo entre módulos práticos SENAI com tooltips de
 * média, mediana, taxa de conclusão e domínio de competências.
 */
export function ClassSkillsEvolutionChart({ modules = DEFAULT_MODULE_SKILLS_EVOLUTION }) {
  const [selectedClass, setSelectedClass] = useState('Todas as turmas');
  const [activeModuleId, setActiveModuleId] = useState(modules[0]?.id ?? null);

  const classOptions = ['Todas as turmas', ...Array.from(new Set(modules.map((m) => m.className)))];
  const visibleModules =
    selectedClass === 'Todas as turmas'
      ? modules
      : modules.filter((m) => m.className === selectedClass);

  const activeModule =
    visibleModules.find((m) => m.id === activeModuleId) || visibleModules[0] || modules[0];

  return (
    <section
      aria-labelledby="heading-skills-evolution"
      className="mt-5 rounded-2xl border border-slate-200/80 bg-white p-5 shadow-[0_2px_8px_rgba(34,64,99,.035)]"
      data-testid="section-skills-evolution-chart"
    >
      <div className="mb-5 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <div className="flex items-center gap-2">
            <span className="rounded-lg bg-sky-50 p-1.5 text-sky-700">
              <BarChart3 size={16} />
            </span>
            <h2
              id="heading-skills-evolution"
              className="font-[var(--app-font-serif)] text-lg font-bold text-slate-800"
            >
              Evolução de habilidades e desempenho por módulo prático
            </h2>
          </div>
          <p className="mt-1 text-xs text-slate-500">
            Comparativo entre média, mediana, taxa de conclusão de oficina e domínio técnico das turmas SENAI
          </p>
        </div>

        <div className="flex items-center gap-2">
          <label htmlFor="select-skills-evolution-class" className="sr-only">
            Filtrar evolução por turma
          </label>
          <select
            id="select-skills-evolution-class"
            value={selectedClass}
            onChange={(e) => {
              const nextClass = e.target.value;
              setSelectedClass(nextClass);
              const firstMatch =
                nextClass === 'Todas as turmas'
                  ? modules[0]
                  : modules.find((m) => m.className === nextClass);
              if (firstMatch) setActiveModuleId(firstMatch.id);
            }}
            className="h-9 rounded-xl border border-slate-200 bg-slate-50/70 px-3 text-xs font-semibold text-slate-700 outline-none focus:border-sky-600"
            data-testid="select-skills-evolution-class"
          >
            {classOptions.map((option) => (
              <option key={option} value={option}>
                {option}
              </option>
            ))}
          </select>
        </div>
      </div>

      <div className="grid gap-5 xl:grid-cols-[1.45fr_1fr]">
        {/* Gráfico SVG / Barras Comparativas Responsivo */}
        <div className="rounded-xl border border-slate-100 bg-slate-50/50 p-4">
          <div
            role="list"
            aria-label="Gráfico comparativo de módulos práticos"
            className="grid grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-5"
          >
            {visibleModules.map((mod) => {
              const isSelected = activeModule?.id === mod.id;
              const avgHeightPercent = Math.round((mod.average / 10) * 100);
              const masteryHeightPercent = mod.skillMastery;

              return (
                <button
                  key={mod.id}
                  type="button"
                  role="listitem"
                  onMouseEnter={() => setActiveModuleId(mod.id)}
                  onFocus={() => setActiveModuleId(mod.id)}
                  onClick={() => setActiveModuleId(mod.id)}
                  aria-pressed={isSelected}
                  className={cx(
                    'group flex flex-col justify-between rounded-xl border p-3 text-left transition-all cursor-pointer outline-none focus:ring-2 focus:ring-sky-500',
                    isSelected
                      ? 'border-sky-400 bg-white shadow-sm'
                      : 'border-transparent bg-white/60 hover:border-slate-200 hover:bg-white',
                  )}
                  data-testid={`bar-module-${mod.id}`}
                >
                  <div className="flex items-center justify-between text-[11px] font-bold text-slate-700">
                    <span>{fmt(mod.average)}</span>
                    <span className="rounded bg-emerald-50 px-1.5 py-0.5 text-[10px] font-bold text-emerald-700">
                      {mod.completionRate}%
                    </span>
                  </div>

                  <div className="my-3 flex h-28 items-end justify-center gap-2 border-b border-slate-200 pb-1">
                    <div className="flex h-full w-5 flex-col justify-end">
                      <div
                        className="w-full rounded-t-md bg-[#214d75] transition-all duration-300 group-hover:bg-[#1889a0]"
                        style={{ height: `${avgHeightPercent}%` }}
                        title={`Média: ${fmt(mod.average)}`}
                      />
                    </div>
                    <div className="flex h-full w-5 flex-col justify-end">
                      <div
                        className="w-full rounded-t-md bg-[#3da58d] transition-all duration-300"
                        style={{ height: `${masteryHeightPercent}%` }}
                        title={`Domínio de habilidade: ${mod.skillMastery}%`}
                      />
                    </div>
                  </div>

                  <div>
                    <strong className="block truncate text-xs font-bold text-slate-800">
                      {mod.shortName}
                    </strong>
                    <span className="block truncate text-[10px] text-slate-400">
                      {mod.className}
                    </span>
                  </div>
                </button>
              );
            })}
          </div>

          <div className="mt-4 flex flex-wrap items-center justify-between gap-3 border-t border-slate-200/70 pt-3 text-xs text-slate-500">
            <div className="flex flex-wrap items-center gap-4">
              <span className="flex items-center gap-1.5">
                <i className="h-2.5 w-2.5 rounded-xs bg-[#214d75]" />
                Média do módulo (0 a 10)
              </span>
              <span className="flex items-center gap-1.5">
                <i className="h-2.5 w-2.5 rounded-xs bg-[#3da58d]" />
                Domínio de competências (%)
              </span>
            </div>
            <span className="text-[11px] text-slate-400">
              Passe o mouse ou selecione um módulo para inspecionar
            </span>
          </div>
        </div>

        {/* Tooltip / Painel Analítico Detalhado do Módulo Selecionado */}
        {activeModule && (
          <div
            className="flex flex-col justify-between rounded-xl border border-sky-100 bg-[linear-gradient(145deg,#f8fbfd,#eef6fa)] p-4"
            data-testid="tooltip-module-evolution"
          >
            <div>
              <div className="flex items-start justify-between gap-2">
                <div>
                  <span className="text-[10px] font-bold uppercase tracking-wider text-sky-700">
                    Detalhamento do módulo · {activeModule.className}
                  </span>
                  <h3 className="mt-0.5 font-[var(--app-font-serif)] text-base font-bold text-slate-800">
                    {activeModule.moduleName}
                  </h3>
                </div>
                <span className="inline-flex items-center gap-1 rounded-lg bg-white px-2.5 py-1 text-xs font-bold text-sky-800 shadow-2xs">
                  <TrendingUp size={13} />
                  Média {fmt(activeModule.average)}
                </span>
              </div>

              <p className="mt-2 text-xs text-slate-600">{activeModule.highlight}</p>

              <div className="mt-4 grid grid-cols-3 gap-2.5">
                <div className="rounded-xl bg-white p-2.5 shadow-2xs">
                  <span className="block text-[10px] font-semibold uppercase text-slate-400">
                    Mediana
                  </span>
                  <strong
                    className="mt-0.5 block text-sm font-bold text-slate-800"
                    data-testid="tooltip-module-median"
                  >
                    {fmt(activeModule.median)}
                  </strong>
                </div>
                <div className="rounded-xl bg-white p-2.5 shadow-2xs">
                  <span className="block text-[10px] font-semibold uppercase text-slate-400">
                    Conclusão
                  </span>
                  <strong
                    className="mt-0.5 block text-sm font-bold text-emerald-700"
                    data-testid="tooltip-module-completion"
                  >
                    {activeModule.completionRate}%
                  </strong>
                </div>
                <div className="rounded-xl bg-white p-2.5 shadow-2xs">
                  <span className="block text-[10px] font-semibold uppercase text-slate-400">
                    Assiduidade
                  </span>
                  <strong
                    className="mt-0.5 block text-sm font-bold text-sky-800"
                    data-testid="tooltip-module-attendance"
                  >
                    {activeModule.attendanceRate}%
                  </strong>
                </div>
              </div>
            </div>

            <div className="mt-4 border-t border-sky-200/60 pt-3">
              <div className="mb-1 flex items-center justify-between text-xs">
                <span className="flex items-center gap-1.5 font-semibold text-slate-700">
                  <CheckCircle2 size={14} className="text-emerald-600" />
                  Índice de domínio das rubricas práticas
                </span>
                <strong className="text-slate-800">{activeModule.skillMastery}%</strong>
              </div>
              <div className="h-2 overflow-hidden rounded-full bg-white">
                <div
                  className="h-full rounded-full bg-[#3da58d] transition-all duration-300"
                  style={{ width: `${activeModule.skillMastery}%` }}
                />
              </div>
              <p className="mt-2 flex items-center gap-1.5 text-[11px] text-slate-500">
                <Sparkles size={12} className="text-sky-700" />
                {activeModule.average < 7
                  ? 'Atenção: módulo com maior concentração de dúvidas práticas na bancada.'
                  : 'Desempenho consistente: turma acima da meta institucional (7,0) neste módulo.'}
              </p>
            </div>
          </div>
        )}
      </div>

      {/* Tabela equivalente para leitores de tela (Acessibilidade WCAG - FE-049) */}
      <table className="sr-only">
        <caption>Evolução de habilidades e desempenho por módulo prático SENAI</caption>
        <thead>
          <tr>
            <th>Módulo</th>
            <th>Turma</th>
            <th>Média</th>
            <th>Mediana</th>
            <th>Taxa de Conclusão</th>
            <th>Domínio de Competências</th>
          </tr>
        </thead>
        <tbody>
          {visibleModules.map((mod) => (
            <tr key={mod.id}>
              <td>{mod.moduleName}</td>
              <td>{mod.className}</td>
              <td>{fmt(mod.average)}</td>
              <td>{fmt(mod.median)}</td>
              <td>{mod.completionRate}%</td>
              <td>{mod.skillMastery}%</td>
            </tr>
          ))}
        </tbody>
      </table>
    </section>
  );
}
