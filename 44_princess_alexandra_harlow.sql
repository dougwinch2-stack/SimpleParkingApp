-- =====================================================================
-- Doug's Parking App · 44_princess_alexandra_harlow.sql
-- Adds The Princess Alexandra Hospital, Harlow (PAHT, Hamstel Road CM20 1QX).
-- 5 parking spots from Doug's pins (17 Dec 2026), and the wards/departments
-- from the Trust's own ward pages (zone and floor as the Trust lists them).
-- Inside, the main building is split into Pink, Blue and Green zones.
-- Safe to run more than once.
-- =====================================================================

-- 1. Hospital
insert into hospitals (name, active)
select 'Princess Alexandra Harlow', true
where not exists (select 1 from hospitals where name = 'Princess Alexandra Harlow');

-- 2. Where to park
insert into parking_locations (hospital_id, name, latitude, longitude, driver_notes, active)
select h.id, v.name, v.lat, v.lng, v.notes, true
from hospitals h
cross join (values
  ('MAIN ENTRANCE', 51.7720033, 0.0866431,
   'Princess Alexandra Hospital main entrance, Hamstel Road, Harlow CM20 1QX|Main switchboard 01279 444455'),
  ('BACK DOOR (FLEMING WARD)', 51.7713965, 0.0868244,
   'Back door – quickest way in for Fleming ward and the Green Zone ground floor'),
  ('WOMENS HEALTH UNIT', 51.7708243, 0.0852768,
   'Women''s Health Unit – maternity, early pregnancy and neonatal'),
  ('RENAL UNIT', 51.7703759, 0.0853053,
   'Harlow Renal (dialysis) Unit – has its own parking bays'),
  ('BUILDING 15', 51.7700981, 0.0852654,
   'Building 15')
) as v(name, lat, lng, notes)
where h.name = 'Princess Alexandra Harlow'
on conflict (hospital_id, name) do nothing;

-- 3. The cards
drop table if exists pah_cards;
create temp table pah_cards (name text, floor text, park text, notes text);
insert into pah_cards values
  -- Back door
  ('Fleming ward', 'Ground', 'BACK DOOR (FLEMING WARD)', 'Green Zone, ground floor|Cardiology|Call 01279 973530'),
  ('OPAL Unit (Older Person''s Assessment and Liaison)', 'Ground', 'BACK DOOR (FLEMING WARD)', 'Green Zone, ground floor – same floor as Fleming ward|Elderly care, fast assessment|If the back door is no good, use the main entrance|Call 01279 827241'),

  -- Main entrance: Pink Zone
  ('Harold ward', 'Ground', 'MAIN ENTRANCE', 'Pink Zone, ground floor|Respiratory|Call 01279 973661 or 01279 973830'),
  ('Adult Assessment Unit (AAU)', '1', 'MAIN ENTRANCE', 'Pink Zone, level 1|Patients waiting for medical or surgical assessment|Call 01279 952870 or 01279 952871'),
  ('Charnley ward', '1', 'MAIN ENTRANCE', 'Pink Zone, level 1|Acute medicine|Call 01279 973616 or 01279 973638'),
  ('Kingsmoor ward', '1', 'MAIN ENTRANCE', 'Pink Zone, level 1|Orthopaedic and elective surgery|Call 01279 827047 (orthopaedics) or 01279 973508 (elective surgery)'),
  ('Tye Green ward', 'Lower ground', 'MAIN ENTRANCE', 'Pink Zone, lower ground floor|Elderly patients and hip (femoral) fractures|Call 01279 973613'),

  -- Main entrance: Blue Zone
  ('Nightingale ward', 'Lower ground', 'MAIN ENTRANCE', 'Blue Zone, lower ground floor|Medical ward|Call 01279 827612 or 01279 973278'),

  -- Main entrance: Green Zone
  ('X-Ray and Radiology', 'Ground', 'MAIN ENTRANCE', 'Green Zone, ground floor – main corridor|X-ray, CT, MRI, ultrasound, fluoroscopy|X-ray walk-in Mon–Fri 8am–8pm|Call 01279 827179'),
  ('Henry Moore ward', '1', 'MAIN ENTRANCE', 'Green Zone, level 1|Elective and emergency surgery|Call 01279 827345'),
  ('John Snow ward', '1', 'MAIN ENTRANCE', 'Green Zone, level 1|Elective orthopaedic surgery|Call 01279 827596'),
  ('Penn ward', '1', 'MAIN ENTRANCE', 'Green Zone, level 1|Emergency surgery|Call 01279 827063'),
  ('Dolphin ward (children)', '2', 'MAIN ENTRANCE', 'Green Zone, level 2|Children''s ward – medical, surgical and orthopaedic|Call 01279 827173'),
  ('Locke ward', '2', 'MAIN ENTRANCE', 'Green Zone, level 2|Elderly care|Call 01279 973212'),
  ('Ray ward', '2', 'MAIN ENTRANCE', 'Green Zone, level 2|Medical ward|Call 01279 973689'),
  ('Saunders ward', '2', 'MAIN ENTRANCE', 'Green Zone, level 2|General surgery|Call 01279 973606'),
  ('Lister ward', '3', 'MAIN ENTRANCE', 'Green Zone, level 3|Elderly care|Call 01279 827064'),
  ('Winter ward', '3', 'MAIN ENTRANCE', 'Green Zone, level 3|Elderly care|Call 01279 973940 or 01279 827051'),
  ('Critical Care Unit (ITU)', '4', 'MAIN ENTRANCE', 'Green Zone, level 4|Intensive care|Call 01279 827010'),
  ('Harvey ward', '4', 'MAIN ENTRANCE', 'Green Zone, level 4|Gastroenterology and liver (hepatobiliary)|Call 01279 973610 or 01279 973774'),

  -- Main entrance: other
  ('Acute Medical Unit', null, 'MAIN ENTRANCE', 'Location not listed online – ask at main reception'),
  ('Outpatients', null, 'MAIN ENTRANCE', 'Not sure where a clinic is? Start at main reception|Appointments 01279 827391'),
  ('Eye Unit (Ophthalmology)', null, 'MAIN ENTRANCE', 'Eye clinics and eye casualty|Open every day 8am–8pm|Ask at main reception'),
  ('Pharmacy', 'Ground', 'MAIN ENTRANCE', 'Ground floor, main building, location B24|Weekdays only'),
  ('Emergency Department (A&E)', 'Ground', 'MAIN ENTRANCE', 'Separate A&E entrance|Note: suspected stroke patients are not taken to PAH – they go to the Lister'),
  ('Williams Day Unit (Oncology and Chemotherapy)', null, 'MAIN ENTRANCE', 'Building 5 – a separate building, not the main hospital|Cancer care and chemotherapy|Oncology outpatients 01279 827852 or 01279 827854|Chemo appointments 01279 827397'),
  ('Gibberd ward (Building 6)', null, 'MAIN ENTRANCE', 'Building 6 – at the rear of the site, behind the Derwent Centre|Children''s outpatients, therapies, blood tests and some procedures|Call 01279 973486'),

  -- Women's Health Unit
  ('Early Pregnancy Unit (EPU)', 'Lower ground', 'WOMENS HEALTH UNIT', 'Blue Zone, lower ground floor, Women''s Health Unit|Up to 15 weeks 6 days pregnant – appointment needed|Mon–Fri 8.30am–6pm|Call 01279 827107'),
  ('Maternity Triage', 'Lower ground', 'WOMENS HEALTH UNIT', 'Lower ground floor, Blue Zone, location A40|From 16 weeks pregnant to 28 days after birth – open 24/7|Call 01279 827286'),
  ('Chamberlen ward', 'Lower ground', 'WOMENS HEALTH UNIT', 'Lower ground floor, location A39|Antenatal – high-risk pre-labour care|Call 01279 827109'),
  ('Neonatal Unit (NICU)', 'Lower ground', 'WOMENS HEALTH UNIT', 'Lower ground floor, location A28 – next to the Early Pregnancy Unit|Call 01279 827255'),
  ('Samson ward', null, 'WOMENS HEALTH UNIT', 'Location A36|Postnatal ward|Call 01279 827108'),
  ('Labour Ward', 'Ground', 'WOMENS HEALTH UNIT', 'Ground floor, maternity unit|Call 01279 973203 or 01279 973142'),
  ('Birth Centre', 'Ground', 'WOMENS HEALTH UNIT', 'Ground floor, maternity unit|Midwife-led births|Call 01279 827176'),

  -- Renal
  ('Harlow Renal Unit (Dialysis)', null, 'RENAL UNIT', 'Kidney dialysis – run by East and North Herts NHS Trust|Mon–Sat 7.15am–10.30pm|Call 01279 973029'),

  -- Building 15
  ('Building 15', null, 'BUILDING 15', 'Separate building on the Princess Alexandra site');

-- Update cards that already exist (notes, floor, parking)
update wards w set notes = c.notes, floor = c.floor, parking_location_id = p.id
from pah_cards c, hospitals h, parking_locations p
where h.name = 'Princess Alexandra Harlow' and w.hospital_id = h.id and w.name = c.name
  and p.hospital_id = h.id and p.name = c.park;

-- Add the new ones
insert into wards (hospital_id, name, floor, parking_location_id, notes, active)
select h.id, c.name, c.floor, p.id, c.notes, true
from pah_cards c
join hospitals h on h.name = 'Princess Alexandra Harlow'
join parking_locations p on p.hospital_id = h.id and p.name = c.park
where not exists (select 1 from wards w where w.hospital_id = h.id and w.name = c.name);

drop table pah_cards;

-- Check: 5 parking spots, 36 cards
select (select count(*) from parking_locations p join hospitals h on h.id = p.hospital_id where h.name = 'Princess Alexandra Harlow') as parking_spots,
       (select count(*) from wards w join hospitals h on h.id = w.hospital_id where h.name = 'Princess Alexandra Harlow') as cards;
