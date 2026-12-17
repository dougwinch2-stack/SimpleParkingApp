-- =====================================================================
-- Doug's Parking App · 47_stifford_hall_eye_screening.sql
-- Adds Diabetic Eye Screening at the Mercure Thurrock (Stifford Hall hotel),
-- North Stifford, Grays RM16 5UE, to "Clinics & Surgeries".
-- Pin from Doug (17 Dec 2026): the hotel's side door, signed
-- "Through to Stifford Suite Conference Centre".
-- The job's own Map / Navigate pin (51.499467, 0.310462) lands on a house on High Road,
-- so the warning says to use this app's Navigate.
-- Safe to run more than once.
-- =====================================================================

insert into parking_locations (hospital_id, name, latitude, longitude, driver_notes, active)
select h.id, 'STIFFORD HALL (MERCURE THURROCK)', 51.5010643, 0.3139063,
       '**WARNING** The job''s Map / Navigate pin goes to a house on High Road, not the hotel – use Navigate here instead|Park by the side door signed "Through to Stifford Suite Conference Centre"',
       true
from hospitals h
where h.name = 'Clinics & Surgeries'
on conflict (hospital_id, name) do update set driver_notes = excluded.driver_notes;

insert into wards (hospital_id, name, floor, parking_location_id, notes, active)
select h.id,
       'Diabetic Eye Screening – Stifford Hall (Mercure Thurrock)',
       null,
       p.id,
       'Diabetic eye screening clinic held in the Mercure Thurrock hotel (Stifford Hall)|North Stifford, Grays RM16 5UE|Go in through the side door to the Stifford Suite Conference Centre',
       true
from hospitals h
join parking_locations p on p.hospital_id = h.id and p.name = 'STIFFORD HALL (MERCURE THURROCK)'
where h.name = 'Clinics & Surgeries'
  and not exists (select 1 from wards w where w.hospital_id = h.id and w.name = 'Diabetic Eye Screening – Stifford Hall (Mercure Thurrock)');

-- Check: should show 2 rows (Tylers Ride and Stifford Hall)
select w.name as card, p.name as park_at, p.latitude, p.longitude
from wards w
join hospitals h on h.id = w.hospital_id
join parking_locations p on p.id = w.parking_location_id
where h.name = 'Clinics & Surgeries';
