# Yer Sabitliği Sözleşmesi

> **Bu belge bağlayıcıdır.** Gelecekteki her tasarım değişikliği bu kurallara uymak zorundadır.
> Kaynak: Kariyer.net kullanıcı yorumları + IEEE Xplore akademik çalışması
> (`kariyernet-arastirma.html` — 67.2 milyon etkileşimlik analiz).

---

## Neden bu belge var?

Kariyer.net'in App Store puanı **2.4/5** ve en çok tek edilen şikâyet şu:

> *"Your latest development is very bad... you redesign the page from scratch
> every time, we have to learn and find it from scratch."*

Akademik çalışma aynı sonuca varıyor: **fazla özellik, kullanıcı başarısını %76 oranında engelliyor.**
Optimal olan **3-4 aksiyon + kademeli açılım**.

Yani sadeleşmek yalnızca öğeleri azaltmak değil; **öğrenilen düzeni korumaktır.**

---

## 1. Navigasyon — DEĞİŞMEYECEK

Alt sekme çubuğu **daima 4 sekme**, bu sırada:

| # | Sekme | Sembol | İçerik |
|---|---|---|---|
| 1 | **Ana Sayfa** | `house` | Karşılama, arama, özgeçmiş gücü, sana özel ilanlar, araçlar |
| 2 | **İlanlar** | `briefcase` | Arama, filtre çipleri, ilan listesi |
| 3 | **Başvurular** | `doc.text` | **Başvurularım** + **Favorilerim** (iki sekmeli) |
| 4 | **Profil** | `person` | Özgeçmiş gücü, istatistikler, ayarlar |

### Kurallar
- Sekme **eklenmez, çıkarılmaz, yeri değiştirilmez**.
- Aktif sekme `AppColor.primary`, pasif `AppColor.textSoft`.
- Favoriler ayrı sekme **olmayacak** — Başvurular içinde sekmedir.
- Yeni özellik eklenirse mevcut sekmelerden birinin **içine** girer.

---

## 2. Eylem yerleşimi — DEĞİŞMEYECEK

| Kural | Açıklama |
|---|---|
| **Birincil eylem altta** | Ekranın alt sabit çubuğunda, başparmak mesafesinde |
| **Birincil eylem tek** | Her ekranda yalnızca **bir** teal renkli birincil buton |
| **İkincil eylemler ikon** | Paylaş / Kaydet gibi — `BarIconButton`, birincilin solunda |
| **Kaydet = kalp** | `heart` / `heart.fill`, aktifse **turuncu** |

Örnek (ilan detayı):
```
[ Paylaş ] [ Kaydet ♥ ] [        BAŞVUR        ]
```

---

## 3. Renk anlamı — DEĞİŞMEYECEK

| Renk | Anlam | Başka yerde KULLANILMAZ |
|---|---|---|
| **Teal** `#00A8B5` | Eylem, seçili durum, ilerleme | Dekorasyon |
| **Turuncu** `#FF6B00` | Dikkat, bekleme, aktif favori | Normal bilgi |
| **Yeşil** `#34C759` | Onay, tamamlandı | — |
| **Kırmızı** `#FF3B30` | Hata, ret, silme | — |
| **Gri tonları** | Pasif, meta, ikincil metin | — |

Karanlık mod **baştan desteklenir**: `AppColor.*` semboliktir, hex değer doğrudan yazılmaz.

---

## 4. Ekran başına aksiyon sayısı

**En fazla 3-4 dokunulabilir seçenek.** Fazlası `CollapsibleSection` ile gizlenir.

| Ekran | Aksiyonlar | Gizli olan |
|---|---|---|
| Ana Sayfa | Ara · İlan aç · Hızlı Başvur · Araç | — |
| İlanlar | Ara · Filtrele · İlan aç · Hızlı Başvur | Detaylı filtre sayfası |
| İlan Detayı | Paylaş · Kaydet · Başvur | Uzun açıklama, benzer ilanlar |
| Başvuru Takibi | Geri · Benzer ilanlar | — |
| Profil | CV tamamla · Satırlar · Çıkış | — |

---

## 5. Bilgi görünürlüğü

| Kural | Gerekçe |
|---|---|
| **Kritik sayılar üstte** | Kariyer.net şikâyeti: "görüntülenme sayısı aşağı düştü, kaydırıyoruz" |
| **Aynı işlev tek yerde** | Kariyer.net şikâyeti: "aynı iş iki ayrı sekmede" |
| **Aktif filtreler daima görünür** | Kariyer.net şikâyeti: "filtreyi kaldırınca ne seçtiğimi unutuyorum" |
| **Durum asla "havada" kalmaz** | Her başvuru bir zaman çizelgesi gösterir |

---

## 6. Tasarım dili

| Öğe | Değer |
|---|---|
| Boşluk ızgarası | `AppSpacing`: 4 / 8 / 12 / 16 / 20 / 24 / 32 / 40 |
| Yarıçap | `AppRadius`: 8 / 12 / 14 / 20 / 999 |
| Başlık | Large Title (30pt bold) → kaydırınca küçülür |
| Liste | `ListGroup` + `ListRow` — kutu değil, ince ayraç |
| Etiket | `pill` / `StatusBadge` / `TrustBadge` — kart başına **en fazla 3** |
| Gölge | Yalnızca kart ve birincil buton |

---

## 7. Yaş grubu gereksinimleri

Kullanıcılar **14-18 yaş** öğrenci. Bu yüzden:

- **Güven unsurları görünür**: onaylı işletme, usta öğretici skoru, veli muvafakati
- **Yasal akışlar net**: KVKK onayı ve veli onayı durumu daima takip ekranında görünür
- **Dil sade ve doğrudan**: teknik terim yok, "sen" dili
- **Erişilebilirlik**: en az 44pt dokunma alanı, Dynamic Type destekli, karanlık mod

---

## 8. Yeni özellik eklerken kontrol listesi

- [ ] Yeni aksiyon, ekrandaki 3-4 aksiyon sınırını aşıyor mu? → `CollapsibleSection` kullan
- [ ] Bir öğe **yeni bir yere** mi taşınıyor? → **Bu sözleşmeyi ihlal eder, yapma**
- [ ] Renk anlamına uygun mu? (teal=eylem, turuncu=dikkat)
- [ ] Karanlık modda okunabilir mi?
- [ ] 8pt ızgaraya uyuyor mu?
- [ ] Boş / yükleniyor / hata durumları tanımlı mı?
- [ ] `accessibilityLabel` eklendi mi?

---

## 9. Bilinçli istisnalar

Aşağıdakiler sözleşmenin **dışında** tutulabilir:

- **Yeni tam ekran sayfalar** (ör. Staj Defteri) — sekme eklemez, mevcut bir akıştan açılır
- **Onboarding / karşılama** — yalnızca ilk açılışta
- **Acil uyarılar** (ör. oturum süresi doldu) — modal olarak

Bunların dışındaki tüm değişiklikler bu sözleşmeye tabidir.