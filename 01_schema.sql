-- File 1: database and tables (WARNING: drops staypoint_db if it already exists)
DROP DATABASE IF EXISTS staypoint_db;
CREATE DATABASE staypoint_db;
USE staypoint_db;

CREATE TABLE hotels (
  hotel_id VARCHAR(20) PRIMARY KEY,
  hotel_name VARCHAR(100) NOT NULL,
  city VARCHAR(50),
  star_rating INT,
  total_rooms INT,
  opened_date DATE
);
CREATE TABLE rooms (
  room_id VARCHAR(20) PRIMARY KEY,
  hotel_id VARCHAR(20) NOT NULL,
  room_type VARCHAR(20),
  floor_number INT,
  max_occupancy INT,
  price_per_night DECIMAL(10,2),
  is_active VARCHAR(3) NOT NULL DEFAULT 'Yes',
  FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id)
);
CREATE TABLE guests (
  guest_id VARCHAR(20) PRIMARY KEY,
  guest_name VARCHAR(100) NOT NULL,
  city VARCHAR(50),
  guest_type VARCHAR(20),
  preferred_room_type VARCHAR(20),
  loyalty_tier VARCHAR(20),
  account_since DATE
);
CREATE TABLE staff (
  staff_id VARCHAR(20) PRIMARY KEY,
  staff_name VARCHAR(100) NOT NULL,
  hire_date DATE,
  rating DECIMAL(3,2),
  department VARCHAR(30),
  is_active VARCHAR(3) NOT NULL DEFAULT 'Yes'
);
CREATE TABLE bookings (
  booking_id VARCHAR(20) PRIMARY KEY,
  guest_id VARCHAR(20) NOT NULL,
  hotel_id VARCHAR(20) NOT NULL,
  booking_date DATE,
  room_type_requested VARCHAR(20),
  booking_channel VARCHAR(30),
  nights_booked INT,
  total_amount DECIMAL(12,2),
  FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
  FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id)
);
CREATE TABLE stays (
  stay_id VARCHAR(20) PRIMARY KEY,
  booking_id VARCHAR(20) NOT NULL,
  room_id VARCHAR(20) NOT NULL,
  staff_id VARCHAR(20) NOT NULL,
  check_in_date DATE,
  check_out_date DATE,
  status VARCHAR(20),
  nights_stayed INT DEFAULT 0,
  service_requests INT DEFAULT 0,
  stay_duration_hrs INT DEFAULT 0,
  FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
  FOREIGN KEY (room_id) REFERENCES rooms(room_id),
  FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
);
