# Staj Defteri Kuralları — Platform Parite Sözleşmesi

> Bu dosya, **Staj Defteri Kontrol Merkezi**'nin iki platformdaki (Android · iOS)
> davranışını tek kaynaktan tanımlar. Kod iki ayrı dilde yazılır ama
> **çıktı birebir aynı olmak zorundadır**.
>
> Uygulama: Android `core/JournalAnalysis.kt` · iOS `Core/JournalAnalysis.swift`
> Test/doğrulama: `shared/JOURNAL_RULES.md` → `scripts/journal-parity.cjs`

---

## 1. Neden bu özellik "vazgeçilmez"

Staj defteri, MESEM/MTAL öğrencisi için **zorunlu, imzalanan ve okula teslim
edilen** belgedir. Öğrenci bugün defteri elle doldurup fotoğrafını okula
göndermek zorunda. Uygulama şu an günlük kayıt tutuyor ama:

| Sorun | Sonuç |
|---|---|
| Eksik gün fark edilmiyor | Öğrenci defteri son anda öğrenir, kalfalık riski |
| İlerleme görünmüyor | "Stajın ne kadarı bitti?" sorusu cevapsız |
| Belge üretilemiyor | Defter okula **elle** kopyalanıyor → uygulama gereksiz |
| Haftalık kontrol zor | Öğretmen/veli "bu hafta ne yaptın?" sorusuna cevap yok |

Bu modül bu dördünü tek ekranda çözer: **eksik gün**, **ilerleme**,
**haftalık özet**, **teslim edilebilir belge**.

---

## 2. Analiz motoru (saf fonksiyon)

```text
analyze(entries, excusedDates, today, targetHours) -> JournalAnalysis
```

| Parametre | Tip | Kaynak |
|---|---|---|
| `entries` | `{date: YYYY-MM-DD, hours: Int?, work: String}` | `staj_entries` (canlı DB) |
| `excusedDates` | `Set<YYYY-MM-DD>` | **cihazda** (local-first) — izin günleri |
| `today` | `YYYY-MM-DD` | cihaz saati |
| `targetHours` | `Int?` | **cihazda** (local-first) — öğrencinin hedefi |

### 2.1 Kurallar (sırayla uygulanır)

1. **`totalDays`** = kayıttaki **benzersiz** tarih sayısı.
2. **`totalHours`** = tüm kayıtların saat toplamı (`hours` boşsa 0).
3. **Hafta** = `today`'ı içeren **pazartesi başlangıçlı** hafta.
   - `weekDays` = bu haftadaki benzersiz kayıt sayısı.
   - `weekHours` = bu haftadaki saat toplamı.
4. **`todayPending`** = `totalDays > 0` **ve** `today` hafta içi (Pazartesi–Cuma)
   **ve** `today` için kayıt yok **ve** `today` izin günü değil.
   → "Bugün defteri henüz yazılmadı." uyarısı.
5. **`missingDays`** = ilk kayıt tarihinden `today - 1 gün`'e kadar (bugün
   **hariç**) hafta içi olan, kaydı olmayan ve izin günü olmayan günler.
   - Kayıt hiç yoksa boştur (kıyaslama tabanı yok).
   - Hafta sonu (Cumartesi–Pazar) **sayılmaz** — 4+1 modelinde hafta sonu
     okul günü olabilir.
6. **`streakDays`** (seri) = bugüne kadar **kesintisiz** gün sayısı:
   - Bugün için kayıt varsa bugünden, yoksa dünden geriye sayılır.
   - Hafta sonu atlanır (seri bozulmaz, sayıya da eklenmez).
   - Hafta içi bir gün kayıtsızsa seri biter.
7. **`progress`** =
   - `targetHours` boşsa → `weekDays / 5` (bu haftanın tamamlanma oranı),
   - `targetHours > 0` ise → `min(totalHours / targetHours, 1)`.

### 2.2 Durum bandı (tek kaynak)

| Koşul | Metin | Renk |
|---|---|---|
| `totalDays == 0` | "Henüz kayıt yok. İlk staj gününü yaz." | birincil (teal) |
| `todayPending` | "Bugün defteri henüz yazılmadı." | dikkat (turuncu) |
| `missingDays` boş değil | "N gün eksik." | dikkat (turuncu) |
| aksi | "Defter güncel — bu hafta N gün, X saat." | başarı (yeşil) |

---

## 3. Rapor biçimleri (iki platformda birebir aynı metin)

### 3.1 Haftalık özet

```text
STAJ DEFTERİ — HAFTALIK ÖZET
İşletme: <işletme adı>
Dönem: 15 – 21 Aralık 2026
Bu hafta: 4 gün, 30 saat
Toplam: 12 gün, 90 saat

15.12.2026 Pazartesi — 8 saat
  Elektrik panosu montajı ve kontrolü

16.12.2026 Salı — 8 saat
  ...
```

- Başlıklar **sabit**; veriler araya girmez.
- Tarih biçimi: `d.MM.yyyy EEEE` (tr-TR) → "15.12.2026 Pazartesi".
- Saat boşsa başlıkta `— 8 saat` parçası **yazılmaz**.
- Hafta aralığı: aynı ay ise `15 – 21 Aralık 2026`, farklı ay ise
  `29 Aralık 2026 – 4 Ocak 2027`.

### 3.2 Tam defter (teslim belgesi)

```text
STAJ DEFTERİ
Öğrenci: <ad soyad>
Okul: <okul adı veya "-">
İşletme: <işletme adı>
İlan: <ilan başlığı>
Kayıt dönemi: 01.09.2026 – 17.12.2026
Toplam: 12 gün, 90 saat

<kayıtlar eskiden yeniye>
```

- Kayıt dönemi = ilk kayıt tarihi → bugün.
- Eksik kayıt satırları arasında **boş satır** yok; her kayıt iki satır:
  başlık + "  " (iki boşluk) ile girintilenmiş açıklama.

---

## 4. Local-first ayarlar

Canlı DB'de `staj_entries` **var** ama izin günü / hedef saat **yok**.
Bu iki ayar **cihazda** saklanır (favorilerle aynı desen):

| Ayar | Android | iOS | Kapsam |
|---|---|---|---|
| İzin günleri | `LocalJournalStore` (SharedPreferences) | `JournalPreferences` (UserDefaults) | `application_id` |
| Hedef saat | aynı | aynı | `application_id` |

İzin günü = "bu gün çalışmadım" (rapor yok, izin var). Eksik gün listesinden
tek dokunuşla işaretlenir ve listeden çıkar.

> **Hedef saat neden kullanıcıdan?** 3308 kapsamındaki hedef süre okulun
> programına göre değişir. Uygulama kanuni bir sayı uydurmaz; öğrenci
> okulundan öğrendiği değeri girer. Alan boşsa halka "bu hafta N/5 gün"
> anlamına gelir.

---

## 5. Eylem sayısı kuralı (3–4 aksiyon)

| Eylem | Nerede | Koşul |
|---|---|---|
| "Yeni Gün Ekle" | alt sabit çubuk | her zaman |
| "Bu günü yaz" | kontrol kartı | yalnızca `todayPending` |
| "Haftayı Kopyala" | kontrol kartı | her zaman |
| "Defteri Paylaş" | kontrol kartı | her zaman |

Eksik gün satırındaki "İzin" düğmesi **bağlamsal** bir satır kontrolüdür
(dizi satırlarındaki düzenle/sil menüsü gibi), ekran eylemi sayısına girmez.

---

## 6. Gizlilik

- Rapor **yalnızca** öğrencinin kendi kayıtlarını içerir.
- Başka öğrencinin verisi, yorumu veya puanı rapora girmez.
- Rapor cihazdan paylaşılır; sunucuya yeni bir şey yazılmaz.
