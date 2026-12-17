-- 08: Site hatası / iletişim formu girişsiz ziyaretçiden de gelebilsin (17.12.2026, TEK1 "İlk 3 madde")
-- Ziyaretçi tabloya doğrudan yazamaz ve okuyamaz; sadece bu fonksiyonu çağırır.
-- Fonksiyon: türü ve uzunluğu denetler, bağlantı (link) kabul etmez, saatte en çok 30 bildirim alır.
-- Bildirimleri sadece admin okur (mevcut hata_oku kuralı değişmez).

alter table hata_bildirimleri add column if not exists bolum text;
alter table hata_bildirimleri add column if not exists ad text;
alter table hata_bildirimleri add column if not exists iletisim text;

create or replace function hata_bildir(p_tur text, p_bolum text, p_metin text, p_ad text, p_iletisim text, p_ekran text)
returns bigint
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id bigint;
  v_metin text := btrim(coalesce(p_metin, ''));
  v_ekran text := nullif(p_ekran, '');
begin
  if p_tur is null or p_tur not in ('hata', 'istek', 'bilgi', 'mesaj') then
    raise exception 'Geçersiz bildirim türü';
  end if;
  if char_length(v_metin) = 0 or char_length(v_metin) > 1000 then
    raise exception 'Açıklama 1 ile 1000 karakter arasında olmalı';
  end if;
  if v_metin ~* '(https?://|www\.)' then
    raise exception 'Bağlantı (link) eklenemez';
  end if;
  if v_ekran is not null and (v_ekran not like 'data:image/%' or char_length(v_ekran) > 400000) then
    v_ekran := null;
  end if;
  if (select count(*) from hata_bildirimleri where zaman > now() - interval '1 hour') >= 30 then
    raise exception 'Şu an çok fazla bildirim var, biraz sonra tekrar dene';
  end if;
  insert into hata_bildirimleri (bildiren, tur, metin, ekran_goruntusu, bolum, ad, iletisim)
  values (
    (select id from profiller where id = auth.uid()),
    p_tur,
    v_metin,
    v_ekran,
    left(nullif(btrim(coalesce(p_bolum, '')), ''), 80),
    left(nullif(btrim(coalesce(p_ad, '')), ''), 60),
    left(nullif(btrim(coalesce(p_iletisim, '')), ''), 40)
  )
  returning id into v_id;
  return v_id;
end;
$$;

revoke all on function hata_bildir(text, text, text, text, text, text) from public;
grant execute on function hata_bildir(text, text, text, text, text, text) to anon, authenticated;
