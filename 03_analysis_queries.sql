-- File 3: Sprint 3 and Sprint 4 queries (MySQL 8)
USE staypoint_db;

-- Verify row counts
SELECT 'hotels' t, COUNT(*) n FROM hotels UNION ALL SELECT 'rooms',COUNT(*) FROM rooms UNION ALL SELECT 'guests',COUNT(*) FROM guests UNION ALL SELECT 'bookings',COUNT(*) FROM bookings UNION ALL SELECT 'stays',COUNT(*) FROM stays UNION ALL SELECT 'staff',COUNT(*) FROM staff;

-- S3.1 Total guests
SELECT COUNT(*) AS total_guests FROM guests;

-- S3.2 Total bookings
SELECT COUNT(*) AS total_bookings FROM bookings;

-- S3.3 Total stays
SELECT COUNT(*) AS total_stays FROM stays;

-- S3.4 Room types
SELECT DISTINCT room_type FROM rooms;

-- S3.5 Active staff
SELECT COUNT(*) AS active_staff FROM staff WHERE is_active='Yes';

-- S3.6 Booking channels
SELECT DISTINCT booking_channel FROM bookings;

-- S3.7 Total booking amount
SELECT SUM(total_amount) AS total_amount FROM bookings;

-- S3.8 Average nights booked
SELECT ROUND(AVG(nights_booked),2) AS avg_nights FROM bookings;

-- 4.1a Top 10 hotels by bookings
SELECT h.hotel_name, COUNT(*) AS bookings, SUM(b.total_amount) AS amount FROM bookings b JOIN hotels h ON b.hotel_id=h.hotel_id GROUP BY h.hotel_id,h.hotel_name ORDER BY bookings DESC LIMIT 10;

-- 4.1b Which channel brings most bookings?
SELECT booking_channel, COUNT(*) AS bookings, ROUND(100*COUNT(*)/(SELECT COUNT(*) FROM bookings),2) AS share_pct, SUM(total_amount) AS amount, ROUND(AVG(total_amount),2) AS avg_amount FROM bookings GROUP BY booking_channel ORDER BY bookings DESC;

-- 4.1c Demand by room type
SELECT room_type_requested, COUNT(*) AS bookings, SUM(total_amount) AS amount, ROUND(AVG(nights_booked),2) AS avg_nights FROM bookings GROUP BY room_type_requested ORDER BY bookings DESC;

-- 4.1d Yearly trend (2026 data ends 12-Aug-2026)
SELECT YEAR(booking_date) AS yr, COUNT(*) AS bookings, COUNT(DISTINCT MONTH(booking_date)) AS months, ROUND(COUNT(*)/(DATEDIFF(MAX(booking_date),MIN(booking_date))+1)*30,1) AS bookings_per_30_days, SUM(total_amount) AS amount FROM bookings GROUP BY yr ORDER BY yr;

-- 4.2a Top 10 guests by amount
SELECT g.guest_id,g.guest_name,g.guest_type,COUNT(*) AS bookings,SUM(b.total_amount) AS amount FROM bookings b JOIN guests g ON b.guest_id=g.guest_id GROUP BY g.guest_id,g.guest_name,g.guest_type ORDER BY amount DESC LIMIT 10;

-- 4.2b Repeat vs one-time guests
SELECT CASE WHEN c=0 THEN '0 bookings' WHEN c=1 THEN '1' WHEN c<=5 THEN '2-5' WHEN c<=10 THEN '6-10' ELSE '11+' END AS booking_band, COUNT(*) AS guests FROM (SELECT g.guest_id, COUNT(b.booking_id) c FROM guests g LEFT JOIN bookings b ON g.guest_id=b.guest_id GROUP BY g.guest_id) x GROUP BY booking_band ORDER BY MIN(c);

-- 4.2c Individual vs Corporate
SELECT g.guest_type, COUNT(DISTINCT g.guest_id) AS guests, COUNT(b.booking_id) AS bookings, ROUND(COUNT(b.booking_id)/COUNT(DISTINCT g.guest_id),2) AS per_guest, ROUND(AVG(b.total_amount),2) AS avg_amount, ROUND(AVG(b.nights_booked),2) AS avg_nights FROM guests g LEFT JOIN bookings b ON g.guest_id=b.guest_id GROUP BY g.guest_type;

-- 4.2d Loyalty tier
SELECT COALESCE(g.loyalty_tier,'No tier') AS tier, COUNT(DISTINCT g.guest_id) AS guests, ROUND(COUNT(b.booking_id)/COUNT(DISTINCT g.guest_id),2) AS per_guest, ROUND(AVG(b.total_amount),2) AS avg_amount FROM guests g LEFT JOIN bookings b ON g.guest_id=b.guest_id GROUP BY tier;

-- 4.2e Guests who use many hotels
SELECT guest_id, COUNT(DISTINCT hotel_id) AS hotels_used, COUNT(*) AS bookings FROM bookings GROUP BY guest_id ORDER BY hotels_used DESC, bookings DESC LIMIT 10;

-- 4.2f Guest booking pattern over time
SELECT YEAR(b.booking_date) AS yr, g.guest_type, COUNT(*) AS bookings,
       COUNT(DISTINCT b.guest_id) AS active_guests, SUM(b.total_amount) AS amount
FROM bookings b JOIN guests g ON b.guest_id = g.guest_id
GROUP BY yr, g.guest_type ORDER BY yr, g.guest_type;

-- 4.3a Overall stay outcomes
SELECT status, COUNT(*) AS stays, ROUND(100*COUNT(*)/(SELECT COUNT(*) FROM stays),2) AS pct, ROUND(AVG(nights_stayed),2) AS avg_nights FROM stays GROUP BY status ORDER BY stays DESC;

-- 4.3b Hotels with highest problem rate
SELECT h.hotel_name, COUNT(*) AS stays, SUM(s.status='Checked-out') AS checked_out, SUM(s.status='No-show') AS no_show, SUM(s.status='Cancelled') AS cancelled, SUM(s.status='In-progress') AS in_progress, ROUND(100*SUM(s.status IN ('No-show','Cancelled'))/COUNT(*),2) AS problem_pct FROM stays s JOIN bookings b ON s.booking_id=b.booking_id JOIN hotels h ON b.hotel_id=h.hotel_id GROUP BY h.hotel_id,h.hotel_name ORDER BY problem_pct DESC LIMIT 10;

-- 4.3c Outcomes by check-in year
SELECT YEAR(s.check_in_date) AS yr, COUNT(*) AS stays, SUM(s.status='Checked-out') AS checked_out, SUM(s.status='No-show') AS no_show, SUM(s.status='Cancelled') AS cancelled, SUM(s.status='In-progress') AS in_progress, ROUND(100*SUM(s.status IN ('No-show','Cancelled'))/COUNT(*),2) AS problem_pct FROM stays s GROUP BY yr ORDER BY yr;

-- 4.4a Top 10 staff by stays handled
SELECT st.staff_id,st.staff_name,st.department,st.rating,st.is_active,COUNT(*) AS stays, SUM(s.status='Checked-out') AS checked_out, SUM(s.status='No-show') AS no_show, SUM(s.status='Cancelled') AS cancelled, SUM(s.status='In-progress') AS in_progress, ROUND(100*SUM(s.status IN ('No-show','Cancelled'))/COUNT(*),2) AS problem_pct, ROUND(AVG(CASE WHEN s.status='Checked-out' THEN s.stay_duration_hrs END),1) AS avg_hrs FROM stays s JOIN staff st ON s.staff_id=st.staff_id GROUP BY st.staff_id,st.staff_name,st.department,st.rating,st.is_active ORDER BY stays DESC LIMIT 10;

-- 4.4b Staff rating group vs outcome
SELECT CASE WHEN st.rating>=4.5 THEN '4.5+' WHEN st.rating>=4 THEN '4.0-4.49' ELSE 'below 4' END AS rating_group, COUNT(*) AS stays, SUM(s.status='Checked-out') AS checked_out, SUM(s.status='No-show') AS no_show, SUM(s.status='Cancelled') AS cancelled, SUM(s.status='In-progress') AS in_progress, ROUND(100*SUM(s.status IN ('No-show','Cancelled'))/COUNT(*),2) AS problem_pct FROM stays s JOIN staff st ON s.staff_id=st.staff_id GROUP BY rating_group;

-- 4.4c Room type usage
SELECT r.room_type, COUNT(DISTINCT r.room_id) AS rooms, COUNT(s.stay_id) AS stays, ROUND(COUNT(s.stay_id)/COUNT(DISTINCT r.room_id),2) AS stays_per_room, ROUND(AVG(CASE WHEN s.status='Checked-out' THEN s.nights_stayed END),2) AS avg_nights FROM rooms r LEFT JOIN stays s ON r.room_id=s.room_id GROUP BY r.room_type;

-- 4.4d Most used rooms
SELECT r.room_id,r.hotel_id,r.room_type,COUNT(*) AS stays, SUM(s.status='Checked-out') AS checked_out, SUM(s.status='No-show') AS no_show, SUM(s.status='Cancelled') AS cancelled, SUM(s.status='In-progress') AS in_progress, ROUND(100*SUM(s.status IN ('No-show','Cancelled'))/COUNT(*),2) AS problem_pct FROM stays s JOIN rooms r ON s.room_id=r.room_id GROUP BY r.room_id,r.hotel_id,r.room_type ORDER BY stays DESC, r.room_id LIMIT 10;

-- 4.4e Room capacity vs service requests
SELECT r.max_occupancy, COUNT(*) AS completed_stays, ROUND(AVG(s.service_requests),2) AS avg_requests FROM stays s JOIN rooms r ON s.room_id=r.room_id WHERE s.status='Checked-out' GROUP BY r.max_occupancy;

-- 4.4f Requested vs allotted room type
SELECT CASE WHEN b.room_type_requested=r.room_type THEN 'Same' ELSE 'Different' END AS room_match, COUNT(*) AS stays, ROUND(100*COUNT(*)/(SELECT COUNT(*) FROM stays),2) AS pct, SUM(s.status='Checked-out') AS checked_out, SUM(s.status='No-show') AS no_show, SUM(s.status='Cancelled') AS cancelled, SUM(s.status='In-progress') AS in_progress, ROUND(100*SUM(s.status IN ('No-show','Cancelled'))/COUNT(*),2) AS problem_pct FROM stays s JOIN bookings b ON s.booking_id=b.booking_id JOIN rooms r ON s.room_id=r.room_id GROUP BY room_match;

-- 4.5a Problem rate by channel
SELECT b.booking_channel, COUNT(*) AS stays, SUM(s.status='Checked-out') AS checked_out, SUM(s.status='No-show') AS no_show, SUM(s.status='Cancelled') AS cancelled, SUM(s.status='In-progress') AS in_progress, ROUND(100*SUM(s.status IN ('No-show','Cancelled'))/COUNT(*),2) AS problem_pct FROM stays s JOIN bookings b ON s.booking_id=b.booking_id GROUP BY b.booking_channel ORDER BY problem_pct DESC;

-- 4.5b Problem rate by requested room type
SELECT b.room_type_requested, COUNT(*) AS stays, SUM(s.status='Checked-out') AS checked_out, SUM(s.status='No-show') AS no_show, SUM(s.status='Cancelled') AS cancelled, SUM(s.status='In-progress') AS in_progress, ROUND(100*SUM(s.status IN ('No-show','Cancelled'))/COUNT(*),2) AS problem_pct FROM stays s JOIN bookings b ON s.booking_id=b.booking_id GROUP BY b.room_type_requested ORDER BY problem_pct DESC;

-- 4.5c Service request levels (In-progress and completed stays)
SELECT CASE WHEN service_requests>=3 THEN 'High (3+)' ELSE 'Low (0-2)' END AS level, COUNT(*) AS stays, ROUND(AVG(nights_stayed),2) AS avg_nights FROM stays WHERE status IN ('Checked-out','In-progress') GROUP BY level;

-- 4.5d Bookings with no stay record
SELECT COUNT(*) AS bookings_without_stay, SUM(b.total_amount) AS amount FROM bookings b LEFT JOIN stays s ON b.booking_id=s.booking_id WHERE s.stay_id IS NULL;

-- 4.5e Booking-level outcome (a booking can have 2 stays)
SELECT outcome, COUNT(*) AS bookings, SUM(total_amount) AS amount FROM (SELECT b.booking_id,b.total_amount, CASE WHEN COUNT(s.stay_id)=0 THEN 'No stay record' WHEN SUM(s.status='Checked-out')>0 THEN 'At least one checked-out' WHEN SUM(s.status='In-progress')>0 THEN 'In-progress' ELSE 'Only cancelled / no-show' END AS outcome FROM bookings b LEFT JOIN stays s ON b.booking_id=s.booking_id GROUP BY b.booking_id,b.total_amount) x GROUP BY outcome ORDER BY bookings DESC;

-- 4.5f Old stays still marked In-progress
SELECT COUNT(*) AS stale_in_progress, MIN(check_out_date) AS oldest, MAX(check_out_date) AS latest FROM stays WHERE status='In-progress' AND check_out_date<CURDATE();

