-- =====================================================================
-- Doug's Parking App · 49_colleague_notes.sql
-- Three small changes Doug chose (18 Dec 2026):
--  1. Basildon Osteoporosis / DEXA card: "Look for the DEXA scan door next to the lift"
--  2. Basildon Gynaecology Outpatients: "Also Colorectal Clinic"
--  3. Southend Active Home Suite: park at the Tower Block Entrance (Windsor ward, Floor 6);
--     the "to confirm" parking spot is switched off.
-- Safe to run more than once.
-- =====================================================================

-- 1 and 2: add one line to each card (only if not already there)
drop table if exists extra_lines;
create temp table extra_lines (hospital text, card text, line text);
insert into extra_lines values
  ('Basildon', 'Osteoporosis Clinic (DEXA scan)', 'Look for the DEXA scan door next to the lift'),
  ('Basildon', 'Gynaecology Outpatients', 'Also Colorectal Clinic');

update wards w
set notes = case when coalesce(w.notes, '') = '' then e.line else w.notes || '|' || e.line end
from extra_lines e, hospitals h
where h.name = e.hospital and w.hospital_id = h.id and w.name = e.card
  and coalesce(w.notes, '') not like '%' || e.line || '%';

drop table extra_lines;

-- The DEXA card already said "Look for the DEXA scan door": keep only the new, longer line
update wards w
set notes = regexp_replace(w.notes, '\s*\|\s*Look for the DEXA scan door\s*(?=\|\s*Look for the DEXA scan door next to the lift)', '')
from hospitals h
where h.name = 'Basildon' and w.hospital_id = h.id and w.name = 'Osteoporosis Clinic (DEXA scan)';

-- 3: Active Home Suite parks at the Tower Block Entrance
update wards w
set parking_location_id = p.id
from hospitals h, parking_locations p
where h.name = 'Southend' and w.hospital_id = h.id and w.name ilike 'Active home suite%'
  and p.hospital_id = h.id and p.name = 'TOWER BLOCK ENTRANCE';

update parking_locations p set active = false
from hospitals h
where h.name = 'Southend' and p.hospital_id = h.id and p.name = 'ACTIVE HOME SUITE (TO CONFIRM)'
  and not exists (select 1 from wards w where w.parking_location_id = p.id and w.active);

-- Check: 3 rows
select h.name as hospital, w.name as card, p.name as park_at, w.notes
from wards w
join hospitals h on h.id = w.hospital_id
left join parking_locations p on p.id = w.parking_location_id
where (h.name = 'Basildon' and w.name in ('Osteoporosis Clinic (DEXA scan)', 'Gynaecology Outpatients'))
   or (h.name = 'Southend' and w.name ilike 'Active home suite%')
order by 1, 2;
