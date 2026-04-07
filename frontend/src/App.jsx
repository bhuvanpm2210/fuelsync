import { useState, useEffect } from "react";
import {
  BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer, Cell,
  LineChart, Line, PieChart, Pie, Legend,
} from "recharts";

// ─── DATA ────────────────────────────────────────────────────────────────────
const SUPPLIERS = [
  { id: 1, name: "Indian Oil Corporation", shortName: "IOC", fuel_capacity: 850000, price_per_liter: 89.5, reliability: 98, color: "#f97316" },
  { id: 2, name: "Bharat Petroleum", shortName: "BPCL", fuel_capacity: 620000, price_per_liter: 87.2, reliability: 96, color: "#3b82f6" },
  { id: 3, name: "Hindustan Petroleum", shortName: "HPCL", fuel_capacity: 540000, price_per_liter: 88.0, reliability: 94, color: "#22c55e" },
  { id: 4, name: "Nayara Energy", shortName: "NAYARA", fuel_capacity: 310000, price_per_liter: 86.5, reliability: 91, color: "#a855f7" },
];

const AIRLINES = [
  { id: 1, name: "IndiGo", code: "6E", fleet_size: 320, hub: "DEL", color: "#1e6fbf" },
  { id: 2, name: "Air India", code: "AI", fleet_size: 113, hub: "DEL", color: "#e31837" },
  { id: 3, name: "SpiceJet", code: "SG", fleet_size: 90, hub: "DEL", color: "#ff6600" },
  { id: 4, name: "Vistara", code: "UK", fleet_size: 54, hub: "DEL", color: "#7c3aed" },
  { id: 5, name: "Go First", code: "G8", fleet_size: 57, hub: "DEL", color: "#0891b2" },
  { id: 6, name: "Air Asia India", code: "I5", fleet_size: 33, hub: "DEL", color: "#dc2626" },
];

const FUEL_ALLOCS = [
  { id: 1, airline_id: 1, supplier_id: 1, fuel_amount_per_day: 280000 },
  { id: 2, airline_id: 1, supplier_id: 2, fuel_amount_per_day: 150000 },
  { id: 3, airline_id: 2, supplier_id: 1, fuel_amount_per_day: 210000 },
  { id: 4, airline_id: 2, supplier_id: 3, fuel_amount_per_day: 120000 },
  { id: 5, airline_id: 3, supplier_id: 2, fuel_amount_per_day: 95000 },
  { id: 6, airline_id: 3, supplier_id: 4, fuel_amount_per_day: 45000 },
  { id: 7, airline_id: 4, supplier_id: 1, fuel_amount_per_day: 78000 },
  { id: 8, airline_id: 4, supplier_id: 3, fuel_amount_per_day: 42000 },
  { id: 9, airline_id: 5, supplier_id: 2, fuel_amount_per_day: 68000 },
  { id: 10, airline_id: 5, supplier_id: 4, fuel_amount_per_day: 32000 },
  { id: 11, airline_id: 6, supplier_id: 3, fuel_amount_per_day: 41000 },
  { id: 12, airline_id: 6, supplier_id: 4, fuel_amount_per_day: 19000 },
];

const AIRCRAFT_DATA = [
  { airline_id: 1, type: "A320neo", fuel_consumption_per_km: 2.5, range_km: 6300, capacity: 180 },
  { airline_id: 2, type: "B787-8", fuel_consumption_per_km: 5.4, range_km: 13620, capacity: 242 },
  { airline_id: 3, type: "B737-800", fuel_consumption_per_km: 3.1, range_km: 5765, capacity: 162 },
  { airline_id: 4, type: "A320neo", fuel_consumption_per_km: 2.5, range_km: 6300, capacity: 180 },
  { airline_id: 5, type: "A320ceo", fuel_consumption_per_km: 2.9, range_km: 5700, capacity: 180 },
  { airline_id: 6, type: "A320ceo", fuel_consumption_per_km: 2.9, range_km: 5700, capacity: 180 },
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

const AIRCRAFT_TYPES = [
  { type: "Narrow-body (A320/B737)", consumption: 2.7, description: "Short to medium haul" },
  { type: "Wide-body (B787/A330)", consumption: 5.4, description: "Long haul international" },
  { type: "Regional Jet (ATR/CRJ)", consumption: 1.6, description: "Short regional routes" },
  { type: "Jumbo (B747/A380)", consumption: 10.5, description: "High-capacity long haul" },
];

const DESTINATIONS = [
  { city: "Mumbai", distance: 1148, code: "BOM" },
  { city: "Chennai", distance: 2169, code: "MAA" },
  { city: "Kolkata", distance: 1305, code: "CCU" },
  { city: "Bangalore", distance: 1740, code: "BLR" },
  { city: "Dubai", distance: 2193, code: "DXB" },
  { city: "Singapore", distance: 4150, code: "SIN" },
  { city: "London", distance: 6700, code: "LHR" },
  { city: "New York", distance: 11760, code: "JFK" },
];

// ─── HELPERS ─────────────────────────────────────────────────────────────────
const fmt = (n) => n >= 1e6 ? `${(n / 1e6).toFixed(2)}M` : `${(n / 1e3).toFixed(0)}K`;
const fmtCr = (n) => `₹${(n / 1e7).toFixed(2)} Cr`;

function getAirlineData() {
  return AIRLINES.map((airline) => {
    const allocs = FUEL_ALLOCS.filter((a) => a.airline_id === airline.id);
    const totalFuel = allocs.reduce((s, a) => s + a.fuel_amount_per_day, 0);
    const totalCost = allocs.reduce((s, a) => {
      const sup = SUPPLIERS.find((sp) => sp.id === a.supplier_id);
      return s + a.fuel_amount_per_day * sup.price_per_liter;
    }, 0);
    const aircraft = AIRCRAFT_DATA.find((ac) => ac.airline_id === airline.id);
    return { ...airline, totalFuel, totalCost, aircraft, allocs };
  });
}

function getSupplierData() {
  return SUPPLIERS.map((sup) => {
    const allocs = FUEL_ALLOCS.filter((a) => a.supplier_id === sup.id);
    const totalAllocated = allocs.reduce((s, a) => s + a.fuel_amount_per_day, 0);
    const totalRevenue = totalAllocated * sup.price_per_liter;
    const utilization = ((totalAllocated / sup.fuel_capacity) * 100).toFixed(1);
    return { ...sup, totalAllocated, totalRevenue, utilization };
  });
}

// ─── COMPONENTS ──────────────────────────────────────────────────────────────
function StatCard({ label, value, sub, icon, accent = "#38bdf8", darkMode, trend }) {
  const [hovered, setHovered] = useState(false);
  const bg = darkMode ? "#111827" : "#fff";
  const border = darkMode ? "rgba(255,255,255,0.06)" : "rgba(0,0,0,0.07)";
  return (
    <div
      onMouseEnter={() => setHovered(true)}
      onMouseLeave={() => setHovered(false)}
      style={{
        background: bg, border: `1px solid ${border}`, borderRadius: 12, padding: "20px 22px",
        position: "relative", overflow: "hidden", cursor: "default",
        transform: hovered ? "translateY(-2px)" : "translateY(0)",
        boxShadow: hovered ? "0 8px 24px rgba(0,0,0,0.15)" : "none",
        transition: "all 0.2s ease",
      }}
    >
      <div style={{ position: "absolute", top: 0, left: 0, right: 0, height: 3, background: accent, borderRadius: "12px 12px 0 0" }} />
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start" }}>
        <div>
          <div style={{ fontSize: 10, color: darkMode ? "rgba(255,255,255,0.4)" : "#888", letterSpacing: 1, textTransform: "uppercase", fontWeight: 600, marginBottom: 8 }}>{label}</div>
          <div style={{ fontSize: 24, fontWeight: 700, color: darkMode ? "#fff" : "#1a202c", letterSpacing: -0.5, lineHeight: 1 }}>{value}</div>
          {sub && <div style={{ fontSize: 11, color: darkMode ? "rgba(255,255,255,0.35)" : "#999", marginTop: 6 }}>{sub}</div>}
          {trend !== undefined && (
            <div style={{ fontSize: 11, color: trend >= 0 ? "#22c55e" : "#ef4444", marginTop: 6, fontWeight: 500 }}>
              {trend >= 0 ? "↑" : "↓"} {Math.abs(trend)}% vs yesterday
            </div>
          )}
        </div>
        <div style={{ fontSize: 26, background: `${accent}18`, padding: 10, borderRadius: 10 }}>{icon}</div>
      </div>
    </div>
  );
}

// ─── PAGES ───────────────────────────────────────────────────────────────────
function Dashboard({ darkMode }) {
  const [animated, setAnimated] = useState(false);
  const airlineData = getAirlineData();
  const totalFuel = airlineData.reduce((s, a) => s + a.totalFuel, 0);
  const totalCost = airlineData.reduce((s, a) => s + a.totalCost, 0);
  const avgPrice = SUPPLIERS.reduce((s, sp) => s + sp.price_per_liter, 0) / SUPPLIERS.length;
  useEffect(() => { const t = setTimeout(() => setAnimated(true), 80); return () => clearTimeout(t); }, []);

  const card = darkMode ? "#111827" : "#fff";
  const border = darkMode ? "rgba(255,255,255,0.06)" : "rgba(0,0,0,0.07)";
  const muted = darkMode ? "rgba(255,255,255,0.4)" : "#888";
  const primary = darkMode ? "#fff" : "#1a202c";
  const tip = { background: darkMode ? "#1e2a3a" : "#fff", border: `1px solid ${border}`, borderRadius: 8, color: primary, fontSize: 12 };
  const pieData = airlineData.map((a) => ({ name: a.code, value: a.totalFuel, color: a.color }));

  return (
    <div style={{ maxWidth: 1300 }}>
      <div style={{ marginBottom: 24 }}>
        <div style={{ fontSize: 20, fontWeight: 700, color: primary }}>Good morning, Admin 👋</div>
        <div style={{ color: muted, fontSize: 13, marginTop: 4 }}>Today's fuel operations summary — IGI Airport, New Delhi</div>
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "repeat(5, 1fr)", gap: 14, marginBottom: 22, opacity: animated ? 1 : 0, transform: animated ? "translateY(0)" : "translateY(16px)", transition: "all 0.5s ease" }}>
        <StatCard label="Fuel Suppliers" value={SUPPLIERS.length} sub="Active at DEL" icon="⛽" accent="#38bdf8" darkMode={darkMode} trend={0} />
        <StatCard label="Airlines Served" value={AIRLINES.length} sub="Operating today" icon="✈" accent="#818cf8" darkMode={darkMode} trend={16.7} />
        <StatCard label="Total Fuel / Day" value={fmt(totalFuel) + " L"} sub="Across all carriers" icon="🛢" accent="#f97316" darkMode={darkMode} trend={3.2} />
        <StatCard label="Daily Revenue" value={fmtCr(totalCost)} sub="All suppliers" icon="💰" accent="#22c55e" darkMode={darkMode} trend={5.1} />
        <StatCard label="Avg. Fuel Price" value={`₹${avgPrice.toFixed(2)}/L`} sub="Weighted avg" icon="📈" accent="#f43f5e" darkMode={darkMode} trend={-1.4} />
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "2fr 1fr", gap: 14, marginBottom: 14 }}>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 4 }}>Weekly Fuel Usage</div>
          <div style={{ fontSize: 11, color: muted, marginBottom: 14 }}>Liters dispensed per day this week</div>
          <ResponsiveContainer width="100%" height={210}>
            <BarChart data={WEEKLY} barSize={34}>
              <XAxis dataKey="day" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} />
              <YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} tickFormatter={(v) => `${(v / 1e6).toFixed(1)}M`} />
              <Tooltip contentStyle={tip} formatter={(v) => [`${(v / 1e6).toFixed(2)}M L`, "Fuel"]} />
              <Bar dataKey="fuel" fill="#38bdf8" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </div>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 4 }}>Fuel by Airline</div>
          <div style={{ fontSize: 11, color: muted, marginBottom: 6 }}>Distribution share</div>
          <ResponsiveContainer width="100%" height={160}>
            <PieChart>
              <Pie data={pieData} cx="50%" cy="50%" innerRadius={46} outerRadius={72} dataKey="value" paddingAngle={2}>
                {pieData.map((e, i) => <Cell key={i} fill={e.color} />)}
              </Pie>
              <Tooltip contentStyle={tip} formatter={(v) => [`${(v / 1000).toFixed(0)}K L`, "Fuel"]} />
            </PieChart>
          </ResponsiveContainer>
          <div style={{ display: "flex", flexWrap: "wrap", gap: 5, marginTop: 4 }}>
            {pieData.map((d, i) => (
              <div key={i} style={{ display: "flex", alignItems: "center", gap: 4, fontSize: 10, color: muted }}>
                <div style={{ width: 8, height: 8, borderRadius: 2, background: d.color }} />{d.name}
              </div>
            ))}
          </div>
        </div>
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 14 }}>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 4 }}>Daily Cost Trend</div>
          <div style={{ fontSize: 11, color: muted, marginBottom: 14 }}>Total fuel spend in ₹ Crore</div>
          <ResponsiveContainer width="100%" height={175}>
            <LineChart data={WEEKLY}>
              <XAxis dataKey="day" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} />
              <YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} tickFormatter={(v) => `₹${(v / 1e7).toFixed(0)}Cr`} />
              <Tooltip contentStyle={tip} formatter={(v) => [`₹${(v / 1e7).toFixed(2)} Cr`, "Cost"]} />
              <Line type="monotone" dataKey="cost" stroke="#22c55e" strokeWidth={2} dot={{ fill: "#22c55e", r: 3 }} />
            </LineChart>
          </ResponsiveContainer>
        </div>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 16 }}>Airline Fuel Summary</div>
          <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
            {airlineData.map((a) => {
              const pct = (a.totalFuel / totalFuel) * 100;
              return (
                <div key={a.id}>
                  <div style={{ display: "flex", justifyContent: "space-between", fontSize: 12, marginBottom: 4 }}>
                    <span style={{ color: primary, fontWeight: 500 }}>{a.name}</span>
                    <span style={{ color: muted }}>{fmt(a.totalFuel)} L</span>
                  </div>
                  <div style={{ height: 5, background: darkMode ? "rgba(255,255,255,0.06)" : "#f0f0f0", borderRadius: 3 }}>
                    <div style={{ height: "100%", width: `${pct}%`, background: a.color, borderRadius: 3, transition: "width 1s ease" }} />
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </div>
  );
}

function Suppliers({ darkMode }) {
  const supplierData = getSupplierData();
  const card = darkMode ? "#111827" : "#fff";
  const border = darkMode ? "rgba(255,255,255,0.06)" : "rgba(0,0,0,0.07)";
  const muted = darkMode ? "rgba(255,255,255,0.4)" : "#888";
  const primary = darkMode ? "#fff" : "#1a202c";
  const tip = { background: darkMode ? "#1e2a3a" : "#fff", border: `1px solid ${border}`, borderRadius: 8, color: primary, fontSize: 12 };

  return (
    <div style={{ maxWidth: 1200 }}>
      <div style={{ marginBottom: 22 }}>
        <div style={{ fontSize: 20, fontWeight: 700, color: primary }}>Fuel Suppliers</div>
        <div style={{ color: muted, fontSize: 13, marginTop: 4 }}>Authorized suppliers at IGI Airport, New Delhi</div>
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(3, 1fr)", gap: 14, marginBottom: 22 }}>
        {[
          { label: "Total Suppliers", value: supplierData.length },
          { label: "Total Capacity", value: fmt(supplierData.reduce((s, d) => s + d.fuel_capacity, 0)) + " L/day" },
          { label: "Total Revenue", value: fmtCr(supplierData.reduce((s, d) => s + d.totalRevenue, 0)) + "/day" },
        ].map((item, i) => (
          <div key={i} style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: "18px 20px" }}>
            <div style={{ fontSize: 10, color: muted, textTransform: "uppercase", letterSpacing: 1, marginBottom: 6 }}>{item.label}</div>
            <div style={{ fontSize: 22, fontWeight: 700, color: primary }}>{item.value}</div>
          </div>
        ))}
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(2, 1fr)", gap: 14, marginBottom: 22 }}>
        {supplierData.map((sup) => (
          <div key={sup.id} style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20, borderTop: `3px solid ${sup.color}` }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", marginBottom: 14 }}>
              <div>
                <div style={{ fontSize: 14, fontWeight: 700, color: primary }}>{sup.name}</div>
                <div style={{ fontSize: 11, color: muted, marginTop: 2 }}>{sup.shortName} • Govt. PSU</div>
              </div>
              <div style={{ padding: "3px 8px", borderRadius: 20, fontSize: 10, fontWeight: 600, background: `${sup.color}20`, color: sup.color, border: `1px solid ${sup.color}40` }}>
                {sup.reliability}% SLA
              </div>
            </div>
            <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 10, marginBottom: 14 }}>
              {[
                { label: "Capacity", value: `${fmt(sup.fuel_capacity)} L/day` },
                { label: "Price/Liter", value: `₹${sup.price_per_liter}` },
                { label: "Allocated", value: `${fmt(sup.totalAllocated)} L/day` },
                { label: "Revenue", value: fmtCr(sup.totalRevenue) },
              ].map((item, i) => (
                <div key={i}>
                  <div style={{ fontSize: 10, color: muted, marginBottom: 2 }}>{item.label}</div>
                  <div style={{ fontSize: 13, fontWeight: 600, color: primary }}>{item.value}</div>
                </div>
              ))}
            </div>
            <div>
              <div style={{ display: "flex", justifyContent: "space-between", fontSize: 10, color: muted, marginBottom: 4 }}>
                <span>Utilization</span>
                <span style={{ color: sup.color, fontWeight: 600 }}>{sup.utilization}%</span>
              </div>
              <div style={{ height: 6, background: darkMode ? "rgba(255,255,255,0.06)" : "#f0f0f0", borderRadius: 3 }}>
                <div style={{ height: "100%", width: `${sup.utilization}%`, background: sup.color, borderRadius: 3 }} />
              </div>
            </div>
          </div>
        ))}
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 14 }}>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Capacity vs Allocated (L/day)</div>
          <ResponsiveContainer width="100%" height={200}>
            <BarChart data={supplierData} barGap={4}>
              <XAxis dataKey="shortName" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} />
              <YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} tickFormatter={(v) => `${(v / 1e6).toFixed(1)}M`} />
              <Tooltip contentStyle={tip} formatter={(v) => [fmt(v) + " L"]} />
              <Bar dataKey="fuel_capacity" name="Capacity" fill={darkMode ? "rgba(255,255,255,0.08)" : "#e5e7eb"} radius={[4, 4, 0, 0]} />
              <Bar dataKey="totalAllocated" name="Allocated" radius={[4, 4, 0, 0]}>
                {supplierData.map((s, i) => <Cell key={i} fill={s.color} />)}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        </div>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Price per Liter (₹)</div>
          <ResponsiveContainer width="100%" height={200}>
            <BarChart data={supplierData} barSize={44}>
              <XAxis dataKey="shortName" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} />
              <YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} domain={[84, 92]} />
              <Tooltip contentStyle={tip} formatter={(v) => [`₹${v}`, "Price/L"]} />
              <Bar dataKey="price_per_liter" radius={[4, 4, 0, 0]}>
                {supplierData.map((s, i) => <Cell key={i} fill={s.color} />)}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        </div>
      </div>
    </div>
  );
}

function Airlines({ darkMode }) {
  const [selected, setSelected] = useState(null);
  const airlineData = getAirlineData();
  const card = darkMode ? "#111827" : "#fff";
  const border = darkMode ? "rgba(255,255,255,0.06)" : "rgba(0,0,0,0.07)";
  const muted = darkMode ? "rgba(255,255,255,0.4)" : "#888";
  const primary = darkMode ? "#fff" : "#1a202c";
  const tip = { background: darkMode ? "#1e2a3a" : "#fff", border: `1px solid ${border}`, borderRadius: 8, color: primary, fontSize: 12 };
  const sel = airlineData.find((a) => a.id === selected);

  return (
    <div style={{ maxWidth: 1200 }}>
      <div style={{ marginBottom: 22 }}>
        <div style={{ fontSize: 20, fontWeight: 700, color: primary }}>Airlines</div>
        <div style={{ color: muted, fontSize: 13, marginTop: 4 }}>Click a row to view detailed fuel allocation</div>
      </div>
      <div style={{ display: "grid", gridTemplateColumns: selected ? "1fr 320px" : "1fr", gap: 16, alignItems: "start" }}>
        <div>
          <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20, marginBottom: 14 }}>
            <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Fuel Consumption per Day (Liters)</div>
            <ResponsiveContainer width="100%" height={190}>
              <BarChart data={airlineData} barSize={34}>
                <XAxis dataKey="code" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} tickFormatter={(v) => `${(v / 1e3).toFixed(0)}K`} />
                <Tooltip contentStyle={tip} formatter={(v) => [fmt(v) + " L", "Fuel"]} />
                <Bar dataKey="totalFuel" radius={[4, 4, 0, 0]} onClick={(d) => setSelected(d.id === selected ? null : d.id)} style={{ cursor: "pointer" }}>
                  {airlineData.map((a, i) => <Cell key={i} fill={a.color} opacity={selected && a.id !== selected ? 0.3 : 1} />)}
                </Bar>
              </BarChart>
            </ResponsiveContainer>
          </div>
          <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, overflow: "hidden" }}>
            <div style={{ padding: "14px 20px", borderBottom: `1px solid ${border}`, fontSize: 13, fontWeight: 600, color: primary }}>Airline Fuel Register</div>
            <table style={{ width: "100%", borderCollapse: "collapse" }}>
              <thead>
                <tr style={{ background: darkMode ? "rgba(255,255,255,0.02)" : "#f9fafb" }}>
                  {["Airline", "Code", "Fleet", "Fuel/Day", "Daily Cost", "Aircraft", ""].map((h, i) => (
                    <th key={i} style={{ padding: "9px 14px", textAlign: "left", fontSize: 10, color: muted, fontWeight: 600, letterSpacing: 0.5 }}>{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {airlineData.map((a) => (
                  <tr key={a.id} onClick={() => setSelected(a.id === selected ? null : a.id)}
                    style={{ borderBottom: `1px solid ${border}`, cursor: "pointer", background: selected === a.id ? `${a.color}12` : "transparent", transition: "background 0.15s" }}>
                    <td style={{ padding: "11px 14px" }}>
                      <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                        <div style={{ width: 28, height: 28, borderRadius: 6, background: a.color, display: "flex", alignItems: "center", justifyContent: "center", fontSize: 13 }}>✈</div>
                        <span style={{ fontSize: 13, fontWeight: 500, color: primary }}>{a.name}</span>
                      </div>
                    </td>
                    <td style={{ padding: "11px 14px", fontSize: 11, color: muted, fontFamily: "monospace" }}>{a.code}</td>
                    <td style={{ padding: "11px 14px", fontSize: 13, color: primary }}>{a.fleet_size}</td>
                    <td style={{ padding: "11px 14px", fontSize: 13, color: primary, fontWeight: 500 }}>{fmt(a.totalFuel)} L</td>
                    <td style={{ padding: "11px 14px", fontSize: 13, color: "#22c55e", fontWeight: 500 }}>{fmtCr(a.totalCost)}</td>
                    <td style={{ padding: "11px 14px", fontSize: 11, color: muted }}>{a.aircraft?.type}</td>
                    <td style={{ padding: "11px 14px", fontSize: 10, color: a.color, fontWeight: 600 }}>{selected === a.id ? "▲" : "▼"}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {sel && (
          <div style={{ background: darkMode ? "#0d1526" : "#f8fafc", border: `1px solid ${border}`, borderRadius: 12, padding: 20, position: "sticky", top: 80 }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: 16 }}>
              <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
                <div style={{ width: 36, height: 36, borderRadius: 8, background: sel.color, display: "flex", alignItems: "center", justifyContent: "center", fontSize: 16 }}>✈</div>
                <div>
                  <div style={{ fontSize: 14, fontWeight: 700, color: primary }}>{sel.name}</div>
                  <div style={{ fontSize: 11, color: muted }}>IATA: {sel.code}</div>
                </div>
              </div>
              <button onClick={() => setSelected(null)} style={{ background: "none", border: "none", cursor: "pointer", color: muted, fontSize: 16 }}>✕</button>
            </div>
            <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8, marginBottom: 14 }}>
              {[
                { label: "Fleet", value: sel.fleet_size + " ac" },
                { label: "Hub", value: sel.hub },
                { label: "Fuel/day", value: fmt(sel.totalFuel) + " L" },
                { label: "Cost/day", value: fmtCr(sel.totalCost) },
              ].map((item, i) => (
                <div key={i} style={{ background: card, padding: 10, borderRadius: 8, border: `1px solid ${border}` }}>
                  <div style={{ fontSize: 10, color: muted, marginBottom: 3 }}>{item.label}</div>
                  <div style={{ fontSize: 12, fontWeight: 600, color: primary }}>{item.value}</div>
                </div>
              ))}
            </div>
            <div style={{ fontSize: 11, fontWeight: 600, color: muted, marginBottom: 8, letterSpacing: 0.5 }}>FUEL SUPPLIERS</div>
            {sel.allocs.map((alloc, i) => {
              const sup = SUPPLIERS.find((s) => s.id === alloc.supplier_id);
              return (
                <div key={i} style={{ background: card, border: `1px solid ${border}`, borderRadius: 8, padding: 12, marginBottom: 8 }}>
                  <div style={{ display: "flex", justifyContent: "space-between", marginBottom: 4 }}>
                    <span style={{ fontSize: 12, fontWeight: 500, color: primary }}>{sup.name}</span>
                    <span style={{ fontSize: 11, color: sup.color, fontWeight: 600 }}>₹{sup.price_per_liter}/L</span>
                  </div>
                  <div style={{ fontSize: 11, color: muted }}>{fmt(alloc.fuel_amount_per_day)} L/day</div>
                  <div style={{ height: 4, background: darkMode ? "rgba(255,255,255,0.06)" : "#f0f0f0", borderRadius: 2, marginTop: 8 }}>
                    <div style={{ height: "100%", width: `${(alloc.fuel_amount_per_day / sel.totalFuel) * 100}%`, background: sup.color, borderRadius: 2 }} />
                  </div>
                </div>
              );
            })}
            {sel.aircraft && (
              <>
                <div style={{ fontSize: 11, fontWeight: 600, color: muted, margin: "12px 0 8px", letterSpacing: 0.5 }}>AIRCRAFT</div>
                <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 8, padding: 12 }}>
                  <div style={{ fontSize: 12, fontWeight: 600, color: primary, marginBottom: 8 }}>{sel.aircraft.type}</div>
                  {[
                    { label: "Burn rate", value: `${sel.aircraft.fuel_consumption_per_km} L/km` },
                    { label: "Range", value: `${sel.aircraft.range_km.toLocaleString()} km` },
                    { label: "Seats", value: `${sel.aircraft.capacity} pax` },
                  ].map((item, i) => (
                    <div key={i} style={{ display: "flex", justifyContent: "space-between", fontSize: 11, padding: "4px 0", borderBottom: i < 2 ? `1px solid ${border}` : "none" }}>
                      <span style={{ color: muted }}>{item.label}</span>
                      <span style={{ color: primary, fontWeight: 500 }}>{item.value}</span>
                    </div>
                  ))}
                </div>
              </>
            )}
          </div>
        )}
      </div>
    </div>
  );
}

function FuelAnalysis({ darkMode }) {
  const airlineData = getAirlineData();
  const supplierData = getSupplierData();
  const card = darkMode ? "#111827" : "#fff";
  const border = darkMode ? "rgba(255,255,255,0.06)" : "rgba(0,0,0,0.07)";
  const muted = darkMode ? "rgba(255,255,255,0.4)" : "#888";
  const primary = darkMode ? "#fff" : "#1a202c";
  const tip = { background: darkMode ? "#1e2a3a" : "#fff", border: `1px solid ${border}`, borderRadius: 8, color: primary, fontSize: 12 };
  const totalFuel = airlineData.reduce((s, a) => s + a.totalFuel, 0);

  const handleExport = () => {
    const rows = airlineData.map((a) => `${a.name},${a.code},${a.totalFuel},${(a.totalCost / 1e7).toFixed(2)}`).join("\n");
    const csv = `Airline,Code,Fuel (L/day),Cost (Cr/day)\n${rows}`;
    const blob = new Blob([csv], { type: "text/csv" });
    const url = URL.createObjectURL(blob);
    const el = document.createElement("a");
    el.href = url; el.download = "fuel_analysis_DEL.csv"; el.click();
  };

  return (
    <div style={{ maxWidth: 1200 }}>
      <div style={{ marginBottom: 22 }}>
        <div style={{ fontSize: 20, fontWeight: 700, color: primary }}>Fuel Analysis</div>
        <div style={{ color: muted, fontSize: 13, marginTop: 4 }}>Detailed usage and cost breakdown for IGI Airport</div>
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "repeat(4, 1fr)", gap: 12, marginBottom: 18, padding: 16, background: card, borderRadius: 12, border: `1px solid ${border}` }}>
        {[
          { label: "Highest Consumption", value: "IndiGo", sub: "430K L/day", color: "#1e6fbf" },
          { label: "Most Expensive", value: "IOC", sub: "₹89.50/L", color: "#f97316" },
          { label: "Cheapest Supplier", value: "Nayara", sub: "₹86.50/L", color: "#a855f7" },
          { label: "Peak Day", value: "Friday", sub: "2.1M L • ₹18.6 Cr", color: "#22c55e" },
        ].map((item, i) => (
          <div key={i} style={{ textAlign: "center" }}>
            <div style={{ fontSize: 10, color: muted, textTransform: "uppercase", letterSpacing: 1, marginBottom: 4 }}>{item.label}</div>
            <div style={{ fontSize: 15, fontWeight: 700, color: item.color }}>{item.value}</div>
            <div style={{ fontSize: 11, color: muted }}>{item.sub}</div>
          </div>
        ))}
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 14, marginBottom: 14 }}>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Airline Fuel Volume (L/day)</div>
          <ResponsiveContainer width="100%" height={195}>
            <BarChart data={airlineData} barSize={32}>
              <XAxis dataKey="code" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} />
              <YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} tickFormatter={(v) => `${(v / 1e3).toFixed(0)}K`} />
              <Tooltip contentStyle={tip} formatter={(v) => [fmt(v) + " L", "Volume"]} />
              <Bar dataKey="totalFuel" radius={[4, 4, 0, 0]}>
                {airlineData.map((a, i) => <Cell key={i} fill={a.color} />)}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        </div>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Airline Daily Cost (₹ Cr)</div>
          <ResponsiveContainer width="100%" height={195}>
            <BarChart data={airlineData.map((a) => ({ ...a, costCr: parseFloat((a.totalCost / 1e7).toFixed(2)) }))} barSize={32}>
              <XAxis dataKey="code" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} />
              <YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} />
              <Tooltip contentStyle={tip} formatter={(v) => [`₹${v} Cr`, "Cost"]} />
              <Bar dataKey="costCr" radius={[4, 4, 0, 0]}>
                {airlineData.map((a, i) => <Cell key={i} fill={a.color} />)}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        </div>
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 14, marginBottom: 14 }}>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Weekly: Volume (M L) vs Cost (₹ Cr)</div>
          <ResponsiveContainer width="100%" height={195}>
            <LineChart data={WEEKLY.map((w) => ({ ...w, fuelM: parseFloat((w.fuel / 1e6).toFixed(2)), costCr: parseFloat((w.cost / 1e7).toFixed(2)) }))}>
              <XAxis dataKey="day" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} />
              <YAxis yAxisId="l" tick={{ fill: muted, fontSize: 10 }} axisLine={false} tickLine={false} tickFormatter={(v) => `${v}M`} />
              <YAxis yAxisId="r" orientation="right" tick={{ fill: muted, fontSize: 10 }} axisLine={false} tickLine={false} tickFormatter={(v) => `₹${v}`} />
              <Tooltip contentStyle={tip} />
              <Line yAxisId="l" type="monotone" dataKey="fuelM" stroke="#38bdf8" strokeWidth={2} dot={{ r: 3, fill: "#38bdf8" }} name="Fuel (M L)" />
              <Line yAxisId="r" type="monotone" dataKey="costCr" stroke="#22c55e" strokeWidth={2} dot={{ r: 3, fill: "#22c55e" }} name="Cost (₹ Cr)" />
              <Legend wrapperStyle={{ fontSize: 11, color: muted }} />
            </LineChart>
          </ResponsiveContainer>
        </div>
        <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Supplier Revenue (₹ Cr/day)</div>
          <ResponsiveContainer width="100%" height={195}>
            <BarChart data={getSupplierData().map((s) => ({ ...s, rev: parseFloat((s.totalRevenue / 1e7).toFixed(2)) }))} barSize={40}>
              <XAxis dataKey="shortName" tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} />
              <YAxis tick={{ fill: muted, fontSize: 11 }} axisLine={false} tickLine={false} />
              <Tooltip contentStyle={tip} formatter={(v) => [`₹${v} Cr`, "Revenue"]} />
              <Bar dataKey="rev" radius={[4, 4, 0, 0]}>
                {getSupplierData().map((s, i) => <Cell key={i} fill={s.color} />)}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        </div>
      </div>

      <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, overflow: "hidden" }}>
        <div style={{ padding: "14px 20px", borderBottom: `1px solid ${border}`, display: "flex", justifyContent: "space-between", alignItems: "center" }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: primary }}>Detailed Cost Analysis</div>
          <button onClick={handleExport} style={{ background: "rgba(56,189,248,0.1)", border: "1px solid rgba(56,189,248,0.3)", color: "#38bdf8", borderRadius: 6, padding: "6px 14px", fontSize: 12, cursor: "pointer", fontWeight: 500 }}>
            ↓ Export CSV
          </button>
        </div>
        <table style={{ width: "100%", borderCollapse: "collapse" }}>
          <thead>
            <tr style={{ background: darkMode ? "rgba(255,255,255,0.02)" : "#f9fafb" }}>
              {["Airline", "Aircraft", "Fuel (L/day)", "Cost/day", "₹/Liter", "% of Total"].map((h) => (
                <th key={h} style={{ padding: "9px 14px", textAlign: "left", fontSize: 10, color: muted, fontWeight: 600 }}>{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {airlineData.map((a) => {
              const costPerLiter = (a.totalCost / a.totalFuel).toFixed(2);
              const pct = ((a.totalFuel / totalFuel) * 100).toFixed(1);
              return (
                <tr key={a.id} style={{ borderBottom: `1px solid ${border}` }}>
                  <td style={{ padding: "11px 14px" }}>
                    <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                      <div style={{ width: 8, height: 8, borderRadius: 2, background: a.color }} />
                      <span style={{ fontSize: 13, color: primary, fontWeight: 500 }}>{a.name}</span>
                    </div>
                  </td>
                  <td style={{ padding: "11px 14px", fontSize: 11, color: muted }}>{a.aircraft?.type || "—"}</td>
                  <td style={{ padding: "11px 14px", fontSize: 12, color: primary, fontFamily: "monospace" }}>{fmt(a.totalFuel)}</td>
                  <td style={{ padding: "11px 14px", fontSize: 12, color: "#22c55e", fontWeight: 500 }}>{fmtCr(a.totalCost)}</td>
                  <td style={{ padding: "11px 14px", fontSize: 12, color: primary }}>₹{costPerLiter}</td>
                  <td style={{ padding: "11px 14px" }}>
                    <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                      <div style={{ flex: 1, height: 5, background: darkMode ? "rgba(255,255,255,0.06)" : "#f0f0f0", borderRadius: 3 }}>
                        <div style={{ height: "100%", width: `${pct}%`, background: a.color, borderRadius: 3 }} />
                      </div>
                      <span style={{ fontSize: 10, color: muted, minWidth: 34 }}>{pct}%</span>
                    </div>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}

function TravelEstimation({ darkMode }) {
  const [fuel, setFuel] = useState(50000);
  const [aircraftType, setAircraftType] = useState(AIRCRAFT_TYPES[0].type);
  const card = darkMode ? "#111827" : "#fff";
  const border = darkMode ? "rgba(255,255,255,0.06)" : "rgba(0,0,0,0.07)";
  const muted = darkMode ? "rgba(255,255,255,0.4)" : "#888";
  const primary = darkMode ? "#fff" : "#1a202c";
  const inputBg = darkMode ? "#0d1526" : "#f8fafc";

  const sel = AIRCRAFT_TYPES.find((a) => a.type === aircraftType) || AIRCRAFT_TYPES[0];
  const distanceKm = Math.round(fuel / sel.consumption);
  const distanceMiles = Math.round(distanceKm * 0.621371);
  const flightHours = (distanceKm / 850).toFixed(1);
  const reachable = DESTINATIONS.filter((d) => d.distance <= distanceKm);
  const nearestMissed = DESTINATIONS.filter((d) => d.distance > distanceKm).sort((a, b) => a.distance - b.distance)[0];

  return (
    <div style={{ maxWidth: 1100 }}>
      <div style={{ marginBottom: 22 }}>
        <div style={{ fontSize: 20, fontWeight: 700, color: primary }}>Travel Estimator</div>
        <div style={{ color: muted, fontSize: 13, marginTop: 4 }}>Calculate how far an aircraft can fly based on available fuel</div>
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "360px 1fr", gap: 20 }}>
        <div>
          <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 22, marginBottom: 14 }}>
            <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 20 }}>Estimation Parameters</div>
            <div style={{ marginBottom: 20 }}>
              <label style={{ fontSize: 10, color: muted, letterSpacing: 1, textTransform: "uppercase", fontWeight: 600, display: "block", marginBottom: 8 }}>Fuel Volume (Liters)</label>
              <input type="number" value={fuel} onChange={(e) => setFuel(Math.max(0, Number(e.target.value)))}
                style={{ width: "100%", padding: "10px 14px", background: inputBg, border: `1px solid ${border}`, borderRadius: 8, color: primary, fontSize: 16, fontWeight: 600, outline: "none", boxSizing: "border-box" }} />
              <input type="range" min={1000} max={250000} step={1000} value={fuel} onChange={(e) => setFuel(Number(e.target.value))}
                style={{ width: "100%", marginTop: 10, accentColor: "#38bdf8" }} />
              <div style={{ display: "flex", justifyContent: "space-between", fontSize: 10, color: muted, marginTop: 2 }}>
                <span>1,000 L</span><span>250,000 L</span>
              </div>
            </div>
            <div style={{ marginBottom: 20 }}>
              <label style={{ fontSize: 10, color: muted, letterSpacing: 1, textTransform: "uppercase", fontWeight: 600, display: "block", marginBottom: 8 }}>Aircraft Type</label>
              <select value={aircraftType} onChange={(e) => setAircraftType(e.target.value)}
                style={{ width: "100%", padding: "10px 14px", background: inputBg, border: `1px solid ${border}`, borderRadius: 8, color: primary, fontSize: 13, outline: "none" }}>
                {AIRCRAFT_TYPES.map((a) => <option key={a.type} value={a.type}>{a.type}</option>)}
              </select>
              <div style={{ fontSize: 11, color: muted, marginTop: 6 }}>{sel.description} • {sel.consumption} L/km</div>
            </div>
            <div>
              <div style={{ fontSize: 10, color: muted, letterSpacing: 1, fontWeight: 600, marginBottom: 10 }}>QUICK PRESETS</div>
              <div style={{ display: "flex", flexWrap: "wrap", gap: 6 }}>
                {[{ label: "Short", fuel: 15000 }, { label: "Domestic", fuel: 30000 }, { label: "Regional", fuel: 60000 }, { label: "Long Haul", fuel: 120000 }].map((p) => (
                  <button key={p.label} onClick={() => setFuel(p.fuel)}
                    style={{ padding: "5px 12px", background: fuel === p.fuel ? "rgba(56,189,248,0.15)" : "transparent", border: `1px solid ${fuel === p.fuel ? "#38bdf8" : border}`, borderRadius: 20, color: fuel === p.fuel ? "#38bdf8" : muted, fontSize: 11, cursor: "pointer", fontWeight: 500 }}>
                    {p.label}
                  </button>
                ))}
              </div>
            </div>
          </div>
          <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 20 }}>
            <div style={{ fontSize: 13, fontWeight: 600, color: primary, marginBottom: 14 }}>Fuel Cost Estimate</div>
            {[
              { label: "At IOC (₹89.50/L)", value: `₹${(fuel * 89.5).toLocaleString("en-IN", { maximumFractionDigits: 0 })}`, color: "#f97316" },
              { label: "At Nayara (₹86.50/L)", value: `₹${(fuel * 86.5).toLocaleString("en-IN", { maximumFractionDigits: 0 })}`, color: "#a855f7" },
            ].map((item, i) => (
              <div key={i} style={{ display: "flex", justifyContent: "space-between", padding: "10px 0", borderBottom: i < 1 ? `1px solid ${border}` : "none" }}>
                <span style={{ fontSize: 12, color: muted }}>{item.label}</span>
                <span style={{ fontSize: 13, fontWeight: 700, color: item.color }}>{item.value}</span>
              </div>
            ))}
          </div>
        </div>

        <div>
          <div style={{ background: "linear-gradient(135deg, #0f2942, #1a1040)", border: "1px solid rgba(56,189,248,0.2)", borderRadius: 16, padding: 28, marginBottom: 16, position: "relative", overflow: "hidden" }}>
            <div style={{ position: "absolute", top: -30, right: -30, width: 160, height: 160, borderRadius: "50%", background: "rgba(56,189,248,0.05)" }} />
            <div style={{ fontSize: 10, color: "rgba(56,189,248,0.7)", letterSpacing: 1.5, fontWeight: 600, marginBottom: 8 }}>ESTIMATED RANGE</div>
            <div style={{ fontSize: 52, fontWeight: 700, color: "#fff", lineHeight: 1, marginBottom: 4 }}>{distanceKm.toLocaleString()}</div>
            <div style={{ fontSize: 16, color: "rgba(255,255,255,0.4)", marginBottom: 20 }}>kilometers</div>
            <div style={{ display: "grid", gridTemplateColumns: "repeat(3, 1fr)", gap: 12 }}>
              {[
                { label: "Miles", value: distanceMiles.toLocaleString() },
                { label: "Flight Time", value: `~${flightHours} hrs` },
                { label: "Burn Rate", value: `${sel.consumption} L/km` },
              ].map((item, i) => (
                <div key={i} style={{ background: "rgba(255,255,255,0.07)", borderRadius: 8, padding: 12, textAlign: "center" }}>
                  <div style={{ fontSize: 10, color: "rgba(255,255,255,0.4)", marginBottom: 4 }}>{item.label}</div>
                  <div style={{ fontSize: 15, fontWeight: 600, color: "#fff" }}>{item.value}</div>
                </div>
              ))}
            </div>
          </div>

          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 14 }}>
            <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 18 }}>
              <div style={{ fontSize: 12, fontWeight: 600, color: "#22c55e", marginBottom: 12 }}>✓ Reachable ({reachable.length})</div>
              {reachable.length === 0 ? (
                <div style={{ fontSize: 12, color: muted }}>Increase fuel to reach destinations</div>
              ) : (
                <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
                  {reachable.map((d) => (
                    <div key={d.code} style={{ display: "flex", justifyContent: "space-between", alignItems: "center", padding: "7px 0", borderBottom: `1px solid ${border}` }}>
                      <div>
                        <div style={{ fontSize: 12, fontWeight: 500, color: primary }}>{d.city}</div>
                        <div style={{ fontSize: 10, color: muted }}>{d.code} • {d.distance.toLocaleString()} km</div>
                      </div>
                      <div style={{ fontSize: 10, color: "#22c55e", fontWeight: 600, background: "rgba(34,197,94,0.1)", padding: "2px 7px", borderRadius: 4 }}>✓</div>
                    </div>
                  ))}
                </div>
              )}
            </div>
            <div style={{ display: "flex", flexDirection: "column", gap: 14 }}>
              {nearestMissed && (
                <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 18 }}>
                  <div style={{ fontSize: 12, fontWeight: 600, color: "#f97316", marginBottom: 10 }}>Nearest Unreachable</div>
                  <div style={{ fontSize: 16, fontWeight: 700, color: primary, marginBottom: 4 }}>{nearestMissed.city}</div>
                  <div style={{ fontSize: 12, color: muted, marginBottom: 10 }}>{nearestMissed.distance.toLocaleString()} km needed</div>
                  <div style={{ fontSize: 10, color: muted, marginBottom: 3 }}>Additional fuel needed:</div>
                  <div style={{ fontSize: 15, fontWeight: 700, color: "#f97316" }}>{Math.round((nearestMissed.distance - distanceKm) * sel.consumption).toLocaleString()} L</div>
                </div>
              )}
              <div style={{ background: card, border: `1px solid ${border}`, borderRadius: 12, padding: 18, flex: 1 }}>
                <div style={{ fontSize: 12, fontWeight: 600, color: primary, marginBottom: 12 }}>Fleet Ranges (Max)</div>
                {AIRCRAFT_DATA.map((ac, i) => {
                  const airline = AIRLINES.find((a) => a.id === ac.airline_id);
                  if (!airline) return null;
                  return (
                    <div key={i} style={{ display: "flex", justifyContent: "space-between", alignItems: "center", padding: "5px 0" }}>
                      <div style={{ display: "flex", alignItems: "center", gap: 6 }}>
                        <div style={{ width: 6, height: 6, borderRadius: "50%", background: airline.color }} />
                        <span style={{ fontSize: 11, color: primary }}>{airline.name}</span>
                      </div>
                      <span style={{ fontSize: 10, color: muted, fontFamily: "monospace" }}>{ac.range_km.toLocaleString()} km</span>
                    </div>
                  );
                })}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

// ─── NAV ─────────────────────────────────────────────────────────────────────
const NAV_ITEMS = [
  { id: "dashboard", label: "Dashboard", icon: "⬡" },
  { id: "suppliers", label: "Suppliers", icon: "⛽" },
  { id: "airlines", label: "Airlines", icon: "✈" },
  { id: "fuel-analysis", label: "Analysis", icon: "📊" },
  { id: "travel-estimation", label: "Estimator", icon: "🗺" },
];

const PAGE_TITLES = {
  dashboard: "Dashboard Overview",
  suppliers: "Fuel Suppliers",
  airlines: "Airlines",
  "fuel-analysis": "Fuel Analysis",
  "travel-estimation": "Travel Estimator",
};

// ─── APP ROOT ─────────────────────────────────────────────────────────────────
export default function App() {
  const [page, setPage] = useState("dashboard");
  const [dark, setDark] = useState(true);
  const [sidebarOpen, setSidebarOpen] = useState(true);

  const PAGES = { dashboard: Dashboard, suppliers: Suppliers, airlines: Airlines, "fuel-analysis": FuelAnalysis, "travel-estimation": TravelEstimation };
  const PageComp = PAGES[page] || Dashboard;

  const sideBg = dark ? "#080c18" : "#1a1f36";
  const navBg = dark ? "rgba(10,14,26,0.96)" : "rgba(255,255,255,0.96)";
  const mainBg = dark ? "#0a0e1a" : "#f0f2f8";
  const borderColor = dark ? "rgba(255,255,255,0.06)" : "rgba(0,0,0,0.08)";
  const accent = "#38bdf8";

  return (
    <div style={{ display: "flex", height: "100vh", fontFamily: "'IBM Plex Sans', system-ui, sans-serif", background: mainBg, color: dark ? "#e2e8f0" : "#1a202c" }}>
      {/* Sidebar */}
      {sidebarOpen && (
        <aside style={{ width: 220, background: sideBg, display: "flex", flexDirection: "column", borderRight: `1px solid rgba(56,189,248,0.08)`, flexShrink: 0 }}>
          <div style={{ padding: "20px 18px 16px", borderBottom: `1px solid rgba(255,255,255,0.05)` }}>
            <div style={{ display: "flex", alignItems: "center", gap: 9 }}>
              <div style={{ width: 32, height: 32, background: "linear-gradient(135deg, #38bdf8, #818cf8)", borderRadius: 7, display: "flex", alignItems: "center", justifyContent: "center", fontSize: 16 }}>✈</div>
              <div>
                <div style={{ fontSize: 12, fontWeight: 700, color: "#fff", letterSpacing: 0.5 }}>FUELSYNC</div>
                <div style={{ fontSize: 9, color: "rgba(255,255,255,0.35)", letterSpacing: 1 }}>DEL AIRPORT</div>
              </div>
            </div>
          </div>
          <div style={{ margin: "12px 12px 4px", padding: "10px 12px", background: "rgba(56,189,248,0.07)", borderRadius: 7, border: "1px solid rgba(56,189,248,0.13)" }}>
            <div style={{ fontSize: 9, color: accent, fontWeight: 600, letterSpacing: 1, marginBottom: 3 }}>ACTIVE AIRPORT</div>
            <div style={{ fontSize: 12, color: "#fff", fontWeight: 500 }}>IGI Airport</div>
            <div style={{ fontSize: 10, color: "rgba(255,255,255,0.35)" }}>New Delhi • IATA: DEL</div>
          </div>
          <nav style={{ flex: 1, padding: "6px 10px" }}>
            {NAV_ITEMS.map((item) => {
              const isActive = page === item.id;
              return (
                <button key={item.id} onClick={() => setPage(item.id)}
                  style={{ width: "100%", display: "flex", alignItems: "center", gap: 9, padding: "9px 11px", borderRadius: 7, border: "none", cursor: "pointer", marginBottom: 2, background: isActive ? "rgba(56,189,248,0.13)" : "transparent", color: isActive ? accent : "rgba(255,255,255,0.45)", fontWeight: isActive ? 600 : 400, fontSize: 12, textAlign: "left", position: "relative" }}>
                  {isActive && <div style={{ position: "absolute", left: 0, top: "20%", height: "60%", width: 3, background: accent, borderRadius: "0 2px 2px 0" }} />}
                  <span style={{ fontSize: 14 }}>{item.icon}</span>
                  <span>{item.label}</span>
                </button>
              );
            })}
          </nav>
          <div style={{ padding: "12px 18px", borderTop: `1px solid rgba(255,255,255,0.05)` }}>
            <div style={{ fontSize: 9, color: "rgba(255,255,255,0.2)", lineHeight: 1.7 }}>FuelSync v2.4.1<br />Last sync: 2 min ago</div>
          </div>
        </aside>
      )}

      {/* Main */}
      <div style={{ flex: 1, display: "flex", flexDirection: "column", overflow: "hidden" }}>
        {/* Navbar */}
        <header style={{ background: navBg, backdropFilter: "blur(12px)", borderBottom: `1px solid ${borderColor}`, padding: "0 22px", height: 56, display: "flex", alignItems: "center", justifyContent: "space-between", flexShrink: 0, zIndex: 100 }}>
          <div style={{ display: "flex", alignItems: "center", gap: 14 }}>
            <button onClick={() => setSidebarOpen(!sidebarOpen)} style={{ background: "none", border: "none", cursor: "pointer", color: dark ? "rgba(255,255,255,0.5)" : "#666", fontSize: 17, lineHeight: 1 }}>☰</button>
            <div>
              <div style={{ fontSize: 15, fontWeight: 600, color: dark ? "#fff" : "#1a202c" }}>{PAGE_TITLES[page]}</div>
              <div style={{ fontSize: 10, color: dark ? "rgba(255,255,255,0.3)" : "#999" }}>IGI Airport, New Delhi — Live Data</div>
            </div>
          </div>
          <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
            <div style={{ display: "flex", alignItems: "center", gap: 5, padding: "3px 9px", background: "rgba(34,197,94,0.1)", border: "1px solid rgba(34,197,94,0.22)", borderRadius: 20, fontSize: 10, color: "#22c55e", fontWeight: 500 }}>
              <div style={{ width: 5, height: 5, borderRadius: "50%", background: "#22c55e", animation: "pulse 2s infinite" }} />LIVE
            </div>
            <button onClick={() => setDark(!dark)} style={{ background: dark ? "rgba(255,255,255,0.07)" : "rgba(0,0,0,0.05)", border: `1px solid ${borderColor}`, borderRadius: 7, padding: "5px 9px", cursor: "pointer", color: dark ? "#fff" : "#333", fontSize: 13 }}>
              {dark ? "☀️" : "🌙"}
            </button>
            <div style={{ width: 30, height: 30, borderRadius: "50%", background: "linear-gradient(135deg, #38bdf8, #818cf8)", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 12, fontWeight: 700, color: "#fff" }}>A</div>
          </div>
        </header>

        {/* Page content */}
        <main style={{ flex: 1, overflow: "auto", padding: 22, background: mainBg }}>
          <PageComp darkMode={dark} />
        </main>
      </div>

      <style>{`@keyframes pulse { 0%,100%{opacity:1} 50%{opacity:0.35} }`}</style>
    </div>
  );
}