-- 09: Ana sayfadaki tarih yazısı ve 10 köy fotoğrafı, Tarih ve Fotoğraflar sayfalarına (17.12.2026, TEK1 "Asitleri yapalım da canlıya o zaman geçelim")
-- Metinler ana sayfadaki onaylı tarih yazısıyla aynı; kaynaklar 13.12'de okunup doğrulandı (her bilgi 2 kaynak).
-- Fotoğraflar sitenin içindeki img/koy/ dosyaları. Bu dosyalar canlıda zaten var, sıralama önemli değil.
-- Ekleyen boş (yönetim), sitede yazar "Yönetim" görünür.
-- DİKKAT: Bu SQL canlı sitede de hemen görünür. TEK1 "Uygula" deyince, yeni koy.html ile birlikte uygula.

-- 1) Mevcut 1987 kaydı: ana sayfadaki tam paragraf (Turhal'dan Pazar'a geçiş dahil)
update icerikler
set metin = 'Pazar, 19 Haziran 1987''de kabul edilen 3392 sayılı Kanunla ilçe oldu; kanun 4 Temmuz 1987''de Resmî Gazete''de yayımlanarak yürürlüğe girdi. Kanunun ekli listesine göre köyümüz o güne kadar Turhal ilçesinin Pazar bucağına bağlıydı; bu kanunla yeni kurulan Pazar ilçesine bağlandı.',
    ek = coalesce(ek,'{}'::jsonb) || jsonb_build_object('src', 'Kaynak: Resmî Gazete, 4 Temmuz 1987, sayı 19507 (3392 sayılı kanun ve ekli liste); Lexpera mevzuat metni; Kuzey Anadolu Kalkınma Ajansı, Pazar İlçe Raporu (2018).')
where tur = 'tarih' and baslik = 'Pazar ilçe oldu' and silindi is null;

-- 2) Fetva defteri (Munamak): ana sayfadaki onaylı cümle
insert into icerikler (tur, baslik, metin, yil, yil_yaklasik, ek, durum, gorunurluk)
select 'tarih', 'Fetva defterinde köyümüz',
       '1916-1935 yıllarına ait Tokat fetva defterinde köyümüzün adı Munamak olarak geçer.',
       '1916', true,
       jsonb_build_object('src', 'Kaynak: Demir ve Kaya (2023), Tokat fetva defteri dizini; Kültür ve Turizm Bakanlığı yer adı kaydı.'),
       'ok', 'herkes'
where not exists (select 1 from icerikler where tur = 'tarih' and baslik = 'Fetva defterinde köyümüz' and silindi is null);

-- 3) Arkeolojik sit alanı
insert into icerikler (tur, baslik, metin, yil, ek, durum, gorunurluk)
select 'tarih', 'Ocaklı Yamaç Yerleşimi ve Nekropolü',
       'Köyümüzde tarihî bir yerleşim izi de vardır: Ocaklı Göleti kil malzeme saha incelemesinde tespit edilen Ocaklı Yamaç Yerleşimi ve Nekropolü, Sivas Kültür Varlıklarını Koruma Bölge Kurulunun 30 Mayıs 2017 tarihli kararıyla I. derece arkeolojik sit alanı olarak tescil edilmiştir.',
       '2017',
       jsonb_build_object('src', 'Kaynak: Sivas Kültür Varlıklarını Koruma Bölge Kurulu kararı, 30.05.2017, sayı 3656; Tokat Valiliği ve Pazar Kaymakamlığı duyurusu.'),
       'ok', 'herkes'
where not exists (select 1 from icerikler where tur = 'tarih' and baslik = 'Ocaklı Yamaç Yerleşimi ve Nekropolü' and silindi is null);

-- 4) Çağlayan makalesi
insert into icerikler (tur, baslik, metin, yil, ek, durum, gorunurluk)
select 'tarih', 'Ocaklı Çağlayanı makalesi',
       'Köyümüzün sınırları içinde, Pazar ilçe merkezine yaklaşık 7 km uzaklıkta Ocaklı Çağlayanı bulunur. Çağlayanın suyu Akdağ''ın eteklerinden doğar. Çağlayan, coğrafyacıların da incelediği bir doğa varlığıdır; H. İbrahim Zeybek 2000 yılında "Ocaklı Çağlayanı (Pazar-Tokat)" başlıklı bir makale yayımlamıştır.',
       '2000',
       jsonb_build_object('src', 'Kaynak: Anadolu Ajansı, 23 Haziran 2023; H. İ. Zeybek, Doğu Coğrafya Dergisi (Akdağ makalesi); Zeybek 2000 makalesinin künyesi (OMÜ AVESİS).'),
       'ok', 'herkes'
where not exists (select 1 from icerikler where tur = 'tarih' and baslik = 'Ocaklı Çağlayanı makalesi' and silindi is null);

-- 5) 10 köy fotoğrafı (ana sayfadaki "Köyümüzden kareler")
insert into icerikler (tur, baslik, metin, gorseller, durum, gorunurluk)
select 'foto', v.baslik, v.metin, array[v.yol], 'ok', 'herkes'
from (values
  ('Köyümüzün genel görünümü', 'Köyümüz', 'img/koy/koy-genel.webp', 1),
  ('Vadi manzarası', 'Doğamız', 'img/koy/vadi-1.webp', 2),
  ('Vadi manzarası', 'Doğamız', 'img/koy/vadi-2.webp', 3),
  ('Göl kıyısı', 'Doğamız', 'img/koy/gol-1.webp', 4),
  ('Göl ve güneş', 'Doğamız', 'img/koy/gol-2.webp', 5),
  ('Yamaçta otlayan inek', 'Yaylamız', 'img/koy/yamac-inek.webp', 6),
  ('Kasada domatesler', 'Bağımız bahçemiz', 'img/koy/domates-kasa.webp', 7),
  ('Dalında domatesler', 'Bağımız bahçemiz', 'img/koy/domates-dal.webp', 8),
  ('Dalında fasulyeler', 'Bağımız bahçemiz', 'img/koy/fasulye-1.webp', 9),
  ('Dalında fasulyeler', 'Bağımız bahçemiz', 'img/koy/fasulye-2.webp', 10)
) as v(baslik, metin, yol, sira)
where not exists (select 1 from icerikler i where i.gorseller[1] = v.yol and i.silindi is null)
order by v.sira desc;

-- Kontrol
select id, tur, baslik, yil, gorseller[1] as foto from icerikler where silindi is null order by tur, id;
