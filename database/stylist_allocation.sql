CREATE OR REPLACE FUNCTION get_available_stylists(
    p_service_name TEXT,
    p_start_time TIMESTAMPTZ
)
RETURNS TABLE (
    stylist_id BIGINT,
    stylist_name VARCHAR,
    experience_years INT,
    service_name VARCHAR,
    service_price NUMERIC,
    duration_minutes INT,
    daily_bookings BIGINT
)
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public
AS $$
    SELECT
        st.stylist_id,
        st.name,
        st.experience_years,
        sv.name,
        sv.price,
        sv.duration_minutes,

        (
            SELECT COUNT(*)
            FROM appointments a
            WHERE a.stylist_id = st.stylist_id
            AND (a.start_time AT TIME ZONE 'Asia/Kolkata')::date =
                (p_start_time AT TIME ZONE 'Asia/Kolkata')::date
            AND a.status IN (
                'pending', 'confirmed', 'completed'
            )
        ) AS daily_bookings

    FROM stylists st

    JOIN stylist_skills sk
        ON st.stylist_id = sk.stylist_id

    JOIN services sv
        ON sk.service_id = sv.service_id

    WHERE LOWER(sv.name) = LOWER(p_service_name)

    AND st.is_active = TRUE
    AND sv.is_active = TRUE
    AND p_start_time >= NOW()

    AND EXISTS (
        SELECT 1
        FROM stylist_availability sa
        WHERE sa.stylist_id = st.stylist_id

        AND p_start_time >=
            ((sa.available_date + sa.start_time)
                AT TIME ZONE 'Asia/Kolkata')

        AND p_start_time +
            make_interval(mins => sv.duration_minutes)
            <= ((sa.available_date + sa.end_time)
                AT TIME ZONE 'Asia/Kolkata')
    )

    AND NOT EXISTS (
        SELECT 1
        FROM appointments a
        WHERE a.stylist_id = st.stylist_id
        AND a.status IN ('pending', 'confirmed')

        AND a.start_time <
            p_start_time +
            make_interval(mins => sv.duration_minutes)

        AND a.end_time > p_start_time
    )

    ORDER BY
        daily_bookings ASC,
        st.experience_years DESC,
        st.stylist_id ASC;
$$;

REVOKE EXECUTE ON FUNCTION
    get_available_stylists(TEXT, TIMESTAMPTZ)
    FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION
    get_available_stylists(TEXT, TIMESTAMPTZ)
    TO service_role;