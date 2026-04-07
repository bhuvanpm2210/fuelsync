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
