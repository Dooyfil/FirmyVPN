import React, { useMemo } from 'react'
import { motion } from 'framer-motion'
import {
  Activity,
  ArrowDown,
  ArrowUp,
  BarChart3,
  Clock,
  Cpu,
  Gauge,
  Globe,
  Layers,
  Radio,
  Server,
  Signal,
  TrendingUp,
  Zap,
} from 'lucide-react'
import SpeedGraph from './SpeedGraph'
import { AnimatedNumber, Badge, Btn, Card, Empty, SectionTitle } from './ui'
import {
  fmtBytes,
  fmtDuration,
  fmtSpeed,
  pingColor,
  PROTO_COLOR,
  PROTO_LABEL,
} from '../lib/format'

function Metric({ icon: Icon, label, value, sub, accent = 'lime', delay = 0 }) {
  const accents = {
    lime: 'text-neon-lime bg-lime-500/10 border-lime-400/25',
    mint: 'text-teal-300 bg-teal-500/10 border-teal-400/25',
    violet: 'text-violet-300 bg-violet-500/10 border-violet-400/25',
    amber: 'text-neon-amber bg-amber-500/10 border-amber-400/25',
    sky: 'text-sky-300 bg-sky-500/10 border-sky-400/25',
    rose: 'text-rose-300 bg-rose-500/10 border-rose-400/25',
  }
  return (
    <motion.div
      initial={{ opacity: 0, y: 12 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ delay, type: 'spring', stiffness: 380, damping: 30 }}
      className="glass glass-hover rounded-2xl px-3.5 py-3 flex items-start gap-3 min-w-0 overflow-hidden"
    >
      <div className={`w-9 h-9 rounded-xl border flex items-center justify-center shrink-0 ${accents[accent]}`}>
        <Icon size={16} />
      </div>
      <div className="min-w-0 flex-1">
        <div className="text-[10px] uppercase tracking-[0.13em] text-mist-700 truncate">{label}</div>
        <div className="text-[16px] font-semibold tracking-tight text-mist-100 truncate mt-0.5 tabular-nums">{value}</div>
        {sub && <div className="text-[10px] text-mist-500 truncate">{sub}</div>}
      </div>
    </motion.div>
  )
}

function ProtoBar({ proto, count, total, index }) {
  const pct = total ? Math.round((count / total) * 100) : 0
  const cls = PROTO_COLOR[proto] || 'from-white/10 to-white/5 text-mist-300 border-white/15'
  return (
    <motion.div
      initial={{ opacity: 0, x: -10 }}
      animate={{ opacity: 1, x: 0 }}
      transition={{ delay: 0.04 * index }}
      className="flex items-center gap-2.5 min-w-0"
    >
      <span className={`w-7 h-7 rounded-lg bg-gradient-to-br border flex items-center justify-center shrink-0 text-[8.5px] font-bold ${cls}`}>
        {(PROTO_LABEL[proto] || proto || '?').slice(0, 3).toUpperCase()}
      </span>
      <div className="flex-1 min-w-0">
        <div className="flex items-baseline justify-between gap-2">
          <span className="text-[12px] text-mist-300 truncate">{PROTO_LABEL[proto] || proto}</span>
          <span className="text-[10.5px] text-mist-500 mono shrink-0">{count} · {pct}%</span>
        </div>
        <div className="h-1.5 rounded-full bg-white/[0.06] overflow-hidden mt-1">
          <motion.div
            initial={{ width: 0 }}
            animate={{ width: `${pct}%` }}
            transition={{ duration: 0.8, delay: 0.15 + index * 0.06, ease: [0.22, 1, 0.36, 1] }}
            className="h-full rounded-full bg-gradient-to-r from-lime-400 to-teal-400"
          />
        </div>
      </div>
    </motion.div>
  )
}

export default function StatsView({ status, settings, servers, samples, now, onSelect, onToggleConnect }) {
  const sessionMs = status.connected && status.startedAt ? now - status.startedAt : 0
  const total = (status.downloadTot || 0) + (status.uploadTot || 0)

  const agg = useMemo(() => {
    const n = samples.length || 0
    let upSum = 0, downSum = 0, upPeak = 0, downPeak = 0
    for (const s of samples) {
      const u = s.up || 0, d = s.down || 0
      upSum += u; downSum += d
      if (u > upPeak) upPeak = u
      if (d > downPeak) downPeak = d
    }
    return {
      avgUp: n ? upSum / n : 0,
      avgDown: n ? downSum / n : 0,
      peakUp: upPeak,
      peakDown: downPeak,
    }
  }, [samples])

  const proto = useMemo(() => {
    const m = {}
    for (const s of servers) m[s.protocol || '?'] = (m[s.protocol || '?'] || 0) + 1
    return Object.entries(m).sort((a, b) => b[1] - a[1])
  }, [servers])

  const fastest = useMemo(
    () => servers.filter((s) => s.ping >= 0).sort((a, b) => a.ping - b.ping).slice(0, 6),
    [servers]
  )

  const healthy = servers.filter((s) => s.ping >= 0)
  const avgPing = healthy.length ? Math.round(healthy.reduce((a, s) => a + s.ping, 0) / healthy.length) : -1
  const hasGraphData = status.connected || samples.some((s) => (s.up || 0) > 0 || (s.down || 0) > 0)

  return (
    <div className="flex flex-col gap-4 h-full overflow-y-auto pr-1 pb-2">
      <SectionTitle
        icon={BarChart3}
        title="Статистика"
        sub="трафик, скорости и здоровье соединений в одном месте"
        right={
          <Btn size="sm" variant={status.connected ? 'danger' : 'primary'} onClick={onToggleConnect}>
            <Zap size={13} /> {status.connected ? 'Отключиться' : 'Подключиться'}
          </Btn>
        }
      />

      {/* текущая сессия */}
      <Card className="p-4">
        <div className="flex items-center gap-3 flex-wrap">
          <div className="flex items-center gap-2.5 min-w-0">
            <span className={`relative w-2.5 h-2.5 rounded-full shrink-0 ${status.connected ? 'bg-neon-emerald status-dot' : 'bg-mist-700'}`} />
            <div className="min-w-0">
              <div className="text-[13.5px] font-semibold truncate">
                {status.connected ? status.serverName : 'Соединение не активно'}
              </div>
              <div className="text-[10.5px] text-mist-500 truncate">
                {status.connected
                  ? `${(status.protocol || 'VPN').toUpperCase()} · ${status.mode === 'tun' ? 'TUN' : 'прокси'}`
                  : 'подключитесь, чтобы собирать статистику'}
              </div>
            </div>
          </div>
          <div className="ml-auto flex items-center gap-4">
            <div className="text-right">
              <div className="text-[9.5px] uppercase tracking-[0.15em] text-mist-700">Сессия</div>
              <div className="text-[15px] font-semibold mono tabular-nums text-mist-100">
                {status.connected ? fmtDuration(sessionMs) : '—'}
              </div>
            </div>
            <div className="text-right">
              <div className="text-[9.5px] uppercase tracking-[0.15em] text-mist-700">Всего</div>
              <div className="text-[15px] font-semibold mono tabular-nums text-neon-lime">
                <AnimatedNumber value={total} format={fmtBytes} />
              </div>
            </div>
          </div>
        </div>
      </Card>

      {/* метрики: 2 колонки */}
      <div className="grid grid-cols-2 gap-3">
        <Metric delay={0.02} icon={ArrowDown} accent="lime" label="Сейчас ↓"
          value={<AnimatedNumber value={status.download || 0} format={fmtSpeed} />} sub="скачивание" />
        <Metric delay={0.05} icon={ArrowUp} accent="violet" label="Сейчас ↑"
          value={<AnimatedNumber value={status.upload || 0} format={fmtSpeed} />} sub="отдача" />

        <Metric delay={0.08} icon={TrendingUp} accent="mint" label="Средняя ↓"
          value={fmtSpeed(agg.avgDown)} sub="за последние 60 с" />
        <Metric delay={0.11} icon={TrendingUp} accent="violet" label="Средняя ↑"
          value={fmtSpeed(agg.avgUp)} sub="за последние 60 с" />

        <Metric delay={0.14} icon={Activity} accent="rose" label="Пик ↓"
          value={fmtSpeed(agg.peakDown)} sub="максимум за 60 с" />
        <Metric delay={0.17} icon={Activity} accent="violet" label="Пик ↑"
          value={fmtSpeed(agg.peakUp)} sub="максимум за 60 с" />

        <Metric delay={0.2} icon={Clock} accent="amber" label="Сессия"
          value={status.connected ? fmtDuration(sessionMs) : '—'} sub="время подключения" />
        <Metric delay={0.23} icon={Gauge} accent="sky" label="Пинг (сред.)"
          value={avgPing < 0 ? '—' : `${avgPing} мс`} sub={`${healthy.length} из ${servers.length} серверов`} />

        <Metric delay={0.26} icon={Globe} accent="mint" label="Трафик ↓"
          value={<AnimatedNumber value={status.downloadTot || 0} format={fmtBytes} />} sub="скачано за сессию" />
        <Metric delay={0.29} icon={Globe} accent="violet" label="Трафик ↑"
          value={<AnimatedNumber value={status.uploadTot || 0} format={fmtBytes} />} sub="отправлено за сессию" />
      </div>

      {/* график */}
      <Card className="px-4 pt-3.5 pb-3 min-h-[210px] flex flex-col overflow-hidden">
        <div className="flex items-center justify-between mb-1">
          <div className="flex items-center gap-4 text-[12px] font-medium">
            <span className="flex items-center gap-1.5">
              <span className="w-2 h-2 rounded-full bg-lime-400 shadow-[0_0_8px_2px_rgba(163,230,53,.6)] animate-breathe" />
              Скачивание
            </span>
            <span className="flex items-center gap-1.5">
              <span className="w-2 h-2 rounded-full bg-violet-400 shadow-[0_0_8px_2px_rgba(167,139,250,.6)] animate-breathe" />
              Загрузка
            </span>
          </div>
          <span className="text-[10.5px] mono text-mist-500">последние 60 секунд</span>
        </div>
        <div className="flex-1 min-h-0 relative">
          <SpeedGraph samples={samples} />
          {!hasGraphData && (
            <div className="absolute inset-0 flex items-center justify-center pointer-events-none">
              <div className="text-[11.5px] text-mist-500 bg-black/35 border border-white/[0.07] rounded-lg px-2.5 py-1.5">
                Нет данных — подключитесь, чтобы увидеть график
              </div>
            </div>
          )}
        </div>
      </Card>

      <div className="grid grid-cols-2 gap-3">
        {/* протоколы */}
        <Card className="p-4 flex flex-col min-h-[180px]">
          <div className="flex items-center gap-2 mb-3">
            <Layers size={14} className="text-neon-lime" />
            <span className="text-[13px] font-semibold">Протоколы</span>
            <Badge className="ml-auto bg-white/[0.06] text-mist-400 border-white/10">{servers.length}</Badge>
          </div>
          {proto.length === 0 ? (
            <Empty icon={Server} title="Нет серверов" sub="Импортируйте ключи — появится разбивка." />
          ) : (
            <div className="flex flex-col gap-2.5">
              {proto.slice(0, 6).map(([p, c], i) => (
                <ProtoBar key={p} proto={p} count={c} total={servers.length} index={i} />
              ))}
            </div>
          )}
        </Card>

        {/* быстрейшие */}
        <Card className="p-4 flex flex-col min-h-[180px]">
          <div className="flex items-center gap-2 mb-3">
            <Signal size={14} className="text-teal-300" />
            <span className="text-[13px] font-semibold">Быстрейшие</span>
            <Radio size={12} className="ml-auto text-mist-700 animate-blink" />
          </div>
          {fastest.length === 0 ? (
            <Empty icon={Signal} title="Нет пинга" sub="Запустите ping на вкладке «Подключение»." />
          ) : (
            <div className="flex flex-col gap-1">
              {fastest.map((s, i) => (
                <button
                  key={s.id}
                  onClick={() => onSelect(s.id)}
                  title="Подключиться к этому серверу"
                  className="flex items-center gap-2.5 px-2 py-1.5 rounded-lg hover:bg-white/[0.05] transition-colors cursor-pointer text-left min-w-0"
                >
                  <span className="text-[10px] mono text-mist-700 w-3 shrink-0">{i + 1}</span>
                  {s.id === settings.selectedServer && (
                    <span className="w-1.5 h-1.5 rounded-full bg-neon-lime shrink-0" title="Выбран" />
                  )}
                  <span className="text-[12px] text-mist-200 truncate flex-1">{s.name}</span>
                  <span className={`text-[11px] mono shrink-0 ${pingColor(s.ping)}`}>{s.ping} мс</span>
                </button>
              ))}
            </div>
          )}
        </Card>
      </div>

      {/* параметры */}
      <Card className="p-4">
        <div className="flex items-center gap-2 mb-3">
          <Cpu size={14} className="text-sky-300" />
          <span className="text-[13px] font-semibold">Текущие параметры</span>
        </div>
        <div className="flex flex-wrap gap-1.5">
          <Badge className="bg-white/[0.06] text-mist-300 border-white/10">Режим: {settings.mode === 'tun' ? 'TUN' : 'Прокси'}</Badge>
          <Badge className="bg-white/[0.06] text-mist-300 border-white/10">DNS: {settings.dns}</Badge>
          <Badge className="bg-white/[0.06] text-mist-300 border-white/10">MTU: {settings.mtu || 9000}</Badge>
          <Badge className="bg-white/[0.06] text-mist-300 border-white/10">Kill switch: {settings.killSwitch ? 'вкл' : 'выкл'}</Badge>
          <Badge className="bg-white/[0.06] text-mist-300 border-white/10">Блок рекламы: {settings.blockAds ? 'вкл' : 'выкл'}</Badge>
          <Badge className="bg-white/[0.06] text-mist-300 border-white/10">Прокси-порт: {settings.proxyPort}</Badge>
          {status.assignedIp && (
            <Badge className="bg-white/[0.06] text-mist-300 border-white/10">IP: {status.assignedIp}</Badge>
          )}
          {status.proxyAddr && (
            <Badge className="bg-white/[0.06] text-mist-300 border-white/10">Прокси: {status.proxyAddr}</Badge>
          )}
        </div>
      </Card>
    </div>
  )
}
