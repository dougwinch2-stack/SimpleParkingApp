-- =====================================================================
-- Doug's Parking App · 50_southend_heart_chest_clinic.sql
-- Southend: Heart and Chest Clinic / ECG – Floor 1, Hillborough Building.
-- Route from the hospital's AccessAble guide: in through the Cardigan
-- main entrance, Lift 13 in the Prittlewell Building.
-- Safe to run more than once.
-- =====================================================================

insert into wards (hospital_id, name, floor, parking_location_id, notes, active)
select h.id,
       'Heart and Chest Clinic (ECG)',
       '1',
       p.id,
       'Floor 1, Hillborough Building|Cardiology clinic and ECG|In through the Cardigan main entrance, along into the Prittlewell Building – Lift 13 on the left|Floor 1: turn left out of the lift, up a slight slope – clinic ahead on the right|Call 0300 443 0114',
       true
from hospitals h
join parking_locations p on p.hospital_id = h.id and p.name = 'CARDIGAN ENTRANCE'
where h.name = 'Southend'
  and not exists (select 1 from wards w where w.hospital_id = h.id and w.name = 'Heart and Chest Clinic (ECG)');

-- Check: one row
select w.name as card, w.floor, p.name as park_at
from wards w
join hospitals h on h.id = w.hospital_id
join parking_locations p on p.id = w.parking_location_id
where h.name = 'Southend' and w.name = 'Heart and Chest Clinic (ECG)';
