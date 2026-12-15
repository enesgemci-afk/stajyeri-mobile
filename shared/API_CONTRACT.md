# Stajyeri.net — Mobil API Kontratı

> **Kaynak:** `stajyeri-web/supabase/00_install_all.sql` + `stajyeri-web/lib/constants.ts`
> Bu belge kaynak koddan doğrulanmıştır (03.11.2026). Tersine mühendislik DEĞİL, gerçek şemadır.

Android (Kotlin) ve iOS (Swift) uygulamaları **aynı Supabase projesine** doğrudan bağlanır.
Ara katman yoktur; her iki uygulama da PostgREST (REST) + GoTrue (auth) uçlarını kullanır.

```
Base URL : https://eftlmmunitzrnfenqlbv.supabase.co
Auth     : GoTrue   →  /auth/v1/...
Data     : PostgREST → /rest/v1/...
Storage  : /storage/v1/...   (bucket: company-logos, cv-photos)
```

## 0. Genel Kurallar

- Her istekte başlıklar:
  - `apikey: <anon key>`
  - `Authorization: Bearer <access_token | anon key>`
  - `Accept-Profile: public`
- Yazmada `Prefer: return=representation`.
- Tarihler ISO-8601 UTC. `date` kolonları `YYYY-MM-DD`.
- UUID'ler string.
- Hata gövdesi: `{ "message": "...", "code": "23505", "details": null, "hint": null }`
  - `23505` = unique ihlali (ör. aynı ilana ikinci başvuru)
  - `42501` / `row-level security` = yetki yok

## 1. Auth (GoTrue)

| İşlem | Uç | Gövde |
|---|---|---|
| Kayıt | `POST /auth/v1/signup` | `{ email, password, data: { full_name } }` |
| Giriş | `POST /auth/v1/token?grant_type=password` | `{ email, password }` |
| Çıkış | `POST /auth/v1/logout` | — |
| Token yenile | `POST /auth/v1/token?grant_type=refresh_token` | `{ refresh_token }` |
| Şifre sıfırla | `POST /auth/v1/recover` | `{ email, redirect_to }` |
| Kullanıcı | `GET /auth/v1/user` | — |

**Kayıt sonrası profil:**
```
POST /rest/v1/profiles   (upsert)
{ "id": "<auth.uid>", "full_name": "<ad soyad>", "user_type": "student" }
```

Token saklama: Android → `EncryptedSharedPreferences`, iOS → Keychain.

## 2. Veri Modeli

### `profiles`
`id` (uuid, PK = auth.uid), `full_name`, `phone`, `user_type` (`student`|`employer`),
`avatar_url`, `created_at`, `is_admin` (bool), `premium_until` (timestamptz)

### `student_profiles`
`id` (uuid), `profile_id` (→ profiles.id), `field_name`, `education_level`,
`school_name`, `created_at`

### `company_details`
`id`, `profile_id`, `company_name`, `tax_number`, `industrial_zone`, `city`, `district`,
`has_master_trainer` (bool), `website`, `company_logo_url`, `logo_url`, `logo_color`, `created_at`

### `job_posts`
`id`, `company_id` (→ company_details.id), `title`, `description`, `field_name`,
`program_type`, `city`, `district`, `has_shuttle` (bool), `has_lunch` (bool), `quota` (int),
`wage_info` (text), `is_active` (bool), `created_at`

İlişkili sorgu:
```
GET /rest/v1/job_posts?is_active=eq.true
    &select=*,company_details(company_name,has_master_trainer,logo_url,logo_color)
    &order=created_at.desc
```

### `applications` ⚠️
| Kolon | Tip | Not |
|---|---|---|
| `id` | uuid PK | |
| `job_id` | uuid | → job_posts.id, `on delete cascade` |
| `student_id` | uuid | → student_profiles.id (NOT profiles.id!) |
| **`status`** | text | **`pending` \| `approved` \| `rejected`** — `fulfilled` YOK |
| `phone` | text | |
| `message` | text | ön yazı / not |
| `birth_year` | int | |
| `guardian_status` | text | `not_required` \| `pending` \| `approved` \| `rejected` (default `not_required`) |
| `kvkk_consented_at` | timestamptz | KVKK açık rıza zamanı |
| `responded_at` | timestamptz | işverenin ilk yanıt verdiği an |
| `created_at` | timestamptz | |

- `UNIQUE (job_id, student_id)` → ikinci başvuru `23505`
- Durum etiketleri (`lib/appStatus.ts`): `pending`→**"İncelemede"**, `approved`→**"Olumlu"**, `rejected`→**"Olumsuz"**

### `favorites`
`id` (uuid PK), `job_id`, `student_id`, `created_at`
`UNIQUE (job_id, student_id)`

### `job_alerts`
**PK = `student_id`** (öğrenci başına tek kayıt — upsert mantığı!)
`field_name`, `city`, `created_at`
Kaydetme: `POST /rest/v1/job_alerts` (insert) veya varsa `PATCH ...?student_id=eq.<id>`.
Yoksa `POST` 23505 verir → bu durumda `PATCH` yap.

### `student_cvs`
| Kolon | Tip | Not |
|---|---|---|
| `id` | uuid PK | |
| `profile_id` | uuid | → profiles.id, **`UNIQUE`** (öğrenci başına tek CV) |
| `full_name`, `phone`, `email`, `city` | text | |
| `education_level`, `field_name`, `school_name`, `about` | text | |
| **`skills`** | **jsonb** | dizi, default `[]` |
| **`experiences`** | **jsonb** | dizi, default `[]` |
| `photo_url` | text | bucket `cv-photos` |
| `created_at`, `updated_at` | timestamptz | |

### `guardian_consents` ⚠️
| Kolon | Tip | Not |
|---|---|---|
| `id` | uuid PK | |
| `application_id` | uuid | **`UNIQUE`** (başvuru başına tek kayıt) |
| `student_id` | uuid | |
| `guardian_name` | text | **NOT NULL** |
| `guardian_phone` | text | |
| `relation` | text | |
| `student_birth_year` | int | |
| `consent_token` | text | **`UNIQUE`** |
| `provider` | text | `link` \| `sms` \| `edevlet` (default `link`) |
| `status` | text | `pending` \| `approved` \| `rejected` \| `expired` (default `pending`) |
| `expires_at` | timestamptz | default `now() + 7 gün` |
| `approved_at`, `approver_ip` | | |
| `consent_text_version` | text | default `v1` |
| `created_at` | timestamptz | |

Veli onay sayfası girişsiz çalışır → **RPC** kullanılır:
```
POST /rest/v1/rpc/get_guardian_consent     { "p_token": "<consent_token>" }
POST /rest/v1/rpc/approve_guardian_consent { "p_token": "<token>", "p_decision": "approved"|"rejected" }
```
Onay `applications.guardian_status` alanına da yazılır.

### `notifications`
| Kolon | Tip | Not |
|---|---|---|
| `id` | uuid PK | |
| `profile_id` | uuid | → profiles.id |
| `type` | text | default `info` |
| `title` | text | NOT NULL |
| `body`, `link` | text | |
| `is_read` | bool | default false |
| `created_at` | timestamptz | |

⚠️ **İstemci bildirim YAZAMAZ** — insert yalnızca `SECURITY DEFINER` RPC `create_notification` ile.
İstemci yalnızca `SELECT` (kendi kayıtları) ve `UPDATE is_read` yapabilir.

### `staj_entries` (Staj Defteri) — yeni
`id`, `application_id`, `student_id`, `entry_date` (date, default bugün), `work_done` (text **NOT NULL**), `hours` (int), `created_at`
`UNIQUE (application_id, entry_date)` → aynı güne ikinci kayıt `23505`
⚠️ INSERT yalnızca başvuru **`status = 'approved'`** iken mümkündür (RLS).

### `trainer_ratings` (Staj Kalite Puanı) — yeni
Canlı API ile doğrulandı (kolon-probe + hata-güdümlü döngü):

| Kolon | Tip | Not |
|---|---|---|
| `id` | uuid | PK |
| `application_id` | uuid | **UNIQUE** — ikinci değerlendirme `23505` |
| `company_id` | uuid | FK → `company_details.id` |
| `student_id` | uuid | FK → `student_profiles.id` |
| `trainer_name` | text | usta öğretici adı |
| `safety` | int | 1-5 — güvenlik |
| `education_quality` | int | 1-5 — eğitim kalitesi |
| `respect` | int | 1-5 — saygı |
| `wage_order` | int | 1-5 — ücret düzeni (3308 kapsamı) |
| `would_recommend` | bool | tavsiye |
| `comment` | text | serbest yorum |
| `created_at` | timestamptz | |

⚠️ **RLS:** `SELECT` **anon'a kapalı** (`anon → []`). Yalnızca `authenticated` okuyabilir.
⚠️ **INSERT** yalnızca başvuru **`status = 'approved'`** iken mümkündür; sahte/başkasına ait
`application_id` ile `42501` döner.
⚠️ **DELETE** RLS'e takılır — temizlik `company_details` DELETE cascade ile yapılır.

**Dört boyut neden bu?** 3308 sayılı Kanun ekseninde seçildi: güvenlik, öğretim kalitesi,
saygı ve ücret düzeni. Rakiplerde (StajCep, MEB-İMES, İŞKUR, stajyeri.com.tr) benzeri
bir puanlama döngüsü yok — hepsi "başvuru" adımında duruyor.

**Gizlilik:** Uygulama hiçbir zaman yorum, öğrenci adı veya usta adını başka öğrencilere
göstermez. Döküm ekranları yalnızca **sayısal boyutların ortalamasını** toplar:
`select=id,company_id,safety,education_quality,respect,wage_order,would_recommend`.

## 3. RPC'ler (tam liste — imzalar SQL'den doğrulandı)

| Fonksiyon | Parametre | Dönen | Erişim |
|---|---|---|---|
| `get_company_trust_scores` | `p_company_id uuid` | `table (company_id uuid, trust_score numeric, rating_count bigint, badge text)` | `anon, authenticated` |
| `get_company_response_time` | `p_company_id uuid` | `table (avg_hours numeric, sample_count bigint)` | ⚠️ **yalnızca `authenticated`** |
| `get_guardian_consent` | `p_token text` | veli onay kaydı | girişsiz (SECURITY DEFINER) |
| `approve_guardian_consent` | `p_token text, p_decision text` | `approved` \| `rejected` → `applications.guardian_status`'a da yazar | girişsiz |
| `notify_employer_new_application` | `p_job_id uuid` | `void` — başvuru sonrası, hata yutulur | authenticated |
| `public_school_list` | — | `table (id uuid, school_name text, city text, district text, verified boolean)` | herkes |
| `create_notification` | `p_profile_id uuid, p_type text, p_title text, p_body text, p_link text` | `void` (sistemsel) | authenticated |

**Önemli:** `get_company_response_time` anon role'e **grant edilmemiş**. Giriş yapılmamış kullanıcı ilan detayını
gezerken bu RPC **401/42501** döner → sessizce yoksayılmalı, rozet gizlenmeli. Yanlış hata mesajı gösterme.

## 4. Öğrenci Akışları

### 4.1 İlan listeleme
```
GET /rest/v1/job_posts?is_active=eq.true
  &select=id,title,field_name,program_type,city,district,quota,has_lunch,has_shuttle,wage_info,created_at,company_details(company_name,logo_url,logo_color)
  &order=created_at.desc
```
Filtreleme **istemci tarafında**:
- `field_name` — **iki sekme**: MESEM alanları ve Üniversite alanları ayrı listelenir (bkz. `constants.json`)
- `program_type` — 5 değer (MESEM_4_1, MTAL_3_DAYS, SUMMER_INTERN, UNIV_MANDATORY, UNIV_VOLUNTARY)
- `city` (tr-TR, harf duyarlı değil), `district` (şehir seçimine göre)
- yayın tarihi: `all` | `today` | `7` | `30` gün
- serbest metin: `title, description, field_name, city, district, company_details.company_name`
Sıralama: `newest` | `oldest`.

### 4.2 İlan detayı
```
GET /rest/v1/job_posts?id=eq.<id>
  &select=*,company_details(company_name,has_master_trainer,logo_url,logo_color)
```
Ek: `rpc/get_company_trust_scores {p_company_id}`, `rpc/get_company_response_time {p_company_id}`
Benzer ilanlar: aynı `field_name`, yoksa aynı `city`, `neq id`, `limit 6`, ilk 3'ü.

### 4.3 Favori
```
GET  /rest/v1/favorites?student_id=eq.<studentProfileId>&select=job_id
POST /rest/v1/favorites            { job_id, student_id }
DELETE /rest/v1/favorites?student_id=eq.<id>&job_id=eq.<id>
```
Giriş yoksa öğrenci girişine yönlendir.

### 4.4 Başvuru — SIRA ÇOK ÖNEMLİ
1. `student_profiles` yoksa oluştur:
   `POST /rest/v1/student_profiles { profile_id, field_name, education_level }`
2. Yaş: `birth_year` → 18 altıysa veli adı zorunlu, veli telefonu ≥ 10 rakam.
3. Başvuru:
```
POST /rest/v1/applications
{ job_id, student_id, status:"pending", phone, message,
  birth_year, guardian_status:"pending"|"not_required",
  kvkk_consented_at:"<now>" }
```
   - `23505` → "Bu ilana zaten başvurdunuz..."
   - Kolon yoksa (eski DB) `kvkk_consented_at`/`birth_year`/`guardian_status` olmadan tekrar dene.
4. `rpc/notify_employer_new_application {p_job_id}` — **hata yutulur** (try/catch).
5. 18 altıysa:
```
POST /rest/v1/guardian_consents
{ application_id, student_id, guardian_name, guardian_phone, relation,
  student_birth_year, consent_token:"<uuid>", provider:"link" }
```
   Link: `https://stajyeri.vercel.app/veli-onay/<consent_token>`

### 4.5 Başvurularım
```
GET /rest/v1/applications?student_id=eq.<id>&order=created_at.desc
  &select=*,job_posts(id,title,field_name,program_type,city,district,created_at,company_details(id,company_name))
```
⚠️ `company_details(id, ...)` **zorunlu** — onaylı başvurudan "Stajı Değerlendir"
ekranına gitmek için `company_id` gerekir.
Durum etiketi: **İncelemede / Olumlu / Olumsuz**.

### 4.6 Favorilerim + iş uyarısı
```
GET /rest/v1/favorites?student_id=eq.<id>&select=job_id
GET /rest/v1/job_posts?id=in.(<ids>)&select=...
GET /rest/v1/job_alerts?student_id=eq.<id>&select=field_name,city&limit=1
```
Son 30 günün eşleşen ilanları:
```
GET /rest/v1/job_posts?is_active=eq.true&created_at=gte.<now-30d>
  &select=id,title,field_name,program_type,city,district,created_at,company_details(company_name)
  &order=created_at.desc&limit=9
```

### 4.7 CV
- Oku: `GET /rest/v1/student_cvs?profile_id=eq.<uid>&select=*` (`maybeSingle`)
- Yaz: varsa `PATCH ...?id=eq.<id>`, yoksa `POST` (`profile_id` UNIQUE).
  Alanlar: `full_name, phone, email, city, education_level, field_name, school_name, about, skills(jsonb array), experiences(jsonb array), updated_at`
- Fotoğraf: bucket `cv-photos` → `POST /storage/v1/object/cv-photos/<uid>.jpg`, sonra `PATCH photo_url`.

### 4.8 Bildirimler
```
GET /rest/v1/notifications?profile_id=eq.<uid>&is_read=eq.false&select=id
  &head=true    +  Prefer: count=exact      → okunmamış sayısı
GET /rest/v1/notifications?profile_id=eq.<uid>&order=created_at.desc
PATCH /rest/v1/notifications?id=eq.<id>  { is_read: true }
```

### 4.9 Staj Defteri (V2 ama şema hazır)
```
GET    /rest/v1/staj_entries?student_id=eq.<id>&order=entry_date.desc
POST   /rest/v1/staj_entries  { application_id, student_id, entry_date, work_done, hours }
```
⚠️ Sadece `applications.status = 'approved'` ise insert çalışır.

### 4.10 Staj Kalite Puanı — öğrenci değerlendirme döngüsü
**Nerede görünür:** Başvurularım → onaylı (`approved`) staj → "Stajı Değerlendir".
İlan detayındaki "İşletme Güven Skoru" kartı bu puanlardan beslenir.

**1) Boyut dökümü (üye erişimi — RLS: anon kapalı)**
```
GET /rest/v1/trainer_ratings?company_id=eq.<companyId>
  &select=id,company_id,safety,education_quality,respect,wage_order,would_recommend
```
⚠️ **Yalnızca sayısal boyutlar seçilir.** `comment`, `trainer_name`, `student_id`
başka öğrencilere **asla** toplanmaz/görünmez.
Misafir (`anon`) bu sorguyu boş liste alır → kart yalnızca RPC toplamını gösterir,
"girişle detaylı döküm" notu çıkar.

**2) Kendi değerlendirmeni kontrol et**
```
GET /rest/v1/trainer_ratings?application_id=eq.<applicationId>&select=*
```

**3) Değerlendirmeyi gönder**
```
POST /rest/v1/trainer_ratings
{ application_id, company_id, student_id,
  safety, education_quality, respect, wage_order,   // 1-5, dördü de zorunlu
  trainer_name, comment, would_recommend }
```
- `23505` → "Bu staj için zaten bir değerlendirme yaptın."
- `42501` → "Değerlendirme yapabilmek için stajının onaylanmış (Olumlu) olması gerekir."

**4) Rozet (herkese açık)**
```
POST /rest/v1/rpc/get_company_trust_scores { "p_company_id": "<companyId>" }
→ [{ company_id, trust_score, rating_count, badge }]
```
- `trust_score` **0-5** ölçeğindedir (yüzde karşılığı = ×20).
- `badge`: `none | bronze | silver | gold` — `rating_count >= 3` gerekir.
- Rozet seviyeleri: Altın = turuncu, Gümüş = mavi, Bronz = açık turuncu, Yok = gri.
  Rozet **her zaman etiketle birlikte** gösterilir — renk tek başına anlam taşımaz.

## 5. Hata / Durum Metinleri (web ile birebir)

| Durum | Mesaj |
|---|---|
| Oturum yok | "Kaydetmek için giriş yapmalısın." |
| Zaten başvuru | "Bu ilana zaten başvurdunuz. Durumunu Başvurularım sayfasından takip edebilirsiniz." |
| Veli adı eksik | "18 yaş altı başvurular için veli adı-soyadı zorunludur (3308 sayılı Kanun kapsamında veli muvafakati)." |
| Veli telefon | "Veli telefon numarası geçerli değil; onay bağlantısı bu numara iletilir." |
| KVKK kapalı | "Devam etmek için KVKK Aydınlatma Metni'ni onaylamanız gerekiyor." |
| E-posta kayıtlı | "Bu e-posta adresi ile zaten bir hesabınız var. Lütfen giriş yapın." |
| Genel | "Beklenmeyen bir hata oluştu." |

## 6. Yasal / KVKK

- `kvkk_consented_at` **zorunlu** — açık rıza kayıt altına alınır.
- 18 yaş altı: `guardian_consents` zorunlu (3308 s. Kanun veli muvafakati). 7 gün geçerli, `expired` olabilir.
- 4904 s. Kanun: öğrencilerden ücret alınamaz → **uygulama içi satın alma olmayacak**.
- Gizlilik: `https://stajyeri.vercel.app/kvkk`

## 7. Yapılandırma

`supabase.url` + `supabase.anonKey` build-time config:
- Android → `local.properties` → `BuildConfig` (commit edilmez)
- iOS → `Secrets.xcconfig` → Info.plist (commit edilmez)

## 8. ⚠️ RLS Gerçeği ve Güvenlik Notu

Kaynak SQL'de şu politikalar **`using (true)`** — yani anon dahil herkes OKUYABİLİR:

| Tablo | Politika | Etki |
|---|---|---|
| `applications` | `for select using (true)` | **Tüm başvurular (telefon, mesaj, doğum yılı) herkese açık** |
| `favorites` | `for select using (true)` | Favoriler herkese açık |
| `job_alerts` | `for select using (true)` | İş alarmları herkese açık |
| `trainer_ratings` | anon **kapalı**, authenticated açık | ✅ Yorum/öğrenci adı/usta adı misafire sızmaz — boyut dökümü üyelere özel |

**Mobil uygulamada bunu kötüye kullanma:**
- Yalnızca kendi verini oku (`?student_id=eq.<kendi id>` / `?profile_id=eq.<uid>`).
- Listeleri geniş çekip istemcide süzme; mümkünse filtre ekle.
- Bu politikalar web tarafında da böyle; kullanıcıya gösterilecek veri seçiminde dikkatli ol.

**Öneri (web repo'suna yapılacak iyileştirme):** bu üç tabloya
`to authenticated using (student_id in (select id from student_profiles where profile_id = auth.uid()))`
kuralı eklenmeli. Mobil buna göre savunmacı yazılmalı.