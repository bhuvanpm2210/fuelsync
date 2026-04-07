# ============================================================
#  FuelSync - Airport Fuel Supply & Cost Analyzer
#  Auto-Setup Script for Windows PowerShell
#  Run: .\setup.ps1
# ============================================================

Write-Host ""
Write-Host "=======================================" -ForegroundColor Cyan
Write-Host "  FuelSync Auto-Setup Starting..." -ForegroundColor Cyan
Write-Host "=======================================" -ForegroundColor Cyan
Write-Host ""

# --- Create folder structure ---
Write-Host "[1/5] Creating folder structure..." -ForegroundColor Yellow
New-Item -ItemType Directory -Force -Path "frontend\src" | Out-Null
New-Item -ItemType Directory -Force -Path "backend" | Out-Null
Write-Host "      Done." -ForegroundColor Green

# --- Create frontend/index.html ---
Write-Host "[2/5] Creating frontend files..." -ForegroundColor Yellow

@'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>FuelSync - Airport Fuel Analyzer</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@300;400;500;600;700&display=swap" rel="stylesheet">
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
  </body>
</html>
'@ | Set-Content "frontend\index.html" -Encoding UTF8

# --- Create frontend/src/main.jsx ---
@'
import React from "react";
import ReactDOM from "react-dom/client";
import App from "./App.jsx";

ReactDOM.createRoot(document.getElementById("root")).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
'@ | Set-Content "frontend\src\main.jsx" -Encoding UTF8

# --- Create frontend/package.json ---
@'
{
  "name": "fuelsync-frontend",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "react": "^18.3.1",
    "react-dom": "^18.3.1",
    "recharts": "^2.12.7"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "^4.3.1",
    "vite": "^5.4.2"
  }
}
'@ | Set-Content "frontend\package.json" -Encoding UTF8

# --- Create vite.config.js ---
@'
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
});
'@ | Set-Content "frontend\vite.config.js" -Encoding UTF8

# --- Create App.jsx (full app) ---
$appJsx = @'
import { useState, useEffect } from "react";
import { BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer, Cell, LineChart, Line, PieChart, Pie, Legend } from "recharts";

const SUPPLIERS = [
  { id: 1, name: "Indian Oil Corporation", shortName: "IOC",    fuel_capacity: 850000, price_per_liter: 89.5, reliability: 98, color: "#f97316" },
  { id: 2, name: "Bharat Petroleum",       shortName: "BPCL",   fuel_capacity: 620000, price_per_liter: 87.2, reliability: 96, color: "#3b82f6" },
  { id: 3, name: "Hindustan Petroleum",    shortName: "HPCL",   fuel_capacity: 540000, price_per_liter: 88.0, reliability: 94, color: "#22c55e" },
  { id: 4, name: "Nayara Energy",          shortName: "NAYARA", fuel_capacity: 310000, price_per_liter: 86.5, reliability: 91, color: "#a855f7" },
];

const AIRLINES = [
  { id: 1, name: "IndiGo",        code: "6E", fleet_size: 320, color: "#1e6fbf" },
  { id: 2, name: "Air India",     code: "AI", fleet_size: 113, color: "#e31837" },
  { id: 3, name: "SpiceJet",      code: "SG", fleet_size:  90, color: "#ff6600" },
  { id: 4, name: "Vistara",       code: "UK", fleet_size:  54, color: "#7c3aed" },
  { id: 5, name: "Go First",      code: "G8", fleet_size:  57, color: "#0891b2" },
  { id: 6, name: "Air Asia India",code: "I5", fleet_size:  33, color: "#dc2626" },
];

const FUEL_ALLOCS = [
  { airline_id: 1, supplier_id: 1, fuel_amount_per_day: 280000 },
  { airline_id: 1, supplier_id: 2, fuel_amount_per_day: 150000 },
  { airline_id: 2, supplier_id: 1, fuel_amount_per_day: 210000 },
  { airline_id: 2, supplier_id: 3, fuel_amount_per_day: 120000 },
  { airline_id: 3, supplier_id: 2, fuel_amount_per_day:  95000 },
  { airline_id: 3, supplier_id: 4, fuel_amount_per_day:  45000 },
  { airline_id: 4, supplier_id: 1, fuel_amount_per_day:  78000 },
  { airline_id: 4, supplier_id: 3, fuel_amount_per_day:  42000 },
  { airline_id: 5, supplier_id: 2, fuel_amount_per_day:  68000 },
  { airline_id: 5, supplier_id: 4, fuel_amount_per_day:  32000 },
  { airline_id: 6, supplier_id: 3, fuel_amount_per_day:  41000 },
  { airline_id: 6, supplier_id: 4, fuel_amount_per_day:  19000 },
];

const AIRCRAFT = [
  { airline_id: 1, type: "A320neo",  consumption: 2.5, range_km: 6300  },
  { airline_id: 2, type: "B787-8",   consumption: 5.4, range_km: 13620 },
  { airline_id: 3, type: "B737-800", consumption: 3.1, range_km: 5765  },
  { airline_id: 4, type: "A320neo",  consumption: 2.5, range_km: 6300  },
  { airline_id: 5, type: "A320ceo",  consumption: 2.9, range_km: 5700  },
  { airline_id: 6, type: "A320ceo",  consumption: 2.9, range_km: 5700  },
];

const WEEKLY = [
  { day: "Mon", fuel: 1820000, cost: 161290000 },
  { day: "Tue", fuel: 1650000, cost: 146175000 },
  { day: "Wed", fuel: 1980000, cost: 175410000 },
  { day: "Thu", fuel: 1750000, cost: 155125000 },
  { day: "Fri", fuel: 2100000, cost: 186060000 },
  { day: "Sat", fuel: 1920000, cost: 170112000 },
  { day: "Sun", fuel: 1180000, cost: 104541000 },
];

const AC_TYPES = [
  { type: "Narrow-body (A320/B737)", consumption: 2.7 },
  { type: "Wide-body (B787/A330)",   consumption: 5.4 },
  { type: "Regional Jet (ATR/CRJ)", consumption: 1.6 },
  { type: "Jumbo (B747/A380)",       consumption: 10.5 },
];

const DESTINATIONS = [
  { city: "Mumbai",    distance: 1148,  code: "BOM" },
  { city: "Chennai",   distance: 2169,  code: "MAA" },
  { city: "Kolkata",   distance: 1305,  code: "CCU" },
  { city: "Bangalore", distance: 1740,  code: "BLR" },
  { city: "Dubai",     distance: 2193,  code: "DXB" },
  { city: "Singapore", distance: 4150,  code: "SIN" },
  { city: "London",    distance: 6700,  code: "LHR" },
  { city: "New York",  distance: 11760, code: "JFK" },
];

const fmt    = (n) => n >= 1e6 ? `${(n/1e6).toFixed(2)}M` : `${(n/1e3).toFixed(0)}K`;
const fmtCr  = (n) => `Rs.${(n/1e7).toFixed(2)} Cr`;

function getAirlines() {
  return AIRLINES.map((a) => {
    const allocs = FUEL_ALLOCS.filter((f) => f.airline_id === a.id);
    const totalFuel = allocs.reduce((s, f) => s + f.fuel_amount_per_day, 0);
    const totalCost = allocs.reduce((s, f) => {
      const sup = SUPPLIERS.find((sp) => sp.id === f.supplier_id);
      return s + f.fuel_amount_per_day * sup.price_per_liter;
    }, 0);
    return { ...a, totalFuel, totalCost, allocs, aircraft: AIRCRAFT.find((ac) => ac.airline_id === a.id) };
  });
}

function getSuppliers() {
  return SUPPLIERS.map((s) => {
    const allocs = FUEL_ALLOCS.filter((f) => f.supplier_id === s.id);
    const totalAllocated = allocs.reduce((sum, f) => sum + f.fuel_amount_per_day, 0);
    const totalRevenue   = totalAllocated * s.price_per_liter;
    const utilization    = ((totalAllocated / s.fuel_capacity) * 100).toFixed(1);
    return { ...s, totalAllocated, totalRevenue, utilization };
  });
}

const NAV = [
  { id: "dashboard",         label: "Dashboard",  icon: "▦" },
  { id: "suppliers",         label: "Suppliers",  icon: "⛽" },
  { id: "airlines",          label: "Airlines",   icon: "✈" },
  { id: "fuel-analysis",     label: "Analysis",   icon: "📊" },
  { id: "travel-estimation", label: "Estimator",  icon: "🗺" },
];

const TITLES = { dashboard: "Dashboard Overview", suppliers: "Fuel Suppliers", airlines: "Airlines", "fuel-analysis": "Fuel Analysis", "travel-estimation": "Travel Estimator" };

// ---------- STAT CARD ----------
function StatCard({ label, value, sub, icon, accent, dark, trend }) {
  const [hov, setHov] = useState(false);
  return (
    <div onMouseEnter={() => setHov(true)} onMouseLeave={() => setHov(false)}
      style={{ background: dark ? "#111827" : "#fff", border: `1px solid ${dark ? "rgba(255,255,255,.06)" : "rgba(0,0,0,.07)"}`, borderRadius: 12, padding: "20px 22px", position: "relative", overflow: "hidden", transform: hov ? "translateY(-2px)" : "none", boxShadow: hov ? "0 8px 24px rgba(0,0,0,.15)" : "none", transition: "all .2s" }}>
      <div style={{ position: "absolute", top: 0, left: 0, right: 0, height: 3, background: accent, borderRadius: "12px 12px 0 0" }} />
      <div style={{ display: "flex", justifyContent: "space-between" }}>
        <div>
          <div style={{ fontSize: 10, color: dark ? "rgba(255,255,255,.4)" : "#888", letterSpacing: 1, textTransform: "uppercase", fontWeight: 600, marginBottom: 8 }}>{label}</div>
          <div style={{ fontSize: 22, fontWeight: 700, color: dark ? "#fff" : "#1a202c" }}>{value}</div>
          {sub   && <div style={{ fontSize: 11, color: dark ? "rgba(255,255,255,.35)" : "#999", marginTop: 6 }}>{sub}</div>}
          {trend != null && <div style={{ fontSize: 11, color: trend >= 0 ? "#22c55e" : "#ef4444", marginTop: 6 }}>{trend >= 0 ? "↑" : "↓"} {Math.abs(trend)}% vs yesterday</div>}
        </div>
        <div style={{ fontSize: 24, background: `${accent}18`, padding: 10, borderRadius: 10 }}>{icon}</div>
      </div>
    </div>
  );
}

// ---------- DASHBOARD ----------
function Dashboard({ dark }) {
  const airlineData  = getAirlines();
  const totalFuel    = airlineData.reduce((s, a) => s + a.totalFuel, 0);
  const totalCost    = airlineData.reduce((s, a) => s + a.totalCost, 0);
  const avgPrice     = SUPPLIERS.reduce((s, sp) => s + sp.price_per_liter, 0) / SUPPLIERS.length;
  const card = dark ? "#111827" : "#fff";
  const border = dark ? "rgba(255,255,255,.06)" : "rgba(0,0,0,.07)";
  const muted = dark ? "rgba(255,255,255,.4)" : "#888";
  const primary = dark ? "#fff" : "#1a202c";
  const tip = { background: dark ? "#1e2a3a" : "#fff", border: `1px solid ${border}`, borderRadius: 8, color: primary, fontSize: 12 };

  return (
    <div style={{ maxWidth: 1300 }}>
      <div style={{ marginBottom: 22 }}>
        <div style={{ fontSize: 20, fontWeight: 700, color: primary }}>Good morning, Admin 👋</div>
        <div style={{ color: muted, fontSize: 13, marginTop: 4 }}>Today's fuel operations — IGI Airport, New Delhi</div>
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(5,1fr)", gap: 14, marginBottom: 22 }}>
        <StatCard label="Fuel Suppliers" value={SUPPLIERS.length} sub="Active at DEL" icon="⛽" accent="#38bdf8" dark={dark} trend={0} />
        <StatCard label="Airlines Served" value={AIRLINES.length} sub="Operating today" icon="✈" accent="#818cf8" dark={dark} trend={16.7} />
        <StatCard label="Total Fuel/Day" value={fmt(totalFuel)+" L"} sub="All carriers" icon="🛢" accent="#f97316" dark={dark} trend={3.2} />
        <StatCard label="Daily Revenue" value={fmtCr(totalCost)} sub="All suppliers" icon="💰" accent="#22c55e" dark={dark} trend={5.1} />
        <StatCard label="Avg Price" value={`Rs.${avgPrice.toFixed(2)}/L`} sub="Weighted avg" icon="📈" accent="#f43f5e" dark={dark} trend={-1.4} />
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "2fr 1fr", gap: 14, marginBottom: 14 }}>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Weekly Fuel Usage (Liters)</div>
          <ResponsiveContainer width="100%" height={210}>
            <BarChart data={WEEKLY} barSize={32}><XAxis dataKey="day" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} /><YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} tickFormatter={(v) => `${(v/1e6).toFixed(1)}M`} /><Tooltip contentStyle={tip} formatter={(v) => [`${(v/1e6).toFixed(2)}M L`,"Fuel"]} /><Bar dataKey="fuel" fill="#38bdf8" radius={[4,4,0,0]} /></BarChart>
          </ResponsiveContainer>
        </div>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 8 }}>Fuel by Airline</div>
          <ResponsiveContainer width="100%" height={165}>
            <PieChart><Pie data={airlineData.map((a) => ({ name: a.code, value: a.totalFuel, color: a.color }))} cx="50%" cy="50%" innerRadius={45} outerRadius={70} dataKey="value" paddingAngle={2}>{airlineData.map((a, i) => <Cell key={i} fill={a.color} />)}</Pie><Tooltip contentStyle={tip} formatter={(v) => [`${(v/1000).toFixed(0)}K L`,"Fuel"]} /></PieChart>
          </ResponsiveContainer>
          <div style={{ display: "flex", flexWrap: "wrap", gap: 5 }}>
            {airlineData.map((a, i) => <div key={i} style={{ display: "flex", alignItems: "center", gap: 4, fontSize: 10, color: muted }}><div style={{ width: 8, height: 8, borderRadius: 2, background: a.color }} />{a.code}</div>)}
          </div>
        </div>
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 14 }}>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Daily Cost Trend (Rs. Crore)</div>
          <ResponsiveContainer width="100%" height={175}>
            <LineChart data={WEEKLY}><XAxis dataKey="day" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} /><YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} tickFormatter={(v) => `${(v/1e7).toFixed(0)}Cr`} /><Tooltip contentStyle={tip} formatter={(v) => [`Rs.${(v/1e7).toFixed(2)} Cr`,"Cost"]} /><Line type="monotone" dataKey="cost" stroke="#22c55e" strokeWidth={2} dot={{ fill: "#22c55e", r: 3 }} /></LineChart>
          </ResponsiveContainer>
        </div>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 16 }}>Airline Fuel Summary</div>
          {airlineData.map((a) => (
            <div key={a.id} style={{ marginBottom: 10 }}>
              <div style={{ display: "flex", justifyContent: "space-between", fontSize: 12, marginBottom: 4 }}><span style={{ color: primary, fontWeight: 500 }}>{a.name}</span><span style={{ color: muted }}>{fmt(a.totalFuel)} L</span></div>
              <div style={{ height: 5, background: dark ? "rgba(255,255,255,.06)" : "#f0f0f0", borderRadius: 3 }}><div style={{ height: "100%", width: `${(a.totalFuel/totalFuel)*100}%`, background: a.color, borderRadius: 3 }} /></div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

// ---------- SUPPLIERS ----------
function Suppliers({ dark }) {
  const data = getSuppliers();
  const card = dark ? "#111827" : "#fff"; const border = dark ? "rgba(255,255,255,.06)" : "rgba(0,0,0,.07)"; const muted = dark ? "rgba(255,255,255,.4)" : "#888"; const primary = dark ? "#fff" : "#1a202c";
  const tip = { background: dark ? "#1e2a3a" : "#fff", border: `1px solid ${border}`, borderRadius: 8, color: primary, fontSize: 12 };
  return (
    <div style={{ maxWidth: 1200 }}>
      <div style={{ marginBottom: 22 }}><div style={{ fontSize: 20, fontWeight: 700, color: primary }}>Fuel Suppliers</div><div style={{ color: muted, fontSize: 13, marginTop: 4 }}>Authorized suppliers at IGI Airport</div></div>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(3,1fr)", gap: 14, marginBottom: 22 }}>
        {[{ label: "Total Suppliers", value: data.length }, { label: "Total Capacity", value: fmt(data.reduce((s,d)=>s+d.fuel_capacity,0))+" L/day" }, { label: "Total Revenue", value: fmtCr(data.reduce((s,d)=>s+d.totalRevenue,0))+"/day" }].map((item,i) => (
          <div key={i} style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: "18px 20px" }}><div style={{ fontSize: 10, color: muted, textTransform: "uppercase", letterSpacing: 1, marginBottom: 6 }}>{item.label}</div><div style={{ fontSize: 22, fontWeight: 700, color: primary }}>{item.value}</div></div>
        ))}
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(2,1fr)", gap: 14, marginBottom: 22 }}>
        {data.map((s) => (
          <div key={s.id} style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20, borderTop: `3px solid ${s.color}` }}>
            <div style={{ display: "flex", justifyContent: "space-between", marginBottom: 14 }}>
              <div><div style={{ fontSize: 14, fontWeight: 700, color: primary }}>{s.name}</div><div style={{ fontSize: 11, color: muted }}>{s.shortName}</div></div>
              <div style={{ padding: "3px 8px", borderRadius: 20, fontSize: 10, fontWeight: 600, background: `${s.color}20`, color: s.color }}>{s.reliability}% SLA</div>
            </div>
            <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 10, marginBottom: 14 }}>
              {[{ l: "Capacity", v: `${fmt(s.fuel_capacity)} L/day` },{ l: "Price/L", v: `Rs.${s.price_per_liter}` },{ l: "Allocated", v: `${fmt(s.totalAllocated)} L/day` },{ l: "Revenue", v: fmtCr(s.totalRevenue) }].map((item,i) => (
                <div key={i}><div style={{ fontSize: 10, color: muted, marginBottom: 2 }}>{item.l}</div><div style={{ fontSize: 13, fontWeight: 600, color: primary }}>{item.v}</div></div>
              ))}
            </div>
            <div><div style={{ display: "flex", justifyContent: "space-between", fontSize: 10, color: muted, marginBottom: 4 }}><span>Utilization</span><span style={{ color: s.color, fontWeight: 600 }}>{s.utilization}%</span></div><div style={{ height: 6, background: dark ? "rgba(255,255,255,.06)" : "#f0f0f0", borderRadius: 3 }}><div style={{ height: "100%", width: `${s.utilization}%`, background: s.color, borderRadius: 3 }} /></div></div>
          </div>
        ))}
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 14 }}>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Capacity vs Allocated</div>
          <ResponsiveContainer width="100%" height={200}><BarChart data={data}><XAxis dataKey="shortName" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} /><YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} tickFormatter={(v)=>`${(v/1e6).toFixed(1)}M`} /><Tooltip contentStyle={tip} formatter={(v)=>[fmt(v)+" L"]} /><Bar dataKey="fuel_capacity" name="Capacity" fill={dark?"rgba(255,255,255,.08)":"#e5e7eb"} radius={[4,4,0,0]} /><Bar dataKey="totalAllocated" name="Allocated" radius={[4,4,0,0]}>{data.map((s,i)=><Cell key={i} fill={s.color} />)}</Bar></BarChart></ResponsiveContainer>
        </div>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Price per Liter (Rs.)</div>
          <ResponsiveContainer width="100%" height={200}><BarChart data={data} barSize={44}><XAxis dataKey="shortName" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} /><YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} domain={[84,92]} /><Tooltip contentStyle={tip} formatter={(v)=>[`Rs.${v}`,"Price/L"]} /><Bar dataKey="price_per_liter" radius={[4,4,0,0]}>{data.map((s,i)=><Cell key={i} fill={s.color} />)}</Bar></BarChart></ResponsiveContainer>
        </div>
      </div>
    </div>
  );
}

// ---------- AIRLINES ----------
function Airlines({ dark }) {
  const [sel, setSel] = useState(null);
  const data = getAirlines();
  const card = dark ? "#111827" : "#fff"; const border = dark ? "rgba(255,255,255,.06)" : "rgba(0,0,0,.07)"; const muted = dark ? "rgba(255,255,255,.4)" : "#888"; const primary = dark ? "#fff" : "#1a202c";
  const tip = { background: dark ? "#1e2a3a" : "#fff", border: `1px solid ${border}`, borderRadius: 8, color: primary, fontSize: 12 };
  const selA = data.find((a) => a.id === sel);
  return (
    <div style={{ maxWidth: 1200 }}>
      <div style={{ marginBottom: 22 }}><div style={{ fontSize: 20, fontWeight: 700, color: primary }}>Airlines</div><div style={{ color: muted, fontSize: 13, marginTop: 4 }}>Click a row to view details</div></div>
      <div style={{ display: "grid", gridTemplateColumns: sel ? "1fr 300px" : "1fr", gap: 16, alignItems: "start" }}>
        <div>
          <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20, marginBottom: 14 }}>
            <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Fuel Consumption per Day (Liters)</div>
            <ResponsiveContainer width="100%" height={190}><BarChart data={data} barSize={34}><XAxis dataKey="code" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} /><YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} tickFormatter={(v)=>`${(v/1e3).toFixed(0)}K`} /><Tooltip contentStyle={tip} formatter={(v)=>[fmt(v)+" L","Fuel"]} /><Bar dataKey="totalFuel" radius={[4,4,0,0]} onClick={(d)=>setSel(d.id===sel?null:d.id)} style={{ cursor:"pointer" }}>{data.map((a,i)=><Cell key={i} fill={a.color} opacity={sel&&a.id!==sel?0.3:1} />)}</Bar></BarChart></ResponsiveContainer>
          </div>
          <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, overflow: "hidden" }}>
            <div style={{ padding: "14px 20px", borderBottom: `1px solid ${border}`, fontSize: 13, fontWeight: 600, color: primary }}>Airline Fuel Register</div>
            <table style={{ width: "100%", borderCollapse: "collapse" }}>
              <thead><tr style={{ background: dark?"rgba(255,255,255,.02)":"#f9fafb" }}>{["Airline","Code","Fleet","Fuel/Day","Daily Cost","Aircraft",""].map((h,i)=><th key={i} style={{ padding:"9px 14px",textAlign:"left",fontSize:10,color:muted,fontWeight:600 }}>{h}</th>)}</tr></thead>
              <tbody>
                {data.map((a) => (
                  <tr key={a.id} onClick={()=>setSel(a.id===sel?null:a.id)} style={{ borderBottom:`1px solid ${border}`,cursor:"pointer",background:sel===a.id?`${a.color}12`:"transparent" }}>
                    <td style={{ padding:"11px 14px" }}><div style={{ display:"flex",alignItems:"center",gap:8 }}><div style={{ width:28,height:28,borderRadius:6,background:a.color,display:"flex",alignItems:"center",justifyContent:"center",fontSize:13 }}>✈</div><span style={{ fontSize:13,fontWeight:500,color:primary }}>{a.name}</span></div></td>
                    <td style={{ padding:"11px 14px",fontSize:11,color:muted }}>{a.code}</td>
                    <td style={{ padding:"11px 14px",fontSize:13,color:primary }}>{a.fleet_size}</td>
                    <td style={{ padding:"11px 14px",fontSize:13,color:primary,fontWeight:500 }}>{fmt(a.totalFuel)} L</td>
                    <td style={{ padding:"11px 14px",fontSize:13,color:"#22c55e",fontWeight:500 }}>{fmtCr(a.totalCost)}</td>
                    <td style={{ padding:"11px 14px",fontSize:11,color:muted }}>{a.aircraft?.type}</td>
                    <td style={{ padding:"11px 14px",fontSize:10,color:a.color,fontWeight:600 }}>{sel===a.id?"▲":"▼"}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
        {selA && (
          <div style={{ background:dark?"#0d1526":"#f8fafc",border:`1px solid ${border}`,borderRadius:12,padding:20,position:"sticky",top:80 }}>
            <div style={{ display:"flex",justifyContent:"space-between",alignItems:"center",marginBottom:16 }}>
              <div style={{ display:"flex",alignItems:"center",gap:10 }}><div style={{ width:36,height:36,borderRadius:8,background:selA.color,display:"flex",alignItems:"center",justifyContent:"center",fontSize:16 }}>✈</div><div><div style={{ fontSize:14,fontWeight:700,color:primary }}>{selA.name}</div><div style={{ fontSize:11,color:muted }}>{selA.code}</div></div></div>
              <button onClick={()=>setSel(null)} style={{ background:"none",border:"none",cursor:"pointer",color:muted,fontSize:16 }}>✕</button>
            </div>
            <div style={{ display:"grid",gridTemplateColumns:"1fr 1fr",gap:8,marginBottom:14 }}>
              {[{l:"Fleet",v:selA.fleet_size+" ac"},{l:"Fuel/day",v:fmt(selA.totalFuel)+" L"},{l:"Cost/day",v:fmtCr(selA.totalCost)},{l:"Aircraft",v:selA.aircraft?.type}].map((item,i)=>(
                <div key={i} style={{ background:card,padding:10,borderRadius:8,border:`1px solid ${border}` }}><div style={{ fontSize:10,color:muted,marginBottom:3 }}>{item.l}</div><div style={{ fontSize:12,fontWeight:600,color:primary }}>{item.v}</div></div>
              ))}
            </div>
            <div style={{ fontSize:11,fontWeight:600,color:muted,marginBottom:8 }}>FUEL SUPPLIERS</div>
            {selA.allocs.map((alloc,i)=>{
              const sup=SUPPLIERS.find((s)=>s.id===alloc.supplier_id);
              return(<div key={i} style={{ background:card,border:`1px solid ${border}`,borderRadius:8,padding:12,marginBottom:8 }}><div style={{ display:"flex",justifyContent:"space-between",marginBottom:4 }}><span style={{ fontSize:12,fontWeight:500,color:primary }}>{sup.name}</span><span style={{ fontSize:11,color:sup.color,fontWeight:600 }}>Rs.{sup.price_per_liter}/L</span></div><div style={{ fontSize:11,color:muted }}>{fmt(alloc.fuel_amount_per_day)} L/day</div><div style={{ height:4,background:dark?"rgba(255,255,255,.06)":"#f0f0f0",borderRadius:2,marginTop:8 }}><div style={{ height:"100%",width:`${(alloc.fuel_amount_per_day/selA.totalFuel)*100}%`,background:sup.color,borderRadius:2 }} /></div></div>);
            })}
          </div>
        )}
      </div>
    </div>
  );
}

// ---------- FUEL ANALYSIS ----------
function FuelAnalysis({ dark }) {
  const airlineData = getAirlines();
  const supplierData = getSuppliers();
  const totalFuel = airlineData.reduce((s,a)=>s+a.totalFuel,0);
  const card = dark?"#111827":"#fff"; const border=dark?"rgba(255,255,255,.06)":"rgba(0,0,0,.07)"; const muted=dark?"rgba(255,255,255,.4)":"#888"; const primary=dark?"#fff":"#1a202c";
  const tip={background:dark?"#1e2a3a":"#fff",border:`1px solid ${border}`,borderRadius:8,color:primary,fontSize:12};
  const handleExport=()=>{
    const rows=airlineData.map((a)=>`${a.name},${a.code},${a.totalFuel},${(a.totalCost/1e7).toFixed(2)}`).join("\n");
    const csv=`Airline,Code,Fuel (L/day),Cost (Cr/day)\n${rows}`;
    const blob=new Blob([csv],{type:"text/csv"});
    const url=URL.createObjectURL(blob);
    const el=document.createElement("a");el.href=url;el.download="fuel_analysis_DEL.csv";el.click();
  };
  return (
    <div style={{ maxWidth:1200 }}>
      <div style={{ marginBottom:22 }}><div style={{ fontSize:20,fontWeight:700,color:primary }}>Fuel Analysis</div><div style={{ color:muted,fontSize:13,marginTop:4 }}>Detailed breakdown for IGI Airport</div></div>
      <div style={{ display:"grid",gridTemplateColumns:"repeat(4,1fr)",gap:12,marginBottom:18,padding:16,background:card,borderRadius:12,border:`1px solid ${border}` }}>
        {[{label:"Highest Usage",value:"IndiGo",sub:"430K L/day",color:"#1e6fbf"},{label:"Most Expensive",value:"IOC",sub:"Rs.89.50/L",color:"#f97316"},{label:"Cheapest",value:"Nayara",sub:"Rs.86.50/L",color:"#a855f7"},{label:"Peak Day",value:"Friday",sub:"2.1M L",color:"#22c55e"}].map((item,i)=>(
          <div key={i} style={{ textAlign:"center" }}><div style={{ fontSize:10,color:muted,textTransform:"uppercase",letterSpacing:1,marginBottom:4 }}>{item.label}</div><div style={{ fontSize:15,fontWeight:700,color:item.color }}>{item.value}</div><div style={{ fontSize:11,color:muted }}>{item.sub}</div></div>
        ))}
      </div>
      <div style={{ display:"grid",gridTemplateColumns:"1fr 1fr",gap:14,marginBottom:14 }}>
        <div style={{ background:card,border:`1px solid ${border}`,borderRadius:12,padding:20 }}>
          <div style={{ fontSize:13,fontWeight:600,color:primary,marginBottom:14 }}>Airline Fuel Volume (L/day)</div>
          <ResponsiveContainer width="100%" height={195}><BarChart data={airlineData} barSize={32}><XAxis dataKey="code" tick={{fill:muted,fontSize:11}} axisLine={false} tickLine={false} /><YAxis tick={{fill:muted,fontSize:11}} axisLine={false} tickLine={false} tickFormatter={(v)=>`${(v/1e3).toFixed(0)}K`} /><Tooltip contentStyle={tip} formatter={(v)=>[fmt(v)+" L","Volume"]} /><Bar dataKey="totalFuel" radius={[4,4,0,0]}>{airlineData.map((a,i)=><Cell key={i} fill={a.color} />)}</Bar></BarChart></ResponsiveContainer>
        </div>
        <div style={{ background:card,border:`1px solid ${border}`,borderRadius:12,padding:20 }}>
          <div style={{ fontSize:13,fontWeight:600,color:primary,marginBottom:14 }}>Airline Daily Cost (Rs. Cr)</div>
          <ResponsiveContainer width="100%" height={195}><BarChart data={airlineData.map((a)=>({...a,costCr:parseFloat((a.totalCost/1e7).toFixed(2))}))} barSize={32}><XAxis dataKey="code" tick={{fill:muted,fontSize:11}} axisLine={false} tickLine={false} /><YAxis tick={{fill:muted,fontSize:11}} axisLine={false} tickLine={false} /><Tooltip contentStyle={tip} formatter={(v)=>[`Rs.${v} Cr`,"Cost"]} /><Bar dataKey="costCr" radius={[4,4,0,0]}>{airlineData.map((a,i)=><Cell key={i} fill={a.color} />)}</Bar></BarChart></ResponsiveContainer>
        </div>
      </div>
      <div style={{ display:"grid",gridTemplateColumns:"1fr 1fr",gap:14,marginBottom:14 }}>
        <div style={{ background:card,border:`1px solid ${border}`,borderRadius:12,padding:20 }}>
          <div style={{ fontSize:13,fontWeight:600,color:primary,marginBottom:14 }}>Weekly Volume vs Cost</div>
          <ResponsiveContainer width="100%" height={195}><LineChart data={WEEKLY.map((w)=>({...w,fuelM:parseFloat((w.fuel/1e6).toFixed(2)),costCr:parseFloat((w.cost/1e7).toFixed(2))}))}><XAxis dataKey="day" tick={{fill:muted,fontSize:11}} axisLine={false} tickLine={false} /><YAxis yAxisId="l" tick={{fill:muted,fontSize:10}} axisLine={false} tickLine={false} tickFormatter={(v)=>`${v}M`} /><YAxis yAxisId="r" orientation="right" tick={{fill:muted,fontSize:10}} axisLine={false} tickLine={false} tickFormatter={(v)=>`${v}Cr`} /><Tooltip contentStyle={tip} /><Line yAxisId="l" type="monotone" dataKey="fuelM" stroke="#38bdf8" strokeWidth={2} dot={{r:3,fill:"#38bdf8"}} name="Fuel (M L)" /><Line yAxisId="r" type="monotone" dataKey="costCr" stroke="#22c55e" strokeWidth={2} dot={{r:3,fill:"#22c55e"}} name="Cost (Cr)" /><Legend wrapperStyle={{fontSize:11,color:muted}} /></LineChart></ResponsiveContainer>
        </div>
        <div style={{ background:card,border:`1px solid ${border}`,borderRadius:12,padding:20 }}>
          <div style={{ fontSize:13,fontWeight:600,color:primary,marginBottom:14 }}>Supplier Revenue (Rs. Cr/day)</div>
          <ResponsiveContainer width="100%" height={195}><BarChart data={supplierData.map((s)=>({...s,rev:parseFloat((s.totalRevenue/1e7).toFixed(2))}))} barSize={40}><XAxis dataKey="shortName" tick={{fill:muted,fontSize:11}} axisLine={false} tickLine={false} /><YAxis tick={{fill:muted,fontSize:11}} axisLine={false} tickLine={false} /><Tooltip contentStyle={tip} formatter={(v)=>[`Rs.${v} Cr`,"Revenue"]} /><Bar dataKey="rev" radius={[4,4,0,0]}>{supplierData.map((s,i)=><Cell key={i} fill={s.color} />)}</Bar></BarChart></ResponsiveContainer>
        </div>
      </div>
      <div style={{ background:card,border:`1px solid ${border}`,borderRadius:12,overflow:"hidden" }}>
        <div style={{ padding:"14px 20px",borderBottom:`1px solid ${border}`,display:"flex",justifyContent:"space-between",alignItems:"center" }}>
          <div style={{ fontSize:13,fontWeight:600,color:primary }}>Detailed Cost Analysis</div>
          <button onClick={handleExport} style={{ background:"rgba(56,189,248,.1)",border:"1px solid rgba(56,189,248,.3)",color:"#38bdf8",borderRadius:6,padding:"6px 14px",fontSize:12,cursor:"pointer",fontWeight:500 }}>↓ Export CSV</button>
        </div>
        <table style={{ width:"100%",borderCollapse:"collapse" }}>
          <thead><tr style={{ background:dark?"rgba(255,255,255,.02)":"#f9fafb" }}>{["Airline","Aircraft","Fuel (L/day)","Cost/day","Rs./Liter","% of Total"].map((h)=><th key={h} style={{ padding:"9px 14px",textAlign:"left",fontSize:10,color:muted,fontWeight:600 }}>{h}</th>)}</tr></thead>
          <tbody>
            {airlineData.map((a)=>{
              const cpl=(a.totalCost/a.totalFuel).toFixed(2);
              const pct=((a.totalFuel/totalFuel)*100).toFixed(1);
              return(<tr key={a.id} style={{ borderBottom:`1px solid ${border}` }}><td style={{ padding:"11px 14px" }}><div style={{ display:"flex",alignItems:"center",gap:8 }}><div style={{ width:8,height:8,borderRadius:2,background:a.color }} /><span style={{ fontSize:13,color:primary,fontWeight:500 }}>{a.name}</span></div></td><td style={{ padding:"11px 14px",fontSize:11,color:muted }}>{a.aircraft?.type||"—"}</td><td style={{ padding:"11px 14px",fontSize:12,color:primary,fontFamily:"monospace" }}>{fmt(a.totalFuel)}</td><td style={{ padding:"11px 14px",fontSize:12,color:"#22c55e",fontWeight:500 }}>{fmtCr(a.totalCost)}</td><td style={{ padding:"11px 14px",fontSize:12,color:primary }}>Rs.{cpl}</td><td style={{ padding:"11px 14px" }}><div style={{ display:"flex",alignItems:"center",gap:8 }}><div style={{ flex:1,height:5,background:dark?"rgba(255,255,255,.06)":"#f0f0f0",borderRadius:3 }}><div style={{ height:"100%",width:`${pct}%`,background:a.color,borderRadius:3 }} /></div><span style={{ fontSize:10,color:muted,minWidth:34 }}>{pct}%</span></div></td></tr>);
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}

// ---------- TRAVEL ESTIMATOR ----------
function TravelEstimation({ dark }) {
  const [fuel, setFuel] = useState(50000);
  const [acType, setAcType] = useState(AC_TYPES[0].type);
  const card=dark?"#111827":"#fff"; const border=dark?"rgba(255,255,255,.06)":"rgba(0,0,0,.07)"; const muted=dark?"rgba(255,255,255,.4)":"#888"; const primary=dark?"#fff":"#1a202c"; const inputBg=dark?"#0d1526":"#f8fafc";
  const sel = AC_TYPES.find((a)=>a.type===acType)||AC_TYPES[0];
  const distKm = Math.round(fuel/sel.consumption);
  const distMi = Math.round(distKm*0.621371);
  const hrs = (distKm/850).toFixed(1);
  const reachable = DESTINATIONS.filter((d)=>d.distance<=distKm);
  const missed = DESTINATIONS.filter((d)=>d.distance>distKm).sort((a,b)=>a.distance-b.distance)[0];
  return (
    <div style={{ maxWidth:1100 }}>
      <div style={{ marginBottom:22 }}><div style={{ fontSize:20,fontWeight:700,color:primary }}>Travel Estimator</div><div style={{ color:muted,fontSize:13,marginTop:4 }}>Calculate flight range based on fuel</div></div>
      <div style={{ display:"grid",gridTemplateColumns:"360px 1fr",gap:20 }}>
        <div>
          <div style={{ background:card,border:`1px solid ${border}`,borderRadius:12,padding:22,marginBottom:14 }}>
            <div style={{ fontSize:13,fontWeight:600,color:primary,marginBottom:20 }}>Parameters</div>
            <div style={{ marginBottom:20 }}>
              <label style={{ fontSize:10,color:muted,letterSpacing:1,textTransform:"uppercase",fontWeight:600,display:"block",marginBottom:8 }}>Fuel Volume (Liters)</label>
              <input type="number" value={fuel} onChange={(e)=>setFuel(Math.max(0,Number(e.target.value)))} style={{ width:"100%",padding:"10px 14px",background:inputBg,border:`1px solid ${border}`,borderRadius:8,color:primary,fontSize:16,fontWeight:600,outline:"none",boxSizing:"border-box" }} />
              <input type="range" min={1000} max={250000} step={1000} value={fuel} onChange={(e)=>setFuel(Number(e.target.value))} style={{ width:"100%",marginTop:10,accentColor:"#38bdf8" }} />
              <div style={{ display:"flex",justifyContent:"space-between",fontSize:10,color:muted }}><span>1,000 L</span><span>250,000 L</span></div>
            </div>
            <div style={{ marginBottom:20 }}>
              <label style={{ fontSize:10,color:muted,letterSpacing:1,textTransform:"uppercase",fontWeight:600,display:"block",marginBottom:8 }}>Aircraft Type</label>
              <select value={acType} onChange={(e)=>setAcType(e.target.value)} style={{ width:"100%",padding:"10px 14px",background:inputBg,border:`1px solid ${border}`,borderRadius:8,color:primary,fontSize:13,outline:"none" }}>
                {AC_TYPES.map((a)=><option key={a.type} value={a.type}>{a.type}</option>)}
              </select>
              <div style={{ fontSize:11,color:muted,marginTop:6 }}>{sel.consumption} L/km burn rate</div>
            </div>
            <div style={{ display:"flex",flexWrap:"wrap",gap:6 }}>
              {[{label:"Short",fuel:15000},{label:"Domestic",fuel:30000},{label:"Regional",fuel:60000},{label:"Long Haul",fuel:120000}].map((p)=>(
                <button key={p.label} onClick={()=>setFuel(p.fuel)} style={{ padding:"5px 12px",background:fuel===p.fuel?"rgba(56,189,248,.15)":"transparent",border:`1px solid ${fuel===p.fuel?"#38bdf8":border}`,borderRadius:20,color:fuel===p.fuel?"#38bdf8":muted,fontSize:11,cursor:"pointer",fontWeight:500 }}>{p.label}</button>
              ))}
            </div>
          </div>
          <div style={{ background:card,border:`1px solid ${border}`,borderRadius:12,padding:20 }}>
            <div style={{ fontSize:13,fontWeight:600,color:primary,marginBottom:14 }}>Cost Estimate</div>
            {[{label:"At IOC (Rs.89.50/L)",value:`Rs.${(fuel*89.5).toLocaleString("en-IN",{maximumFractionDigits:0})}`,color:"#f97316"},{label:"At Nayara (Rs.86.50/L)",value:`Rs.${(fuel*86.5).toLocaleString("en-IN",{maximumFractionDigits:0})}`,color:"#a855f7"}].map((item,i)=>(
              <div key={i} style={{ display:"flex",justifyContent:"space-between",padding:"10px 0",borderBottom:i<1?`1px solid ${border}`:"none" }}><span style={{ fontSize:12,color:muted }}>{item.label}</span><span style={{ fontSize:13,fontWeight:700,color:item.color }}>{item.value}</span></div>
            ))}
          </div>
        </div>
        <div>
          <div style={{ background:"linear-gradient(135deg,#0f2942,#1a1040)",border:"1px solid rgba(56,189,248,.2)",borderRadius:16,padding:28,marginBottom:16 }}>
            <div style={{ fontSize:10,color:"rgba(56,189,248,.7)",letterSpacing:1.5,fontWeight:600,marginBottom:8 }}>ESTIMATED RANGE</div>
            <div style={{ fontSize:52,fontWeight:700,color:"#fff",lineHeight:1,marginBottom:4 }}>{distKm.toLocaleString()}</div>
            <div style={{ fontSize:16,color:"rgba(255,255,255,.4)",marginBottom:20 }}>kilometers</div>
            <div style={{ display:"grid",gridTemplateColumns:"repeat(3,1fr)",gap:12 }}>
              {[{label:"Miles",value:distMi.toLocaleString()},{label:"Flight Time",value:`~${hrs} hrs`},{label:"Burn Rate",value:`${sel.consumption} L/km`}].map((item,i)=>(
                <div key={i} style={{ background:"rgba(255,255,255,.07)",borderRadius:8,padding:12,textAlign:"center" }}><div style={{ fontSize:10,color:"rgba(255,255,255,.4)",marginBottom:4 }}>{item.label}</div><div style={{ fontSize:15,fontWeight:600,color:"#fff" }}>{item.value}</div></div>
              ))}
            </div>
          </div>
          <div style={{ display:"grid",gridTemplateColumns:"1fr 1fr",gap:14 }}>
            <div style={{ background:card,border:`1px solid ${border}`,borderRadius:12,padding:18 }}>
              <div style={{ fontSize:12,fontWeight:600,color:"#22c55e",marginBottom:12 }}>Reachable ({reachable.length})</div>
              {reachable.length===0?<div style={{ fontSize:12,color:muted }}>Increase fuel to reach destinations</div>:reachable.map((d)=>(
                <div key={d.code} style={{ display:"flex",justifyContent:"space-between",alignItems:"center",padding:"7px 0",borderBottom:`1px solid ${border}` }}>
                  <div><div style={{ fontSize:12,fontWeight:500,color:primary }}>{d.city}</div><div style={{ fontSize:10,color:muted }}>{d.code} • {d.distance.toLocaleString()} km</div></div>
                  <div style={{ fontSize:10,color:"#22c55e",fontWeight:600,background:"rgba(34,197,94,.1)",padding:"2px 7px",borderRadius:4 }}>✓</div>
                </div>
              ))}
            </div>
            <div style={{ display:"flex",flexDirection:"column",gap:14 }}>
              {missed && (
                <div style={{ background:card,border:`1px solid ${border}`,borderRadius:12,padding:18 }}>
                  <div style={{ fontSize:12,fontWeight:600,color:"#f97316",marginBottom:10 }}>Nearest Unreachable</div>
                  <div style={{ fontSize:16,fontWeight:700,color:primary,marginBottom:4 }}>{missed.city}</div>
                  <div style={{ fontSize:12,color:muted,marginBottom:10 }}>{missed.distance.toLocaleString()} km needed</div>
                  <div style={{ fontSize:10,color:muted,marginBottom:3 }}>Additional fuel needed:</div>
                  <div style={{ fontSize:15,fontWeight:700,color:"#f97316" }}>{Math.round((missed.distance-distKm)*sel.consumption).toLocaleString()} L</div>
                </div>
              )}
              <div style={{ background:card,border:`1px solid ${border}`,borderRadius:12,padding:18,flex:1 }}>
                <div style={{ fontSize:12,fontWeight:600,color:primary,marginBottom:12 }}>Fleet Max Ranges</div>
                {AIRCRAFT.map((ac,i)=>{
                  const airline=AIRLINES.find((a)=>a.id===ac.airline_id);
                  return(<div key={i} style={{ display:"flex",justifyContent:"space-between",alignItems:"center",padding:"5px 0" }}><div style={{ display:"flex",alignItems:"center",gap:6 }}><div style={{ width:6,height:6,borderRadius:"50%",background:airline.color }} /><span style={{ fontSize:11,color:primary }}>{airline.name}</span></div><span style={{ fontSize:10,color:muted,fontFamily:"monospace" }}>{ac.range_km.toLocaleString()} km</span></div>);
                })}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

// ---------- ROOT APP ----------
export default function App() {
  const [page, setPage] = useState("dashboard");
  const [dark, setDark] = useState(true);
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const PAGES = { dashboard: Dashboard, suppliers: Suppliers, airlines: Airlines, "fuel-analysis": FuelAnalysis, "travel-estimation": TravelEstimation };
  const PageComp = PAGES[page] || Dashboard;
  const sideBg = dark ? "#080c18" : "#1a1f36";
  const navBg  = dark ? "rgba(10,14,26,.96)" : "rgba(255,255,255,.96)";
  const mainBg = dark ? "#0a0e1a" : "#f0f2f8";
  const border = dark ? "rgba(255,255,255,.06)" : "rgba(0,0,0,.08)";
  const accent = "#38bdf8";
  return (
    <div style={{ display:"flex",height:"100vh",fontFamily:"'IBM Plex Sans',system-ui,sans-serif",background:mainBg,color:dark?"#e2e8f0":"#1a202c",overflow:"hidden" }}>
      {sidebarOpen && (
        <aside style={{ width:210,background:sideBg,display:"flex",flexDirection:"column",borderRight:`1px solid rgba(56,189,248,.08)`,flexShrink:0 }}>
          <div style={{ padding:"18px 16px 14px",borderBottom:`1px solid rgba(255,255,255,.05)` }}>
            <div style={{ display:"flex",alignItems:"center",gap:9 }}>
              <div style={{ width:32,height:32,background:"linear-gradient(135deg,#38bdf8,#818cf8)",borderRadius:7,display:"flex",alignItems:"center",justifyContent:"center",fontSize:16 }}>✈</div>
              <div><div style={{ fontSize:12,fontWeight:700,color:"#fff",letterSpacing:.5 }}>FUELSYNC</div><div style={{ fontSize:9,color:"rgba(255,255,255,.35)",letterSpacing:1 }}>DEL AIRPORT</div></div>
            </div>
          </div>
          <div style={{ margin:"12px 12px 4px",padding:"10px 12px",background:"rgba(56,189,248,.07)",borderRadius:7,border:"1px solid rgba(56,189,248,.13)" }}>
            <div style={{ fontSize:9,color:accent,fontWeight:600,letterSpacing:1,marginBottom:3 }}>ACTIVE AIRPORT</div>
            <div style={{ fontSize:12,color:"#fff",fontWeight:500 }}>IGI Airport</div>
            <div style={{ fontSize:10,color:"rgba(255,255,255,.35)" }}>New Delhi • DEL</div>
          </div>
          <nav style={{ flex:1,padding:"6px 10px" }}>
            {NAV.map((item)=>{
              const isActive=page===item.id;
              return(<button key={item.id} onClick={()=>setPage(item.id)} style={{ width:"100%",display:"flex",alignItems:"center",gap:9,padding:"9px 11px",borderRadius:7,border:"none",cursor:"pointer",marginBottom:2,background:isActive?"rgba(56,189,248,.13)":"transparent",color:isActive?accent:"rgba(255,255,255,.45)",fontWeight:isActive?600:400,fontSize:12,textAlign:"left",position:"relative" }}>
                {isActive&&<div style={{ position:"absolute",left:0,top:"20%",height:"60%",width:3,background:accent,borderRadius:"0 2px 2px 0" }} />}
                <span style={{ fontSize:14 }}>{item.icon}</span><span>{item.label}</span>
              </button>);
            })}
          </nav>
          <div style={{ padding:"12px 18px",borderTop:`1px solid rgba(255,255,255,.05)` }}><div style={{ fontSize:9,color:"rgba(255,255,255,.2)",lineHeight:1.7 }}>FuelSync v2.4.1<br />Last sync: 2 min ago</div></div>
        </aside>
      )}
      <div style={{ flex:1,display:"flex",flexDirection:"column",overflow:"hidden" }}>
        <header style={{ background:navBg,backdropFilter:"blur(12px)",borderBottom:`1px solid ${border}`,padding:"0 22px",height:56,display:"flex",alignItems:"center",justifyContent:"space-between",flexShrink:0,zIndex:100 }}>
          <div style={{ display:"flex",alignItems:"center",gap:14 }}>
            <button onClick={()=>setSidebarOpen(!sidebarOpen)} style={{ background:"none",border:"none",cursor:"pointer",color:dark?"rgba(255,255,255,.5)":"#666",fontSize:17,lineHeight:1 }}>☰</button>
            <div><div style={{ fontSize:15,fontWeight:600,color:dark?"#fff":"#1a202c" }}>{TITLES[page]}</div><div style={{ fontSize:10,color:dark?"rgba(255,255,255,.3)":"#999" }}>IGI Airport, New Delhi</div></div>
          </div>
          <div style={{ display:"flex",alignItems:"center",gap:10 }}>
            <div style={{ display:"flex",alignItems:"center",gap:5,padding:"3px 9px",background:"rgba(34,197,94,.1)",border:"1px solid rgba(34,197,94,.22)",borderRadius:20,fontSize:10,color:"#22c55e",fontWeight:500 }}>
              <div style={{ width:5,height:5,borderRadius:"50%",background:"#22c55e",animation:"pulse 2s infinite" }} />LIVE
            </div>
            <button onClick={()=>setDark(!dark)} style={{ background:dark?"rgba(255,255,255,.07)":"rgba(0,0,0,.05)",border:`1px solid ${border}`,borderRadius:7,padding:"5px 9px",cursor:"pointer",color:dark?"#fff":"#333",fontSize:13 }}>{dark?"☀️":"🌙"}</button>
            <div style={{ width:30,height:30,borderRadius:"50%",background:"linear-gradient(135deg,#38bdf8,#818cf8)",display:"flex",alignItems:"center",justifyContent:"center",fontSize:12,fontWeight:700,color:"#fff" }}>A</div>
          </div>
        </header>
        <main style={{ flex:1,overflow:"auto",padding:22,background:mainBg }}><PageComp dark={dark} /></main>
      </div>
      <style>{`@keyframes pulse{0%,100%{opacity:1}50%{opacity:.35}}*{box-sizing:border-box;margin:0;padding:0}`}</style>
    </div>
  );
}
'@

$appJsx | Set-Content "frontend\src\App.jsx" -Encoding UTF8
Write-Host "      Done." -ForegroundColor Green

# --- Create backend files ---
Write-Host "[3/5] Creating backend files..." -ForegroundColor Yellow

@'
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional

app = FastAPI(title="Airport Fuel Supply API", version="1.0.0")
app.add_middleware(CORSMiddleware, allow_origins=["http://localhost:5173","http://localhost:3000"], allow_methods=["*"], allow_headers=["*"])

SUPPLIERS = [
    {"id":1,"name":"Indian Oil Corporation","short_name":"IOC","fuel_capacity":850000,"price_per_liter":89.50,"reliability_pct":98},
    {"id":2,"name":"Bharat Petroleum","short_name":"BPCL","fuel_capacity":620000,"price_per_liter":87.20,"reliability_pct":96},
    {"id":3,"name":"Hindustan Petroleum","short_name":"HPCL","fuel_capacity":540000,"price_per_liter":88.00,"reliability_pct":94},
    {"id":4,"name":"Nayara Energy","short_name":"NAYARA","fuel_capacity":310000,"price_per_liter":86.50,"reliability_pct":91},
]
AIRLINES = [
    {"id":1,"name":"IndiGo","code":"6E","fleet_size":320},
    {"id":2,"name":"Air India","code":"AI","fleet_size":113},
    {"id":3,"name":"SpiceJet","code":"SG","fleet_size":90},
    {"id":4,"name":"Vistara","code":"UK","fleet_size":54},
    {"id":5,"name":"Go First","code":"G8","fleet_size":57},
    {"id":6,"name":"Air Asia India","code":"I5","fleet_size":33},
]
FUEL_ALLOCS = [
    {"airline_id":1,"supplier_id":1,"fuel_amount_per_day":280000},
    {"airline_id":1,"supplier_id":2,"fuel_amount_per_day":150000},
    {"airline_id":2,"supplier_id":1,"fuel_amount_per_day":210000},
    {"airline_id":2,"supplier_id":3,"fuel_amount_per_day":120000},
    {"airline_id":3,"supplier_id":2,"fuel_amount_per_day":95000},
    {"airline_id":3,"supplier_id":4,"fuel_amount_per_day":45000},
    {"airline_id":4,"supplier_id":1,"fuel_amount_per_day":78000},
    {"airline_id":4,"supplier_id":3,"fuel_amount_per_day":42000},
    {"airline_id":5,"supplier_id":2,"fuel_amount_per_day":68000},
    {"airline_id":5,"supplier_id":4,"fuel_amount_per_day":32000},
    {"airline_id":6,"supplier_id":3,"fuel_amount_per_day":41000},
    {"airline_id":6,"supplier_id":4,"fuel_amount_per_day":19000},
]
AIRCRAFT_TYPES = {
    "narrow_body":{"label":"Narrow-body (A320/B737)","consumption":2.7},
    "wide_body":{"label":"Wide-body (B787/A330)","consumption":5.4},
    "regional":{"label":"Regional Jet (ATR/CRJ)","consumption":1.6},
    "jumbo":{"label":"Jumbo (B747/A380)","consumption":10.5},
}

class DistanceRequest(BaseModel):
    fuel_liters: float
    aircraft_type: str
    airport: Optional[str] = "DEL"

@app.get("/")
def root(): return {"service":"Airport Fuel Supply API","airport":"DEL","version":"1.0.0"}

@app.get("/suppliers")
def get_suppliers():
    result = []
    for s in SUPPLIERS:
        allocs = [a for a in FUEL_ALLOCS if a["supplier_id"]==s["id"]]
        total = sum(a["fuel_amount_per_day"] for a in allocs)
        result.append({**s,"total_allocated":total,"total_revenue":round(total*s["price_per_liter"],2),"utilization_pct":round((total/s["fuel_capacity"])*100,1)})
    return {"suppliers":result}

@app.get("/airlines")
def get_airlines():
    result = []
    for a in AIRLINES:
        allocs = [f for f in FUEL_ALLOCS if f["airline_id"]==a["id"]]
        fuel = sum(f["fuel_amount_per_day"] for f in allocs)
        cost = sum(f["fuel_amount_per_day"]*next(s["price_per_liter"] for s in SUPPLIERS if s["id"]==f["supplier_id"]) for f in allocs)
        result.append({**a,"total_fuel_per_day":fuel,"total_daily_cost":round(cost,2)})
    return {"airlines":result}

@app.get("/fuel-data")
def get_fuel_data():
    airlines = get_airlines()["airlines"]
    suppliers = get_suppliers()["suppliers"]
    return {"summary":{"total_fuel":sum(a["total_fuel_per_day"] for a in airlines),"total_cost":sum(a["total_daily_cost"] for a in airlines)},"airlines":airlines,"suppliers":suppliers}

@app.post("/estimate-distance")
def estimate_distance(req: DistanceRequest):
    if req.fuel_liters <= 0: raise HTTPException(400,"fuel_liters must be positive")
    ac = AIRCRAFT_TYPES.get(req.aircraft_type)
    if not ac: raise HTTPException(400,f"Valid types: {list(AIRCRAFT_TYPES.keys())}")
    dist = req.fuel_liters / ac["consumption"]
    return {"distance_km":round(dist,1),"distance_miles":round(dist*0.621371,1),"flight_hours":round(dist/850,2),"consumption_per_km":ac["consumption"]}
'@ | Set-Content "backend\main.py" -Encoding UTF8

@'
fastapi
uvicorn
pydantic
'@ | Set-Content "backend\requirements.txt" -Encoding UTF8

Write-Host "      Done." -ForegroundColor Green

# --- Create schema.sql ---
Write-Host "[4/5] Creating database schema..." -ForegroundColor Yellow

@'
CREATE DATABASE airport_fuel_db;
\c airport_fuel_db;

CREATE TABLE suppliers (id SERIAL PRIMARY KEY, name VARCHAR(120) NOT NULL, short_name VARCHAR(20), fuel_capacity INTEGER, price_per_liter NUMERIC(6,2), reliability_pct INTEGER DEFAULT 95);
CREATE TABLE airlines (id SERIAL PRIMARY KEY, name VARCHAR(100) NOT NULL, iata_code CHAR(2) UNIQUE, fleet_size INTEGER, hub_airport CHAR(3) DEFAULT 'DEL');
CREATE TABLE aircraft_data (id SERIAL PRIMARY KEY, airline_id INTEGER REFERENCES airlines(id), aircraft_type VARCHAR(50), fuel_consumption_per_km NUMERIC(5,2), range_km INTEGER, passenger_capacity INTEGER);
CREATE TABLE fuel_allocation (id SERIAL PRIMARY KEY, airline_id INTEGER REFERENCES airlines(id), supplier_id INTEGER REFERENCES suppliers(id), fuel_amount_per_day INTEGER, effective_date DATE DEFAULT CURRENT_DATE);
CREATE TABLE daily_fuel_log (id SERIAL PRIMARY KEY, log_date DATE DEFAULT CURRENT_DATE, airline_id INTEGER REFERENCES airlines(id), supplier_id INTEGER REFERENCES suppliers(id), fuel_dispensed INTEGER, total_cost NUMERIC(14,2));

INSERT INTO suppliers (name,short_name,fuel_capacity,price_per_liter,reliability_pct) VALUES ('Indian Oil Corporation','IOC',850000,89.50,98),('Bharat Petroleum','BPCL',620000,87.20,96),('Hindustan Petroleum','HPCL',540000,88.00,94),('Nayara Energy','NAYARA',310000,86.50,91);
INSERT INTO airlines (name,iata_code,fleet_size) VALUES ('IndiGo','6E',320),('Air India','AI',113),('SpiceJet','SG',90),('Vistara','UK',54),('Go First','G8',57),('Air Asia India','I5',33);
INSERT INTO aircraft_data (airline_id,aircraft_type,fuel_consumption_per_km,range_km,passenger_capacity) VALUES (1,'A320neo',2.5,6300,180),(2,'B787-8',5.4,13620,242),(3,'B737-800',3.1,5765,162),(4,'A320neo',2.5,6300,180),(5,'A320ceo',2.9,5700,180),(6,'A320ceo',2.9,5700,180);
INSERT INTO fuel_allocation (airline_id,supplier_id,fuel_amount_per_day) VALUES (1,1,280000),(1,2,150000),(2,1,210000),(2,3,120000),(3,2,95000),(3,4,45000),(4,1,78000),(4,3,42000),(5,2,68000),(5,4,32000),(6,3,41000),(6,4,19000);
'@ | Set-Content "schema.sql" -Encoding UTF8

Write-Host "      Done." -ForegroundColor Green

# --- Install frontend dependencies ---
Write-Host "[5/5] Installing npm dependencies..." -ForegroundColor Yellow
Set-Location frontend
npm install
Set-Location ..
Write-Host "      Done." -ForegroundColor Green

Write-Host ""
Write-Host "=======================================" -ForegroundColor Green
Write-Host "  FuelSync Setup Complete!" -ForegroundColor Green
Write-Host "=======================================" -ForegroundColor Green
Write-Host ""
Write-Host "To run the app:" -ForegroundColor Cyan
Write-Host "  cd frontend" -ForegroundColor White
Write-Host "  npm run dev" -ForegroundColor White
Write-Host ""
Write-Host "Then open: http://localhost:5173" -ForegroundColor Cyan
Write-Host ""