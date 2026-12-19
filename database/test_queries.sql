-- Test 1: Verify database tables
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- Test 2: Verify sample data
SELECT 'services' AS table_name, COUNT(*) AS total
FROM services
UNION ALL
SELECT 'stylists', COUNT(*) FROM stylists
UNION ALL
SELECT 'stylist_skills', COUNT(*) FROM stylist_skills
UNION ALL
SELECT 'stylist_availability', COUNT(*) FROM stylist_availability
UNION ALL
SELECT 'customers', COUNT(*) FROM customers;

-- Test 3: Haircut availability
SELECT *
FROM get_available_stylists(
    'Haircut',
    (
        (NOW() AT TIME ZONE 'Asia/Kolkata')::date
        + 1 + TIME '11:00'
    ) AT TIME ZONE 'Asia/Kolkata'
);

-- Test 4: Facial availability
SELECT *
FROM get_available_stylists(
    'Facial',
    (
        (NOW() AT TIME ZONE 'Asia/Kolkata')::date
        + 1 + TIME '14:00'
    ) AT TIME ZONE 'Asia/Kolkata'
);

-- Test 5: Outside working hours
SELECT *
FROM get_available_stylists(
    'Haircut',
    (
        (NOW() AT TIME ZONE 'Asia/Kolkata')::date
        + 1 + TIME '20:00'
    ) AT TIME ZONE 'Asia/Kolkata'
);

-- Test 6: Booking, conflict prevention and cancellation
-- Run against a seeded development database.

BEGIN;

DO $$
DECLARE
    v_appointment_id BIGINT;
    v_stylist_id BIGINT;
    v_start TIMESTAMPTZ;
BEGIN
    v_start := (
        (NOW() AT TIME ZONE 'Asia/Kolkata')::date
        + 1 + TIME '14:00'
    ) AT TIME ZONE 'Asia/Kolkata';

    SELECT stylist_id INTO STRICT v_stylist_id
    FROM get_available_stylists('Facial', v_start)
    LIMIT 1;

    INSERT INTO appointments (
        customer_id, stylist_id, service_id,
        start_time, end_time, total_price, status
    )
    SELECT
        c.customer_id,
        v_stylist_id,
        sv.service_id,
        v_start,
        v_start + make_interval(mins => sv.duration_minutes),
        sv.price,
        'confirmed'
    FROM customers c
    CROSS JOIN services sv
    WHERE c.phone = 'TEST001'
    AND sv.name = 'Facial'
    RETURNING appointment_id INTO STRICT v_appointment_id;

    RAISE NOTICE 'PASS: Appointment created';

    IF EXISTS (
        SELECT 1
        FROM get_available_stylists('Facial', v_start) s
        WHERE s.stylist_id = v_stylist_id
    ) THEN
        RAISE EXCEPTION 'FAIL: Booked stylist is still available';
    END IF;

    RAISE NOTICE 'PASS: Booked stylist excluded';

    BEGIN
        INSERT INTO appointments (
            customer_id, stylist_id, service_id,
            start_time, end_time, total_price, status
        )
        SELECT
            c.customer_id,
            a.stylist_id,
            a.service_id,
            a.start_time,
            a.end_time,
            a.total_price,
            'confirmed'
        FROM appointments a
        CROSS JOIN customers c
        WHERE a.appointment_id = v_appointment_id
        AND c.phone = 'TEST002';

        RAISE EXCEPTION 'FAIL: Duplicate booking accepted';

    EXCEPTION
        WHEN exclusion_violation THEN
            RAISE NOTICE 'PASS: Double booking prevented';
    END;

    UPDATE appointments
    SET status = 'cancelled'
    WHERE appointment_id = v_appointment_id;

    IF NOT EXISTS (
        SELECT 1
        FROM get_available_stylists('Facial', v_start) s
        WHERE s.stylist_id = v_stylist_id
    ) THEN
        RAISE EXCEPTION 'FAIL: Availability not restored';
    END IF;

    RAISE NOTICE 'PASS: Cancellation restored availability';
END;
$$;

ROLLBACK;