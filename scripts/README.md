# Stajyeri.net demo veri scriptleri

Bu klasör, Stajyeri.net uygulamasını canlı Supabase veritabanında denemek için **6 demo işletme** ve **8 demo staj ilanı** ekleyen, bunları güvenli biçimde temizleyen Node.js scriptlerini içerir.

> **DİKKAT: BU SCRİPTLER CANLI SUPABASE VERİTABANINA YAZAR VE SİLER. YANLIŞ ORTAM DEĞİŞKENİ KULLANMAYIN.**

Scriptler yalnızca Node.js 18+ standart kütüphanesini kullanır; harici npm paketi gerekmez.

## Dosyalar

- `seed-demo-data.mjs`: Demo veriyi ekler.
- `cleanup-demo-data.mjs`: Demo veriyi listeler veya `--force` ile siler.
- `.gitignore`: `.env` ve benzeri gizli dosyaları ignore eder.

## Ortam değişkenleri

| Değişken | Zorunlu | Açıklama |
| --- | --- | --- |
| `SUPABASE_URL` | Hayır | Varsayılan: `https://eftlmmunitzrnfenqlbv.supabase.co` |
| `SUPABASE_ANON_KEY` | Hayır | Varsayılan olarak projede tanımlı herkese açık anon key kullanılır. |
| `SUPABASE_SERVICE_ROLE_KEY` | Hayır | RLS yetki hatası alınırsa kullanılır. **Hiçbir anahtar koda gömülmez.** |

Service role anahtarı yalnızca shell/otomasyon ortam değişkeni olarak verilmelidir; dosyaya veya komut satırına yazmayın.

## Çalıştırma

Komutları `mobile/` dizininden çalıştırın.

### PowerShell

```powershell
$env:SUPABASE_URL = "https://eftlmmunitzrnfenqlbv.supabase.co"
$env:SUPABASE_ANON_KEY = "<anon-key>"
# Anon anahtarı yetmezse yalnızca yerel ortamda geçici olarak tanımlayın:
$env:SUPABASE_SERVICE_ROLE_KEY = "<service-role-key>"

node scripts/seed-demo-data.mjs --dry-run
node scripts/seed-demo-data.mjs
node scripts/cleanup-demo-data.mjs
node scripts/cleanup-demo-data.mjs --force
```

### Bash

```bash
export SUPABASE_URL="https://eftlmmunitzrnfenqlbv.supabase.co"
export SUPABASE_ANON_KEY="<anon-key>"
# Anon anahtarı yetmezse:
export SUPABASE_SERVICE_ROLE_KEY="<service-role-key>"

node scripts/seed-demo-data.mjs --dry-run
node scripts/seed-demo-data.mjs
node scripts/cleanup-demo-data.mjs
node scripts/cleanup-demo-data.mjs --force
```

## Seed davranışı

- `node scripts/seed-demo-data.mjs --dry-run`: Yalnızca eklenecek/silinecek kayıt planını gösterir; **hiçbir şey yazmaz veya silmez**.
- `node scripts/seed-demo-data.mjs`: `company_details` içinde `company_name LIKE 'Demo —%'` eşleşmesi varsa değişiklik yapmaz ve `Demo verisi zaten mevcut, --force ile yeniden yazılır` mesajıyla çıkar. Demo yoksa 6 işletme ve 8 ilan ekler.
- `node scripts/seed-demo-data.mjs --force`: Mevcut demo ilanları önce, demo işletmeleri sonra siler; ardından veriyi yeniden oluşturur.
- Ekleme sırasında hata olursa oluşturulan tüm `company_id` ve `job_post id` değerleri loglanır. Script bu kısmi kayıtları otomatik geri almaya çalışır; geri alma başarısızsa temizlik için id'ler ekrana yazılır.
- `company_details.profile_id` UNIQUE olduğundan script, var olan ve henüz `company_details` tarafından kullanılmayan profil id'lerini kullanır. Profil satırlarını değiştirmez veya silmez.

Tüm demo işletme adları `Demo — ` önekiyle başlar. Aynı önek demo ilan başlıklarında da kullanılır. `logo_color` alanları geçerli 6 haneli hex renklerdir; `program_type`, konten, kota, ücret, shuttle ve öğle yemeği alanları çeşitlilik için örnek değerlerdir.

> **Canlı şema notu:** `job_posts.program_type` için web arayüzünde beş değer listelense de canlı `job_posts_program_type_check` kısıtı şu anda yalnızca `MESEM_4_1`, `MTAL_3_DAYS` ve `SUMMER_INTERN` değerlerini kabul etmektedir. `UNIV_MANDATORY` ve `UNIV_VOLUNTARY` canlı API'de `23514` ile reddedilmiştir; seed scripti bu nedenle canlı DB ile uyumlu değerleri kullanır.

## Temizleme

Temizleme scripti varsayılan olarak **dry-run** modundadır:

```bash
node scripts/cleanup-demo-data.mjs
```

Bu komut yalnızca silinecek işletme, ilan ve ilişkili kayıtları listeler. Gerçekten silmek için:

```bash
node scripts/cleanup-demo-data.mjs --force
```

`--force`, önce demo ilanları, sonra `company_name LIKE 'Demo —%'` ile eşleşen `company_details` kayıtlarını siler. `company_details` silinirken bağlı `job_posts`, `applications` ve `trainer_ratings` kayıtları FK cascade ile temizlenir. Silinen ilan ve işletme sayıları raporlanır.

## Pazaryerde görünen demo etiketi

**Demo kayıtları uygulamada gerçek işveren ilanları gibi görünebilir.** Görünen şirket adlarında `Demo —` etiketi bulunur. Bu kayıtları gerçek işveren örneği, referans veya gerçek staj teklifi gibi kullanmayın.

## RLS / service role notu

Supabase RLS politikaları projede değişebilir. Script önce `SUPABASE_SERVICE_ROLE_KEY`, yoksa anon key ile çalışır. Yetki hatası alınırsa hata mesajı service role key ister; service role anahtarını **asla kaynak koda eklemeyin** ve `.env*` dosyalarını commit etmeyin.
