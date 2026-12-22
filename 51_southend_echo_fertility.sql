-- =====================================================================
-- Doug's Parking App · 51_southend_echo_fertility.sql
-- Southend floor 1 (from the hospital's floor 1 map, Tower Block end):
--   X-ray / Echocardiogram, and Histopathology (Fertility).
-- Both park at the Tower Block Entrance. Safe to run more than once.
-- =====================================================================

insert into wards (hospital_id, name, floor, parking_location_id, notes, active)
select h.id, v.name, '1', p.id, v.notes, true
from hospitals h
join parking_locations p on p.hospital_id = h.id and p.name = 'TOWER BLOCK ENTRANCE'
cross join (values
  ('X-ray / Echocardiogram (Echo)', 'Floor 1, Tower Block'),
  ('Histopathology (Fertility)', 'Floor 1, Tower Block – near the Elective Admissions Lounge')
) as v(name, notes)
where h.name = 'Southend'
  and not exists (select 1 from wards w where w.hospital_id = h.id and w.name = v.name);

-- Check: two rows
select w.name as card, w.floor, p.name as park_at
from wards w
join hospitals h on h.id = w.hospital_id
join parking_locations p on p.id = w.parking_location_id
where h.name = 'Southend' and w.name in ('X-ray / Echocardiogram (Echo)', 'Histopathology (Fertility)');
