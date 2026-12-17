-- =====================================================================
-- Doug's Parking App · 44_princess_alexandra_harlow.sql
-- Adds The Princess Alexandra Hospital, Harlow (PAHT, Hamstel Road CM20 1QX).
-- 5 parking spots from Doug's pins (17 Dec 2026), and the wards/departments
-- from the Trust's site map (April 2023) and its ward pages.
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

-- 3. The cards (zones and floors from the Trust's site map, April 2023, and its ward pages)
--    park = null: separate building with no pin yet – the card shows the site map instead
drop table if exists pah_cards;
create temp table pah_cards (name text, floor text, park text, notes text);
insert into pah_cards values
  -- Back door (Green Zone ground floor)
  ('Fleming ward', 'Ground', 'BACK DOOR (FLEMING WARD)', 'Green Zone, ground floor|Cardiology|Call 01279 973530'),
  ('Coronary Care Unit (CCU)', 'Ground', 'BACK DOOR (FLEMING WARD)', 'Green Zone, ground floor – same floor as Fleming ward|If the back door is no good, use the main entrance'),
  ('OPAL Unit (Older Person''s Assessment and Liaison)', 'Ground', 'BACK DOOR (FLEMING WARD)', 'Green Zone, ground floor – same floor as Fleming ward|Elderly care, fast assessment|If the back door is no good, use the main entrance|Call 01279 827241'),

  -- Main entrance: Green Zone
  ('Outpatients', 'Ground', 'MAIN ENTRANCE', 'Green Zone, ground floor – by main reception|Appointments 01279 827391'),
  ('X-Ray and Radiology', 'Ground', 'MAIN ENTRANCE', 'Green Zone, ground floor – main corridor|X-ray, CT, MRI, ultrasound, fluoroscopy|X-ray walk-in Mon–Fri 8am–8pm|Call 01279 827179'),
  ('Pharmacy', 'Ground', 'MAIN ENTRANCE', 'Green Zone, ground floor, location B24'),
  ('Henry Moore ward', '1', 'MAIN ENTRANCE', 'Green Zone, level 1|Elective and emergency surgery|Call 01279 827345'),
  ('John Snow ward', '1', 'MAIN ENTRANCE', 'Green Zone, level 1|Elective orthopaedic surgery|Call 01279 827596'),
  ('Penn ward', '1', 'MAIN ENTRANCE', 'Green Zone, level 1|Emergency surgery|Call 01279 827063'),
  ('Saunders ward', '2', 'MAIN ENTRANCE', 'Green Zone, level 2 (the 2023 site map says level 1)|General surgery|Call 01279 973606'),
  ('Dolphin ward (children)', '2', 'MAIN ENTRANCE', 'Green Zone, level 2|Children''s ward – medical, surgical and orthopaedic|Call 01279 827173'),
  ('Locke ward', '2', 'MAIN ENTRANCE', 'Green Zone, level 2|Elderly care|Call 01279 973212'),
  ('Ray ward', '2', 'MAIN ENTRANCE', 'Green Zone, level 2|Medical ward|Call 01279 973689'),
  ('Lister ward', '3', 'MAIN ENTRANCE', 'Green Zone, level 3|Elderly care|Call 01279 827064'),
  ('Winter ward', '3', 'MAIN ENTRANCE', 'Green Zone, level 3|Elderly care|Call 01279 973940 or 01279 827051'),
  ('Critical Care Unit (ITU)', '4', 'MAIN ENTRANCE', 'Green Zone, level 4|Intensive Care and High Dependency Unit (HDU)|Call 01279 827010'),
  ('Harvey ward', '4', 'MAIN ENTRANCE', 'Green Zone, level 4|Gastroenterology and liver (hepatobiliary)|Call 01279 973610 or 01279 973774'),

  -- Main entrance: Pink Zone
  ('Harold ward', 'Ground', 'MAIN ENTRANCE', 'Pink Zone, ground floor|Respiratory|Call 01279 973661 or 01279 973830'),
  ('Tye Green ward', 'Lower ground', 'MAIN ENTRANCE', 'Pink Zone, lower ground floor|Elderly patients and hip (femoral) fractures|Call 01279 973613'),
  ('Adult Assessment Unit (AAU)', '1', 'MAIN ENTRANCE', 'Pink Zone, level 1|Patients waiting for medical or surgical assessment|Call 01279 952870 or 01279 952871'),
  ('Charnley ward', '1', 'MAIN ENTRANCE', 'Pink Zone, level 1|Acute medicine|Call 01279 973616 or 01279 973638'),
  ('Kingsmoor ward', '1', 'MAIN ENTRANCE', 'Pink Zone, level 1|Orthopaedic and elective surgery|Call 01279 827047 (orthopaedics) or 01279 973508 (elective surgery)'),
  ('Netteswell Admissions', '1', 'MAIN ENTRANCE', 'Pink Zone, level 1'),

  -- Main entrance: Blue Zone (not maternity)
  ('Cardiology (outpatients)', 'Ground', 'MAIN ENTRANCE', 'Blue Zone, ground floor|Heart clinics and tests – cardiology, ECG, echo|Cardiology Cath Lab is on the Blue Zone lower ground floor'),
  ('Cardiology Cath Lab', 'Lower ground', 'MAIN ENTRANCE', 'Blue Zone, lower ground floor|Angiograms, pacemakers'),
  ('Day Stay Unit', 'Lower ground', 'MAIN ENTRANCE', 'Blue Zone, lower ground floor'),
  ('Fracture Clinic', 'Lower ground', 'MAIN ENTRANCE', 'Blue Zone, lower ground floor|Orthopaedic clinic'),
  ('Pre-Assessment Unit', null, 'MAIN ENTRANCE', 'Blue Zone|Checks before an operation'),
  ('Nightingale ward', 'Lower ground', 'MAIN ENTRANCE', 'Blue Zone, lower ground floor|Medical ward|Call 01279 827612 or 01279 973278'),

  -- A&E and SDEC have their own entrances beside the main entrance
  ('Emergency Department (A&E)', 'Ground', 'MAIN ENTRANCE', 'Own entrance (B) next to the main entrance|Children''s A&E entrance is D|Note: suspected stroke patients are not taken to PAH – they go to the Lister'),
  ('Same Day Emergency Care (SDEC)', null, 'MAIN ENTRANCE', 'Own entrance (A) next to A&E|Same-day treatment without staying in'),

  -- Women's Health Unit pin
  ('Women''s Health Unit', 'Lower ground', 'WOMENS HEALTH UNIT', 'Blue Zone, lower ground floor (maternity)|Maternity has its own entrance: Entrance 3 (F on the site map)'),
  ('Women''s Health Clinic (Building 19)', null, 'WOMENS HEALTH UNIT', 'Building 19'),
  ('Antenatal Clinic', 'Lower ground', 'WOMENS HEALTH UNIT', 'Blue Zone, lower ground floor (maternity)'),
  ('Colposcopy', 'Lower ground', 'WOMENS HEALTH UNIT', 'Blue Zone, lower ground floor (maternity)|Gynaecology'),
  ('Gynaecology Ambulatory Unit', 'Lower ground', 'WOMENS HEALTH UNIT', 'Blue Zone, lower ground floor (maternity)'),
  ('Early Pregnancy Unit (EPU)', 'Lower ground', 'WOMENS HEALTH UNIT', 'Blue Zone, lower ground floor (maternity)|Up to 15 weeks 6 days pregnant – appointment needed|Mon–Fri 8.30am–6pm|Call 01279 827107'),
  ('Maternity Triage', 'Lower ground', 'WOMENS HEALTH UNIT', 'Blue Zone, lower ground floor, location A40|From 16 weeks pregnant to 28 days after birth – open 24/7|Call 01279 827286'),
  ('Chamberlen ward', 'Lower ground', 'WOMENS HEALTH UNIT', 'Blue Zone, lower ground floor, location A39|Antenatal – high-risk pre-labour care|Call 01279 827109'),
  ('Neonatal Unit (NICU)', 'Lower ground', 'WOMENS HEALTH UNIT', 'Blue Zone, lower ground floor, location A28 – next to the Early Pregnancy Unit|Call 01279 827255'),
  ('Samson ward', null, 'WOMENS HEALTH UNIT', 'Blue Zone maternity, location A36|Postnatal ward|Call 01279 827108'),
  ('Labour Ward', null, 'WOMENS HEALTH UNIT', 'Blue Zone maternity|Call 01279 973203 or 01279 973142'),
  ('Birth Centre', null, 'WOMENS HEALTH UNIT', 'Birthing Unit – Building 16 on the site map|Midwife-led births|Call 01279 827176'),

  -- Renal
  ('Harlow Renal Unit (Dialysis)', null, 'RENAL UNIT', 'Building 18|Kidney dialysis – run by East and North Herts NHS Trust|Mon–Sat 7.15am–10.30pm|Call 01279 973029'),

  -- Building 15
  ('Building 15 (Michael Letcher)', null, 'BUILDING 15', 'Building 15 – the Michael Letcher building'),

  -- Separate buildings with no pin yet (see the site map)
  ('Eye Unit (Ophthalmology)', null, null, 'Building 8 – a separate building, not the main hospital|Eye clinics and eye casualty, open every day 8am–8pm'),
  ('Williams Day Unit (Oncology and Chemotherapy)', null, null, 'Building 5 – a separate building at the rear of the site|Cancer care and chemotherapy|Oncology outpatients 01279 827852 or 01279 827854|Chemo appointments 01279 827397'),
  ('Gibberd ward (Building 6)', null, null, 'Building 6 – at the rear of the site, behind the Derwent Centre|Children''s outpatients, therapies and some procedures|Call 01279 973486'),
  ('Bevan ward (Building 14)', null, null, 'Building 14 – a separate building at the rear of the site'),
  ('Alexandra Day Stay Unit (Building 20)', null, null, 'Building 20|Day surgery and endoscopy'),
  ('Derwent Centre (mental health)', null, null, 'Building 3 – a separate building|Mental health unit');

-- Update cards that already exist (notes, floor, parking)
update wards w set notes = c.notes, floor = c.floor,
  parking_location_id = (select p.id from parking_locations p where p.hospital_id = h.id and p.name = c.park)
from pah_cards c, hospitals h
where h.name = 'Princess Alexandra Harlow' and w.hospital_id = h.id and w.name = c.name;

-- Add the new ones
insert into wards (hospital_id, name, floor, parking_location_id, notes, active)
select h.id, c.name, c.floor, p.id, c.notes, true
from pah_cards c
join hospitals h on h.name = 'Princess Alexandra Harlow'
left join parking_locations p on p.hospital_id = h.id and p.name = c.park
where not exists (select 1 from wards w where w.hospital_id = h.id and w.name = c.name);

-- Cards from the first version of this file that aren't on the site map
update wards w set active = false
from hospitals h
where h.name = 'Princess Alexandra Harlow' and w.hospital_id = h.id
  and w.name in ('Acute Medical Unit', 'Building 15');

drop table pah_cards;

-- 4. Map buttons
insert into diagrams (hospital_id, name, file, sort_order)
select h.id, v.name, v.file, v.sort_order
from hospitals h
cross join (values
  ('Site map', 'map-pah-site.jpg', 1),
  ('Zones and buildings', 'map-pah-zones.jpg', 2)
) as v(name, file, sort_order)
where h.name = 'Princess Alexandra Harlow'
  and not exists (select 1 from diagrams d where d.hospital_id = h.id and d.file = v.file);

-- Check: 5 parking spots, 51 cards, 2 map buttons
select (select count(*) from parking_locations p join hospitals h on h.id = p.hospital_id where h.name = 'Princess Alexandra Harlow') as parking_spots,
       (select count(*) from wards w join hospitals h on h.id = w.hospital_id where h.name = 'Princess Alexandra Harlow' and w.active) as cards,
       (select count(*) from diagrams d join hospitals h on h.id = d.hospital_id where h.name = 'Princess Alexandra Harlow') as map_buttons;
