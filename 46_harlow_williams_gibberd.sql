-- =====================================================================
-- Doug's Parking App · 46_harlow_williams_gibberd.sql
-- Princess Alexandra Harlow: own pins for Williams Day Unit (Building 5)
-- and Gibberd ward (Building 6), from Doug (17 Dec 2026).
-- Fixes 45, which wrongly parked them at Buildings 12-14.
-- Safe to run more than once.
-- =====================================================================

insert into parking_locations (hospital_id, name, latitude, longitude, driver_notes, active)
select h.id, v.name, v.lat, v.lng, v.notes, true
from hospitals h
cross join (values
  ('WILLIAMS DAY UNIT (BUILDING 5)', 51.7710940, 0.0844148, 'Williams Day Unit – Building 5|Cancer care and chemotherapy'),
  ('GIBBERD WARD (BUILDING 6)', 51.7712884, 0.0838992, 'Gibberd ward – Building 6')
) as v(name, lat, lng, notes)
where h.name = 'Princess Alexandra Harlow'
on conflict (hospital_id, name) do nothing;

update parking_locations p set driver_notes = 'Buildings 12, 13 and 14 – rear of the site|For Bevan ward (Building 14)'
from hospitals h
where h.name = 'Princess Alexandra Harlow' and p.hospital_id = h.id and p.name = 'BUILDINGS 12-14';

update wards w set
  parking_location_id = p.id,
  notes = case w.name
    when 'Williams Day Unit (Oncology and Chemotherapy)' then 'Building 5 – a separate building at the rear of the site|Cancer care and chemotherapy|Oncology outpatients 01279 827852 or 01279 827854|Chemo appointments 01279 827397'
    else 'Building 6 – a separate building at the rear of the site, behind the Derwent Centre|Children''s outpatients, therapies and some procedures|Call 01279 973486'
  end
from hospitals h, parking_locations p
where h.name = 'Princess Alexandra Harlow' and w.hospital_id = h.id and p.hospital_id = h.id
  and ((w.name = 'Williams Day Unit (Oncology and Chemotherapy)' and p.name = 'WILLIAMS DAY UNIT (BUILDING 5)')
    or (w.name = 'Gibberd ward (Building 6)' and p.name = 'GIBBERD WARD (BUILDING 6)'));

-- Check: 10 parking spots; Williams and Gibberd on their own pins
select w.name as card, p.name as parks_at,
       (select count(*) from parking_locations x where x.hospital_id = h.id) as parking_spots
from wards w join hospitals h on h.id = w.hospital_id
left join parking_locations p on p.id = w.parking_location_id
where h.name = 'Princess Alexandra Harlow'
  and w.name in ('Williams Day Unit (Oncology and Chemotherapy)', 'Gibberd ward (Building 6)');
