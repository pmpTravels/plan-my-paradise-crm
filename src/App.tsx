import { useState } from 'react';
import {
  LayoutDashboard, Users, Plane, ClipboardList, Handshake, Wallet,
  GraduationCap, Settings, Search, Bell, ChevronDown, Plus, ArrowUpRight,
  Clock3, TrendingUp, CircleDollarSign, Menu, X, Sparkles, CalendarDays,
  MapPin, MoreHorizontal
} from 'lucide-react';

type NavItem = { label: string; icon: typeof LayoutDashboard; section: string };

const navItems: NavItem[] = [
  { label: 'Overview', icon: LayoutDashboard, section: 'Workspace' },
  { label: 'Leads & Customers', icon: Users, section: 'Sales' },
  { label: 'Quotes & Itineraries', icon: ClipboardList, section: 'Sales' },
  { label: 'Bookings & Operations', icon: Plane, section: 'Operations' },
  { label: 'Suppliers & DMCs', icon: Handshake, section: 'Operations' },
  { label: 'Finance', icon: Wallet, section: 'Management' },
  { label: 'Founder-CEO Academy', icon: GraduationCap, section: 'Management' },
  { label: 'Settings', icon: Settings, section: 'System' }
];

const activities = [
  { initials: 'AK', name: 'Aarav Khanna', detail: 'New enquiry · Kazakhstan family holiday', time: '12 min ago', tone: 'gold' },
  { initials: 'SR', name: 'Sana Rahman', detail: 'Quotation sent · Singapore · 2 travellers', time: '48 min ago', tone: 'blue' },
  { initials: 'VM', name: 'Vikram Mehta', detail: 'Follow-up due · Uzbekistan · 4 travellers', time: '1 hr ago', tone: 'green' }
];

function App() {
  const [active, setActive] = useState('Overview');
  const [menuOpen, setMenuOpen] = useState(false);
  const sections = [...new Set(navItems.map((item) => item.section))];

  return (
    <div className="app-shell">
      <aside className={`sidebar ${menuOpen ? 'sidebar-open' : ''}`}>
        <div className="brand-lockup">
          <div className="brand-mark">PM</div>
          <div><strong>PLAN MY PARADISE</strong><span>TRAVELS · STAFF WORKSPACE</span></div>
          <button className="icon-button mobile-close" onClick={() => setMenuOpen(false)} aria-label="Close menu"><X size={18} /></button>
        </div>
        <div className="workspace-label">YOUR WORKSPACE</div>
        <div className="nav-groups">
          {sections.map((section) => (
            <div className="nav-group" key={section}>
              <p>{section}</p>
              {navItems.filter((item) => item.section === section).map(({ label, icon: Icon }) => (
                <button key={label} className={`nav-link ${active === label ? 'active' : ''}`} onClick={() => { setActive(label); setMenuOpen(false); }}>
                  <Icon size={17} strokeWidth={1.8} /><span>{label}</span>
                </button>
              ))}
            </div>
          ))}
        </div>
        <div className="sidebar-bottom">
          <div className="help-card"><Sparkles size={16} /><div><strong>Need a hand?</strong><span>Open the team playbook</span></div><ArrowUpRight size={15} /></div>
          <div className="profile-mini"><div className="avatar avatar-gold">AP</div><div><strong>Arvind Pratap</strong><span>Co-Founder & MD</span></div><MoreHorizontal size={18} /></div>
        </div>
      </aside>

      {menuOpen && <button className="scrim" onClick={() => setMenuOpen(false)} aria-label="Close navigation" />}
      <main className="main-area">
        <header className="topbar">
          <button className="icon-button mobile-menu" onClick={() => setMenuOpen(true)} aria-label="Open menu"><Menu size={20} /></button>
          <div className="breadcrumb">Workspace <span>/</span> <strong>{active}</strong></div>
          <div className="topbar-actions">
            <label className="search-box"><Search size={16} /><input placeholder="Search anything..." /><kbd>⌘ K</kbd></label>
            <button className="icon-button notification-button" aria-label="Notifications"><Bell size={18} /><i /></button>
            <div className="topbar-profile"><div className="avatar avatar-gold">AP</div><ChevronDown size={15} /></div>
          </div>
        </header>

        <div className="page-content">
          {active === 'Overview' ? (
            <>
              <section className="welcome-row">
                <div><div className="eyebrow"><span className="eyebrow-line" /> SATURDAY, 28 NOVEMBER 2026</div><h1>Good morning, Arvind<span>.</span></h1><p>Here’s what’s happening across your travel business today.</p></div>
                <button className="primary-button"><Plus size={17} /> Create new enquiry</button>
              </section>
              <section className="metric-grid">
                <Metric title="Active enquiries" value="128" change="+12.8%" note="vs. last month" icon={<Users size={18} />} />
                <Metric title="Quotes in progress" value="36" change="+8.2%" note="vs. last month" icon={<ClipboardList size={18} />} />
                <Metric title="Confirmed bookings" value="24" change="+18.4%" note="vs. last month" icon={<Plane size={18} />} />
                <Metric title="Revenue this month" value="₹18.6L" change="+14.6%" note="vs. last month" icon={<CircleDollarSign size={18} />} />
              </section>
              <section className="content-grid">
                <div className="panel pipeline-panel">
                  <div className="panel-heading"><div><h2>Lead pipeline</h2><p>Enquiry movement across your sales stages</p></div><button className="subtle-button">View pipeline <ArrowUpRight size={14} /></button></div>
                  <div className="pipeline-total"><strong>128</strong><span>total active leads</span><span className="positive"><TrendingUp size={14} /> 12.8%</span></div>
                  <div className="pipeline-bars">
                    <Pipeline label="New enquiries" count="42" width="78%" color="navy" />
                    <Pipeline label="Contacted" count="31" width="59%" color="blue" />
                    <Pipeline label="Quotation sent" count="28" width="52%" color="gold" />
                    <Pipeline label="Follow-up" count="19" width="38%" color="sage" />
                    <Pipeline label="Negotiation" count="8" width="22%" color="slate" />
                  </div>
                </div>
                <div className="panel tasks-panel">
                  <div className="panel-heading"><div><h2>Today’s priorities</h2><p>Keep the momentum going</p></div><span className="count-pill">4 due</span></div>
                  <div className="task-item"><span className="task-dot urgent" /><div><strong>Follow up with Singapore lead</strong><span><Clock3 size={12} /> 10:30 AM · Sales</span></div><MoreHorizontal size={17} /></div>
                  <div className="task-item"><span className="task-dot gold-dot" /><div><strong>Confirm Almaty hotel allotment</strong><span><Clock3 size={12} /> 12:00 PM · Operations</span></div><MoreHorizontal size={17} /></div>
                  <div className="task-item"><span className="task-dot sage-dot" /><div><strong>Review supplier payment draft</strong><span><Clock3 size={12} /> 03:00 PM · Accounts</span></div><MoreHorizontal size={17} /></div>
                  <div className="task-item"><span className="task-dot blue-dot" /><div><strong>Approve weekly content plan</strong><span><Clock3 size={12} /> 05:00 PM · Marketing</span></div><MoreHorizontal size={17} /></div>
                </div>
              </section>
              <section className="content-grid lower-grid">
                <div className="panel activity-panel">
                  <div className="panel-heading"><div><h2>Recent activity</h2><p>Latest updates from your team</p></div><button className="subtle-button">View all <ArrowUpRight size={14} /></button></div>
                  {activities.map((activity) => <div className="activity-row" key={activity.name}><div className={`avatar avatar-${activity.tone}`}>{activity.initials}</div><div className="activity-copy"><strong>{activity.name}</strong><span>{activity.detail}</span></div><time>{activity.time}</time></div>)}
                </div>
                <div className="panel destinations-panel">
                  <div className="panel-heading"><div><h2>Popular destinations</h2><p>Enquiry interest this month</p></div><CalendarDays size={17} className="muted-icon" /></div>
                  <div className="destination-row"><div className="destination-thumb kazakhstan"><MapPin size={15} /></div><div><strong>Kazakhstan</strong><span>Almaty · Astana</span></div><b>32</b></div>
                  <div className="destination-row"><div className="destination-thumb uzbekistan"><MapPin size={15} /></div><div><strong>Uzbekistan</strong><span>Tashkent · Samarkand</span></div><b>26</b></div>
                  <div className="destination-row"><div className="destination-thumb singapore"><MapPin size={15} /></div><div><strong>Singapore</strong><span>City · Sentosa</span></div><b>19</b></div>
                </div>
              </section>
              <footer className="footer-note">PLAN MY PARADISE TRAVELS <span>·</span> JOURNEYS, BEYOND ORDINARY.</footer>
            </>
          ) : (
            <section className="module-placeholder panel"><div className="placeholder-icon"><Sparkles size={22} /></div><div className="eyebrow">WORKSPACE MODULE</div><h1>{active}</h1><p>This module is part of the staged CRM rollout. The foundation is in place; functionality will be added and tested sprint by sprint.</p><button className="subtle-button" onClick={() => setActive('Overview')}>Return to overview <ArrowUpRight size={14} /></button></section>
          )}
        </div>
      </main>
    </div>
  );
}

function Metric({ title, value, change, note, icon }: { title: string; value: string; change: string; note: string; icon: React.ReactNode }) {
  return <article className="metric-card"><div className="metric-top"><span>{title}</span><i>{icon}</i></div><div className="metric-value">{value}</div><div className="metric-foot"><span className="positive"><TrendingUp size={13} /> {change}</span><span>{note}</span></div></article>;
}
function Pipeline({ label, count, width, color }: { label: string; count: string; width: string; color: string }) {
  return <div className="pipeline-row"><div className="pipeline-label"><span>{label}</span><strong>{count}</strong></div><div className="bar-track"><div className={`bar-fill ${color}`} style={{ width }} /></div></div>;
}
export default App;