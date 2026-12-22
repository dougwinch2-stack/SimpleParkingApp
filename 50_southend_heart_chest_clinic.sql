-- =====================================================================
-- Doug's Parking App · 50_southend_heart_chest_clinic.sql
-- Southend: Heart and Chest Clinic / ECG – Floor 1, Hillborough Building.
-- Parks at the Prittlewell (old main) entrance – Doug, 22 Dec 2026.
-- Lift 13 and the route on floor 1 are from the hospital's AccessAble guide.
-- Safe to run more than once.
-- =====================================================================

insert into wards (hospital_id, name, floor, parking_location_id, notes, active)
select h.id,
       'Heart and Chest Clinic (ECG)',
       '1',
       p.id,
       'Floor 1, Hillborough Building|Cardiology clinic and ECG|Lift 13 in the Prittlewell Building|Floor 1: turn left out of the lift, up a slight slope – clinic ahead on the right|Call 0300 443 0114',
       true
from hospitals h
join parking_locations p on p.hospital_id = h.id and p.name = 'PRITTLEWELL ENTRANCE'
where h.name = 'Southend'
  and not exists (select 1 from wards w where w.hospital_id = h.id and w.name = 'Heart and Chest Clinic (ECG)');

-- If the first version was already run: move it to the Prittlewell entrance
update wards w set parking_location_id = p.id, notes = 'Floor 1, Hillborough Building|Cardiology clinic and ECG|Lift 13 in the Prittlewell Building|Floor 1: turn left out of the lift, up a slight slope – clinic ahead on the right|Call 0300 443 0114'
from hospitals h, parking_locations p
where h.name = 'Southend' and w.hospital_id = h.id and w.name = 'Heart and Chest Clinic (ECG)'
  and p.hospital_id = h.id and p.name = 'PRITTLEWELL ENTRANCE';

-- Check: one row
select w.name as card, w.floor, p.name as park_at
from wards w
join hospitals h on h.id = w.hospital_id
join parking_locations p on p.id = w.parking_location_id
where h.name = 'Southend' and w.name = 'Heart and Chest Clinic (ECG)';
