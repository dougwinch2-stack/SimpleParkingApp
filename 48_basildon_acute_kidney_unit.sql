-- =====================================================================
-- Doug's Parking App · 48_basildon_acute_kidney_unit.sql
-- Basildon: new Basildon Acute Kidney Unit (BAKU), Dec 2026.
-- Single-storey renal ward joined to the main hospital by a new link corridor;
-- takes over from Elizabeth Fry ward. Level B, parks at the Jubilee Entrance (Doug).
-- Safe to run more than once.
-- =====================================================================

insert into wards (hospital_id, name, floor, parking_location_id, notes, active)
select h.id,
       'Acute Kidney Unit (BAKU)',
       'B',
       p.id,
       'New renal (kidney) ward, December 2026 – takes over from Elizabeth Fry ward|Joined to the main hospital by a new link corridor|Kidney inpatients, assessment, biopsies and line insertions',
       true
from hospitals h
join parking_locations p on p.hospital_id = h.id and p.name = 'JUBILEE ENTRANCE'
where h.name = 'Basildon'
  and not exists (select 1 from wards w where w.hospital_id = h.id and w.name = 'Acute Kidney Unit (BAKU)');

-- If the first version was already run: set the floor
update wards w set floor = 'B'
from hospitals h
where h.name = 'Basildon' and w.hospital_id = h.id and w.name = 'Acute Kidney Unit (BAKU)';

-- Check: one row
select w.name as card, w.floor, p.name as park_at
from wards w
join hospitals h on h.id = w.hospital_id
join parking_locations p on p.id = w.parking_location_id
where h.name = 'Basildon' and w.name = 'Acute Kidney Unit (BAKU)';
