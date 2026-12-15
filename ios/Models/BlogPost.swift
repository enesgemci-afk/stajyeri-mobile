//
//  BlogPost.swift
//  Stajyeri
//
//  Kariyer Blogu içerik kütüphanesi — 9 yazı, p/h2/li/note blokları.
//  Web kaynağı: lib/blogYazilari.ts.
//

import Foundation

enum BlogBlockKind: String, Hashable {
    case paragraph = "p"
    case heading = "h2"
    case listItem = "li"
    case note = "note"
}

struct BlogContentBlock: Identifiable, Hashable {
    let type: BlogBlockKind
    let text: String

    var id: String { type.rawValue + "-" + text }
}

struct BlogPostItem: Identifiable, Hashable {
    let slug: String
    let title: String
    let description: String
    let date: String
    let category: String
    let emoji: String
    let readMin: Int
    let blocks: [BlogContentBlock]

    var id: String { slug }
}

struct BlogCategoryItem: Identifiable, Hashable {
    let name: String
    let icon: String
    let description: String

    var id: String { name }
}

enum BlogContent {

    static let posts: [BlogPostItem] = [
        BlogPostItem(
            slug: "imep-maasi-ne-kadar",
            title: "İMEP maaşı ne kadar? Çırak ve kalfa ücretleri (2026)",
            description: "İşletmelerde Mesleki Eğitim Programı kapsamında çırak öğrenci ne kadar kazanır? %30 ve %50 kurallarını, SGK ve devlet desteğini sade dille anlattık.",
            date: "2026-01-15",
            category: "Ücret & Haklar",
            emoji: "💰",
            readMin: 4,
            blocks: [
                BlogContentBlock(type: .paragraph, text: "MESEM’de okurken çalışırken maaş alırsın — bu bir iyilik değil, kanuni hakkın. 3308 sayılı Meslekî Eğitim Kanunu ve İMEP (İşletmelerde Mesleki Eğitim Programı) kapsamında alacağın asgari tutarlar bellidir."),
                BlogContentBlock(type: .heading, text: "Çıraklık (9-11. sınıf): asgari ücretin en az %30’u"),
                BlogContentBlock(type: .paragraph, text: "Haftada 4 gün işletmede çalışıp 1 gün okula giden çırak öğrenciler, net asgari ücretin en az %30’unu alır. İşletme daha yüksek ödeyebilir; altına inemez."),
                BlogContentBlock(type: .heading, text: "Kalfa eğitimi (12. sınıf): en az %50"),
                BlogContentBlock(type: .paragraph, text: "12. sınıfta kalfa eğitimine geçtiğinde taban oranın %50’ye yükselir. Yani aynı işletmede sınıf atladıkça cebine giren para belirgin biçimde artar."),
                BlogContentBlock(type: .heading, text: "Devlet desteği: senin ücretini düşürmüyor"),
                BlogContentBlock(type: .note, text: "İMEP kapsamında işletme, çırak öğrenci başına brüt asgari ücretin %30’u tutarında destek alır; SGK primleri Hazine tarafından karşılanır. Yani işverenin maliyeti azalır, senin ücretin değişmez."),
                BlogContentBlock(type: .listItem, text: "İş kazası ve meslek hastalıkları sigortan zorunludur — primini devlet öder."),
                BlogContentBlock(type: .listItem, text: "Ücret ay sonunda, eğitim sözleşmen uyarınca işletmece ödenir."),
                BlogContentBlock(type: .paragraph, text: "Güncel tutarları hesaplamak için sitemizdeki staj ücretleri sayfasındaki anlık hesaplayıcıyı kullan; rakamlar asgari ücret güncellemeleriyle birlikte değişir.")
            ]
        ),
        BlogPostItem(
            slug: "kalfalik-belgesi-nasil-alinir",
            title: "Kalfalık belgesi nasıl alınır? Adım adım rehber",
            description: "Kalfalık belgesi mesleği tek başına yapma yetkisi verir. Başvuru şartları, sınav süreci ve belgeyle gelen hakları adım adım anlattık.",
            date: "2026-01-22",
            category: "Belgeler & Sınavlar",
            emoji: "⚙️",
            readMin: 5,
            blocks: [
                BlogContentBlock(type: .paragraph, text: "Kalfalık belgesi, bir mesleği tek başına yapabileceğini resmî olarak belgeleyen yetki belgesidir. İşe alımda, maaş pazarlığında ve ileride usta belgesi yolunda en güçlü belgendir."),
                BlogContentBlock(type: .heading, text: "Kimler girebilir?"),
                BlogContentBlock(type: .listItem, text: "MESEM’de 12. sınıf kalfa eğitimindeki öğrenciler (eğitim tamamlanınca sınav hakkı doğar)."),
                BlogContentBlock(type: .listItem, text: "Meslek lisesi mezunları, alanıyla ilgili çalışarak da kalfalık sınavına hazırlanabilir."),
                BlogContentBlock(type: .heading, text: "Süreç nasıl işler?"),
                BlogContentBlock(type: .listItem, text: "1) Okulundaki mesleki eğitim birimine kayıt yaptır — sınav başvurusu okul üzerinden yürür."),
                BlogContentBlock(type: .listItem, text: "2) Teorik modüllerini tamamla; eksik derslerin varsa tamamlama eğitimine katıl."),
                BlogContentBlock(type: .listItem, text: "3) Pratikini usta öğreticinle tekrar et: sınavda hem teori hem beceri ölçülür."),
                BlogContentBlock(type: .note, text: "Kalfalık belgesi yurt genelinde geçerlidir ve kalfalıktan sonra 3 yıl çalışma + ustalık eğitimi ile ustalık sınavına giriş hakkı kazandırır."),
                BlogContentBlock(type: .paragraph, text: "Sınava hazırlanırken alanındaki ders listesini Meslek Rehberi sayfamızdan kontrol edebilirsin; her alanın temel modülleri orada listelenir.")
            ]
        ),
        BlogPostItem(
            slug: "mesem-mi-meslek-lisesi-mi",
            title: "MESEM mi meslek lisesi mi? Hangisi sana uygun?",
            description: "8. sınıf sonrası iki güçlü yol: MESEM’in 4+1 modeli mi, meslek lisesinin 3+2 modeli mi? Farkları, ücret haklarını ve üniversite yollarını karşılaştırdık.",
            date: "2026-02-03",
            category: "Yol Seçimi",
            emoji: "🧭",
            readMin: 6,
            blocks: [
                BlogContentBlock(type: .paragraph, text: "İki model de 3308 güvencesinde, ikisinde de maaşlı ve sigortalı çalışıyorsun. Fark; zaman bölenişinde, ödeme tabanında ve okul ritminde."),
                BlogContentBlock(type: .heading, text: "MESEM: 4 gün işletme + 1 gün okul"),
                BlogContentBlock(type: .listItem, text: "9. sınıftan itibaren yılın 12 ayı işletmedesin; okul 1 gün."),
                BlogContentBlock(type: .listItem, text: "Çıraklıkta net asgari ücretin en az %30’u; 12. sınıf kalfa eğitiminde %50."),
                BlogContentBlock(type: .listItem, text: "İş yapmayı, atölyeyi, sahayı seviyorsan en hızlı gerçek deneyim bu modelde."),
                BlogContentBlock(type: .heading, text: "Meslek lisesi (MTAL): 3 gün işletme + 2 gün okul"),
                BlogContentBlock(type: .listItem, text: "12. sınıfta beceri eğitimine geçersin; ücret tabanı net asgari ücretin en az %30’u."),
                BlogContentBlock(type: .listItem, text: "SGK primini devlet karşılar; okul-gün sayısı daha fazla, ders ritmi güçlüdür."),
                BlogContentBlock(type: .listItem, text: "Mezuniyet sonrası MYO’lara ayrılmış kontenjanlardan yararlanabilirsin."),
                BlogContentBlock(type: .heading, text: "Karar için 3 soru"),
                BlogContentBlock(type: .note, text: "1) Ellerinle mi yoksa ekranda mı çalışmak istiyorsun? 2) Hangi sektörde iş bulma potansiyeli yüksek? 3) Ailen hangi modelin günlük ritmini daha uygun görüyor? Bu üçünü birlikte düşün, rehber öğretmeninle netleştir."),
                BlogContentBlock(type: .paragraph, text: "Kararsızsan 6 soruluk Alan Seçim Testimizi çöz, sonra Staj Patikası ile iki yolun da haritasını çıkarabilirsin. Kimseyi etiketlemiyoruz — sadece seçimini netleştiriyoruz.")
            ]
        ),
        BlogPostItem(
            slug: "usta-belgesi-ile-isyeri-acma",
            title: "Usta belgesi ile kendi işyerini açmak: bilmen gerekenler",
            description: "Usta belgesi bazı mesleklerde işyeri açma şartı. Ruhsat, esnaf odası, vergi kaydı ve çırak alarak devlet desteğinden yararlanma yollarını anlattık.",
            date: "2026-02-14",
            category: "Girişimcilik",
            emoji: "🏪",
            readMin: 5,
            blocks: [
                BlogContentBlock(type: .paragraph, text: "Kendi işinin patronu olmak çoğu teknisyenin ve zanaatkârın hayali. İlk durak: ustalık belgesi. Kimi mesleklerde kalfalıktan sonra 3 yıl çalışma + ustalık eğitimiyle sınavı geçmek şart; bazı mesleklerde belge işyeri açmanın yasal ön koşuludur."),
                BlogContentBlock(type: .heading, text: "Yol haritası"),
                BlogContentBlock(type: .listItem, text: "Kalfalık belgesini al → 3 yıl mesleğinde çalış (çalışma kaydın biriksin)."),
                BlogContentBlock(type: .listItem, text: "Ustalık eğitimini tamamla ve ustalık sınavına gir."),
                BlogContentBlock(type: .listItem, text: "Belge elinde: vergi kaydı + esnaf odası tescili + işyeri açma ve çalışma ruhsatı."),
                BlogContentBlock(type: .heading, text: "Belge seni güçlendirir"),
                BlogContentBlock(type: .note, text: "Ustalık belgesi yurt genelinde geçerlidir; bazı mesleklerde işyeri açma şartıdır ve usta öğreticilik eğitimine giriş sağlar. Yani sadece kendi işin için değil, öğrenci eğiterek İMEP desteği almak için de kapı açar."),
                BlogContentBlock(type: .listItem, text: "Çırak kabul edersen işletme başına devlet desteği alırsın — detaylar Teşvik Rehberi sayfamızda."),
                BlogContentBlock(type: .listItem, text: "Halk eğitim merkezlerinin girişimcilik ve işletme yönetimi kursları maliyetleri düşürür."),
                BlogContentBlock(type: .paragraph, text: "Staj Patikası aracımızda “Kendi işyerimi açmak” hedefini seçersen tüm bu aşamalar kişisel haritan olarak listelenir.")
            ]
        ),
        BlogPostItem(
            slug: "meslek-lisesi-mezunu-universiteye-gecis",
            title: "Meslek lisesi / kalfa mezunu üniversiteye nasıl geçer?",
            description: "MYO’larda ayrılmış kontenjanlar, açık öğretim lisans yolu ve alan-uyum avantajları: mezuniyet sonrası üniversite seçeneklerini derledik.",
            date: "2026-02-25",
            category: "Eğitim Yolu",
            emoji: "🎓",
            readMin: 4,
            blocks: [
                BlogContentBlock(type: .paragraph, text: "Mesleki eğitimden üniversiteye geçiş kapanmış bir kapı değil; tam tersine ayrıcalıklı bir yol. Diploma + alan deneyimi ikilisi, hem kontenjan hem iş güvencesi açısından avantaj sağlar."),
                BlogContentBlock(type: .heading, text: "1) Önlisans (MYO) — ayrılmış kontenjanlar"),
                BlogContentBlock(type: .listItem, text: "Meslek liseleri ve alanlarıyla uyumlu bölümler için ÖSYM tercih döneminde ayrılmış kontenjanlar bulunur."),
                BlogContentBlock(type: .listItem, text: "Alanınla uyumlu bölümü seçmek hem şansını artırır hem ders muafiyeti getirebilir."),
                BlogContentBlock(type: .heading, text: "2) Açık öğretim ile lisans"),
                BlogContentBlock(type: .listItem, text: "Çalışırken devam etmek isteyenler için AÖF/AÖL programları uygun ritim sunar."),
                BlogContentBlock(type: .listItem, text: "Kalfalık belgen ve işletme deneyimin CV’nde güçlü referans olur."),
                BlogContentBlock(type: .note, text: "MESEM’de kalfa belgesi alan öğrenci, mezuniyetiyle birlikte hem iş gücünde hem üniversite tercihinde iki kapıyı da açık tutar."),
                BlogContentBlock(type: .heading, text: "Tercih zamanlaması"),
                BlogContentBlock(type: .paragraph, text: "ÖSYM takvimini kaçırmamak için 12. sınıfın baharında tercih takvimiğini okul rehber öğretmeninle birlikte işaretleyin. Staj Patikası’nda “Üniversiteye geçmek” hedefi, bu adımları sırayla listeler.")
            ]
        ),
        BlogPostItem(
            slug: "ilk-staj-mulakati-sorulari",
            title: "İlk staj mülakatında ne sorulur? 7 soru ve cevap ipuçları",
            description: "Çıraklık ve beceri eğitimi başvurularında en sık sorulan sorular; “kendini tanıt” cevabından güvenlik sorularına hazır cevap kalıpları.",
            date: "2026-03-05",
            category: "Başvuru & Mülakat",
            emoji: "💬",
            readMin: 5,
            blocks: [
                BlogContentBlock(type: .paragraph, text: "İşletme seni alırken yeteneğini değil, güvenilirliğini arar. Doğru cevap; kısa, dürüst ve örnekli olur. İşte en sık gelen 7 soru."),
                BlogContentBlock(type: .heading, text: "Sorular ve ipuçları"),
                BlogContentBlock(type: .listItem, text: "“Kendini tanıt.” — 3 cümle: adın, alanın, neden bu iş. Cv’ndeki en güçlü bir beceriyi ekle."),
                BlogContentBlock(type: .listItem, text: "“Neden bu işletme?” — ilanındaki bir detayı geç: “Sizinle mesleği üretimde öğrenmek istiyorum.”"),
                BlogContentBlock(type: .listItem, text: "“Bu alanda ne bildiğini nereden öğrendin?” — okul atölyesi, hobi, düzelttiğin cihaz; somut örnek ver."),
                BlogContentBlock(type: .listItem, text: "“İş güvenliği nedir?” — kurallara uymak, uyarıyı ciddiye almak, soru sormaktan çekinmemek."),
                BlogContentBlock(type: .listItem, text: "“Sabahta gecikirsen ne yaparsın?” — erken haber verir, sorumluluğu alırım; bahane aramam."),
                BlogContentBlock(type: .listItem, text: "“Hangi haftalık programla çalışabilirsin?” — MESEM modelini net söyle; 4+1 ya da 3+2."),
                BlogContentBlock(type: .listItem, text: "“Sormak istediğin şey var mı?” — Evet de: “Usta öğreticim kim olacak? İlk ay ne öğrenmemi beklersiniz?”"),
                BlogContentBlock(type: .note, text: "Altın kural: bilmediğini bilmemek yapmak yok. “Henüz bilmiyorum ama hemen öğrenirim” mülakatta en güçlü cevaplardan biridir."),
                BlogContentBlock(type: .paragraph, text: "Alanına özel soruları Mülakat Soruları sayfamızdan çalış, sonra Mulakat Provası ile kronometreli pratik yap — kendi hızında, kimseye göstermeden.")
            ]
        ),
        BlogPostItem(
            slug: "universite-staji-nasil-bulunur",
            title: "Üniversitede staj nasıl bulunur? (Zorunlu + yaz stajı rehberi)",
            description: "MYO ve lisans öğrencileri için staj bulma rehberi: zorunlu staj günleri, SGK desteği, kariyer merkezi, üniversite CVsi farkları ve yaz stajı zamanlaması.",
            date: "2026-03-18",
            category: "Başvuru & Mülakat",
            emoji: "🎓",
            readMin: 6,
            blocks: [
                BlogContentBlock(type: .paragraph, text: "Üniversitede staj bulmak, mezuniyet sonrası ilk işi bulmak kadar önemlidir — çünkü ilk staj, ilk referanstır. MYO öğrencileri için 30 iş günü, lisans programlarında bölüme göre 40-60 iş günü zorunlu staj vardır ve bu günler diplomadan önce tamamlanmak zorundadır."),
                BlogContentBlock(type: .heading, text: "Zorunlu staj ne zaman yapılır?"),
                BlogContentBlock(type: .listItem, text: "MYO: genellikle 2. sınıf bahar döneminden sonra, 30 iş günü."),
                BlogContentBlock(type: .listItem, text: "Lisans: fakülteye göre değişir — mühendislik fakültelerinde çoğunlukla 2. ve 3. sınıf yazlarında, toplam 40-60 iş günü."),
                BlogContentBlock(type: .listItem, text: "Bazı bölümlerde yaz stajı ders kaydına bağlanır; staj formunu danışmanına başlamadan önce onaylatmayı unutma."),
                BlogContentBlock(type: .heading, text: "Nereden aranır?"),
                BlogContentBlock(type: .listItem, text: "Üniversitenin kariyer merkezi: firmalar doğrudan okulunuza staj ilanı gönderir — ilk adres burası olsun."),
                BlogContentBlock(type: .listItem, text: "İlan platformları: alan/bölüm bazlı filtreleyebildiğin platformlar + LinkedIn profili güncel tutmak."),
                BlogContentBlock(type: .listItem, text: "Hedef firma listesi yapıp sitelerindeki kariyer sayfalarından doğrudan başvurmak — en az beklenen ama en çok dönüş alınan yöntem."),
                BlogContentBlock(type: .listItem, text: "Akademisyen ve mezun ağı: hocanın sektör bağlantısı, mezun toplulukları ve staj yapan üst sınıflar."),
                BlogContentBlock(type: .note, text: "Üniversite öğrencisi stajyerlerin SGK primleri Genç İstihdam Paketi kapsamında devlet tarafından karşılanır — firmaya stajyer maliyeti neredeyse sıfırdır. Başvuru ön yazında bunu nazikçe hatırlatabilirsin."),
                BlogContentBlock(type: .heading, text: "Üniversite CVsi lise CVsinden farklıdır"),
                BlogContentBlock(type: .listItem, text: "Projeler ve ders projeleri: yaptığın grup projelerini hedef rolle bağdaştırarak yaz."),
                BlogContentBlock(type: .listItem, text: "Topluluklar ve organizasyonlar: liderlik göstergesidir, tek satır bile fark yaratır."),
                BlogContentBlock(type: .listItem, text: "İngilizce seviyesi + sertifikalar (SQL, Excel, tasarım araçları vb.) ayrı satırda listelenir."),
                BlogContentBlock(type: .heading, text: "Yaz stajı zamanlaması"),
                BlogContentBlock(type: .paragraph, text: "Firmalar yaz stajı kontenjanlarını çoğunlukla Mart-Nisan aylarında açar; Nisan sonunda başvurmak geç sayılır. Şubat-Mart’ta CV’ni hazırla, Mart’ta toplu başvuruya çık."),
                BlogContentBlock(type: .paragraph, text: "Stajyeri.net’te “Üniversite Zorunlu Stajı” ve “Üniversite Gönüllü / Yaz Stajı” filtreleriyle bölümüne uygun ilanları saniyeler içinde ayıklayabilirsin.")
            ]
        ),
        BlogPostItem(
            slug: "mesem-yas-siniri-ve-kayit-sartlari",
            title: "MESEM yaş sınırı ve kayıt şartları (2026)",
            description: "MESEM’e kaç yaşında girilir, üst yaş sınırı var mı, açık liseye geçenler başvurabilir mi? Kayıt şartlarını, gerekli belgeleri ve sık yapılan hataları anlattık.",
            date: "2026-11-19",
            category: "Yol Seçimi",
            emoji: "🎯",
            readMin: 5,
            blocks: [
                BlogContentBlock(type: .paragraph, text: "MESEM (Mesleki Eğitim Merkezi) hakkında en çok aranan soruların başında yaş şartı geliyor. Kısa cevap: MESEM’de üst yaş sınırı yok; alt sınır ise kanunla belirlenmiş durumda. Aşağıda kimlerin başvurabildiğini ve kayıt için ne gerektiğini adım adım açıkladık."),
                BlogContentBlock(type: .heading, text: "MESEM’de yaş sınırı var mı?"),
                BlogContentBlock(type: .paragraph, text: "3308 sayılı Meslekî Eğitim Kanunu’na göre çırak olarak çalıştırılacak öğrencinin 14 yaşını doldurmuş olması gerekir. Üst yaş sınırı ise yoktur: 20 yaşında da 40 yaşında da MESEM’e kayıt olup meslek öğrenebilirsin."),
                BlogContentBlock(type: .note, text: "Bu yüzden “MESEM’e geç kaldım mı?” sorusunun cevabı hayır. Liseyi yarıda bırakan, açık liseye geçen veya yıllar sonra meslek değiştirmek isteyen yetişkinler için MESEM açık bir kapı."),
                BlogContentBlock(type: .heading, text: "Kimler MESEM’e başvurabilir?"),
                BlogContentBlock(type: .listItem, text: "8. sınıfı bitiren ve liseye MESEM’de devam etmek isteyen öğrenciler."),
                BlogContentBlock(type: .listItem, text: "Meslek lisesinde okurken alanını değiştirmek veya işletmede daha fazla zaman geçirmek isteyenler (nakil)."),
                BlogContentBlock(type: .listItem, text: "Açık öğretim lisesine geçip aynı zamanda çıraklık yapmak isteyenler."),
                BlogContentBlock(type: .listItem, text: "Hiç lise bitirmemiş, meslek edinmek isteyen yetişkinler."),
                BlogContentBlock(type: .heading, text: "MESEM kayıt şartları: gerekli belgeler"),
                BlogContentBlock(type: .listItem, text: "Kimlik kartı ve fotokopisi."),
                BlogContentBlock(type: .listItem, text: "Öğrenim belgesi veya diploma (8. sınıf mezuniyeti)."),
                BlogContentBlock(type: .listItem, text: "18 yaş altı için veli/vasi muvafakati."),
                BlogContentBlock(type: .listItem, text: "Nakil veya açık lise geçişi varsa ilgili dilekçe ve kayıt bilgisi."),
                BlogContentBlock(type: .heading, text: "Kayıt nereye yapılır, ne zaman?"),
                BlogContentBlock(type: .paragraph, text: "Başvuru, ikamet ettiğin ilçedeki Mesleki Eğitim Merkezi müdürlüğüne yapılır. Eğitim yılı boyunca, kontenjan bulundukça kayıt alınabilir; yani “sadece eylülde kayıt var” diye bir kural yok. Yine de kontenjanların erken dolduğu popüler alanlarda (bilişim, elektrik, motorlu araçlar) eylül-ekim aylarını beklememek avantaj sağlar."),
                BlogContentBlock(type: .heading, text: "En sık yapılan 3 hata"),
                BlogContentBlock(type: .listItem, text: "İşletme ayarlamadan MESEM’e gitmek: kayıt için usta öğretici bulunan bir işletmeyle eşleşmen gerekir."),
                BlogContentBlock(type: .listItem, text: "Alanı rastgele seçmek: 4 yıl aynı işi yapacaksın; alan rehberlerini okumadan karar verme."),
                BlogContentBlock(type: .listItem, text: "Ücret hakkını bilmemek: çırakta en az %30, kalfada %50 — bunlar pazarlık değil, kanuni tabandır."),
                BlogContentBlock(type: .paragraph, text: "Alan seçiminde kararsızsan 6 soruluk Alan Seçim Testi’ni çöz; ardından MESEM rehberindeki 41 alan listesinden günlük iş akışlarını karşılaştır.")
            ]
        ),
        BlogPostItem(
            slug: "mesem-staj-yeri-nasil-bulunur",
            title: "MESEM staj yeri nasıl bulunur? İşletme bulma rehberi",
            description: "MESEM’e kayıt için usta öğretici bulunan bir işletme şart. Staj yerini nerede arayacağını, işletmeye nasıl ulaşacağını ve başvuruda fark yaratacak adımları anlattık.",
            date: "2026-11-19",
            category: "Başvuru & Mülakat",
            emoji: "🏢",
            readMin: 5,
            blocks: [
                BlogContentBlock(type: .paragraph, text: "MESEM’e kayıt olmak tek başına yeterli değil: eğitimini sürdüreceğin, usta öğretici bulunan bir işletmeyle eşleşmen gerekiyor. Çoğu öğrenci bu adımda takılıyor. İyi haber: doğru sırayla ilerlersen bu süreç birkaç günde çözülür."),
                BlogContentBlock(type: .heading, text: "1. Alanını netleştir, sonra işletme ara"),
                BlogContentBlock(type: .paragraph, text: "İşletme aramadan önce hangi alanda eğitim alacağını belirle. Çünkü bir işletme yalnızca kendi faaliyet alanında çırak yetiştirebilir; muhasebe alanındaki öğrenciyi mobilya atölyesi kabul edemez. Alan seçimini netleştirmek, boşa giden ziyaretleri önler."),
                BlogContentBlock(type: .heading, text: "2. İlanları filtreleyerek başla"),
                BlogContentBlock(type: .paragraph, text: "Stajyeri.net’te ilanları şehir, ilçe, meslek alanı ve staj modeline göre filtreleyebilirsin. “MESEM (4 gün işletme + 1 gün okul)” filtresi, doğrudan çıraklık ilanlarını gösterir. İşletme profillerinde usta öğretici bilgisi ve Güvenli İşyeri rozeti yer alır — önceliği doğrulanmış işletmelere ver."),
                BlogContentBlock(type: .note, text: "Başvururken tek tıkla gönderilen başvuru formunu kullan; ön yazını kısa tut. İşletmelerin çoğu 3-4 satırlık, neden bu alanı seçtiğini anlatan mesajlara dönüş yapıyor."),
                BlogContentBlock(type: .heading, text: "3. Kapıyı çalmaktan çekinme"),
                BlogContentBlock(type: .listItem, text: "Mahallendeki atölye, servis ve dükkânlara doğrudan uğra: MESEM çıraklığı için en yaygın işe alım yöntemi hâlâ budur."),
                BlogContentBlock(type: .listItem, text: "Okulunun MESEM koordinatörlüğüne sor: işletme anlaşmaları ve stajyer talepleri genelde orada birikir."),
                BlogContentBlock(type: .listItem, text: "Meslek odaları ve esnaf odalarına danış: üyelerine çırak ihtiyacı için çağrı yaparlar."),
                BlogContentBlock(type: .heading, text: "4. Görüşmede ne sorulur, ne sormalısın?"),
                BlogContentBlock(type: .paragraph, text: "İşletme genellikle devam durumunu, alan ilgisini ve çalışma saatlerine uyumunu sorar. Sen de şunları netleştir: usta öğretici var mı, hangi işlerde görev alacaksın, servis/yemek desteği var mı, ücret kanuni tabanın üzerinde mi?"),
                BlogContentBlock(type: .heading, text: "5. Sözleşme ve veli onayı"),
                BlogContentBlock(type: .paragraph, text: "Anlaşma sağlandığında eğitim sözleşmesi imzalanır; 18 yaş altı öğrencilerde veli muvafakati alınır. Stajyeri.net’te bu adım dijital yürür: veliye onay bağlantısı gönderilir, onay kaydı sisteme işlenir."),
                BlogContentBlock(type: .paragraph, text: "Hazır mısın? Bulunduğun şehirdeki MESEM ilanlarını incele, CV’ni dakikalar içinde oluştur ve başvuruna başla.")
            ]
        )
    ]

    static let categories: [BlogCategoryItem] = [
        BlogCategoryItem(name: "Ücret & Haklar",
                         icon: "wallet.pass.fill",
                         description: "Ücret tabloları ile haklar"),
        BlogCategoryItem(name: "Belgeler & Sınavlar",
                         icon: "award.fill",
                         description: "Belge ve sınav rehberleri"),
        BlogCategoryItem(name: "Yol Seçimi",
                         icon: "compass.fill",
                         description: "MESEM mi, meslek lisesi mi?"),
        BlogCategoryItem(name: "Girişimcilik",
                         icon: "store.fill",
                         description: "İşyeri açma ve girişim"),
        BlogCategoryItem(name: "Eğitim Yolu",
                         icon: "graduationcap.fill",
                         description: "Üniversiteye geçiş"),
        BlogCategoryItem(name: "Başvuru & Mülakat",
                         icon: "message.bubble.fill",
                         description: "Ön yazı, CV ve mülakat")
    ]

    static func post(for slug: String) -> BlogPostItem? {
        posts.first { $0.slug == slug }
    }

    static func relatedPosts(to post: BlogPostItem, limit: Int = 2) -> [BlogPostItem] {
        posts.filter { $0.slug != post.slug }.prefix(limit).map { $0 }
    }

    /// Yazının yayın tarihini tr-TR biçiminde döndürür.
    static func formatDate(_ isoDate: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        inputFormatter.calendar = Calendar(identifier: .gregorian)
        inputFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        inputFormatter.dateFormat = "yyyy-MM-dd"

        guard let date = inputFormatter.date(from: isoDate) else { return isoDate }

        let outputFormatter = DateFormatter()
        outputFormatter.locale = Locale(identifier: "tr_TR")
        outputFormatter.calendar = Calendar(identifier: .gregorian)
        outputFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        outputFormatter.dateFormat = "d MMMM yyyy"
        return outputFormatter.string(from: date)
    }
}
