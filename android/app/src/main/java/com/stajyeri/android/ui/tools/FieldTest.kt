package com.stajyeri.android.ui.tools

import com.stajyeri.android.core.AppConstants

data class FieldTestOption(
    val text: String,
    val points: Map<String, Int>,
)

data class FieldTestQuestion(
    val text: String,
    val options: List<FieldTestOption>,
)

data class FieldTestResult(
    val field: String,
    val group: String,
    val score: Int,
    val percent: Int,
)

/** 6 soruluk basit skorlama testi — sonuç `mesemFields` + `universityFields` içinden önerilir. */
object FieldTest {

    fun groupOf(field: String): String =
        if (field in AppConstants.mesemFields) "MESEM" else "Üniversite"

    val questions: List<FieldTestQuestion> = listOf(
        FieldTestQuestion(
            text = "Boş zamanında en çok ne yapmaktan hoşlanırsın?",
            options = listOf(
                FieldTestOption(
                    text = "Bilgisayarla kod yazmak, uygulama yapmak",
                    points = mapOf(
                        "Bilişim Teknolojileri" to 2,
                        "Yazılım Mühendisliği" to 2,
                        "Veri Bilimi" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Bir şeyler onarmak, el aletleriyle uğraşmak",
                    points = mapOf(
                        "Makine ve Tasarım Teknolojisi" to 2,
                        "Motorlu Araçlar Teknolojisi" to 1,
                        "Makine Mühendisliği" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Yemek yapmak, yeni tatlar üretmek",
                    points = mapOf(
                        "Yiyecek İçecek Hizmetleri" to 2,
                        "Gıda Teknolojisi" to 2,
                        "Gastronomi ve Mutfak Sanatları" to 2,
                    ),
                ),
                FieldTestOption(
                    text = "İnsanlara yardımcı olmak, onlarla ilgilenmek",
                    points = mapOf(
                        "Hasta ve Yaşlı Hizmetleri" to 2,
                        "Çocuk Gelişimi ve Eğitimi" to 1,
                        "Hemşirelik" to 2,
                    ),
                ),
            ),
        ),
        FieldTestQuestion(
            text = "Bir projede hangi rol sana daha yakın?",
            options = listOf(
                FieldTestOption(
                    text = "Planı ben kurarım, işi ben organize ederim",
                    points = mapOf(
                        "Endüstriyel Otomasyon Teknolojileri" to 1,
                        "Endüstri Mühendisliği" to 2,
                        "Büro Yönetimi ve Yönetici Asistanlığı" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Tasarımı ben yaparım, görsel tarafı ben yönetirim",
                    points = mapOf(
                        "Grafik ve Fotoğraf" to 2,
                        "Grafik Tasarım" to 2,
                        "Moda Tasarım Teknolojileri" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Sayılarla, bütçeyle ben uğraşırım",
                    points = mapOf(
                        "Muhasebe ve Finansman" to 2,
                        "Bankacılık ve Finans" to 2,
                        "İktisat" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Sahada, üretimde ben çalışırım",
                    points = mapOf(
                        "Elektrik-Elektronik Teknolojisi" to 2,
                        "İnşaat Teknolojisi" to 2,
                        "Elektrik-Elektronik Mühendisliği" to 1,
                    ),
                ),
            ),
        ),
        FieldTestQuestion(
            text = "Okulda en çok hangi ders alanını seviyorsun?",
            options = listOf(
                FieldTestOption(
                    text = "Matematik ve fen bilimleri",
                    points = mapOf(
                        "Bilişim Teknolojileri" to 1,
                        "Laboratuvar Hizmetleri" to 2,
                        "Veri Bilimi" to 2,
                    ),
                ),
                FieldTestOption(
                    text = "Resim, sanat, tasarım",
                    points = mapOf(
                        "Grafik ve Fotoğraf" to 2,
                        "El Sanatları Teknolojisi" to 1,
                        "İç Mimarlık" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Sosyal bilimler, hukuk, dil",
                    points = mapOf(
                        "Adalet" to 2,
                        "Halkla İlişkiler" to 2,
                        "Psikoloji" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Beden eğitimi, doğa, hayvanlar",
                    points = mapOf(
                        "Tarım" to 2,
                        "Hayvan Yetiştiriciliği ve Sağlığı" to 2,
                        "Turizm İşletmeciliği" to 1,
                    ),
                ),
            ),
        ),
        FieldTestQuestion(
            text = "İleride nasıl bir çalışma ortamı istersin?",
            options = listOf(
                FieldTestOption(
                    text = "Atölye, fabrika, üretim alanı",
                    points = mapOf(
                        "Metal Teknolojisi" to 2,
                        "Tesisat Teknolojisi ve İklimlendirme" to 1,
                        "Makine ve Tasarım Teknolojisi" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Ofis, masa başı",
                    points = mapOf(
                        "Büro Yönetimi ve Yönetici Asistanlığı" to 2,
                        "İnsan Kaynakları Yönetimi" to 2,
                        "Uluslararası Ticaret ve Lojistik" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Hastane, klinik, bakım ortamı",
                    points = mapOf(
                        "Biyomedikal Cihaz Teknolojileri" to 2,
                        "Hasta ve Yaşlı Hizmetleri" to 1,
                        "Fizyoterapi ve Rehabilitasyon" to 2,
                    ),
                ),
                FieldTestOption(
                    text = "Restoran, otel, misafirperverlik",
                    points = mapOf(
                        "Konaklama ve Seyahat Hizmetleri" to 2,
                        "Yiyecek İçecek Hizmetleri" to 2,
                        "Turizm İşletmeciliği" to 1,
                    ),
                ),
            ),
        ),
        FieldTestQuestion(
            text = "Bir sorunla karşılaşınca ilk tepkin ne olur?",
            options = listOf(
                FieldTestOption(
                    text = "Önce nedenini araştırırım",
                    points = mapOf(
                        "Laboratuvar Hizmetleri" to 2,
                        "Kimya Teknolojisi" to 1,
                        "Veri Bilimi" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Hemen denerim, deneme-yanılma yaparım",
                    points = mapOf(
                        "Motorlu Araçlar Teknolojisi" to 2,
                        "Uçak Bakım" to 1,
                        "Gemi Yapımı" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Etrafımdakilere sorar, birlikte çözerim",
                    points = mapOf(
                        "Halkla İlişkiler" to 2,
                        "Sosyal Hizmet" to 2,
                        "Pazarlama" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Kendim bir çözüm üretirim",
                    points = mapOf(
                        "Mobilya ve İç Mekan Tasarımı" to 2,
                        "Seramik ve Cam Teknolojisi" to 1,
                        "Tekstil Teknolojisi" to 1,
                    ),
                ),
            ),
        ),
        FieldTestQuestion(
            text = "Seni en çok ne motive eder?",
            options = listOf(
                FieldTestOption(
                    text = "Görünür, somut bir şey üretmek",
                    points = mapOf(
                        "İnşaat Teknolojisi" to 2,
                        "El Sanatları Teknolojisi" to 1,
                        "Mimarlık" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "İnsanların hayatına dokunmak",
                    points = mapOf(
                        "Çocuk Gelişimi ve Eğitimi" to 2,
                        "Sosyal Hizmet" to 2,
                        "Hasta ve Yaşlı Hizmetleri" to 1,
                    ),
                ),
                FieldTestOption(
                    text = "Yeni teknolojiler öğrenmek",
                    points = mapOf(
                        "Bilişim Teknolojileri" to 2,
                        "Endüstriyel Otomasyon Teknolojileri" to 1,
                        "Yenilenebilir Enerji Teknolojileri" to 2,
                    ),
                ),
                FieldTestOption(
                    text = "Ekonomi, ticaret, kazanç yönetmek",
                    points = mapOf(
                        "Muhasebe ve Finansman" to 2,
                        "Bankacılık ve Finans" to 1,
                        "İşletme" to 2,
                    ),
                ),
            ),
        ),
    )
}