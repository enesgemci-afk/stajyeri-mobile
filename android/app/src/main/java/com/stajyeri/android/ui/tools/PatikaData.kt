package com.stajyeri.android.ui.tools

/**
 * Staj Patikası — web `lib/stajPatikasi.ts` veri motorunun Android karşılığı.
 * Durum, hedef, aşama ve ücret metinleri birebir aktarılmıştır.
 */
enum class PatikaDurum {
    SINIF_8,
    CIRAK,
    KALFA_12,
    MTAL_12,
    MEZUN,
}

enum class PatikaHedef {
    USTA,
    ISYERI,
    UNIVERSITE,
    IS,
}

enum class PatikaTrack {
    MESEM,
    MTAL,
}

data class PatikaDurumOption(
    val id: PatikaDurum,
    val emoji: String,
    val label: String,
    val desc: String,
)

data class PatikaHedefOption(
    val id: PatikaHedef,
    val emoji: String,
    val label: String,
    val desc: String,
)

data class PatikaLink(
    val href: String,
    val label: String,
)

data class PatikaStage(
    val ord: Int,
    val emoji: String,
    val title: String,
    val period: String,
    val desc: String,
    val ucret: String? = null,
    val belgeler: List<String>,
    val ipuclari: List<String>,
    val link: PatikaLink? = null,
    /** null değilse yalnızca bu hedeflerde gösterilir. */
    val hedefler: List<PatikaHedef>? = null,
)

data class UcretMilestone(
    val label: String,
    val badge: String,
)

data class PatikaResult(
    val track: PatikaTrack,
    val durum: PatikaDurumOption,
    val hedef: PatikaHedefOption,
    val stages: List<PatikaStage>,
    val ucretMilestones: List<UcretMilestone>,
    val destekNotu: String,
)

object PatikaData {

    val durumlar: List<PatikaDurumOption> = listOf(
        PatikaDurumOption(
            id = PatikaDurum.SINIF_8,
            emoji = "🎒",
            label = "8. sınıfı bitirdim / 9. sınıfa hazırlanıyorum",
            desc = "Alan seçimi ve MESEM kayıt süreci başlayacak.",
        ),
        PatikaDurumOption(
            id = PatikaDurum.CIRAK,
            emoji = "🔧",
            label = "MESEM çırağıyım (9-11. sınıf)",
            desc = "Haftada 4 gün işletmede pratik yapıyorum.",
        ),
        PatikaDurumOption(
            id = PatikaDurum.KALFA_12,
            emoji = "⚙️",
            label = "MESEM kalfa eğitimindeyim (12. sınıf)",
            desc = "Kalfalık sınavına hazırlanıyorum.",
        ),
        PatikaDurumOption(
            id = PatikaDurum.MTAL_12,
            emoji = "🏫",
            label = "Meslek lisesi 12. sınıftayım",
            desc = "3 gün işletme + 2 gün okul modelindeyim.",
        ),
        PatikaDurumOption(
            id = PatikaDurum.MEZUN,
            emoji = "🎓",
            label = "Mezun oldum (kalfa / meslek lisesi)",
            desc = "Sıradaki adımlarımı planlıyorum.",
        ),
    )

    val hedefler: List<PatikaHedefOption> = listOf(
        PatikaHedefOption(
            id = PatikaHedef.USTA,
            emoji = "🏅",
            label = "Usta belgesi almak",
            desc = "Mesleği tam yetkiyle, belgeyle yapmak.",
        ),
        PatikaHedefOption(
            id = PatikaHedef.ISYERI,
            emoji = "🏪",
            label = "Kendi işyerimi açmak",
            desc = "Kendi işimin patronu olmak.",
        ),
        PatikaHedefOption(
            id = PatikaHedef.UNIVERSITE,
            emoji = "🎓",
            label = "Üniversiteye geçmek",
            desc = "MYO veya lisans eğitimine devam etmek.",
        ),
        PatikaHedefOption(
            id = PatikaHedef.IS,
            emoji = "💼",
            label = "Maaşlı olarak işe girmek",
            desc = "Becerimi edinip düzenli işte çalışmak.",
        ),
    )

    private val mesemStages: List<PatikaStage> = listOf(
        PatikaStage(
            ord = 1,
            emoji = "🧭",
            title = "Alanını Seç",
            period = "8. sınıf",
            desc = "İlgi ve çalışma tarzına en uygun MESEM alanını belirle; kararında rehber öğretmenin ve ailenin görüşünü de al.",
            belgeler = listOf(
                "Alan tercih formu (LGS sonrası yönlendirme)",
                "Veli bilgilendirmesi",
            ),
            ipuclari = listOf(
                "Meslek rehberinde alanları gezip \"ne iş yapar\" sorusuna bak",
                "Alanı seçerken iş bulma potansiyelini de düşün",
            ),
            link = PatikaLink(href = "/alan-secim", label = "Alan Seçim Testini Çöz"),
        ),
        PatikaStage(
            ord = 2,
            emoji = "🔧",
            title = "Çıraklığa Başla",
            period = "9. sınıf",
            desc = "Veli onayıyla MESEM kaydını yaptır; eğitim sözleşmesi imzalanır, haftada 4 gün işletmede 1 gün okulda öğrenirsin.",
            ucret = "Net asgari ücretin en az %30'u",
            belgeler = listOf(
                "Veli onayı",
                "Eğitim sözleşmesi",
                "İş kazası ve meslek hastalıkları sigortası (zorunlu)",
            ),
            ipuclari = listOf(
                "İşletme seçerken usta öğreticilik belgesi olan işletmeleri tercih et",
                "İlk yılın hedefi: iş güvenliği ve meslek kültürü",
            ),
            link = PatikaLink(href = "/ilanlar", label = "Çıraklık ilanlarına göz at"),
        ),
        PatikaStage(
            ord = 3,
            emoji = "🛠️",
            title = "Çıraklığında Derinleş",
            period = "10-11. sınıf",
            desc = "4+1 modelle yılın 12 ayı işletmedesin; öğrendiğin becerileri CV’ne yaz, usta öğreticinden düzenli geri bildirim al.",
            ucret = "Net asgari ücretin en az %30'u — işletmeye ayrıca İMEP desteği ödenir",
            belgeler = emptyList(),
            ipuclari = listOf(
                "CV’ni oluştur ve her yıl güncelle",
                "Sigorta primlerinin yatığını velinle birlikte kontrol et",
            ),
            link = PatikaLink(href = "/cv-olustur", label = "Stajyer CV’si oluştur"),
        ),
        PatikaStage(
            ord = 4,
            emoji = "⚙️",
            title = "Kalfa Eğitimi ve Sınavı",
            period = "12. sınıf",
            desc = "12. sınıfta kalfa eğitimine geçersin; okul modülleriyle kalfalık sınavına hazırlanırsın.",
            ucret = "Net asgari ücretin en az %50'si",
            belgeler = listOf(
                "Kalfalık sınav başvurusu",
                "Kalfalık belgesi (sınavı geçince)",
            ),
            ipuclari = listOf(
                "Sınav öncesi ustandan pratiği eksiksiz tekrar et",
                "Kalfalık belgesi mesleği tek başına yapma yetkisi verir",
            ),
            link = PatikaLink(href = "/staj-ucretleri", label = "Ücret haklarını incele"),
        ),
        PatikaStage(
            ord = 5,
            emoji = "🧱",
            title = "Ustalık Yolu",
            period = "Kalfalıktan sonra 3 yıl",
            desc = "Kalfalık sonrası 3 yıl mesleğinde çalışıp ustalık eğitimini tamamlayarak ustalık sınavına girersin.",
            ucret = "Ücret işletmeyle serbestçe belirlenir — deneyiminle artar",
            belgeler = listOf(
                "3 yıl çalışma kaydı",
                "Ustalık eğitimi tamamlama",
                "Ustalık sınavı",
            ),
            ipuclari = listOf(
                "Mümkünse farklı işletmelerde deneyim kazan",
                "Usta öğreticilik eğitimi alıp öğrenci eğitmeye başlayabilirsin",
            ),
            hedefler = listOf(PatikaHedef.USTA, PatikaHedef.ISYERI),
        ),
        PatikaStage(
            ord = 6,
            emoji = "🏅",
            title = "Usta Belgesi",
            period = "Belge aşaması",
            desc = "Ustalık belgesi seni mesleğin tam yetkili ustası yapar; bazı mesleklerde işyeri açmanın şartıdır.",
            belgeler = listOf("Ustalık belgesi (yurt genelinde geçerli)"),
            ipuclari = listOf(
                "Belge, maaş ve pozisyon pazarlığında en güçlü kozun",
                "Kendi atölyen için işyeri açma ruhsatına hazırlan",
            ),
            hedefler = listOf(PatikaHedef.USTA, PatikaHedef.ISYERI),
        ),
        PatikaStage(
            ord = 7,
            emoji = "🏪",
            title = "Kendi İşyerini Aç",
            period = "Girişim",
            desc = "Ustalık belgenle işyeri açabilirsin; vergi, ruhsat ve SGK süreçleri için esnaf odanı ve destek programlarını araştır.",
            belgeler = listOf(
                "Ustalık belgesi (şart olan mesleklerde zorunlu)",
                "Vergi kaydı ve esnaf odası tescili",
                "İşyeri açma ve çalışma ruhsatı",
            ),
            ipuclari = listOf(
                "Halk eğitim merkezlerinin girişimcilik kurslarına bak",
                "Çırak alarak İMEP desteğinden yararlanabilirsin",
            ),
            link = PatikaLink(href = "/tesvik-rehberi", label = "Çırak alırsan devlet desteği"),
            hedefler = listOf(PatikaHedef.ISYERI),
        ),
        PatikaStage(
            ord = 8,
            emoji = "🎓",
            title = "Üniversiteye Geçiş",
            period = "Mezuniyet sonrası",
            desc = "Kalfalık belgenle önlisans (MYO) programlarına geçebilir, açık öğretimle lisans hedefleyebilirsin; meslek liseliere MYO’larda ayrılmış kontenjanlar vardır.",
            belgeler = listOf(
                "Kalfalık / mezuniyet belgesi",
                "ÖSYM tercih başvurusu",
            ),
            ipuclari = listOf(
                "Alanınla uyumlu MYO bölümü avantaj sağlayabilir",
                "Açık öğretim, işiyle birlikte devam etmek için uygundur",
            ),
            hedefler = listOf(PatikaHedef.UNIVERSITE),
        ),
        PatikaStage(
            ord = 9,
            emoji = "💼",
            title = "Maaşlı İşe Giriş",
            period = "İstihdam",
            desc = "CV’ni güncelle, alanındaki ilanlara başvur; kalfalık belgeni ve işletme deneyimini öne çıkar.",
            belgeler = listOf(
                "Güncel CV",
                "Kalfalık belgesi (varsa)",
                "Referanslar (usta öğreticin)",
            ),
            ipuclari = listOf(
                "İşletme sayfasından stajyer alan firmaları takip et",
                "Mülakat sorularını alanına göre çalış",
            ),
            link = PatikaLink(href = "/ilanlar", label = "Aktif ilanları gör"),
            hedefler = listOf(PatikaHedef.IS),
        ),
    )

    private val mtalStages: List<PatikaStage> = listOf(
        PatikaStage(
            ord = 1,
            emoji = "🏫",
            title = "Beceri Eğitimine Başla",
            period = "12. sınıf",
            desc = "Haftada 3 gün işletmede, 2 gün okulda eğitim görürsün; usta öğretici gözetiminde gerçek üretimde yer alırsın.",
            ucret = "Net asgari ücretin en az %30'u",
            belgeler = listOf(
                "Eğitim sözleşmesi",
                "SGK tescili (primi devlet karşılar)",
            ),
            ipuclari = listOf(
                "Becerilerini CV’ne işle",
                "Devamsızlık yapma; belge şartına takılma",
            ),
            link = PatikaLink(href = "/ilanlar", label = "Beceri eğitimi ilanları"),
        ),
        PatikaStage(
            ord = 2,
            emoji = "🎓",
            title = "Mezuniyet",
            period = "Diploma",
            desc = "Okulu bitirdiğinde meslek lisesi diplomanı alırsın; ustalık yoluna veya üniversiteye yönelebilirsin.",
            belgeler = listOf(
                "Meslek lisesi diploması",
                "Staj / beceri eğitimi sicili",
            ),
            ipuclari = listOf("Diploma + alan deneyimi ikilisi işe alımda güçlüdür"),
        ),
        PatikaStage(
            ord = 3,
            emoji = "🧱",
            title = "Ustalık Yolu",
            period = "Mezuniyet + 3 yıl çalışma",
            desc = "Mezuniyetten sonra mesleğinde 3 yıl çalışıp ustalık eğitimini tamamlayarak ustalık sınavına girebilirsin.",
            ucret = "Ücret işletmeyle serbestçe belirlenir — deneyiminle artar",
            belgeler = listOf(
                "3 yıl çalışma kaydı",
                "Ustalık eğitimi tamamlama",
                "Ustalık sınavı",
            ),
            ipuclari = listOf(
                "Farklı işletmelerde deneyim kazanmak pazarlığında güç katar",
                "Usta öğreticilik eğitimiyle öğrenci eğitebilirsin",
            ),
            hedefler = listOf(PatikaHedef.USTA, PatikaHedef.ISYERI),
        ),
        PatikaStage(
            ord = 4,
            emoji = "🏅",
            title = "Usta Belgesi",
            period = "Belge aşaması",
            desc = "Ustalık belgesi seni mesleğin tam yetkili ustası yapar; bazı mesleklerde işyeri açmanın şartıdır.",
            belgeler = listOf("Ustalık belgesi (yurt genelinde geçerli)"),
            ipuclari = listOf(
                "Belge, maaş ve pozisyon pazarlığında en güçlü kozun",
                "Kendi atölyen için işyeri açma ruhsatına hazırlan",
            ),
            hedefler = listOf(PatikaHedef.USTA, PatikaHedef.ISYERI),
        ),
        PatikaStage(
            ord = 5,
            emoji = "🏪",
            title = "Kendi İşyerini Aç",
            period = "Girişim",
            desc = "Ustalık belgenle işyeri açabilirsin; vergi, ruhsat ve SGK süreçleri için esnaf odanı ve destek programlarını araştır.",
            belgeler = listOf(
                "Ustalık belgesi (şart olan mesleklerde zorunlu)",
                "Vergi kaydı ve esnaf odası tescili",
                "İşyeri açma ve çalışma ruhsatı",
            ),
            ipuclari = listOf(
                "Halk eğitim merkezlerinin girişimcilik kurslarına bak",
                "Çırak alarak İMEP desteğinden yararlanabilirsin",
            ),
            link = PatikaLink(href = "/tesvik-rehberi", label = "Çırak alırsan devlet desteği"),
            hedefler = listOf(PatikaHedef.ISYERI),
        ),
        PatikaStage(
            ord = 6,
            emoji = "🎓",
            title = "Üniversiteye Geçiş",
            period = "Mezuniyet sonrası",
            desc = "Meslek lisesi diplomanla MYO’larda ayrılmış kontenjanlardan yararlanabilir, açık öğretimle lisans hedefleyebilirsin.",
            belgeler = listOf(
                "Meslek lisesi diploması",
                "ÖSYM tercih başvurusu",
            ),
            ipuclari = listOf(
                "Alanınla uyumlu MYO bölümü avantaj sağlayabilir",
                "Açık öğretim, işiyle birlikte devam etmek için uygundur",
            ),
            hedefler = listOf(PatikaHedef.UNIVERSITE),
        ),
        PatikaStage(
            ord = 7,
            emoji = "💼",
            title = "Maaşlı İşe Giriş",
            period = "İstihdam",
            desc = "CV’ni güncelle, alanındaki ilanlara başvur; diploma ve beceri eğitimi sicilini öne çıkar.",
            belgeler = listOf(
                "Güncel CV",
                "Meslek lisesi diploması",
                "Referanslar (usta öğreticin)",
            ),
            ipuclari = listOf(
                "İşletme sayfasından stajyer alan firmaları takip et",
                "Mülakat sorularını alanına göre çalış",
            ),
            link = PatikaLink(href = "/ilanlar", label = "Aktif ilanları gör"),
            hedefler = listOf(PatikaHedef.IS),
        ),
    )

    private val startOrd: Map<PatikaDurum, Int> = mapOf(
        PatikaDurum.SINIF_8 to 1,
        PatikaDurum.CIRAK to 2,
        PatikaDurum.KALFA_12 to 3,
        PatikaDurum.MTAL_12 to 1,
        PatikaDurum.MEZUN to 4,
    )

    fun buildPatika(durum: PatikaDurum, hedef: PatikaHedef): PatikaResult {
        val durumOpt = durumlar.first { it.id == durum }
        val hedefOpt = hedefler.first { it.id == hedef }
        val track = if (durum == PatikaDurum.MTAL_12) PatikaTrack.MTAL else PatikaTrack.MESEM
        val firstOrd = startOrd.getValue(durum)
        val ladder = if (track == PatikaTrack.MTAL) mtalStages else mesemStages

        val stages = ladder.filter { stage ->
            if (stage.ord < firstOrd) return@filter false
            stage.hedefler == null || stage.hedefler.contains(hedef)
        }

        val ucretMilestones = if (track == PatikaTrack.MTAL) {
            listOf(
                UcretMilestone(label = "Beceri eğitimi (12)", badge = "Net asgari %30+"),
                UcretMilestone(label = "SGK primi", badge = "Devletçe karşılanır"),
                UcretMilestone(label = "Mezun", badge = "Serbest pazarlık"),
            )
        } else {
            listOf(
                UcretMilestone(label = "Çırak (9-11)", badge = "Net asgari %30+"),
                UcretMilestone(label = "Kalfa (12)", badge = "Net asgari %50+"),
                UcretMilestone(label = "Usta", badge = "Serbest pazarlık"),
            )
        }

        val destekNotu =
            "İMEP kapsamında işletme, çırak öğrenci başına brüt asgari ücretin %30’u tutarında destek alır; SGK primleri Hazine tarafından karşılanır. Senin ücretin düşmez, işverenin maliyeti azalır."

        return PatikaResult(
            track = track,
            durum = durumOpt,
            hedef = hedefOpt,
            stages = stages,
            ucretMilestones = ucretMilestones,
            destekNotu = destekNotu,
        )
    }

    /** Sonuç ekranındaki WhatsApp / kopyala paylaşım metni. */
    fun buildPatikaSummary(
        durumLabel: String,
        hedefLabel: String,
        stageTitles: List<String>,
    ): String = buildString {
        append("Stajyeri.net Staj Patikam:\n")
        append("Şu anki durumum: $durumLabel\n")
        append("Hedefim: $hedefLabel\n")
        append("Yol haritam: ${stageTitles.joinToString(" → ")}\n")
        append("Sen de oluştur: https://www.stajyeri.net/patika")
    }
}
