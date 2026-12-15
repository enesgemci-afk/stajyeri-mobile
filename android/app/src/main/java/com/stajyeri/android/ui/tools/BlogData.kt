package com.stajyeri.android.ui.tools

import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.util.Locale

enum class BlogBlockType {
    PARAGRAPH,
    HEADING,
    LIST,
    NOTE,
}

data class BlogBlock(
    val type: BlogBlockType,
    val text: String,
)

data class BlogPost(
    val slug: String,
    val title: String,
    val description: String,
    val date: String,
    val category: String,
    val emoji: String,
    val readMin: Int,
    val blocks: List<BlogBlock>,
)

data class BlogCategory(
    val name: String,
    val description: String,
)

/** Kariyer Blogu — web `lib/blogYazilari.ts` içerik kütüphanesi. */
object BlogData {

    val posts: List<BlogPost> = listOf(
        BlogPost(
            slug = "imep-maasi-ne-kadar",
            title = "İMEP maaşı ne kadar? Çırak ve kalfa ücretleri (2026)",
            description = "İşletmelerde Mesleki Eğitim Programı kapsamında çırak öğrenci ne kadar kazanır? %30 ve %50 kurallarını, SGK ve devlet desteğini sade dille anlattık.",
            date = "2026-01-15",
            category = "Ücret & Haklar",
            emoji = "💰",
            readMin = 4,
            blocks = listOf(
                BlogBlock(BlogBlockType.PARAGRAPH, "MESEM’de okurken çalışırken maaş alırsın — bu bir iyilik değil, kanuni hakkın. 3308 sayılı Meslekî Eğitim Kanunu ve İMEP (İşletmelerde Mesleki Eğitim Programı) kapsamında alacağın asgari tutarlar bellidir."),
                BlogBlock(BlogBlockType.HEADING, "Çıraklık (9-11. sınıf): asgari ücretin en az %30’u"),
                BlogBlock(BlogBlockType.PARAGRAPH, "Haftada 4 gün işletmede çalışıp 1 gün okula giden çırak öğrenciler, net asgari ücretin en az %30’unu alır. İşletme daha yüksek ödeyebilir; altına inemez."),
                BlogBlock(BlogBlockType.HEADING, "Kalfa eğitimi (12. sınıf): en az %50"),
                BlogBlock(BlogBlockType.PARAGRAPH, "12. sınıfta kalfa eğitimine geçtiğinde taban oranın %50’ye yükselir. Yani aynı işletmede sınıf atladıkça cebine giren para belirgin biçimde artar."),
                BlogBlock(BlogBlockType.HEADING, "Devlet desteği: senin ücretini düşürmüyor"),
                BlogBlock(BlogBlockType.NOTE, "İMEP kapsamında işletme, çırak öğrenci başına brüt asgari ücretin %30’u tutarında destek alır; SGK primleri Hazine tarafından karşılanır. Yani işverenin maliyeti azalır, senin ücretin değişmez."),
                BlogBlock(BlogBlockType.LIST, "İş kazası ve meslek hastalıkları sigortan zorunludur — primini devlet öder."),
                BlogBlock(BlogBlockType.LIST, "Ücret ay sonunda, eğitim sözleşmen uyarınca işletmece ödenir."),
                BlogBlock(BlogBlockType.PARAGRAPH, "Güncel tutarları hesaplamak için sitemizdeki staj ücretleri sayfasındaki anlık hesaplayıcıyı kullan; rakamlar asgari ücret güncellemeleriyle birlikte değişir."),
            ),
        ),
        BlogPost(
            slug = "kalfalik-belgesi-nasil-alinir",
            title = "Kalfalık belgesi nasıl alınır? Adım adım rehber",
            description = "Kalfalık belgesi mesleği tek başına yapma yetkisi verir. Başvuru şartları, sınav süreci ve belgeyle gelen hakları adım adım anlattık.",
            date = "2026-01-22",
            category = "Belgeler & Sınavlar",
            emoji = "⚙️",
            readMin = 5,
            blocks = listOf(
                BlogBlock(BlogBlockType.PARAGRAPH, "Kalfalık belgesi, bir mesleği tek başına yapabileceğini resmî olarak belgeleyen yetki belgesidir. İşe alımda, maaş pazarlığında ve ileride usta belgesi yolunda en güçlü belgendir."),
                BlogBlock(BlogBlockType.HEADING, "Kimler girebilir?"),
                BlogBlock(BlogBlockType.LIST, "MESEM’de 12. sınıf kalfa eğitimindeki öğrenciler (eğitim tamamlanınca sınav hakkı doğar)."),
                BlogBlock(BlogBlockType.LIST, "Meslek lisesi mezunları, alanıyla ilgili çalışarak da kalfalık sınavına hazırlanabilir."),
                BlogBlock(BlogBlockType.HEADING, "Süreç nasıl işler?"),
                BlogBlock(BlogBlockType.LIST, "1) Okulundaki mesleki eğitim birimine kayıt yaptır — sınav başvurusu okul üzerinden yürür."),
                BlogBlock(BlogBlockType.LIST, "2) Teorik modüllerini tamamla; eksik derslerin varsa tamamlama eğitimine katıl."),
                BlogBlock(BlogBlockType.LIST, "3) Pratikini usta öğreticinle tekrar et: sınavda hem teori hem beceri ölçülür."),
                BlogBlock(BlogBlockType.NOTE, "Kalfalık belgesi yurt genelinde geçerlidir ve kalfalıktan sonra 3 yıl çalışma + ustalık eğitimi ile ustalık sınavına giriş hakkı kazandırır."),
                BlogBlock(BlogBlockType.PARAGRAPH, "Sınava hazırlanırken alanındaki ders listesini Meslek Rehberi sayfamızdan kontrol edebilirsin; her alanın temel modülleri orada listelenir."),
            ),
        ),
        BlogPost(
            slug = "mesem-mi-meslek-lisesi-mi",
            title = "MESEM mi meslek lisesi mi? Hangisi sana uygun?",
            description = "8. sınıf sonrası iki güçlü yol: MESEM’in 4+1 modeli mi, meslek lisesinin 3+2 modeli mi? Farkları, ücret haklarını ve üniversite yollarını karşılaştırdık.",
            date = "2026-02-03",
            category = "Yol Seçimi",
            emoji = "🧭",
            readMin = 6,
            blocks = listOf(
                BlogBlock(BlogBlockType.PARAGRAPH, "İki model de 3308 güvencesinde, ikisinde de maaşlı ve sigortalı çalışıyorsun. Fark; zaman bölenişinde, ödeme tabanında ve okul ritminde."),
                BlogBlock(BlogBlockType.HEADING, "MESEM: 4 gün işletme + 1 gün okul"),
                BlogBlock(BlogBlockType.LIST, "9. sınıftan itibaren yılın 12 ayı işletmedesin; okul 1 gün."),
                BlogBlock(BlogBlockType.LIST, "Çıraklıkta net asgari ücretin en az %30’u; 12. sınıf kalfa eğitiminde %50."),
                BlogBlock(BlogBlockType.LIST, "İş yapmayı, atölyeyi, sahayı seviyorsan en hızlı gerçek deneyim bu modelde."),
                BlogBlock(BlogBlockType.HEADING, "Meslek lisesi (MTAL): 3 gün işletme + 2 gün okul"),
                BlogBlock(BlogBlockType.LIST, "12. sınıfta beceri eğitimine geçersin; ücret tabanı net asgari ücretin en az %30’u."),
                BlogBlock(BlogBlockType.LIST, "SGK primini devlet karşılar; okul-gün sayısı daha fazla, ders ritmi güçlüdür."),
                BlogBlock(BlogBlockType.LIST, "Mezuniyet sonrası MYO’lara ayrılmış kontenjanlardan yararlanabilirsin."),
                BlogBlock(BlogBlockType.HEADING, "Karar için 3 soru"),
                BlogBlock(BlogBlockType.NOTE, "1) Ellerinle mi yoksa ekranda mı çalışmak istiyorsun? 2) Hangi sektörde iş bulma potansiyeli yüksek? 3) Ailen hangi modelin günlük ritmini daha uygun görüyor? Bu üçünü birlikte düşün, rehber öğretmeninle netleştir."),
                BlogBlock(BlogBlockType.PARAGRAPH, "Kararsızsan 6 soruluk Alan Seçim Testimizi çöz, sonra Staj Patikası ile iki yolun da haritasını çıkarabilirsin. Kimseyi etiketlemiyoruz — sadece seçimini netleştiriyoruz."),
            ),
        ),
        BlogPost(
            slug = "usta-belgesi-ile-isyeri-acma",
            title = "Usta belgesi ile kendi işyerini açmak: bilmen gerekenler",
            description = "Usta belgesi bazı mesleklerde işyeri açma şartı. Ruhsat, esnaf odası, vergi kaydı ve çırak alarak devlet desteğinden yararlanma yollarını anlattık.",
            date = "2026-02-14",
            category = "Girişimcilik",
            emoji = "🏪",
            readMin = 5,
            blocks = listOf(
                BlogBlock(BlogBlockType.PARAGRAPH, "Kendi işinin patronu olmak çoğu teknisyenin ve zanaatkârın hayali. İlk durak: ustalık belgesi. Kimi mesleklerde kalfalıktan sonra 3 yıl çalışma + ustalık eğitimiyle sınavı geçmek şart; bazı mesleklerde belge işyeri açmanın yasal ön koşuludur."),
                BlogBlock(BlogBlockType.HEADING, "Yol haritası"),
                BlogBlock(BlogBlockType.LIST, "Kalfalık belgesini al → 3 yıl mesleğinde çalış (çalışma kaydın biriksin)."),
                BlogBlock(BlogBlockType.LIST, "Ustalık eğitimini tamamla ve ustalık sınavına gir."),
                BlogBlock(BlogBlockType.LIST, "Belge elinde: vergi kaydı + esnaf odası tescili + işyeri açma ve çalışma ruhsatı."),
                BlogBlock(BlogBlockType.HEADING, "Belge seni güçlendirir"),
                BlogBlock(BlogBlockType.NOTE, "Ustalık belgesi yurt genelinde geçerlidir; bazı mesleklerde işyeri açma şartıdır ve usta öğreticilik eğitimine giriş sağlar. Yani sadece kendi işin için değil, öğrenci eğiterek İMEP desteği almak için de kapı açar."),
                BlogBlock(BlogBlockType.LIST, "Çırak kabul edersen işletme başına devlet desteği alırsın — detaylar Teşvik Rehberi sayfamızda."),
                BlogBlock(BlogBlockType.LIST, "Halk eğitim merkezlerinin girişimcilik ve işletme yönetimi kursları maliyetleri düşürür."),
                BlogBlock(BlogBlockType.PARAGRAPH, "Staj Patikası aracımızda “Kendi işyerimi açmak” hedefini seçersen tüm bu aşamalar kişisel haritan olarak listelenir."),
            ),
        ),
        BlogPost(
            slug = "meslek-lisesi-mezunu-universiteye-gecis",
            title = "Meslek lisesi / kalfa mezunu üniversiteye nasıl geçer?",
            description = "MYO’larda ayrılmış kontenjanlar, açık öğretim lisans yolu ve alan-uyum avantajları: mezuniyet sonrası üniversite seçeneklerini derledik.",
            date = "2026-02-25",
            category = "Eğitim Yolu",
            emoji = "🎓",
            readMin = 4,
            blocks = listOf(
                BlogBlock(BlogBlockType.PARAGRAPH, "Mesleki eğitimden üniversiteye geçiş kapanmış bir kapı değil; tam tersine ayrıcalıklı bir yol. Diploma + alan deneyimi ikilisi, hem kontenjan hem iş güvencesi açısından avantaj sağlar."),
                BlogBlock(BlogBlockType.HEADING, "1) Önlisans (MYO) — ayrılmış kontenjanlar"),
                BlogBlock(BlogBlockType.LIST, "Meslek liseleri ve alanlarıyla uyumlu bölümler için ÖSYM tercih döneminde ayrılmış kontenjanlar bulunur."),
                BlogBlock(BlogBlockType.LIST, "Alanınla uyumlu bölümü seçmek hem şansını artırır hem ders muafiyeti getirebilir."),
                BlogBlock(BlogBlockType.HEADING, "2) Açık öğretim ile lisans"),
                BlogBlock(BlogBlockType.LIST, "Çalışırken devam etmek isteyenler için AÖF/AÖL programları uygun ritim sunar."),
                BlogBlock(BlogBlockType.LIST, "Kalfalık belgen ve işletme deneyimin CV’nde güçlü referans olur."),
                BlogBlock(BlogBlockType.NOTE, "MESEM’de kalfa belgesi alan öğrenci, mezuniyetiyle birlikte hem iş gücünde hem üniversite tercihinde iki kapıyı da açık tutar."),
                BlogBlock(BlogBlockType.HEADING, "Tercih zamanlaması"),
                BlogBlock(BlogBlockType.PARAGRAPH, "ÖSYM takvimini kaçırmamak için 12. sınıfın baharında tercih takvimiğini okul rehber öğretmeninle birlikte işaretleyin. Staj Patikası’nda “Üniversiteye geçmek” hedefi, bu adımları sırayla listeler."),
            ),
        ),
        BlogPost(
            slug = "ilk-staj-mulakati-sorulari",
            title = "İlk staj mülakatında ne sorulur? 7 soru ve cevap ipuçları",
            description = "Çıraklık ve beceri eğitimi başvurularında en sık sorulan sorular; “kendini tanıt” cevabından güvenlik sorularına hazır cevap kalıpları.",
            date = "2026-03-05",
            category = "Başvuru & Mülakat",
            emoji = "💬",
            readMin = 5,
            blocks = listOf(
                BlogBlock(BlogBlockType.PARAGRAPH, "İşletme seni alırken yeteneğini değil, güvenilirliğini arar. Doğru cevap; kısa, dürüst ve örnekli olur. İşte en sık gelen 7 soru."),
                BlogBlock(BlogBlockType.HEADING, "Sorular ve ipuçları"),
                BlogBlock(BlogBlockType.LIST, "“Kendini tanıt.” — 3 cümle: adın, alanın, neden bu iş. Cv’ndeki en güçlü bir beceriyi ekle."),
                BlogBlock(BlogBlockType.LIST, "“Neden bu işletme?” — ilanındaki bir detayı geç: “Sizinle mesleği üretimde öğrenmek istiyorum.”"),
                BlogBlock(BlogBlockType.LIST, "“Bu alanda ne bildiğini nereden öğrendin?” — okul atölyesi, hobi, düzelttiğin cihaz; somut örnek ver."),
                BlogBlock(BlogBlockType.LIST, "“İş güvenliği nedir?” — kurallara uymak, uyarıyı ciddiye almak, soru sormaktan çekinmemek."),
                BlogBlock(BlogBlockType.LIST, "“Sabahta gecikirsen ne yaparsın?” — erken haber verir, sorumluluğu alırım; bahane aramam."),
                BlogBlock(BlogBlockType.LIST, "“Hangi haftalık programla çalışabilirsin?” — MESEM modelini net söyle; 4+1 ya da 3+2."),
                BlogBlock(BlogBlockType.LIST, "“Sormak istediğin şey var mı?” — Evet de: “Usta öğreticim kim olacak? İlk ay ne öğrenmemi beklersiniz?”"),
                BlogBlock(BlogBlockType.NOTE, "Altın kural: bilmediğini bilmemek yapmak yok. “Henüz bilmiyorum ama hemen öğrenirim” mülakatta en güçlü cevaplardan biridir."),
                BlogBlock(BlogBlockType.PARAGRAPH, "Alanına özel soruları Mülakat Soruları sayfamızdan çalış, sonra Mulakat Provası ile kronometreli pratik yap — kendi hızında, kimseye göstermeden."),
            ),
        ),
        BlogPost(
            slug = "universite-staji-nasil-bulunur",
            title = "Üniversitede staj nasıl bulunur? (Zorunlu + yaz stajı rehberi)",
            description = "MYO ve lisans öğrencileri için staj bulma rehberi: zorunlu staj günleri, SGK desteği, kariyer merkezi, üniversite CVsi farkları ve yaz stajı zamanlaması.",
            date = "2026-03-18",
            category = "Başvuru & Mülakat",
            emoji = "🎓",
            readMin = 6,
            blocks = listOf(
                BlogBlock(BlogBlockType.PARAGRAPH, "Üniversitede staj bulmak, mezuniyet sonrası ilk işi bulmak kadar önemlidir — çünkü ilk staj, ilk referanstır. MYO öğrencileri için 30 iş günü, lisans programlarında bölüme göre 40-60 iş günü zorunlu staj vardır ve bu günler diplomadan önce tamamlanmak zorundadır."),
                BlogBlock(BlogBlockType.HEADING, "Zorunlu staj ne zaman yapılır?"),
                BlogBlock(BlogBlockType.LIST, "MYO: genellikle 2. sınıf bahar döneminden sonra, 30 iş günü."),
                BlogBlock(BlogBlockType.LIST, "Lisans: fakülteye göre değişir — mühendislik fakültelerinde çoğunlukla 2. ve 3. sınıf yazlarında, toplam 40-60 iş günü."),
                BlogBlock(BlogBlockType.LIST, "Bazı bölümlerde yaz stajı ders kaydına bağlanır; staj formunu danışmanına başlamadan önce onaylatmayı unutma."),
                BlogBlock(BlogBlockType.HEADING, "Nereden aranır?"),
                BlogBlock(BlogBlockType.LIST, "Üniversitenin kariyer merkezi: firmalar doğrudan okulunuza staj ilanı gönderir — ilk adres burası olsun."),
                BlogBlock(BlogBlockType.LIST, "İlan platformları: alan/bölüm bazlı filtreleyebildiğin platformlar + LinkedIn profili güncel tutmak."),
                BlogBlock(BlogBlockType.LIST, "Hedef firma listesi yapıp sitelerindeki kariyer sayfalarından doğrudan başvurmak — en az beklenen ama en çok dönüş alınan yöntem."),
                BlogBlock(BlogBlockType.LIST, "Akademisyen ve mezun ağı: hocanın sektör bağlantısı, mezun toplulukları ve staj yapan üst sınıflar."),
                BlogBlock(BlogBlockType.NOTE, "Üniversite öğrencisi stajyerlerin SGK primleri Genç İstihdam Paketi kapsamında devlet tarafından karşılanır — firmaya stajyer maliyeti neredeyse sıfırdır. Başvuru ön yazında bunu nazikçe hatırlatabilirsin."),
                BlogBlock(BlogBlockType.HEADING, "Üniversite CVsi lise CVsinden farklıdır"),
                BlogBlock(BlogBlockType.LIST, "Projeler ve ders projeleri: yaptığın grup projelerini hedef rolle bağdaştırarak yaz."),
                BlogBlock(BlogBlockType.LIST, "Topluluklar ve organizasyonlar: liderlik göstergesidir, tek satır bile fark yaratır."),
                BlogBlock(BlogBlockType.LIST, "İngilizce seviyesi + sertifikalar (SQL, Excel, tasarım araçları vb.) ayrı satırda listelenir."),
                BlogBlock(BlogBlockType.HEADING, "Yaz stajı zamanlaması"),
                BlogBlock(BlogBlockType.PARAGRAPH, "Firmalar yaz stajı kontenjanlarını çoğunlukla Mart-Nisan aylarında açar; Nisan sonunda başvurmak geç sayılır. Şubat-Mart’ta CV’ni hazırla, Mart’ta toplu başvuruya çık."),
                BlogBlock(BlogBlockType.PARAGRAPH, "Stajyeri.net’te “Üniversite Zorunlu Stajı” ve “Üniversite Gönüllü / Yaz Stajı” filtreleriyle bölümüne uygun ilanları saniyeler içinde ayıklayabilirsin."),
            ),
        ),
        BlogPost(
            slug = "mesem-yas-siniri-ve-kayit-sartlari",
            title = "MESEM yaş sınırı ve kayıt şartları (2026)",
            description = "MESEM’e kaç yaşında girilir, üst yaş sınırı var mı, açık liseye geçenler başvurabilir mi? Kayıt şartlarını, gerekli belgeleri ve sık yapılan hataları anlattık.",
            date = "2026-11-19",
            category = "Yol Seçimi",
            emoji = "🎯",
            readMin = 5,
            blocks = listOf(
                BlogBlock(BlogBlockType.PARAGRAPH, "MESEM (Mesleki Eğitim Merkezi) hakkında en çok aranan soruların başında yaş şartı geliyor. Kısa cevap: MESEM’de üst yaş sınırı yok; alt sınır ise kanunla belirlenmiş durumda. Aşağıda kimlerin başvurabildiğini ve kayıt için ne gerektiğini adım adım açıkladık."),
                BlogBlock(BlogBlockType.HEADING, "MESEM’de yaş sınırı var mı?"),
                BlogBlock(BlogBlockType.PARAGRAPH, "3308 sayılı Meslekî Eğitim Kanunu’na göre çırak olarak çalıştırılacak öğrencinin 14 yaşını doldurmuş olması gerekir. Üst yaş sınırı ise yoktur: 20 yaşında da 40 yaşında da MESEM’e kayıt olup meslek öğrenebilirsin."),
                BlogBlock(BlogBlockType.NOTE, "Bu yüzden “MESEM’e geç kaldım mı?” sorusunun cevabı hayır. Liseyi yarıda bırakan, açık liseye geçen veya yıllar sonra meslek değiştirmek isteyen yetişkinler için MESEM açık bir kapı."),
                BlogBlock(BlogBlockType.HEADING, "Kimler MESEM’e başvurabilir?"),
                BlogBlock(BlogBlockType.LIST, "8. sınıfı bitiren ve liseye MESEM’de devam etmek isteyen öğrenciler."),
                BlogBlock(BlogBlockType.LIST, "Meslek lisesinde okurken alanını değiştirmek veya işletmede daha fazla zaman geçirmek isteyenler (nakil)."),
                BlogBlock(BlogBlockType.LIST, "Açık öğretim lisesine geçip aynı zamanda çıraklık yapmak isteyenler."),
                BlogBlock(BlogBlockType.LIST, "Hiç lise bitirmemiş, meslek edinmek isteyen yetişkinler."),
                BlogBlock(BlogBlockType.HEADING, "MESEM kayıt şartları: gerekli belgeler"),
                BlogBlock(BlogBlockType.LIST, "Kimlik kartı ve fotokopisi."),
                BlogBlock(BlogBlockType.LIST, "Öğrenim belgesi veya diploma (8. sınıf mezuniyeti)."),
                BlogBlock(BlogBlockType.LIST, "18 yaş altı için veli/vasi muvafakati."),
                BlogBlock(BlogBlockType.LIST, "Nakil veya açık lise geçişi varsa ilgili dilekçe ve kayıt bilgisi."),
                BlogBlock(BlogBlockType.HEADING, "Kayıt nereye yapılır, ne zaman?"),
                BlogBlock(BlogBlockType.PARAGRAPH, "Başvuru, ikamet ettiğin ilçedeki Mesleki Eğitim Merkezi müdürlüğüne yapılır. Eğitim yılı boyunca, kontenjan bulundukça kayıt alınabilir; yani “sadece eylülde kayıt var” diye bir kural yok. Yine de kontenjanların erken dolduğu popüler alanlarda (bilişim, elektrik, motorlu araçlar) eylül-ekim aylarını beklememek avantaj sağlar."),
                BlogBlock(BlogBlockType.HEADING, "En sık yapılan 3 hata"),
                BlogBlock(BlogBlockType.LIST, "İşletme ayarlamadan MESEM’e gitmek: kayıt için usta öğretici bulunan bir işletmeyle eşleşmen gerekir."),
                BlogBlock(BlogBlockType.LIST, "Alanı rastgele seçmek: 4 yıl aynı işi yapacaksın; alan rehberlerini okumadan karar verme."),
                BlogBlock(BlogBlockType.LIST, "Ücret hakkını bilmemek: çırakta en az %30, kalfada %50 — bunlar pazarlık değil, kanuni tabandır."),
                BlogBlock(BlogBlockType.PARAGRAPH, "Alan seçiminde kararsızsan 6 soruluk Alan Seçim Testi’ni çöz; ardından MESEM rehberindeki 41 alan listesinden günlük iş akışlarını karşılaştır."),
            ),
        ),
        BlogPost(
            slug = "mesem-staj-yeri-nasil-bulunur",
            title = "MESEM staj yeri nasıl bulunur? İşletme bulma rehberi",
            description = "MESEM’e kayıt için usta öğretici bulunan bir işletme şart. Staj yerini nerede arayacağını, işletmeye nasıl ulaşacağını ve başvuruda fark yaratacak adımları anlattık.",
            date = "2026-11-19",
            category = "Başvuru & Mülakat",
            emoji = "🏢",
            readMin = 5,
            blocks = listOf(
                BlogBlock(BlogBlockType.PARAGRAPH, "MESEM’e kayıt olmak tek başına yeterli değil: eğitimini sürdüreceğin, usta öğretici bulunan bir işletmeyle eşleşmen gerekiyor. Çoğu öğrenci bu adımda takılıyor. İyi haber: doğru sırayla ilerlersen bu süreç birkaç günde çözülür."),
                BlogBlock(BlogBlockType.HEADING, "1. Alanını netleştir, sonra işletme ara"),
                BlogBlock(BlogBlockType.PARAGRAPH, "İşletme aramadan önce hangi alanda eğitim alacağını belirle. Çünkü bir işletme yalnızca kendi faaliyet alanında çırak yetiştirebilir; muhasebe alanındaki öğrenciyi mobilya atölyesi kabul edemez. Alan seçimini netleştirmek, boşa giden ziyaretleri önler."),
                BlogBlock(BlogBlockType.HEADING, "2. İlanları filtreleyerek başla"),
                BlogBlock(BlogBlockType.PARAGRAPH, "Stajyeri.net’te ilanları şehir, ilçe, meslek alanı ve staj modeline göre filtreleyebilirsin. “MESEM (4 gün işletme + 1 gün okul)” filtresi, doğrudan çıraklık ilanlarını gösterir. İşletme profillerinde usta öğretici bilgisi ve Güvenli İşyeri rozeti yer alır — önceliği doğrulanmış işletmelere ver."),
                BlogBlock(BlogBlockType.NOTE, "Başvururken tek tıkla gönderilen başvuru formunu kullan; ön yazını kısa tut. İşletmelerin çoğu 3-4 satırlık, neden bu alanı seçtiğini anlatan mesajlara dönüş yapıyor."),
                BlogBlock(BlogBlockType.HEADING, "3. Kapıyı çalmaktan çekinme"),
                BlogBlock(BlogBlockType.LIST, "Mahallendeki atölye, servis ve dükkânlara doğrudan uğra: MESEM çıraklığı için en yaygın işe alım yöntemi hâlâ budur."),
                BlogBlock(BlogBlockType.LIST, "Okulunun MESEM koordinatörlüğüne sor: işletme anlaşmaları ve stajyer talepleri genelde orada birikir."),
                BlogBlock(BlogBlockType.LIST, "Meslek odaları ve esnaf odalarına danış: üyelerine çırak ihtiyacı için çağrı yaparlar."),
                BlogBlock(BlogBlockType.HEADING, "4. Görüşmede ne sorulur, ne sormalısın?"),
                BlogBlock(BlogBlockType.PARAGRAPH, "İşletme genellikle devam durumunu, alan ilgisini ve çalışma saatlerine uyumunu sorar. Sen de şunları netleştir: usta öğretici var mı, hangi işlerde görev alacaksın, servis/yemek desteği var mı, ücret kanuni tabanın üzerinde mi?"),
                BlogBlock(BlogBlockType.HEADING, "5. Sözleşme ve veli onayı"),
                BlogBlock(BlogBlockType.PARAGRAPH, "Anlaşma sağlandığında eğitim sözleşmesi imzalanır; 18 yaş altı öğrencilerde veli muvafakati alınır. Stajyeri.net’te bu adım dijital yürür: veliye onay bağlantısı gönderilir, onay kaydı sisteme işlenir."),
                BlogBlock(BlogBlockType.PARAGRAPH, "Hazır mısın? Bulunduğun şehirdeki MESEM ilanlarını incele, CV’ni dakikalar içinde oluştur ve başvuruna başla."),
            ),
        ),
    )

    val categories: List<BlogCategory> = listOf(
        BlogCategory(name = "Ücret & Haklar", description = "Ücret tabloları ile haklar"),
        BlogCategory(name = "Belgeler & Sınavlar", description = "Belge ve sınav rehberleri"),
        BlogCategory(name = "Yol Seçimi", description = "MESEM mi, meslek lisesi mi?"),
        BlogCategory(name = "Girişimcilik", description = "İşyeri açma ve girişim"),
        BlogCategory(name = "Eğitim Yolu", description = "Üniversiteye geçiş"),
        BlogCategory(name = "Başvuru & Mülakat", description = "Ön yazı, CV ve mülakat"),
    )

    private val bySlug: Map<String, BlogPost> = posts.associateBy { it.slug }

    val totalReadMinutes: Int = posts.sumOf { it.readMin }

    fun getPostBySlug(slug: String): BlogPost? = bySlug[slug]

    /** Yazının yayın tarihini tr-TR biçiminde döndürür. */
    fun formatBlogDate(iso: String): String = LocalDate.parse(iso).format(
        DateTimeFormatter.ofPattern("d MMMM yyyy", Locale("tr", "TR")),
    )
}
