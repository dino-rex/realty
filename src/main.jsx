import React, { useEffect, useMemo, useState } from "react";
import { createRoot } from "react-dom/client";
import {
  Building2,
  CalendarDays,
  FileText,
  Home,
  KeyRound,
  Lock,
  ReceiptText,
  Search,
  ShieldCheck,
  Users,
} from "lucide-react";
import {
  dashboard as sampleDashboard,
  locations as sampleLocations,
  tenants as sampleTenants,
  contracts as sampleContracts,
  payments as samplePayments,
  users as sampleUsers,
  manifestItems as sampleManifestItems,
} from "./data/sampleData";
import { loadRealtyData } from "./services/realtyApi";
import "./styles/app.css";

const fallbackData = {
  dashboard: sampleDashboard,
  locations: sampleLocations,
  tenants: sampleTenants,
  contracts: sampleContracts,
  payments: samplePayments,
  users: sampleUsers,
  manifestItems: sampleManifestItems,
  source: "sample",
};

const sections = [
  { id: "dashboard", label: "Dashboard", icon: Home },
  { id: "locations", label: "Locations", icon: Building2 },
  { id: "tenants", label: "Tenants", icon: Users },
  { id: "contracts", label: "Contracts", icon: FileText },
  { id: "rent", label: "Rent Collection", icon: ReceiptText },
  { id: "users", label: "Users", icon: ShieldCheck },
  { id: "admin", label: "Admin", icon: KeyRound },
];

function App() {
  const [isSignedIn, setIsSignedIn] = useState(false);
  const [activeSection, setActiveSection] = useState("dashboard");
  const [query, setQuery] = useState("");
  const [realtyData, setRealtyData] = useState(fallbackData);

  useEffect(() => {
    loadRealtyData(fallbackData).then(setRealtyData);
  }, []);

  if (!isSignedIn) {
    return <Login onSignIn={() => setIsSignedIn(true)} />;
  }

  return (
    <div className="app-shell">
      <aside className="sidebar" aria-label="Main navigation">
        <div className="brand">
          <img src={assetUrl("images/Realty.gif")} alt="Realty" />
          <div>
            <strong>Realty</strong>
            <span>React migration</span>
          </div>
        </div>
        <nav>
          {sections.map((section) => {
            const Icon = section.icon;
            return (
              <button
                key={section.id}
                className={activeSection === section.id ? "active" : ""}
                onClick={() => setActiveSection(section.id)}
              >
                <Icon size={18} />
                {section.label}
              </button>
            );
          })}
        </nav>
      </aside>

      <main>
        <header className="topbar">
          <div>
            <p className="eyebrow">Dev / migration preview</p>
            <h1>{sections.find((section) => section.id === activeSection)?.label}</h1>
          </div>
          <label className="search">
            <Search size={18} />
            <input value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search records" />
          </label>
        </header>
        <Content activeSection={activeSection} query={query} data={realtyData} />
      </main>
    </div>
  );
}

function Login({ onSignIn }) {
  const [userName, setUserName] = useState("demo");
  const [password, setPassword] = useState("demo123");

  return (
    <main className="login-page">
      <section className="login-panel">
        <img src={assetUrl("images/Realty.gif")} alt="Realty" />
        <h1>Welcome to Realty Demo</h1>
        <form
          onSubmit={(event) => {
            event.preventDefault();
            onSignIn();
          }}
        >
          <label>
            Name
            <input value={userName} onChange={(event) => setUserName(event.target.value)} />
          </label>
          <label>
            Password
            <input type="password" value={password} onChange={(event) => setPassword(event.target.value)} />
          </label>
          <button type="submit">
            <Lock size={17} />
            Log in
          </button>
        </form>
        <p>Demo login only. Production authentication should call the SQL-backed `Login` endpoint.</p>
      </section>
    </main>
  );
}

function Content({ activeSection, query, data }) {
  if (activeSection === "dashboard") return <Dashboard data={data} />;
  if (activeSection === "locations") return <Locations query={query} locations={data.locations} />;
  if (activeSection === "tenants") return <Tenants query={query} tenants={data.tenants} />;
  if (activeSection === "contracts") return <Contracts query={query} contracts={data.contracts} />;
  if (activeSection === "rent") return <RentCollection query={query} payments={data.payments} />;
  if (activeSection === "users") return <UsersPanel query={query} users={data.users} />;
  return <Admin manifestItems={data.manifestItems} source={data.source} />;
}

function Dashboard({ data }) {
  return (
    <section className="content-stack">
      <div className="stats-grid">
        {data.dashboard.map((item) => (
          <article className="stat" key={item.label}>
            <span>{item.label}</span>
            <strong>{item.value}</strong>
            <small>{item.note}</small>
          </article>
        ))}
      </div>
      <section className="two-column">
        <Panel title="Collection Run" action="Open rent run">
          <div className="timeline">
            <CalendarDays />
            <div>
              <strong>Next collection date</strong>
              <p>Previewing the flow from `RentCollectionDate.aspx` to receipt posting.</p>
            </div>
          </div>
          <Table rows={data.payments.slice(0, 4)} columns={["tenant", "location", "amount", "status"]} />
        </Panel>
        <Panel title="Migration Status">
          <ul className="status-list">
            <li><span className="done" /> React shell and routing scaffold</li>
            <li><span className="done" /> Legacy procedure inventory</li>
            <li><span className="pending" /> SQL Express export from Phil</li>
            <li><span className="pending" /> Backend API and production auth</li>
          </ul>
        </Panel>
      </section>
    </section>
  );
}

function Locations({ query, locations }) {
  const filtered = filterRows(locations, query);
  return (
    <section className="content-stack">
      <RecordToolbar title="Location Maintenance" cta="New location" />
      <div className="location-grid">
        {filtered.map((location) => (
          <article className="location-card" key={location.id}>
            <img src={assetUrl(location.image)} alt={location.address} />
            <div>
              <span className={`pill ${location.status.toLowerCase()}`}>{location.status}</span>
              <h2>{location.address}</h2>
              <p>{location.suburb}</p>
              <dl>
                <div><dt>Rent</dt><dd>{location.rent}</dd></div>
                <div><dt>Rooms</dt><dd>{location.rooms}</dd></div>
                <div><dt>Managed by</dt><dd>{location.manager}</dd></div>
              </dl>
            </div>
          </article>
        ))}
      </div>
    </section>
  );
}

function Tenants({ query, tenants }) {
  return (
    <section className="content-stack">
      <RecordToolbar title="Tenant Maintenance" cta="New tenant" />
      <Table rows={filterRows(tenants, query)} columns={["name", "phone", "email", "currentLocation", "status"]} />
    </section>
  );
}

function Contracts({ query, contracts }) {
  return (
    <section className="content-stack">
      <RecordToolbar title="Contract Maintenance" cta="New contract" />
      <Table rows={filterRows(contracts, query)} columns={["tenant", "location", "startDate", "endDate", "status", "bond"]} />
    </section>
  );
}

function RentCollection({ query, payments }) {
  const total = useMemo(
    () => payments.reduce((sum, payment) => sum + Number(payment.amount.replace(/[^0-9.]/g, "")), 0),
    [payments]
  );

  return (
    <section className="content-stack">
      <RecordToolbar title="Rent Collection List" cta="Post receipts" />
      <div className="summary-strip">
        <strong>${total.toLocaleString("en-AU", { minimumFractionDigits: 2 })}</strong>
        <span>payments awaiting SQL-backed posting</span>
      </div>
      <Table rows={filterRows(payments, query)} columns={["tenant", "location", "period", "amount", "method", "status"]} />
    </section>
  );
}

function UsersPanel({ query, users }) {
  return (
    <section className="content-stack">
      <RecordToolbar title="User Maintenance" cta="New user" />
      <Table rows={filterRows(users, query)} columns={["name", "login", "role", "lastLogin", "status"]} />
    </section>
  );
}

function Admin({ manifestItems, source }) {
  return (
    <section className="content-stack">
      <Panel title="System Administration" action="Change password">
        <p className="muted">
          This area replaces the legacy admin screen and manifest maintenance pages. Current data source: {source}.
        </p>
        <Table rows={manifestItems} columns={["version", "category", "description", "status"]} />
      </Panel>
    </section>
  );
}

function RecordToolbar({ title, cta }) {
  return (
    <div className="record-toolbar">
      <div>
        <p className="eyebrow">Legacy screen migration</p>
        <h2>{title}</h2>
      </div>
      <button>{cta}</button>
    </div>
  );
}

function Panel({ title, action, children }) {
  return (
    <section className="panel">
      <div className="panel-heading">
        <h2>{title}</h2>
        {action && <button>{action}</button>}
      </div>
      {children}
    </section>
  );
}

function Table({ rows, columns }) {
  return (
    <div className="table-wrap">
      <table>
        <thead>
          <tr>
            {columns.map((column) => (
              <th key={column}>{labelize(column)}</th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((row) => (
            <tr key={row.id ?? `${row.name}-${row.version}`}>
              {columns.map((column) => (
                <td key={column}>{row[column]}</td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

function filterRows(rows, query) {
  const needle = query.trim().toLowerCase();
  if (!needle) return rows;
  return rows.filter((row) => Object.values(row).join(" ").toLowerCase().includes(needle));
}

function labelize(value) {
  return value.replace(/([A-Z])/g, " $1").replace(/^./, (letter) => letter.toUpperCase());
}

function assetUrl(path) {
  return `${import.meta.env.BASE_URL}${path.replace(/^\/+/, "")}`;
}

createRoot(document.getElementById("root")).render(<App />);
