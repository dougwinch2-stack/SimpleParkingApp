-- =====================================================================
-- Doug's Parking App · 49_colleague_notes.sql
-- Directions from a colleague's notes, checked with Doug (18 Dec 2026).
-- Adds a line to existing cards (never overwrites), a Colorectal card,
-- and settles the Southend Active Home Suite: Windsor ward, Floor 6, Tower Block.
-- Safe to run more than once.
-- =====================================================================

-- 1. Extra lines on existing cards (added only if not already there)
drop table if exists extra_lines;
create temp table extra_lines (hospital text, card text, line text);
insert into extra_lines values
  ('Basildon', 'Acute Medical Unit (AMU) East', 'Turn left out of the Endoscopy corridor'),
  ('Basildon', 'Ambulatory Care (Medical same day emergency care unit)', 'Turn left out of the Endoscopy corridor'),
  ('Basildon', 'Ultrasound', 'Near Pharmacy'),
  ('Basildon', 'Lionel Cosin Ward', 'Opposite Osler ward – round the back is quicker'),
  ('Basildon', 'Osler Ward', 'Part of AMU'),
  ('Basildon', 'Osteoporosis Clinic (DEXA scan)', 'Level D – just to the right outside the lift'),
  ('Basildon', 'Breast Care Unit', 'Near the Fracture Clinic'),
  ('Basildon', 'Outpatients', 'Neurology and Haematology (room 14) clinics are here'),
  ('Southend', 'Radiotherapy', '2nd back entrance, by the yellow crash barrier / Eye Clinic');

update wards w
set notes = case when coalesce(w.notes, '') = '' then e.line else w.notes || '|' || e.line end
from extra_lines e, hospitals h
where h.name = e.hospital and w.hospital_id = h.id and w.name = e.card
  and coalesce(w.notes, '') not like '%' || e.line || '%';

drop table extra_lines;

-- 2. Colorectal clinic: its own card, same place and parking as Gynaecology Outpatients
insert into wards (hospital_id, name, floor, parking_location_id, notes, active)
select g.hospital_id, 'Colorectal Clinic', g.floor, g.parking_location_id,
       'In Gynaecology Outpatients (maternity / gynaecology area)', true
from wards g
join hospitals h on h.id = g.hospital_id
where h.name = 'Basildon' and g.name = 'Gynaecology Outpatients'
  and not exists (select 1 from wards w where w.hospital_id = g.hospital_id and w.name = 'Colorectal Clinic');

-- 3. Southend Active Home Suite: Windsor ward, Floor 6, Tower Block
update wards w
set parking_location_id = p.id,
    notes = case when w.notes like '%Floor 6, Tower Block%' then w.notes
                 else 'Windsor ward, Floor 6, Tower Block|' || coalesce(w.notes, '') end
from hospitals h, parking_locations p
where h.name = 'Southend' and w.hospital_id = h.id and w.name ilike 'Active home suite%'
  and p.hospital_id = h.id and p.name = 'TOWER BLOCK ENTRANCE';

-- the "to confirm" spot is no longer needed (switched off, not deleted)
update parking_locations p set active = false
from hospitals h
where h.name = 'Southend' and p.hospital_id = h.id and p.name = 'ACTIVE HOME SUITE (TO CONFIRM)'
  and not exists (select 1 from wards w where w.parking_location_id = p.id and w.active);

-- 4. Broomfield back door
update parking_locations p
set driver_notes = case when coalesce(p.driver_notes, '') = '' then 'Next entrance round the back after Renal'
                        else p.driver_notes || '|Next entrance round the back after Renal' end
from hospitals h
where h.name = 'Broomfield' and p.hospital_id = h.id and p.name = 'Zone B & C - Back Door'
  and coalesce(p.driver_notes, '') not like '%after Renal%';

-- Check: what changed
select h.name as hospital, w.name as card, p.name as park_at, w.notes
from wards w
join hospitals h on h.id = w.hospital_id
left join parking_locations p on p.id = w.parking_location_id
where (h.name = 'Basildon' and w.name in ('Acute Medical Unit (AMU) East', 'Ambulatory Care (Medical same day emergency care unit)',
        'Ultrasound', 'Lionel Cosin Ward', 'Osler Ward', 'Osteoporosis Clinic (DEXA scan)', 'Breast Care Unit', 'Outpatients', 'Colorectal Clinic'))
   or (h.name = 'Southend' and (w.name = 'Radiotherapy' or w.name ilike 'Active home suite%'))
order by 1, 2;
