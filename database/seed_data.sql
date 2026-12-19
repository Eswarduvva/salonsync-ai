-- Sample salon services
INSERT INTO services
(name, description, price, duration_minutes)
VALUES
('Haircut', 'Professional haircut and styling', 500, 45),
('Hair Colouring', 'Professional hair colouring', 2000, 120),
('Hair Spa', 'Hair nourishment and treatment', 1200, 60),
('Facial', 'Facial cleansing and skin treatment', 1500, 60),
('Manicure', 'Hand and nail care', 600, 30),
('Pedicure', 'Foot and nail care', 800, 45),
('Body Massage', 'Full body relaxation massage', 2500, 90),
('Bridal Makeup', 'Professional bridal makeup', 8000, 180);

-- Sample stylists
INSERT INTO stylists (name, experience_years)
VALUES
('Priya', 5),
('Anjali', 4),
('Sneha', 6),
('Rahul', 3),
('Divya', 7);

-- Stylist skill mapping
INSERT INTO stylist_skills (stylist_id, service_id)
SELECT st.stylist_id, sv.service_id
FROM stylists st
CROSS JOIN services sv
WHERE
    (st.name = 'Priya' AND sv.name IN
        ('Haircut', 'Hair Colouring', 'Hair Spa'))
OR
    (st.name = 'Anjali' AND sv.name IN
        ('Haircut', 'Hair Spa', 'Facial'))
OR
    (st.name = 'Sneha' AND sv.name IN
        ('Facial', 'Manicure', 'Pedicure'))
OR
    (st.name = 'Rahul' AND sv.name IN
        ('Haircut', 'Hair Colouring', 'Body Massage'))
OR
    (st.name = 'Divya' AND sv.name IN
        ('Bridal Makeup', 'Facial', 'Manicure', 'Pedicure'));

-- Generate working schedules for 30 days
INSERT INTO stylist_availability
(stylist_id, available_date, start_time, end_time)
SELECT
    stylist_id,
    (NOW() AT TIME ZONE 'Asia/Kolkata')::date + day_offset,
    '09:00:00'::time,
    '18:00:00'::time
FROM stylists
CROSS JOIN generate_series(0, 29) AS days(day_offset);

-- Fictional customers for testing
INSERT INTO customers (name, phone)
VALUES
('Test Customer 1', 'TEST001'),
('Test Customer 2', 'TEST002'),
('Test Customer 3', 'TEST003');