package com.stajyeri.android.ui.tools

/**
 * Alan Seçim Asistanı (6 soruluk test) — içerik web'deki `/alan-secim`
 * sayfasının motoruyla BİREBİR aynıdır.
 *
 * Kaynak: web/lib/fieldQuiz.ts (FIELD_GROUPS + QUIZ_QUESTIONS)
 * Parite kuralı: soru metinleri, seçenek metinleri, grup adları, grup
 * açıklamaları (blurb), alan listeleri ve hayat cümleleri (lifeLines)
 * web'deki gibi aynen aktarılmıştır; yazım/ifade değişikliği yoktur.
 *
 * Motor: 6 soru × 6 seçenek. Her seçenek birincil gruba +2, ikincil gruba
 * +1 puan verir. Cevaplardan grup puanları hesaplanır, en yüksek 3 grup
 * önerilir (web'deki `recommendFields` ile aynı).
 */
data class FieldTestGroup(
    val id: String,
    val name: String,
    val blurb: String,
    val fields: List<String>,
    val lifeLines: List<String>,
)

data class FieldTestOption(
    val emoji: String,
    val label: String,
    /** Grup id → puan (+2 birincil, +1 ikincil). */
    val weights: Map<String, Int>,
)

data class FieldTestQuestion(
    val id: Int,
    val text: String,
    val options: List<FieldTestOption>,
)

/** Sonuç ekranında gösterilen grup + puan. */
data class FieldTestGroupResult(
    val group: FieldTestGroup,
    val score: Int,
)

object FieldTest {

    val groups: List<FieldTestGroup> = listOf(
        FieldTestGroup(
            id = "teknik",
            name = "Teknik ve Tamir",
            blurb = "Ellerini kullanarak, makinelere yakın çalışarak öğrenmeyi seviyorsun.",
            fields = listOf(
                "Elektrik-Elektronik Teknolojisi",
                "Makine ve Tasarım Teknolojisi",
                "Motorlu Araçlar Teknolojisi",
                "Metal Teknolojisi",
                "Endüstriyel Otomasyon Teknolojileri",
                "Uçak Bakım",
                "Tesisat Teknolojisi ve İklimlendirme",
                "Yenilenebilir Enerji Teknolojileri",
            ),
            lifeLines = listOf(
                "Sabah işe ilk ben varım; makinelerin sesi beni uyandırıyor.",
                "Bir arızayı el yordamıyla bulup dakikalar içinde çözerim.",
                "Yaptığım işte \"sağlam\" kelimesinin arkasında dururum.",
            ),
        ),
        FieldTestGroup(
            id = "dijital",
            name = "Bilişim ve Tasarım",
            blurb = "Ekranda tasarım, kod ve görsel üretim seni heyecanlandırıyor.",
            fields = listOf(
                "Bilişim Teknolojileri",
                "Grafik ve Fotoğraf",
                "Mobilya ve İç Mekan Tasarımı",
                "Moda Tasarım Teknolojileri",
                "Matbaa Teknolojisi",
                "Kuyumculuk Teknolojisi",
                "El Sanatları Teknolojisi",
            ),
            lifeLines = listOf(
                "Gün boyu ekranda yeni bir tasarım ya da kod üstünde çalışırım.",
                "Yaptığım işi sosyal medyada sergilerim.",
                "Yeni bir programı saatler içinde öğrenirim.",
            ),
        ),
        FieldTestGroup(
            id = "ofis",
            name = "Ofis ve İdari İşler",
            blurb = "Düzen, planlama, evrak takibi ve iletişim senin gücün.",
            fields = listOf(
                "Adalet",
                "Muhasebe ve Finansman",
                "Büro Yönetimi ve Yönetici Asistanlığı",
                "Halkla İlişkiler",
                "Aile ve Tüketici Hizmetleri",
            ),
            lifeLines = listOf(
                "Günüm takvim ve dosyalarla planlı ilerler.",
                "Kimse evrak kaybetmez, çünkü ben kontrol ederim.",
                "Telefonu kaldırır, doğru kişiye en kısa yoldan ulaştırırım.",
            ),
        ),
        FieldTestGroup(
            id = "saglik",
            name = "Sağlık, Bakım ve Eğitim",
            blurb = "İnsanlara — özellikle çocuklara — yardım etmek seni mutlu ediyor.",
            fields = listOf(
                "Çocuk Gelişimi ve Eğitimi",
                "Hasta ve Yaşlı Hizmetleri",
                "Güzellik Hizmetleri",
                "Aile ve Tüketici Hizmetleri",
            ),
            lifeLines = listOf(
                "Günüm insanların yüzündeki tebessümle biter.",
                "Zor bir günün ardından \"iyi ki varsın\" duyarım.",
                "Kiminle konuşsa rahatlar; herkes bana anlatır.",
            ),
        ),
        FieldTestGroup(
            id = "uretim",
            name = "Üretim, Gıda ve Tarım",
            blurb = "Somut bir şeyler üretmek — yemek, ürün, deney — sana göre.",
            fields = listOf(
                "Gıda Teknolojisi",
                "Yiyecek İçecek Hizmetleri",
                "Tarım",
                "Hayvan Yetiştiriciliği ve Sağlığı",
                "Kimya Teknolojisi",
                "Laboratuvar Hizmetleri",
                "Plastik Teknolojisi",
                "Tekstil Teknolojisi",
                "Seramik ve Cam Teknolojisi",
                "Ayakkabı ve Saraciye Teknolojisi",
                "Müzik Aletleri Yapımı",
            ),
            lifeLines = listOf(
                "Günün sonunda elimde somut bir ürün olur.",
                "Mutfakta ya da atölyede kokular ve sesler beni çalıştırır.",
                "Ürettiğim şeyin satıldığını görmek en büyük gururum.",
            ),
        ),
        FieldTestGroup(
            id = "dismekan",
            name = "Açık Alan ve Ulaştırma",
            blurb = "Ofise değil; sahaya, denize, şantiyeye ve açık alana uygunsun.",
            fields = listOf(
                "Denizcilik",
                "Gemi Yapımı",
                "Ulaştırma Hizmetleri",
                "Harita-Tapu-Kadastro",
                "İnşaat Teknolojisi",
            ),
            lifeLines = listOf(
                "Ofis koltuğunda değil; sahada ve açık havada çalışırım.",
                "Harita, rota ve mesafe benim günlük işimdir.",
                "Hava soğuk ya da sıcak olsun, işim açık havada.",
            ),
        ),
    )

    val questions: List<FieldTestQuestion> = listOf(
        FieldTestQuestion(
            id = 1,
            text = "Boş bir cumartesi gününde seni en çok mutlu eden şey hangisi?",
            options = listOf(
                FieldTestOption(
                    emoji = "🔧",
                    label = "Bozuk bir şeyi söküp tamir etmek",
                    weights = mapOf("teknik" to 2, "uretim" to 1),
                ),
                FieldTestOption(
                    emoji = "💻",
                    label = "Bilgisayarda bir şeyler tasarlamak ya da denemek",
                    weights = mapOf("dijital" to 2, "teknik" to 1),
                ),
                FieldTestOption(
                    emoji = "🍳",
                    label = "Yemek yapmak ya da ellerimle bir şey üretmek",
                    weights = mapOf("uretim" to 2, "dijital" to 1),
                ),
                FieldTestOption(
                    emoji = "🧮",
                    label = "Eşyaları düzenlemek, liste ve plan yapmak",
                    weights = mapOf("ofis" to 2, "saglik" to 1),
                ),
                FieldTestOption(
                    emoji = "🌳",
                    label = "Dışarı çıkmak, sahada bir işe yardım etmek",
                    weights = mapOf("dismekan" to 2, "teknik" to 1),
                ),
                FieldTestOption(
                    emoji = "🤝",
                    label = "Aileme ya da küçük kardeşime yardım etmek",
                    weights = mapOf("saglik" to 2, "ofis" to 1),
                ),
            ),
        ),
        FieldTestQuestion(
            id = 2,
            text = "Bir iş/proje aldığında nasıl ilerlersin?",
            options = listOf(
                FieldTestOption(
                    emoji = "🛠️",
                    label = "Hemen elle işe koyulur, deneye deneye çözerim",
                    weights = mapOf("teknik" to 2, "uretim" to 1),
                ),
                FieldTestOption(
                    emoji = "🔍",
                    label = "İnternetten araştırır, ekranda örnekler bulurum",
                    weights = mapOf("dijital" to 2, "ofis" to 1),
                ),
                FieldTestOption(
                    emoji = "📋",
                    label = "Önce plan yapar, adım adım not alırım",
                    weights = mapOf("ofis" to 2, "dijital" to 1),
                ),
                FieldTestOption(
                    emoji = "👥",
                    label = "Kimseyi yalnız bırakmam, ekiple paylaşırım",
                    weights = mapOf("saglik" to 2, "ofis" to 1),
                ),
                FieldTestOption(
                    emoji = "🧪",
                    label = "Malzemeyi hazırlar, pratik yaparak geliştiririm",
                    weights = mapOf("uretim" to 2, "saglik" to 1),
                ),
                FieldTestOption(
                    emoji = "🗺️",
                    label = "Yerini görür, dışarıda yerinde incelerim",
                    weights = mapOf("dismekan" to 2, "teknik" to 1),
                ),
            ),
        ),
        FieldTestQuestion(
            id = 3,
            text = "Hangi çalışma ortamı sana daha çok uygun?",
            options = listOf(
                FieldTestOption(
                    emoji = "🏭",
                    label = "Atölye / servis — makine ve aletlerin olduğu yer",
                    weights = mapOf("teknik" to 2, "dismekan" to 1),
                ),
                FieldTestOption(
                    emoji = "🖥️",
                    label = "Ekran başı — bilgisayar ve tasarım programları",
                    weights = mapOf("dijital" to 2, "ofis" to 1),
                ),
                FieldTestOption(
                    emoji = "🏢",
                    label = "Ofis — sessiz, düzenli, evraklı bir masa",
                    weights = mapOf("ofis" to 2, "saglik" to 1),
                ),
                FieldTestOption(
                    emoji = "🧒",
                    label = "İnsanların olduğu yer — çocuklar, misafirler, hastalar",
                    weights = mapOf("saglik" to 2, "uretim" to 1),
                ),
                FieldTestOption(
                    emoji = "👨‍🍳",
                    label = "Mutfak / üretim hattı — gürültülü ama verimli",
                    weights = mapOf("uretim" to 2, "teknik" to 1),
                ),
                FieldTestOption(
                    emoji = "🏗️",
                    label = "Açık hava — şantiye, deniz, tarla, saha",
                    weights = mapOf("dismekan" to 2, "uretim" to 1),
                ),
            ),
        ),
        FieldTestQuestion(
            id = 4,
            text = "Öğretmenin seni bir görevle görevlendirse hangisini seçerdin?",
            options = listOf(
                FieldTestOption(
                    emoji = "⚡",
                    label = "Okulun elektrik/teknik düzeneğini kontrol etmek",
                    weights = mapOf("teknik" to 2, "dismekan" to 1),
                ),
                FieldTestOption(
                    emoji = "🎨",
                    label = "Okulun afişlerini ve sosyal medyasını tasarlamak",
                    weights = mapOf("dijital" to 2, "uretim" to 1),
                ),
                FieldTestOption(
                    emoji = "🗄️",
                    label = "Kütüphaneyi kayıt ve düzenle yönetmek",
                    weights = mapOf("ofis" to 2, "dijital" to 1),
                ),
                FieldTestOption(
                    emoji = "❤️",
                    label = "Yeni gelen öğrencilere eşlik edip uyum sağlamak",
                    weights = mapOf("saglik" to 2, "ofis" to 1),
                ),
                FieldTestOption(
                    emoji = "🥘",
                    label = "Okul bahçesine kermes için ürün hazırlamak",
                    weights = mapOf("uretim" to 2, "saglik" to 1),
                ),
                FieldTestOption(
                    emoji = "🧭",
                    label = "Gezi için rota belirleyip yer tespiti yapmak",
                    weights = mapOf("dismekan" to 2, "teknik" to 1),
                ),
            ),
        ),
        FieldTestQuestion(
            id = 5,
            text = "Çevrendeki insanların sana en sık söylediği cümle hangisi?",
            options = listOf(
                FieldTestOption(
                    emoji = "💪",
                    label = "\"Senin ellerin sağlam, her şeyi tamir edersin\"",
                    weights = mapOf("teknik" to 2, "uretim" to 1),
                ),
                FieldTestOption(
                    emoji = "🖱️",
                    label = "\"Bilgisayarda ne ararsan sen bulursun\"",
                    weights = mapOf("dijital" to 2, "ofis" to 1),
                ),
                FieldTestOption(
                    emoji = "✅",
                    label = "\"Çok düzenlisin, işini planlı yaparsın\"",
                    weights = mapOf("ofis" to 2, "saglik" to 1),
                ),
                FieldTestOption(
                    emoji = "😊",
                    label = "\"Çok iyi anlaşırsın, herkes seni sever\"",
                    weights = mapOf("saglik" to 2, "uretim" to 1),
                ),
                FieldTestOption(
                    emoji = "🍰",
                    label = "\"Yaptığın şeyler çok lezzetli / güzel oluyor\"",
                    weights = mapOf("uretim" to 2, "dijital" to 1),
                ),
                FieldTestOption(
                    emoji = "🚀",
                    label = "\"Çok enerjiksin, hiç oturup duramazsın\"",
                    weights = mapOf("dismekan" to 2, "teknik" to 1),
                ),
            ),
        ),
        FieldTestQuestion(
            id = 6,
            text = "Beş yıl sonra hangi hedef seni daha çok heyecanlandırır?",
            options = listOf(
                FieldTestOption(
                    emoji = "🔧",
                    label = "Kalfalığımı alıp usta olma yolunda ilerlemek",
                    weights = mapOf("teknik" to 2, "dismekan" to 1),
                ),
                FieldTestOption(
                    emoji = "🖼️",
                    label = "Kendi tasarımlarımı insanlara satmak",
                    weights = mapOf("dijital" to 2, "uretim" to 1),
                ),
                FieldTestOption(
                    emoji = "💼",
                    label = "Düzenli bir ofiste uzman olarak çalışmak",
                    weights = mapOf("ofis" to 2, "dijital" to 1),
                ),
                FieldTestOption(
                    emoji = "🌟",
                    label = "İnsanlara iyi gelen bir işte çalışmak",
                    weights = mapOf("saglik" to 2, "ofis" to 1),
                ),
                FieldTestOption(
                    emoji = "🏪",
                    label = "Kendi ürünümü üretip satan bir işletme kurmak",
                    weights = mapOf("uretim" to 2, "teknik" to 1),
                ),
                FieldTestOption(
                    emoji = "⚓",
                    label = "Denizde, şantiyede ya da yollarda büyük işlerde olmak",
                    weights = mapOf("dismekan" to 2, "teknik" to 1),
                ),
            ),
        ),
    )

    /** Cevaplardan grup puanlarını hesaplar (web'deki `recommendFields` ile aynı). */
    fun score(answers: Map<Int, Int>): Map<String, Int> {
        val scores = mutableMapOf<String, Int>()
        questions.forEach { question ->
            val optionIndex = answers[question.id] ?: return@forEach
            val option = question.options.getOrNull(optionIndex) ?: return@forEach
            option.weights.forEach { (groupId, points) ->
                scores[groupId] = (scores[groupId] ?: 0) + points
            }
        }
        return scores
    }

    /** En yüksek puanlı 3 grup (puana göre sıralı). */
    fun topGroups(scores: Map<String, Int>): List<FieldTestGroupResult> =
        groups
            .map { group -> FieldTestGroupResult(group = group, score = scores[group.id] ?: 0) }
            .sortedByDescending { it.score }
            .take(3)

    /** Önerilen MESEM alanları — üst grupların alanlarından ilk 3 tanesi. */
    fun recommendedFields(topGroups: List<FieldTestGroupResult>): List<String> =
        topGroups.flatMap { it.group.fields }.take(3)
}
