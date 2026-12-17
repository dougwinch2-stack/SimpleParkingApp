-- =====================================================================
-- Doug's Parking App · 45_harlow_pins.sql
-- Princess Alexandra Harlow: 3 more pins from Doug (17 Dec 2026).
--  * DROP OFF POINT 1 (ZONE A): sign says "You are in Zone A – Locations A1–A40".
--    The maternity wards have A-numbers (A28, A36, A39, A40), so maternity parks here.
--  * EYE UNIT (BUILDING 8)
--  * BUILDINGS 12-14: Bevan ward (14); Williams Day Unit (5) and Gibberd (6) are next to them on the site map.
-- Safe to run more than once.
-- =====================================================================

insert into parking_locations (hospital_id, name, latitude, longitude, driver_notes, active)
select h.id, v.name, v.lat, v.lng, v.notes, true
from hospitals h
cross join (values
  ('DROP OFF POINT 1 (ZONE A)', 51.7708014, 0.0872214,
   'Drop Off Point 1 – sign says "You are in Zone A, locations A1–A40"|For maternity: Triage, Labour Ward, Chamberlen, Samson, Neonatal Unit'),
  ('EYE UNIT (BUILDING 8)', 51.7706460, 0.0850371,
   'Eye Unit – Building 8'),
  ('BUILDINGS 12-14', 51.7706355, 0.0839743,
   'Buildings 12, 13 and 14 – rear of the site|Williams Day Unit (5) and Gibberd (6) are next door')
) as v(name, lat, lng, notes)
where h.name = 'Princess Alexandra Harlow'
on conflict (hospital_id, name) do nothing;

drop table if exists pah_moves;
create temp table pah_moves (name text, park text, notes text);
insert into pah_moves values
  -- Maternity (Blue Zone, old Zone A)
  ('Women''s Health Unit', 'DROP OFF POINT 1 (ZONE A)', 'Blue Zone, lower ground floor (maternity)|Drop Off Point 1 – Zone A, locations A1–A40'),
  ('Antenatal Clinic', 'DROP OFF POINT 1 (ZONE A)', 'Blue Zone, lower ground floor (maternity)'),
  ('Colposcopy', 'DROP OFF POINT 1 (ZONE A)', 'Blue Zone, lower ground floor (maternity)|Gynaecology'),
  ('Gynaecology Ambulatory Unit', 'DROP OFF POINT 1 (ZONE A)', 'Blue Zone, lower ground floor (maternity)'),
  ('Early Pregnancy Unit (EPU)', 'DROP OFF POINT 1 (ZONE A)', 'Blue Zone, lower ground floor (maternity)|Up to 15 weeks 6 days pregnant – appointment needed|Mon–Fri 8.30am–6pm|Call 01279 827107'),
  ('Maternity Triage', 'DROP OFF POINT 1 (ZONE A)', 'Blue Zone, lower ground floor, location A40|From 16 weeks pregnant to 28 days after birth – open 24/7|Call 01279 827286'),
  ('Chamberlen ward', 'DROP OFF POINT 1 (ZONE A)', 'Blue Zone, lower ground floor, location A39|Antenatal – high-risk pre-labour care|Call 01279 827109'),
  ('Neonatal Unit (NICU)', 'DROP OFF POINT 1 (ZONE A)', 'Blue Zone, lower ground floor, location A28 – next to the Early Pregnancy Unit|Call 01279 827255'),
  ('Samson ward', 'DROP OFF POINT 1 (ZONE A)', 'Blue Zone maternity, location A36|Postnatal ward|Call 01279 827108'),
  ('Labour Ward', 'DROP OFF POINT 1 (ZONE A)', 'Blue Zone maternity|Call 01279 973203 or 01279 973142'),
  ('Nightingale ward', 'DROP OFF POINT 1 (ZONE A)', 'Blue Zone, lower ground floor (listed with maternity on the site map)|Medical ward|Call 01279 827612 or 01279 973278'),
  -- Separate buildings
  ('Eye Unit (Ophthalmology)', 'EYE UNIT (BUILDING 8)', 'Building 8 – a separate building, not the main hospital|Eye clinics and eye casualty, open every day 8am–8pm'),
  ('Bevan ward (Building 14)', 'BUILDINGS 12-14', 'Building 14 – a separate building at the rear of the site'),
  ('Williams Day Unit (Oncology and Chemotherapy)', 'BUILDINGS 12-14', 'Building 5 – a separate building at the rear of the site, next to Buildings 12–14|Cancer care and chemotherapy|Oncology outpatients 01279 827852 or 01279 827854|Chemo appointments 01279 827397'),
  ('Gibberd ward (Building 6)', 'BUILDINGS 12-14', 'Building 6 – at the rear of the site, next to Building 14|Children''s outpatients, therapies and some procedures|Call 01279 973486');

update wards w set parking_location_id = p.id, notes = m.notes
from pah_moves m, hospitals h, parking_locations p
where h.name = 'Princess Alexandra Harlow' and w.hospital_id = h.id and w.name = m.name
  and p.hospital_id = h.id and p.name = m.park;

drop table pah_moves;

-- Check: 8 parking spots, 15 cards moved, 2 still without parking (Derwent Centre, Alexandra Day Stay)
select (select count(*) from parking_locations p join hospitals h on h.id = p.hospital_id where h.name = 'Princess Alexandra Harlow') as parking_spots,
       (select count(*) from wards w join hospitals h on h.id = w.hospital_id join parking_locations p on p.id = w.parking_location_id
         where h.name = 'Princess Alexandra Harlow' and p.name in ('DROP OFF POINT 1 (ZONE A)', 'EYE UNIT (BUILDING 8)', 'BUILDINGS 12-14')) as cards_moved,
       (select count(*) from wards w join hospitals h on h.id = w.hospital_id
         where h.name = 'Princess Alexandra Harlow' and w.active and w.parking_location_id is null) as no_parking_yet;
