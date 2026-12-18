-- =====================================================================
-- Doug's Parking App · 49_colleague_notes.sql
-- Directions from a colleague's notes, checked with Doug (18 Dec 2026).
-- Only the bits Doug chose: Osteoporosis/DEXA lift direction, Neurology and
-- Haematology clinics on Basildon Outpatients, a Colorectal card, and the
-- Southend Active Home Suite settled as Windsor ward, Floor 6, Tower Block.
-- Safe to run more than once.
-- =====================================================================

-- 1. Extra lines on existing cards (added only if not already there)
drop table if exists extra_lines;
create temp table extra_lines (hospital text, card text, line text);
insert into extra_lines values
  ('Basildon', 'Osteoporosis Clinic (DEXA scan)', 'Level D – just to the right outside the lift'),
  ('Basildon', 'Outpatients', 'Neurology and Haematology (room 14) clinics are here');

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

-- Check: what changed
select h.name as hospital, w.name as card, p.name as park_at, w.notes
from wards w
join hospitals h on h.id = w.hospital_id
left join parking_locations p on p.id = w.parking_location_id
where (h.name = 'Basildon' and w.name in ('Osteoporosis Clinic (DEXA scan)', 'Outpatients', 'Colorectal Clinic'))
   or (h.name = 'Southend' and w.name ilike 'Active home suite%')
order by 1, 2;
