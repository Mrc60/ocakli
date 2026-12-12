// Ocaklı köy sitesi ayarları.
// Supabase hesabı açılınca, Supabase panelinde Project Settings > API sayfasındaki
// "Project URL" ve "Publishable key" değerleri buraya yazılır. Bu ikisi herkese açık olacak şekilde tasarlanmıştır;
// güvenliği veritabanındaki yetki kuralları sağlar. "service_role" anahtarı ASLA buraya yazılmaz.
window.AYAR = {
  supabaseAdres: 'https://omjllugevfbmgvynoevl.supabase.co',          // örnek biçim: https://xxxx.supabase.co
  supabaseAnahtar: 'sb_publishable_6Ae46Nvpgtu4D8GKv96cbw_TctzeUQo',      // herkese açık (publishable) anahtar
  giris: 'yok',               // 'yok' (girişsiz önizleme, TEK1 12.12.2026) | 'eposta' (ücretsiz giriş bağlantısı)
  konum: { enlem: 40.2624, boylam: 36.3127 },   // hava durumu için; kurulumda doğrulanacak
  whatsappKanal: ''           // köyün WhatsApp kanal bağlantısı (varsa)
};
