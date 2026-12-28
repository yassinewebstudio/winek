-- Winek: publish the initial set of Moroccan destination cities.
-- Run this once in Supabase SQL Editor after schema.sql.
-- Safe to re-run: city slugs are unique and rows are updated in place.
insert into public.cities (slug,name_ar,name_fr,name_en,region,is_published)
values
('agadir','أكادير','Agadir','Agadir','سوس ماسة',true),
('marrakech','مراكش','Marrakech','Marrakech','مراكش آسفي',true),
('essaouira','الصويرة','Essaouira','Essaouira','مراكش آسفي',true),
('casablanca','الدار البيضاء','Casablanca','Casablanca','الدار البيضاء سطات',true),
('rabat','الرباط','Rabat','Rabat','الرباط سلا القنيطرة',true),
('tangier','طنجة','Tanger','Tangier','طنجة تطوان الحسيمة',true),
('fes','فاس','Fès','Fez','فاس مكناس',true),
('meknes','مكناس','Meknès','Meknes','فاس مكناس',true),
('chefchaouen','شفشاون','Chefchaouen','Chefchaouen','طنجة تطوان الحسيمة',true),
('tetouan','تطوان','Tétouan','Tetouan','طنجة تطوان الحسيمة',true),
('ouarzazate','ورزازات','Ouarzazate','Ouarzazate','درعة تافيلالت',true),
('merzouga','مرزوكة','Merzouga','Merzouga','درعة تافيلالت',true),
('errachidia','الرشيدية','Errachidia','Errachidia','درعة تافيلالت',true),
('ifrane','إفران','Ifrane','Ifrane','فاس مكناس',true),
('eljadida','الجديدة','El Jadida','El Jadida','الدار البيضاء سطات',true),
('safi','آسفي','Safi','Safi','مراكش آسفي',true),
('oualidia','واليديا','Oualidia','Oualidia','الدار البيضاء سطات',true),
('larache','العرائش','Larache','Larache','طنجة تطوان الحسيمة',true),
('kenitra','القنيطرة','Kénitra','Kenitra','الرباط سلا القنيطرة',true),
('beni-mellal','بني ملال','Béni Mellal','Beni Mellal','بني ملال خنيفرة',true),
('tiznit','تيزنيت','Tiznit','Tiznit','سوس ماسة',true),
('taroudant','تارودانت','Taroudant','Taroudant','سوس ماسة',true),
('sidi-ifni','سيدي إفني','Sidi Ifni','Sidi Ifni','كلميم واد نون',true),
('dakhla','الداخلة','Dakhla','Dakhla','الداخلة وادي الذهب',true),
('laayoune','العيون','Laâyoune','Laayoune','العيون الساقية الحمراء',true),
('nador','الناظور','Nador','Nador','الشرق',true),
('oujda','وجدة','Oujda','Oujda','الشرق',true)
on conflict (slug) do update set
 name_ar=excluded.name_ar,
 name_fr=excluded.name_fr,
 name_en=excluded.name_en,
 region=excluded.region,
 is_published=excluded.is_published;
