BEGIN;

-- TABLE CREATION

-- 1. Branches
CREATE TABLE IF NOT EXISTS branches (
    branch_id      BIGSERIAL PRIMARY KEY,
    branch_code    TEXT NOT NULL UNIQUE,
    name           TEXT NOT NULL,
    address        TEXT NOT NULL,
    phone_number   TEXT,
    created_at     TIMESTAMP DEFAULT NOW()
);

-- 2 Employees (recursive manager-employee relationship)
CREATE TABLE IF NOT EXISTS employees (
    employee_id   BIGSERIAL PRIMARY KEY,
    branch_id     BIGINT NOT NULL REFERENCES branches(branch_id) ON DELETE RESTRICT,
    manager_id    BIGINT REFERENCES employees(employee_id) ON DELETE SET NULL,
    first_name    TEXT NOT NULL,
    last_name     TEXT NOT NULL,
    email         TEXT UNIQUE,
    hire_date     DATE,
    job_title     TEXT,
    is_active     BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_manager_self CHECK (manager_id IS NULL OR manager_id <> employee_id)
);

-- 3 Customers
CREATE TABLE IF NOT EXISTS customers (
    customer_id        BIGSERIAL PRIMARY KEY,
    first_name         TEXT NOT NULL,
    last_name          TEXT NOT NULL,
    email              TEXT UNIQUE,
    phone_number       TEXT,
    drivers_license_no TEXT NOT NULL UNIQUE,
    created_at         TIMESTAMP DEFAULT NOW()
);

-- 4 Cars
CREATE TABLE IF NOT EXISTS cars (
    car_id              BIGSERIAL PRIMARY KEY,
    registration_number TEXT NOT NULL UNIQUE,
    manufacturer        TEXT NOT NULL,
    model               TEXT NOT NULL,
    manufacturing_year	SMALLINT CHECK (manufacturing_year >= 1950),
    category            TEXT NOT NULL,
    status              TEXT NOT NULL DEFAULT 'available',
    current_branch_id   BIGINT REFERENCES branches(branch_id) ON DELETE SET NULL,
    CONSTRAINT chk_car_status CHECK (status IN ('available','rented','maintenance'))
);

-- 5 Services (for M:N relationship)
CREATE TABLE IF NOT EXISTS services (
    service_id      BIGSERIAL PRIMARY KEY,
    service_code    TEXT NOT NULL UNIQUE,
    service_name    TEXT NOT NULL,
    unit_price      NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);

-- 6 Rental Contracts
CREATE TABLE IF NOT EXISTS rental_contracts (
    rental_id               	BIGSERIAL PRIMARY KEY,
    contract_number        		TEXT NOT NULL UNIQUE,
    customer_id            		BIGINT NOT NULL REFERENCES customers(customer_id),
    car_id                 	 	BIGINT NOT NULL REFERENCES cars(car_id),
    pickup_branch_id        	BIGINT NOT NULL REFERENCES branches(branch_id),
    return_branch_id        	BIGINT REFERENCES branches(branch_id),
    processed_by_employee_id 	BIGINT REFERENCES employees(employee_id),
    start_date              	DATE NOT NULL,
    expected_return_date    	DATE NOT NULL,
    actual_return_date      	DATE,
    total_amount            	NUMERIC(12,2) NOT NULL CHECK (total_amount >= 0),
    status                  	TEXT NOT NULL DEFAULT 'active',
    CONSTRAINT chk_rental_dates CHECK (expected_return_date >= start_date),
    CONSTRAINT chk_return_date CHECK (actual_return_date IS NULL OR actual_return_date >= start_date),
    CONSTRAINT chk_rental_status CHECK (status IN ('active','closed','cancelled'))
);

-- 7 Rental Services (M:N between rentals & services)
CREATE TABLE IF NOT EXISTS rental_services (
    rental_service_id BIGSERIAL PRIMARY KEY,
    rental_id         BIGINT NOT NULL REFERENCES rental_contracts(rental_id) ON DELETE CASCADE,
    service_id        BIGINT NOT NULL REFERENCES services(service_id) ON DELETE RESTRICT,
    quantity          INTEGER NOT NULL DEFAULT 1 CHECK (quantity >= 1),
    price_per_unit    NUMERIC(10,2) NOT NULL CHECK (price_per_unit >= 0),
    line_total        NUMERIC(12,2) NOT NULL CHECK (line_total >= 0),
    CONSTRAINT uq_rental_service UNIQUE (rental_id, service_id)
);

COMMIT;
