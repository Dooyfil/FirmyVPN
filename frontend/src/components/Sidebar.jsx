import React, { useState } from 'react'
import { AnimatePresence, motion } from 'framer-motion'
import {
  Activity,
  BarChart3,
  ChevronsLeft,
  ChevronsRight,
  Gauge,
  Import,
  ScrollText,
  Settings,
  ShieldAlert,
  Zap,
} from 'lucide-react'

const GROUPS = [
  {
    label: 'Связь',
    items: [
      { id: 'connect', label: 'Подключение', icon: Zap, hint: 'VPN и регионы' },
    ],
  },
  {
    label: 'Инструменты',
    items: [
      { id: 'import', label: 'Импорт', icon: Import, hint: 'ключи и подписки' },
      { id: 'speed', label: 'Тест скорости', icon: Gauge, hint: 'пинг и трафик' },
      { id: 'stats', label: 'Статистика', icon: BarChart3, hint: 'цифры и графики' },
    ],
  },
  {
    label: 'Система',
    items: [
      { id: 'logs', label: 'Логи', icon: ScrollText, hint: 'события ядра' },
      { id: 'settings', label: 'Настройки', icon: Settings, hint: 'всё остальное' },
    ],
  },
]

export default function Sidebar({ view, setView, status, serverCount, killActive }) {
  const [collapsed, setCollapsed] = useState(() => localStorage.getItem('fvpn.sidebar') === 'mini')
  const connected = status?.connected
  const connecting = status?.connecting || status?.switching

  const toggle = () => {
    const next = !collapsed
    setCollapsed(next)
    localStorage.setItem('fvpn.sidebar', next ? 'mini' : 'full')
  }

  return (
    <motion.aside
      animate={{ width: collapsed ? 76 : 226 }}
      transition={{ type: 'spring', stiffness: 320, damping: 34 }}
      className="rail shrink-0 border-r border-white/[0.07] flex flex-col py-3 relative z-20 overflow-hidden"
    >
      <span className="absolute right-0 top-0 bottom-0 w-px bg-gradient-to-b from-transparent via-lime-400/30 to-transparent" />

      {/* шапка рельса */}
      <div className={`flex items-center ${collapsed ? 'justify-center' : 'justify-between'} px-3 mb-3 min-h-[30px]`}>
        {!collapsed && (
          <motion.span
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            className="text-[10px] uppercase tracking-[0.22em] text-mist-700 font-semibold pl-1"
          >
            FirmyVPN
          </motion.span>
        )}
        <button
          onClick={toggle}
          title={collapsed ? 'Развернуть меню' : 'Свернуть меню'}
          className="w-7 h-7 rounded-lg flex items-center justify-center text-mist-500 hover:text-lime-300 hover:bg-white/[0.07] transition-colors cursor-pointer shrink-0"
        >
          {collapsed ? <ChevronsRight size={14} /> : <ChevronsLeft size={14} />}
        </button>
      </div>

      <nav className="flex flex-col gap-0.5 px-2 overflow-y-auto overflow-x-hidden flex-1">
        {GROUPS.map((group, gi) => (
          <div key={group.label} className={gi > 0 ? 'mt-3' : ''}>
            {!collapsed && (
              <div className="text-[9.5px] uppercase tracking-[0.2em] text-mist-700 font-semibold px-3 pb-1.5">
                {group.label}
              </div>
            )}
            {collapsed && gi > 0 && <div className="mx-2 my-2 h-px bg-white/[0.06]" />}
            <div className="flex flex-col gap-1">
              {group.items.map((item, i) => {
                const active = view === item.id
                const Icon = item.icon
                return (
                  <motion.button
                    key={item.id}
                    onClick={() => setView(item.id)}
                    title={collapsed ? `${item.label} · ${item.hint}` : item.hint}
                    initial={{ opacity: 0, x: -12 }}
                    animate={{ opacity: 1, x: 0 }}
                    transition={{ delay: 0.03 * (gi * 3 + i), type: 'spring', stiffness: 420, damping: 30 }}
                    whileHover={{ x: collapsed ? 0 : 3 }}
                    whileTap={{ scale: 0.97 }}
                    className={`group relative flex items-center ${collapsed ? 'justify-center' : 'gap-3'} px-2.5 py-2.5 rounded-xl text-[13px] font-medium
                      transition-colors duration-150 cursor-pointer overflow-hidden
                      ${active ? 'nav-active' : 'text-mist-500 hover:text-mist-100 hover:bg-white/[0.05]'}`}
                  >
                    <Icon size={16.5} className={`shrink-0 nav-icon ${active ? '' : 'group-hover:text-lime-300 transition-colors'}`} />
                    {!collapsed && (
                      <>
                        <span className="truncate">{item.label}</span>
                        {item.id === 'connect' && serverCount > 0 && (
                          <span className={`ml-auto text-[10px] px-1.5 py-px rounded-md mono shrink-0
                            ${active ? 'bg-black/25 text-[#04110a]' : 'bg-white/[0.06] text-mist-500'}`}>
                            {serverCount}
                          </span>
                        )}
                        {item.id === 'connect' && connected && (
                          <span className={`ml-auto w-1.5 h-1.5 rounded-full shrink-0 ${active ? 'bg-[#04110a]' : 'bg-neon-emerald status-dot'}`} />
                        )}
                      </>
                    )}
                    {collapsed && connected && item.id === 'connect' && (
                      <span className="absolute right-1.5 top-1.5 w-1.5 h-1.5 rounded-full bg-neon-emerald" />
                    )}
                  </motion.button>
                )
              })}
            </div>
          </div>
        ))}
      </nav>

      {/* футер */}
      <div className="px-2 mt-3 space-y-2">
        <AnimatePresence>
          {killActive && (
            <motion.div
              initial={{ opacity: 0, y: 10, scale: 0.95 }}
              animate={{ opacity: 1, y: 0, scale: 1 }}
              exit={{ opacity: 0, scale: 0.9 }}
              title="Kill switch активен: интернет заблокирован"
              className={`flex items-center gap-2 px-2.5 py-2 rounded-xl bg-rose-500/12 border border-rose-500/30 text-[11px] text-rose-300 ${collapsed ? 'justify-center' : ''}`}
            >
              <ShieldAlert size={14} className="shrink-0 animate-blink" />
              {!collapsed && <span className="truncate">Kill switch активен</span>}
            </motion.div>
          )}
        </AnimatePresence>

        <motion.div layout className={`glass rounded-xl ${collapsed ? 'px-1.5 py-2' : 'px-3 py-2.5'} top-lit overflow-hidden`}>
          <div className={`flex items-center ${collapsed ? 'justify-center' : 'justify-between'} relative z-10`}>
            {!collapsed && <span className="text-[10px] uppercase tracking-[0.14em] text-mist-700">Статус</span>}
            <span
              className={`w-1.5 h-1.5 rounded-full ${
                connected ? 'bg-neon-emerald status-dot' :
                connecting ? 'bg-neon-amber animate-blink' : 'bg-mist-700'
              }`}
            />
          </div>
          {!collapsed && (
            <>
              <div className="text-[12.5px] font-medium mt-1 truncate text-mist-100 relative z-10">
                {connected ? status.serverName :
                 status?.switching ? 'Смена региона…' :
                 connecting ? 'Подключение…' : 'Отключено'}
              </div>
              <div className="text-[10.5px] text-mist-500 mt-0.5 mono truncate relative z-10">
                {connected ? (status.mode === 'tun' ? 'TUN · весь трафик' : 'Прокси · 127.0.0.1') : '—'}
              </div>
            </>
          )}
          {collapsed && (
            <div className="mt-1.5 flex justify-center relative z-10">
              <Activity size={12} className={connected ? 'text-neon-emerald' : 'text-mist-700'} />
            </div>
          )}
        </motion.div>

        {!collapsed && (
          <div className="text-[10px] text-mist-700 text-center pb-1 mono">
            sing-box core · v1.1.0
          </div>
        )}
      </div>
    </motion.aside>
  )
}
