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
