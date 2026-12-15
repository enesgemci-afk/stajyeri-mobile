package com.stajyeri.android.ui.tools

/** Ön yazı örnekleri — web `lib/onyaziExamples.ts` ve rehber sayfasındaki 5 kural. */
data class OnYaziExample(
    val id: String,
    val title: String,
    /** Hangi durumda işe yarar. (Web'deki `when` alanı — Kotlin anahtar kelimesi olduğu için yeniden adlandırıldı.) */
    val usage: String,
    /** Köşeli parantezli kısımlar öğrenci tarafından doldurulur. */
    val body: String,
)

object OnYaziData {

    val tips: List<String> = listOf(
        "Kısa tut: 6-8 satır yeter. İşverenin okuma zamanı azdır.",
        "Köşeli parantezli [kısımları] kendi bilgilerinle değiştirmeyi unutma.",
        "İlanda geçen işe (ör. \"pano montajı\") değinmek, ilanı okuduğunu gösterir.",
        "Yazım hataları ilk izlenimi bozar; göndermeden önce bir kez daha oku.",
        "Aynı metni her işletmeye kopyalamak yerine 1-2 cümleyi ilana göre değiştir.",
    )

    val examples: List<OnYaziExample> = listOf(
        OnYaziExample(
            id = "hevesli",
            title = "İlk Stajım — Hevesli Başlangıç",
            usage = "Henüz deneyimin yoksa; öğrenme isteğini ve disiplinini öne çıkarır.",
            body = "Merhaba,\n\nBen [Ad Soyad], [Okul Adı] [Sınıf]. sınıf [Alan] öğrencisiyim. Bu alana ilgi duyar bir şekilde kendimi geliştirmek istediğim için staj arıyorum. İşletmenizde çalışma disiplinini, mesleğimi ve iş etiğini öğrenmek istiyorum.\n\nKendimi işletmenize faydalı görebileceğimi düşündüğüm noktalar: [beceri 1] ve [beceri 2]. Öğrenmeye açığım ve verilen işi baştan sona tamamlamak istiyorum.\n\nBana bu fırsatı verirseniz memnuniyet duyarım. İyi çalışmalar dilerim.",
        ),
        OnYaziExample(
            id = "deneyim",
            title = "Deneyim Vurgulu",
            usage = "Atölye dersi, deneyim ya da küçük projelerin varsa; somut işler öne çıkar.",
            body = "Merhaba,\n\nBen [Ad Soyad], [Okul Adı] [Alan] alanı öğrencisiyim. Okulumda geçirdiğim atölye derslerinde ve [proje/deneyim] çalışmalarda pratik deneyim kazandım.\n\nİşletmenizin ilanında belirttiğiniz [ilan ile ilgili detay] beni özellikle ilgilendirdi; bu alanda öğrenmek ve katkı sağlamak istiyorum. Usta öğreticili bir ortamda mesleğimi geliştirmek en büyük hedefim.\n\nUygun görürseniz sizinle görüşmekten memnuniyet duyarım. İyi çalışmalar dilerim.",
        ),
        OnYaziExample(
            id = "usta-ogretici",
            title = "Usta Öğreticiye Hitap Eden",
            usage = "İlanda \"usta öğretici mevcut\" yazıyorsa; öğrenme isteğini ve saygıyı vurgular.",
            body = "Merhaba,\n\nBen [Ad Soyad], [Okul Adı] [Sınıf]. sınıf [Alan] öğrencisiyim. İlanınızda usta öğreticiniz olduğu belirtildiği için özellikle başvurmak istedim; mesleği gerçek bir ustadan öğrenmek istiyorum.\n\nÇalışmaya başlarsam işletmenizin düzenine ve ustalarımın yönlendirmesine uyacağım. Verilen işi dikkatli ve zamanında yapmaya özen gösteririm.\n\nUygun görürseniz görüşmek isterim. İyi çalışmalar dilerim.",
        ),
        OnYaziExample(
            id = "yakin",
            title = "Yakın Konum / Ulaşım Vurgulu",
            usage = "Ev adresin işletmeye yakınsa; ulaşım güvenilirliğini öne çıkarır.",
            body = "Merhaba,\n\nBen [Ad Soyad], [Okul Adı] [Alan] öğrencisiyim. [İlçe]'de ikamet ediyorum ve işletmenize ulaşımım çok kolaydır. Bu yüzden düzenli olarak her iş günü zamanında gelebilirim.\n\n[Alan] alanında kendimi geliştirmek ve gerçek iş ortamında deneyim kazanmak istiyorum. Verilen görevleri titizlikle tamamlarım.\n\nİlginiz için şimdiden teşekkür ederim. İyi çalışmalar dilerim.",
        ),
    )
}
