# Stajyeri.net — Mobil API Kontratı

> **Kaynak:** `stajyeri-web/supabase/00_install_all.sql` + `stajyeri-web/lib/constants.ts`
> Bu belge kaynak koddan doğrulanmıştır. **Son canlı DB doğrulaması: 16 Aralık 2026**
> (§2 tabloları, §3.1–3.5 yeni uçlar, §8.1 RLS gerçeği).
> Şema kaynak SQL'den alınmıştır; erişim durumu canlı probe ile doğrulanmıştır.

Android (Kotlin) ve iOS (Swift) uygulamaları **aynı Supabase projesine** doğrudan bağlanır.
Ara katman yoktur; her iki uygulama da PostgREST (REST) + GoTrue (auth) uçlarını kullanır.

> **KAPSAM KARARI (2026-12-19) — Uygulama öğrenci odaklıdır.**
> Mobil uygulama yalnızca **öğrenci** akışlarını içerir: ilan bulma, başvuru,
> takip, Staj Defteri, CV, kariyer araçları. İşveren yönetimi (panel, ilan formu,
> başvuru yanıtlama) ve İMEP Teşvik Simülatörü **mobil'de yoktur**; işverenler
> Kariyer Araçları'ndaki tek satırlık **"İşveren misin?"** yönlendirmesiyle
> `https://www.stajyeri.net` web sitesine gönderilir (boş pazaryeri ekranındaki
> çağrıyla aynı desen). §3.4 ve §3.5 yalnızca **web** sözleşmesi olarak korunur.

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

### `favorites` ⚠️ CANLI DB'DE YOK
Beklenen şema: `id` (uuid PK), `job_id`, `student_id`, `created_at`, `UNIQUE (job_id, student_id)`.

**Canlı DB (2026-12-16) durumu:** tablo **yok** → `GET /rest/v1/favorites` → `404 PGRST205`.
Bu nedenle mobil uygulama favorileri **cihazda** saklar (local-first):
- Android → `LocalFavoritesStore` (SharedPreferences `stajyeri_local_favorites`)
- iOS → `FavoriteStore` (UserDefaults)

Kapsam (scope) = oturumdaki `profiles.id`; giriş yoksa `guest`.
İlan detayları yine de canlı `job_posts` tablosundan okunur.
Giriş yapıldığında `guest` kapsamındaki favoriler otomatik birleştirilir.

### `job_alerts` ⚠️ CANLI DB'DE YOK
Beklenen şema: **PK = `student_id`** (öğrenci başına tek kayıt — upsert mantığı),
`field_name`, `city`, `created_at`.

**Canlı DB (2026-12-16) durumu:** tablo **yok** → `GET /rest/v1/job_alerts` → `404 PGRST205`.
İş uyarısı da **cihazda** saklanır (aynı store, anahtarlar `alert_field_<scope>` / `alert_city_<scope>`).

### `simulator_leads` — 3308 / İMEP Teşvik Simülatörü — **mobil'de kullanılmaz**
> Mobil'den kaldırıldı (öğrenci odaklı kapsam, §3.3). Şema yalnızca **web**
> (`/tesvik-simulasyon`) sözleşmesi için korunur.

Gerçek şema (web `supabase/00_install_all.sql` + web formu):

| Kolon | Tip | Not |
|---|---|---|
| `id` | uuid PK | default `gen_random_uuid()` |
| `company_name` | text | opsiyonel (firma adı) |
| `contact_name` | text | **NOT NULL** — ad soyad |
| `phone` | text | **NOT NULL** — telefon |
| `employee_count` | int | çalışan sayısı |
| `intern_type` | text | staj türü |
| `in_osb` | boolean | **NOT NULL**, default `true` |
| `estimated_support` | text | tahmini destek metni (web: aylık/yıllık teşvik özeti) |
| `created_at` | timestamptz | **NOT NULL**, default `now()` |

> ℹ️ Bu tabloda `full_name`, `email`, `city`, `student_count`, `program_type`,
> `monthly_wage`, `note` **kolonları YOKTUR**. Sözleşmenin önceki sürümünde
> bu isimler geçiyordu; düzeltildi. Kaynak: web `supabase/00_install_all.sql`
> satır 554-564, web `app/tesvik-simulasyon/page.tsx` satır 62-70.

⚠️ Canlı DB'de tablo **var**, ancak INSERT politikası yok →
`anon` → `401`, `authenticated` (öğrenci rolü) → `403 / 42501 row-level security`.
(Kontrol SQL'inde `to anon, authenticated with check (true)` politikası tanımlı;
canlı DB'de bu politika **etkin değil** — canlı gözlem esas alınır.)
Mobil uygulama bu hatayı gizlemez: `Messages.IMEP_LEAD_FORBIDDEN` /
`ErrorTexts.imepLeadForbidden` metnini gösterir ve **"Web'den talep oluştur"** düğmesi sunar.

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

## 3. RPC'ler ve Özel Uçlar

### 3.1 RPC listesi (tam liste — imzalar SQL'den doğrulandı)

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

### 3.2 Erişim matrisi (canlı DB, 2026-12-16 probe sonuçları)

| Tablo | SELECT | INSERT | UPDATE | DELETE | Not |
|---|---|---|---|---|---|
| `profiles` | ✅ | ✅ | ✅ | ✅ | `email` kolonu **yok**; `full_name`, `phone` var |
| `student_profiles` | ✅ | ✅ | ✅ | ✅ | `field_name`, `education_level`, `school_name` |
| `company_details` | ✅ | ✅ | ✅ | ✅ | `logo_url`, `logo_color` de var |
| `job_posts` | ✅ | ✅ | ✅ | ✅ | İşveren CRUD **yalnızca web'de** (mobil'de kaldırıldı) |
| `applications` | ✅ (herkese açık) | ✅ | ❌ **politika yok** | ✅ | UPDATE 0 satır döner → **yeniden okuma ile doğrulanır** |
| `trainer_ratings` | ✅ (yalnızca authenticated) | ✅ (onaylı başvuru) | — | ⚠️ RLS | anon → `[]` |
| `simulator_leads` | ✅ | ❌ **42501** | — | — | **Yalnızca web** — mobil uç kaldırıldı |
| `favorites` | ❌ **tablo yok** | ❌ | ❌ | ❌ | Mobil **cihazda** saklar |
| `job_alerts` | ❌ **tablo yok** | ❌ | ❌ | ❌ | Mobil **cihazda** saklar |

### 3.3 Rol kontrolü (`profiles.user_type`)
```
GET /rest/v1/profiles?id=eq.<uid>&select=id,user_type,full_name,phone
```
`user_type`: `student` | `employer`.

> **Kapsam kararı (2026-12-19):** Mobil uygulama **öğrenci odaklıdır**. İşveren
> Paneli, işveren ilan formu ve İMEP Teşvik Simülatörü **mobil'den kaldırıldı**;
> işverenler Kariyer Araçları'ndaki tek satırlık **"İşveren misin?"** yönlendirmesiyle
> `https://www.stajyeri.net` web sitesine gönderilir (boş pazaryeri ekranındaki
> çağrıyla aynı desen). `user_type` kontrolü bu yüzden mobil'de bir akış kapısı
> değildir; `employer` hesabıyla giren kullanıcı öğrenci arayüzünü görür.

### 3.4 `simulator_leads` — 3308 / İMEP Teşvik Simülatörü (talep formu) — **mobil'de YOK**
> Bu uç mobil'den **kaldırıldı** (öğrenci odaklı kapsam). Aşağıdaki sözleşme
> yalnızca **web** (`/tesvik-simulasyon`) için geçerlidir; mobil buralara istek
> atmaz. İlgili mesaj sabitleri (`IMEP_LEAD_*` / `imepLead*`) ve
> `ImepRepository` / `ImepService` silindi.

Simülasyonun kendisi **istemci tarafında** çalışır (web `lib/incentiveEngine.ts` ile birebir);
tek sunucu çağrısı danışmanlık talebi formudur:
```
POST /rest/v1/simulator_leads
{ company_name?, contact_name, phone, employee_count?,
  intern_type?, in_osb, estimated_support? }
```
⚠️ Canlı DB'de INSERT politikası yok → `403 / 42501 row-level security`.
Web davranışı (dürüst fallback): hata gizlenmez, kullanıcı web formuna yönlendirilir.

Gövde şekli **web formu ile birebir** olmalıdır:
web `app/tesvik-simulasyon/page.tsx` satır 62-70 ve web SQL
`supabase/00_install_all.sql` satır 554-564 esas alınır.

### 3.5 İşveren Paneli uçları (şirket + ilan + başvuru) — **mobil'de YOK**

> Bu uç grubu mobil'den **kaldırıldı** (öğrenci odaklı kapsam; bkz. §3.3).
> Aşağıdaki sözleşme yalnızca **web işveren paneli** içindir. Mobil'deki
> `EmployerApi` / `EmployerRepository` / `EmployerService` / `EmployerModels`
> ve `employer_panel` rotaları silindi. Aşağıda tarihçe olarak korunur.

**Şirket profili**
```
GET    /rest/v1/company_details?profile_id=eq.<uid>
       &select=id,profile_id,company_name,tax_number,industrial_zone,city,district,
              has_master_trainer,website,company_logo_url,created_at
       &order=created_at.desc&limit=1
POST   /rest/v1/company_details   (Prefer: return=representation)
       { profile_id, company_name, city, district, tax_number, industrial_zone,
         has_master_trainer, website }
PATCH  /rest/v1/company_details?id=eq.<id>   (Prefer: return=representation)
       { company_name?, city?, district?, tax_number?, industrial_zone?,
         has_master_trainer?, website? }
```

**İlanlar**
```
GET    /rest/v1/job_posts?company_id=eq.<companyId>
       &select=id,company_id,title,description,field_name,program_type,city,district,
              has_shuttle,has_lunch,quota,wage_info,is_active,created_at
       &order=created_at.desc
POST   /rest/v1/job_posts   (Prefer: return=representation)
       { company_id, title, description, field_name, program_type, city, district,
         quota, has_shuttle, has_lunch, wage_info, is_active }
PATCH  /rest/v1/job_posts?id=eq.<id>   (Prefer: return=representation)
       { title?, description?, field_name?, program_type?, city?, district?,
         quota?, has_shuttle?, has_lunch?, wage_info?, is_active? }
DELETE /rest/v1/job_posts?id=eq.<id>
```

**Başvurular (gömülü filtre — yalnızca kendi ilanları)**
```
GET /rest/v1/applications?job_posts.company_id=eq.<companyId>
  &select=id,status,phone,message,created_at,responded_at,student_id,
          job_posts!inner(id,title,field_name,program_type,city,district),
          student_profiles!inner(field_name,education_level,profiles(full_name,phone))
  &order=created_at.desc
```

**Durum güncelleme (⚠️ yetki yok — dürüst fallback)**
```
PATCH /rest/v1/applications?id=eq.<id>   { status, responded_at }
```
Canlı DB'de UPDATE politikası **yok** → PATCH hata vermez, **0 satır** döner.
Bu yüzden **web işveren paneli** PATCH sonrası satırı **yeniden okur**
(`GET /rest/v1/applications?id=eq.<id>&select=id,status`); durum değişmemişse
dürüst hata gösterilir:
*"Başvuru durumu veritabanı yetkisi nedeniyle bu cihazdan güncellenemiyor.
Web işveren panelinden güncelleyebilirsiniz."* → **"Web işveren panelinde aç"**
düğmesi (`https://www.stajyeri.net/isveren/basvurular`) sunulur.
Sessizce başarılı gösterilmez.
(Mobil'de bu akış kaldırıldı — mesaj sabitleri `EMPLOYER_STATUS_FORBIDDEN` /
`employerStatusForbidden` silindi.)

## 4. Öğrenci Akışları

### 4.1 İlan listeleme
```
GET /rest/v1/job_posts?is_active=eq.true
  &select=id,title,field_name,program_type,city,district,quota,has_lunch,has_shuttle,wage_info,created_at,company_details(company_name,has_master_trainer,logo_url,logo_color)
  &order=created_at.desc
```
> `has_master_trainer` listede **zorunludur**: kart v2'deki "Onaylı işletme"
> güven rozeti bu kolondan türetilir (Android + iOS aynı select'i kullanır).
Filtreleme **istemci tarafında**:
- `field_name` — **iki sekme**: MESEM alanları ve Üniversite alanları ayrı listelenir (bkz. `constants.json`)
- `program_type` — 5 değer (MESEM_4_1, MTAL_3_DAYS, SUMMER_INTERN, UNIV_MANDATORY, UNIV_VOLUNTARY)
- `city` (tr-TR, harf duyarlı değil), `district` (şehir seçimine göre)
- yayın tarihi: `all` | `today` | `7` | `30` gün
- serbest metin: `title, description, field_name, city, district, company_details.company_name`
Sıralama: `newest` | `oldest`.

#### 4.1.1 Başvuru sayısı (kart sosyal kanıtı) — v2 kart
`job_posts` tablosunda başvuru sayısı kolonu **yok**. Gerçek sayı, `applications`
tablosundan **tek toplu istek** ile sayılır:
```
GET /rest/v1/applications?select=job_id&job_id=in.(<ilan-id>,<ilan-id>,...)
```
- Yalnızca `job_id` seçilir — telefon / mesaj / doğum yılı **hiçbir zaman** okunmaz.
- Görünen ilanların id'leri tek çağrıda gönderilir; yanıt istemcide `job_id` başına sayılır.
- Canlı DB (2026-12-16): RLS `for select using (true)` → erişim **açık**, hata vermez.
- Boş DB'de yanıt boş dizidir → kartta sayı satırı **gösterilmez** (sıfır yazılmaz).
- ⚠️ Bu sayı **gerçek** veridir; eski sürümdeki sabit havuz metinleri
  ("Son 2 saatte 8 başvuru") **kaldırılmıştır** — uydurma sosyal kanıt gösterilmez.

### 4.2 İlan detayı
```
GET /rest/v1/job_posts?id=eq.<id>
  &select=*,company_details(company_name,has_master_trainer,logo_url,logo_color)
```
Ek: `rpc/get_company_trust_scores {p_company_id}`, `rpc/get_company_response_time {p_company_id}`
Benzer ilanlar: aynı `field_name`, yoksa aynı `city`, `neq id`, `limit 6`, ilk 3'ü.

### 4.3 Favori — ⚠️ local-first (cihazda saklanır)
Canlı DB'de `favorites` tablosu **yok** (§2, §3.2). Bu yüzden:
```
// Cihazda saklanır (Android: SharedPreferences, iOS: UserDefaults)
favori id'leri → scope = profiles.id (giriş yoksa "guest")
```
- İlan detayındaki kalp simgesi → `toggleFavorite(jobId)` → cihazda ekle/çıkar.
- Favoriler ekranı → id'ler `GET /rest/v1/job_posts?id=in.(<ids>)` ile canlıdan okunur.
- Giriş yapıldığında `guest` kapsamındaki favoriler hesap kapsamına taşınır.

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

### 4.6 Favorilerim + iş uyarısı — ⚠️ local-first (cihazda saklanır)
```
// Cihazda saklanır: favori ilan id'leri + uyarı (alan, şehir)
GET /rest/v1/job_posts?id=in.(<ids>)&select=...    // favori ilanların detayı (canlı)
```
Son 30 günün eşleşen ilanları (canlı `job_posts`):
```
GET /rest/v1/job_posts?is_active=eq.true&created_at=gte.<now-30d>
  &select=id,title,field_name,program_type,city,district,created_at,company_details(company_name)
  &order=created_at.desc&limit=9
```
İş uyarısı: alan ve şehir ikisi de boşsa uyarı kapalıdır (kayıt silinir).
Ekranda bilgi notu: *"Favorilerin ve iş uyarın bu cihazda saklanır."*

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

#### 4.9.1 Staj Defteri Kontrol Merkezi (yeni uç **yok**)

Defteri "zorunlu belge" üreten bir kontrol merkezine dönüştüren özellik
**hiçbir yeni API ucu kullanmaz**. Mevcut `staj_entries` okuma/yazma ile
birlikte hesap **istemci tarafında** yapılır:

| Yetenek | Veri kaynağı | Nerede hesaplanır |
|---|---|---|
| Eksik gün tespiti | `staj_entries.entry_date` | cihaz (saf fonksiyon) |
| İlerleme (gün/saat/seri) | `staj_entries` | cihaz (saf fonksiyon) |
| Haftalık özet raporu | `staj_entries` | cihaz → pano / paylaşım |
| Okula teslim belgesi | `staj_entries` + `applications.job_posts` | cihaz → paylaşım |
| İzin günü | — | **cihazda** (local-first) |
| Hedef saat | — | **cihazda** (local-first) |

- Motor (saf, test edilebilir): Android `core/JournalAnalysis.kt` ·
  iOS `Core/JournalAnalysis.swift`
- Kuralların tek kaynağı: `shared/JOURNAL_RULES.md`
- Parite denetimi: `scripts/journal-parity.cjs`

**Neden local-first?** Canlı DB'de "izin günü" ve "hedef saat" kavramları
**yoktur** (`staj_entries` yalnızca `id, application_id, student_id,
entry_date, work_done, hours, created_at` kolonlarına sahiptir). Favorilerle
aynı desenle cihazda saklanır; kapsam = `application_id`.

**Hedef saat neden kullanıcıdan alınır?** 3308 kapsamındaki hedef süre
okulun programına göre değişir. Uygulama kanuni bir sayı uydurmaz; öğrenci
okulundan öğrendiği değeri girer. Alan boşsa ilerleme halkası
"bu hafta N/5 gün" anlamına gelir.

**Gizlilik:** Rapor yalnızca öğrencinin **kendi** kayıtlarını içerir; başka
öğrencinin verisi, yorumu veya puanı rapora girmez. Rapor cihazdan
paylaşılır, sunucuya yeni bir şey yazılmaz.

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

### 4.11 Hesap silme (Apple App Store 5.1.1(v))

> Hesap oluşturulabilen uygulamalarda hesabın **uygulama içinden**
> silinebilmesi zorunludur. Karşılık: Android `data/repository/AccountRepository.kt`
> · iOS `Services/AccountService.swift` (birebir aynı akış).

Sıra önemlidir — önce alt kayıtlar (hepsi `Prefer: return=representation`):
```
DELETE /rest/v1/applications?student_id=eq.<studentProfileId>
DELETE /rest/v1/staj_entries?student_id=eq.<studentProfileId>
DELETE /rest/v1/trainer_ratings?student_id=eq.<studentProfileId>
DELETE /rest/v1/guardian_consents?student_id=eq.<studentProfileId>
DELETE /rest/v1/student_cvs?profile_id=eq.<uid>
DELETE /rest/v1/notifications?profile_id=eq.<uid>
DELETE /rest/v1/student_profiles?id=eq.<studentProfileId>
DELETE /rest/v1/profiles?id=eq.<uid>
```
- `<studentProfileId>` önce `GET /rest/v1/student_profiles?profile_id=eq.<uid>&select=id` ile çözülür.
  **Okunamıyorsa** (ağ hatası) akış hemen başarısız sayılır — veri varken "silindi" gösterilmez.
  Satır hiç yoksa (boş liste) bu meşru bir durumdur: `student_id` filtreli
  kategorilerde veri olamaz ve adımlar atlanır.
- Her adım **bağımsız** yürütülür; hatalar yutulur çünkü gerçek sonuç
  doğrulamada ölçülür (aşağıda).

**DOĞRULAMALI DÜRÜST RAPOR (kritik — 2026-12-21 canlı test sonucu):**
Çocuk tabloların (`applications`, `staj_entries`, `trainer_ratings`,
`guardian_consents`, `student_cvs`, `notifications`) doğrudan DELETE'i RLS
tarafından **sessizce 0 satır silerek HTTP 200** döner (`return=representation`
gövdesi `[]`); asıl temizlik `student_profiles` + `profiles` silinirken
**FK cascade** ile yapılır. Bu yüzden rapor HTTP durumuna DEĞİL, silme sonrası
kalan satır sayısına bakar:
```
GET /rest/v1/<tablo>?select=id  (aynı filtreyle, kullanıcı JWT'si ile)
→ boş dizi = temiz · dolu dizi = "silinemedi" · okunamadı = "silinemedi"
```
- Doğrulama **JWT hâlâ geçerliyken** yapılır (anon erişim satırları gizler).
- Profil satırı (`profiles`) gerçekten silindiyse: cihaz verileri temizlenir
  (favoriler + iş uyarısı + defter ayarları) ve oturum kapanır. Kalan veri
  varsa `ACCOUNT_DELETE_PARTIAL_PREFIX` + kalan kategoriler dürüstçe listelenir.
- Profil silinemediyse oturum **açık kalır** — kullanıcı uyarıyı okuyup
  yeniden deneyebilir.
- Kategori adları (iki platform birebir): başvurular · staj defteri ·
  değerlendirmeler · veli onayları · CV · bildirimler · öğrenci profili · profil.
- Bilinen sınır: doğrulama, öğrencinin kendi okuma erişimiyle sınırlıdır
  (RLS SELECT görünürlüğü); öğrencinin göremediği satır ölçülemez. Ana
  temizlik mekanizması zaten FK cascade'dir.
- Bilinen sınır: GoTrue kimlik kaydı (e-posta) anon yetkiyle silinemez — kalıcı
  çözüm `SECURITY DEFINER delete_own_account` RPC'si (web repo önerisi).
  Kişisel veri tablolarının **tamamı** uygulama içinden silinir.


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

### 8.1 Canlı DB'de olmayan/yetkisiz olan uçlar (2026-12-16, güncelleme 2026-12-19)
| Uç | Durum | Mobil davranış |
|---|---|---|
| `favorites` (tüm uçlar) | **404 PGRST205 — tablo yok** | Favoriler **cihazda** saklanır (§4.3) |
| `job_alerts` (tüm uçlar) | **404 PGRST205 — tablo yok** | İş uyarısı **cihazda** saklanır (§4.6) |
| `PATCH /applications` | **0 satır** (UPDATE politikası yok) | Mobil'de işveren akışı **kaldırıldı**; uç yalnızca web'de (§3.5) |
| `POST /simulator_leads` | **403 / 42501 row-level security** | Mobil'de İMEP talebi **kaldırıldı**; uç yalnızca web'de (§3.4) |

### 8.2 Kaynak SQL'de `using (true)` olan politikalar
Kaynak SQL'de şu politikalar **`using (true)`** — yani anon dahil herkes OKUYABİLİR:

| Tablo | Politika | Etki |
|---|---|---|
| `applications` | `for select using (true)` | **Tüm başvurular (telefon, mesaj, doğum yılı) herkese açık** |
| `favorites` | `for select using (true)` | Favoriler herkese açık — ⚠️ canlı DB'de tablo yok |
| `job_alerts` | `for select using (true)` | İş alarmları herkese açık — ⚠️ canlı DB'de tablo yok |
| `trainer_ratings` | anon **kapalı**, authenticated açık | ✅ Yorum/öğrenci adı/usta adı misafire sızmaz — boyut dökümü üyelere özel |

**Mobil uygulamada bunu kötüye kullanma:**
- Yalnızca kendi verini oku (`?student_id=eq.<kendi id>` / `?profile_id=eq.<uid>`).
- Listeleri geniş çekip istemcide süzme; mümkünse filtre ekle.
- Bu politikalar web tarafında da böyle; kullanıcıya gösterilecek veri seçiminde dikkatli ol.
- `applications` SELECT herkese açık olduğu için **öğrencinin telefonu/mesajı/doğum yılı**
  yalnızca işverenin kendi ilanlarına başvurular için gömülü filtre ile okunur.

**Öneri (web repo'suna yapılacak iyileştirme):** bu üç tabloya
`to authenticated using (student_id in (select id from student_profiles where profile_id = auth.uid()))`
kuralı eklenmeli. Mobil buna göre savunmacı yazılmalı.

**DB yetkisi olmayan bir işlem sessizce başarılı gösterilmez** — kuralı tüm yeni
özelliklerde geçerlidir (İMEP talebi, başvuru durumu).
