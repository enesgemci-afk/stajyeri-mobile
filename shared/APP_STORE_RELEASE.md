# Stajyeri — App Store Yayın Kiti (iOS)

> Bu belge, uygulamanın **Apple App Store'a gönderimi** için gereken her şeyi
> içerir: hazır metadata (kopyala-yapıştır), gizlilik etiketi cevapları, ekran
> görüntüsü listesi, inceleme notları ve adım adım süreç.
>
> Son güncelleme: 19 Aralık 2026 · Derleme: `2b33a37`+ · Sürüm 1.0.0

---

## 0. Bu turda uygulama için YAPILANLAR (Apple şartlarına uyum)

| Şart | Durum |
|---|---|
| **5.1.1(v) Hesap silme** — hesap oluşturulabilen uygulamada uygulama içinden silme **zorunlu** | ✅ **"Hesabımı Sil"** eklendi (Profil › Hesap): başvurular → staj defteri → değerlendirmeler → veli onayları → CV → bildirimler → öğrenci profili → profil adım adım silinir + cihaz verileri temizlenir + oturum kapanır. **Doğrulamalı dürüst rapor:** rapor HTTP 200'ye değil, silme sonrası kalan satır sayısına bakar — kalan veri varsa "başarılı" gösterilmez. |
| **Gizlilik Politikası URL'si** (zorunlu) | ✅ `https://www.stajyeri.net/kvkk` — mevcut KVKK Aydınlatma Metni; hesap silme durumunu da kapsıyor |
| **App ikonu 1024×1024 alfasız** (ITMS-90717 reddi) | ✅ İkon 24bpp RGB'ye çevrildi (görsel değişiklik yok) |
| **Launch screen** | ✅ `UILaunchScreen` mevcut (Info.plist) |
| **İzin metinleri** (fotoğraf/kamera — CV fotoğrafı) | ✅ Türkçe açıklama metinleri mevcut |
| **Şifreleme beyanı** (export compliance) | ✅ `ITSAppUsesNonExemptEncryption = false` — yalnızca HTTPS kullanılır |
| **Sign in with Apple** | ➖ Gerekmiyor: yalnızca e-posta/şifre girişi var, üçüncü taraf sosyal giriş yok (kural 4.8 yalnızca sosyal giriş varsa zorunlu) |
| **iPad ekran görüntüsü yükü** | ✅ Azaltıldı: `TARGETED_DEVICE_FAMILY = 1` (yalnızca iPhone). iPad desteği ileride açılabilir. |
| **Reklam/İAP yok** | ➖ Reklam yok, uygulama içi satın alma yok → ek beyan gerekmez |
| **Hesap: demo/test hesabı** (inceleme için) | ✅ `stajyeri-test-1738879086@example.com / Test12345!x` |

---

## 1. Ön koşullar (sizin yapmanız gerekenler)

1. **Apple Developer Program** üyeliği — https://developer.apple.com/programs/
   - Bireysel üyelik: **99 USD/yıl** (D-U-N-S numarası gerekmez, yalnızca kurumsal üyelik ister)
   - Apple Kimliği ile kaydolun, kimlik doğrulamayı tamamlayın
2. **App Store Connect** erişimi — üyelik aktif olunca otomatik açılır (https://appstoreconnect.apple.com)
3. iPhone'da gerçek cihaz testi (AltStore ile mevcut `.ipa` kurulabilir — imzasız CI derlemesi AltStore ile yeniden imzalanır)

---

## 2. Uygulama Kimliği

| Alan | Değer |
|---|---|
| Uygulama adı (App Store) | **Stajyeri — Staj Bul** (30 karakter sınırı içinde) |
| Bundle ID | `net.stajyeri.mobile` (App Store Connect'te **aynısını** kaydedin) |
| SKU | `stajyeri-ios-1` (serbest, benzersiz) |
| Ana dil | Türkçe (`tr`) |
| Sürüm | 1.0.0 (Build 1) |
| Telif | `© 2026 Stajyeri.net` |

---

## 3. App Store Metadata (kopyala-yapıştır)

### Ad
```
Stajyeri — Staj Bul
```

### Alt Başlık (Subtitle, 30 karakter)
```
MESEM ve meslek lisesi stajı
```

### Tanıtım Metni (Promotional Text — her zaman değiştirilebilir)
```
MESEM ve meslek lisesi öğrencileri için staj ilanları, staj defteri ve kariyer araçları — tek uygulamada.
```

### Açıklama (Description)
```
Stajyeri.net, MESEM ve meslek lisesi öğrencilerini onaylı işletmelerle buluşturan staj pazaryeridir. 3308 sayılı Meslekî Eğitim Kanunu güvencesiyle maaşlı çıraklık ve staj fırsatlarını keşfet.

STAJ BUL
• 41 resmî meslek alanında ilanlar: Bilişim, Elektrik-Elektronik, Muhasebe, Sağlık ve daha fazlası
• Alan, şehir ve program tipine göre filtrele (MESEM 4+1, MTAL 3 gün, yaz stajı, üniversite)
• İlan kartında gerçek bilgiler: ücret, kontenjan, servis/yemek, onaylı işletme rozeti
• "N kişi başvurdu" — gerçek başvuru sayısı (uydurma sosyal kanıt yok)

BAŞVUR VE TAKİP ET
• Adım adım başvuru formu (KVKK onayı dahil)
• 4 adımlı başvuru takibi: Başvurdun → Veli onayı → İşveren yanıtı → Staj onayı
• Favoriler ve iş uyarısı — internet olmasa bile çalışır (cihazında saklanır)

STAJ DEFTERİ — KONTROL MERKEZİ
Okula teslim edilebilir belge üreten defter:
• Eksik gün tespiti: hangi günlerin eksik olduğunu tek ekranda gör
• İlerleme: gün, saat ve kesintisiz seri takibi
• Hedef saat: okulunun programına göre hedefini belirle
• Haftalık özet: öğretmenine/veline panodan yapıştır
• Tam defter: okula teslim edilebilir belge olarak paylaş

KARİYER ARAÇLARI (tamamı ücretsiz)
• Staj Patikası: çıraktan ustaya kişisel yol haritası
• Alan Seçim Testi: 6 soruda sana uygun alanlar
• Staj Ücretleri Hesaplayıcı: 3308 ücret hakları
• Mülakat Soruları: alanına göre sorular ve ipuçları
• Ön Yazı Örnekleri: hazır şablonlar
• Kariyer Blogu: İMEP maaşı, kalfalık belgesi, staj taktikleri
• CV Oluşturucu: dakikalar içinde stajyer CV'si

GİZLİLİĞİN ÖNEMLİ
• Değerlendirmelerde yorum ve öğrenci adı asla gösterilmez — yalnızca puan ortalaması
• Favorilerin ve iş uyarın yalnızca senin cihazında saklanır
• Hesabını istediğin zaman uygulama içinden silebilirsin (Profil › Hesabımı Sil)

4904 sayılı Kanun gereği öğrencilerden iş bulma karşılığı ücret alınmaz — tüm araçlar ücretsizdir.
```

### Anahtar Kelimeler (Keywords, 100 karakter)
```
staj,mezun,mesem,çırak,stajyer,lise,3308,kalfa,imei,staj defteri,cv,mülakat,myo,üniversite,iş
```
(Not: `imei` yazımı — `imep`'nin yaygın yazım hatası; aramada yakalar. 100 karakteri aşarsa `cv,` öncesi kısaltılabilir.)

### Kategori
- Birincil: **Eğitim** (Education)
- İkincil: Kariyer (Business) — opsiyonel

### Yaş Derecelendirmesi (soru-cevap)
| Soru | Cevap |
|---|---|
| Çıplaklık/pornografik içerik | Hayır |
| Kaba/hakaret içeren dil | Hayır |
| Kullanıcılar arası yarışma/savaş | Hayır |
| Şans oyunları/bahis | Hayır |
| Alkol/tütün/uyuşturucu teması | Hayır |
| Tıbbi bilgiler | Hayır |
| Kullanıcı tarafından üretilen içerik (UGC) | **Evet** — staj değerlendirmeleri (yalnızca sayısal puan; yorum/yazı herkese açık gösterilmez) |
| Sosyal ağ özelliği | Hayır |
| İnternet üzerinden müzik/video akışı | Hayır |

**Sonuç: 4+**

### Gizlilik (App Privacy) etiketi
| Veri türü | Toplanıyor mu | Amaç | Kimlikle ilişkili | Takip |
|---|---|---|---|---|
| İletişim Bilgileri — E-posta | Evet | Uygulama İşlevselliği, Kimlik Doğrulama | Evet | Hayır |
| İletişim Bilgileri — Telefon | Evet | Uygulama İşlevselliği | Evet | Hayır |
| Ad | Evet | Uygulama İşlevselliği | Evet | Hayır |
| Kullanıcı İçeriği — CV fotoğrafı | Evet | Uygulama İşlevselliği | Evet | Hayır |
| Tanımlayıcılar — kullanıcı kimliği | Evet | Kimlik Doğrulama | Evet | Hayır |

- **Veri toplama takip amaçlı kullanılmaz** → "Verileriniz takip için kullanılmaz" seçilir
- Reklam SDK'sı yok → reklam tanımlayıcı beyanı gerekmez
- Üçüncü tarafla paylaşım: başvuru verisi, yalnızca başvurulan işletmeye iletilir (ilan akışı)

### URL'ler
| Alan | Değer |
|---|---|
| Gizlilik Politikası URL | `https://www.stajyeri.net/kvkk` |
| Destek URL | `https://www.stajyeri.net/iletisim` (veya `https://www.stajyeri.net`) |
| Pazarlama URL | `https://www.stajyeri.net` |

---

## 4. Ekran Görüntüleri (sizin hazırlamanız gereken)

**Gerekli:** 6.7" (1290×2796 veya 1320×2868) — en az 1, ideal 3-10 adet.
iPhone'da: Ana Sayfa · İlanlar · Başvuru Takibi (pipeline) · **Staj Defteri Kontrol Merkezi** · Kariyer Araçları · Profil.

**Çekim talimatı:**
1. iPhone'a uygulamayı kur (AltStore + `Stajyeri.ipa`)
2. Ayarlar › Ekran Yayınlama yok — basitçe **Güç + Ses Açma** ile ekran görüntüsü al
3. Durum çubuğunda pil/tarih doğal kalabilir; simülatör kullanmıyorsanız sorun değil
4. Gönderim sırası önemli: ilk görüntü **Staj Defteri Kontrol Merkezi** veya **İlan Kartı** olsun (en güçlü ekran)

> Canlı DB'de **8 demo ilan** var (20 Aralık 2026'da eklendi, "Demo — "
> etiketli). Ekran görüntülerini bu ilanlar görünürken çekin — boş liste
> görüntüsü göndermeyin. Geri alınması gerekirse:
> `node scripts/cleanup-demo-data.mjs --force`

---

## 5. İnceleme Notları (Review Notes — kopyala-yapıştır)

```
Test hesabı:
E-posta: stajyeri-test-1738879086@example.com
Şifre: Test12345!x

Uygulama, MESEM/meslek lisesi öğrencileri için staj pazaryeridir.

Notlar:
1) Pazaryerinde "Demo — " etiketli örnek ilanlar bulunur (8 adet;
   yeni ürünün tanıtımı için). Ana akışlar (ilanlar, başvuru,
   Staj Defteri, kariyer araçları) hesapla gezilebilir.
2) Hesap silme: Profil › Hesap bölümünün altındaki "Hesabımı Sil" —
   onay sonrası tüm veriler silinir ve oturum kapanır. (Test hesabını
   silerseniz yeniden kayıt oluşturabilirsiniz; kayıt açıktır.)
3) İşveren işlemleri bilinçli olarak mobil uygulamada yoktur; işveren
   yönetimi www.stajyeri.net web sitesindedir.
4) CV fotoğrafı özelliği kamera/fotoğraf izni ister (yalnızca seçilen fotoğrafa erişir).
```

---

## 6. Derleme ve Yükleme (imzalı .ipa)

### Yol A — GitHub Actions + App Store Connect API (önerilen; Mac gerekmez) ✅ HAZIR

Repo'da hazır iş akışı: `.github/workflows/appstore-release.yml` — Apple Distribution
sertifikası + IOS_APP_STORE provizyon profilini **App Store Connect API'siyle adım
içinde oluşturur** (portalda elle işlem yok), imzalı .ipa üretir, TestFlight'a yükler.

**Bir kez yapılacak kurulum (3 GitHub secret):**
1. App Store Connect › **Users and Access** › **Integrations** › **App Store Connect API** ›
   **Team Keys** › **Generate API Key** (+)
   - İsim: `github-actions` · Rol: **Admin**
   - Oluşunca: **Key ID** (10 hane) + **Issuer ID** (UUID) not edin, **.p8 dosyasını indirin**
     (içerik yalnız bir kez gösterilir)
2. GitHub › `stajyeri-mobile` › **Settings › Secrets and variables › Actions** ›
   **New repository secret** ile 3 değer ekleyin:

   | Secret adı | Değer |
   |---|---|
   | `ASC_KEY_ID` | Key ID (örn. `AB12CD34EF`) |
   | `ASC_ISSUER_ID` | Issuer ID (UUID) |
   | `ASC_KEY_P8` | .p8 dosyasının **tam içeriği** (PEM, `-----BEGIN PRIVATE KEY-----` ile başlar) |

3. Actions › **App Store Release** › **Run workflow**:
   - `build_number`: her yüklemede artırın (1, 2, 3…)
   - `upload`: TestFlight'a yüklensin mi

**Sonuç:** TestFlight'ta derleme belirir (işleme ~5-10 dk) → iPhone'unuzda
TestFlight uygulamasından kurulur.

> Not: Bu iş akışı macOS koşucusu kullanır (dakika kotası 10x harcar).
> Kota tükendiyse 1 Ocak'ta sıfırlanır veya depo public yapılır (sınırsız).

### Yol B — Xcode Cloud (Mac'iniz olursa)
Xcode Cloud'un ilk iş akışı **Xcode içinden** oluşturulur (Product › Workflow);
web'den ilk kurulum artık yapılamıyor. 25 saat/ay ücretsiz compute.

### Yol C — Mac'te Xcode ile doğrudan
Xcode'da **Product › Archive** → Distribute App → App Store Connect.

> Not: CI'daki mevcut `ios.yml` **imzasız** derler (AltStore/sideload için).
> App Store'a giden derleme mutlaka Apple Distribution sertifikasıyla imzalanmalıdır.

### TestFlight önerisi
App Store göndermeden önce **TestFlight (dahili test)** ile kendi iPhone'unuzda imzalı sürümü 1 gün kullanın — inceleme reddi riskini düşürür.

---

## 7. İnceleme riskleri ve savunmalar

| Risk | Savunma |
|---|---|
| **2.1 Uygulama eksik / boş içerik** — pazaryerinde ilan yoksa inceleyici "içerik yok" diyebilir | ✅ **Demo veri eklendi (20 Aralık 2026):** "Demo — " etiketli 6 işletme + 8 ilan canlıda. Geri alınması gerekirse: `node scripts/cleanup-demo-data.mjs --force`. Ekran görüntülerini bu veriyle çekin. |
| **4.2 Minimum işlevsellik** — "sadece web sarması" izlenimi | Uygulama yerel özellikler içerir: Staj Defteri (cihazda saklanan izin/hedef, pano, paylaşım), local-first favoriler/iş uyarısı, push'suz bildirim rozeti, offline davranış. İnceleme notlarında belirtildi. |
| **5.1.1(gizlilik) veri toplama beyanı** | §3'teki Gizlilik etiketi cevapları birebir girilirse sorun çıkmaz |
| **1.2 UGC** (değerlendirmeler) | Herkese açık yalnızca **sayısal ortalama**; yorum/metin ve öğrenci adı gösterilmez. Kullanıcıya kendi verisi dışında içerik yaratma/yayın alanı sunulmaz. |
| Ekran görüntüsü uyuşmazlığı | Görüntüler gönderilen sürümle aynı akışlardan alınmalı (özellikle Staj Defteri) |

---

## 8. Adım adım süreç (özet)

1. ✅ Apple Developer Program üyeliği — aktif (Ücretsiz Uygulamalar Sözleşmesi imzalı)
2. ✅ Bundle ID `net.stajyeri.mobile` kaydı + App Store Connect uygulaması: ad `Stajyeri — Staj Bul`, dil Türkçe, SKU `stajyeri-ios-1` (Apple ID 6850406786, Takım T96R2S5PKV)
3. ✅ Fiyatlandırma: **Ücretsiz** (175 ülke) + kullanılabilirlik 175 ülke
4. ✅ Bilgi sayfası: §3 metadata girildi (açıklama, kelimeler, URL'ler, alt başlık, kategori Eğitim+İşletme, telif)
5. ✅ Gizlilik: etiketler işaretlendi + politika URL'si — **yayınlandı**
6. ✅ Yaş derecelendirmesi: 4+ (anket tamamlandı)
7. ☐ Ekran görüntüleri: §4 (6.7" — en az 1; TestFlight derlemesinden çekilir)
8. ✅ İnceleme notları: §5 metni + test hesabı + Content Rights beyanı
9. ☐ İnceleme iletişimi: ad/telefon/e-posta (App Review Information)
10. ☐ DSA ticari durum beyanı (Business › Complete Compliance Requirements — AB satışı için)
11. ✅ İmzalı derleme yükle: §6 Yol A (GitHub Actions + ASC API anahtarı) — **build 1 (1.0) TestFlight'ta, durum VALID** (25 Aralık 2026, run 51749149190)
12. ☐ TestFlight'ta kendi cihazında doğrula → ekran görüntülerini çek
13. ☐ "İncelemeye Gönder" — ilk inceleme genellikle **24-48 saat**
14. ☐ Onay → otomatik yayına al veya yayınlanacak sürümü planla

---

## 9. Teknik referans

- Bundle: `net.stajyeri.mobile` · Sürüm 1.0.0 (build 1) · iOS 16.0+ · Yalnızca iPhone · Portre
- Gizlilik politikası: https://www.stajyeri.net/kvkk (hesap silmeyi de kapsar)
- Hesap silme kodu: Android `data/repository/AccountRepository.kt` · iOS `Services/AccountService.swift` (birebir aynı akış; mesajlar `Messages.kt` ↔ `ErrorTexts.swift`)
- Silme adımları: applications → staj_entries → trainer_ratings → student_cvs → notifications → student_profiles → profiles (her adım bağımsız, dürüst rapor)
- Kalıcı bilinen sınırlar: GoTrue kimlik kaydı (e-posta) anon yetkiyle silinemez; kalıcı çözüm `SECURITY DEFINER delete_own_account` RPC (web repo'suna önerilir). Kişisel veri tablolarının tamamı uygulama içinden silinir.
