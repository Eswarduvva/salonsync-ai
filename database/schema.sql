CREATE EXTENSION IF NOT EXISTS btree_gist;

-- Customers
CREATE TABLE customers (
    customer_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(150),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Services
CREATE TABLE services (
    service_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    duration_minutes INT NOT NULL CHECK (duration_minutes > 0),
    is_active BOOLEAN DEFAULT TRUE
);

-- Stylists
CREATE TABLE stylists (
    stylist_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    experience_years INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE
);

-- Stylist skills
CREATE TABLE stylist_skills (
    stylist_id BIGINT REFERENCES stylists(stylist_id),
    service_id BIGINT REFERENCES services(service_id),
    PRIMARY KEY (stylist_id, service_id)
);

-- Stylist availability
CREATE TABLE stylist_availability (
    availability_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    stylist_id BIGINT NOT NULL REFERENCES stylists(stylist_id),
    available_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    CHECK (end_time > start_time),
    UNIQUE (stylist_id, available_date, start_time, end_time)
);

-- Appointments
CREATE TABLE appointments (
    appointment_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES customers(customer_id),
    stylist_id BIGINT NOT NULL,
    service_id BIGINT NOT NULL,
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,
    total_price NUMERIC(10,2) NOT NULL CHECK (total_price >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'confirmed',
    created_at TIMESTAMPTZ DEFAULT NOW(),

    FOREIGN KEY (stylist_id, service_id)
        REFERENCES stylist_skills(stylist_id, service_id),

    CHECK (end_time > start_time),

    CHECK (
        status IN (
            'pending', 'confirmed', 'completed',
            'cancelled', 'no_show'
        )
    ),

    CONSTRAINT prevent_double_booking
    EXCLUDE USING gist (
        stylist_id WITH =,
        tstzrange(start_time, end_time, '[)') WITH &&
    )
    WHERE (status IN ('pending', 'confirmed'))
);

-- Notifications
CREATE TABLE notifications (
    notification_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    appointment_id BIGINT NOT NULL REFERENCES appointments(appointment_id),
    notification_type VARCHAR(30) NOT NULL,
    message TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'pending',
    scheduled_at TIMESTAMPTZ,
    sent_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Database security
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE services ENABLE ROW LEVEL SECURITY;
ALTER TABLE stylists ENABLE ROW LEVEL SECURITY;
ALTER TABLE stylist_skills ENABLE ROW LEVEL SECURITY;
ALTER TABLE stylist_availability ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;