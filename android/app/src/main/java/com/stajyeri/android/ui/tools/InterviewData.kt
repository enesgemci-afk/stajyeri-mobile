package com.stajyeri.android.ui.tools

/** Mülakat soruları rehberi — web `lib/interviewContent.ts` içerikleri. */
data class InterviewQuestion(
    val q: String,
    val tip: String,
)

object InterviewData {

    /** Tüm alanlar için geçerli genel sorular. */
    val generalQuestions: List<InterviewQuestion> = listOf(
        InterviewQuestion(
            q = "Kendini kısaca tanıtır mısın?",
            tip = "Adın, okulun, alanın ve 1 güçlü özelliğin. 30 saniyede bitir; CV'ni kelime kelime tekrar etme.",
        ),
        InterviewQuestion(
            q = "Neden bizim işletmemizde staj yapmak istiyorsun?",
            tip = "İlanı okuduğunu göster: işletmenin yaptığı işe, ekip büyüklüğüne ya da öğreneceğin tekniklere değin.",
        ),
        InterviewQuestion(
            q = "Bu meslek alanını neden seçtin?",
            tip = "Kısa bir hikâye anlat: ne zaman ilgilendin, o zamandan beri ne yaptın.",
        ),
        InterviewQuestion(
            q = "Güçlü ve geliştirmen gereken yönlerin neler?",
            tip = "Güçlü yönünü örnekle (\"...bu yüzden hocam bana ... görevini verdi\"). Gelişme alanını bir planla bağla.",
        ),
        InterviewQuestion(
            q = "Daha önce bir işletmede ya da atölyede bulundun mu?",
            tip = "Okuldaki atölye saatleri, aile işi ya da kısa gönüllü işler bile sayılır; orada ne öğrendiğini söyle.",
        ),
        InterviewQuestion(
            q = "Haftada hangi günler ve saatlerde çalışabilirsin?",
            tip = "3308 kurallarına göre günlük çalışma süresini öğren; net ve gerçekçi bir program söyle.",
        ),
        InterviewQuestion(
            q = "Bize sormak istediğin bir soru var mı?",
            tip = "Hazırlıklı git: \"İlk aylarımda bana kim eşlik edecek?\" gibi 1-2 soru sor; \"yok\" deme.",
        ),
        InterviewQuestion(
            q = "Sigorta ve staj sözleşmesi hakkında ne biliyorsun?",
            tip = "3308 kapsamında sigortanın işletme tarafından yapılacağını bildiğini göster; detayı bilmesen de açık konuş.",
        ),
    )

    /** Alan bazlı sorular; öğrencinin alanına göre ekstra gösterilir. */
    val fieldQuestions: Map<String, List<InterviewQuestion>> = mapOf(
        "Elektrik-Elektronik Teknolojisi" to listOf(
            InterviewQuestion(
                q = "Seri ve paralel bağlamanın farkını açıklayabilir misin?",
                tip = "Okul atölyesinde yaptığın basit bir devre örneğiyle anlat; ezber tanım yerine örnek ver.",
            ),
            InterviewQuestion(
                q = "Elektrikte en önemli güvenlik kuralı nedir?",
                tip = "Enerjiyi kesmeden çalışmamak, kaçak akım rölesi ve izole eldiven gibi somut kurallar say.",
            ),
            InterviewQuestion(
                q = "Bir priz çalışmıyor, nasıl bulursun sorunu?",
                tip = "Adım adım mantık yürüttüğünü göster: önce test cihazıyla kontrol, sonra sigorta, sonra bağlantı.",
            ),
        ),
        "Bilişim Teknolojileri" to listOf(
            InterviewQuestion(
                q = "Bir bilgisayara Windows kurulumu nasıl yapılır?",
                tip = "USB ile başlatma, disk bölümleme, kurulum sonrası sürücüler şeklinde adımları sıralayabilirsin.",
            ),
            InterviewQuestion(
                q = "İnterneti olmayan bir müşteri geldi, neyi kontrol edersin?",
                tip = "Modem, kablo, ağ ayarları sırasını söyle; müşteri iletişimini de unutma.",
            ),
            InterviewQuestion(
                q = "Kendini geliştirmek için neler yapıyorsun?",
                tip = "İzlediğin YouTube kanalları, denediğin küçük projeler ya da ücretsiz kurslar olsa da anlat.",
            ),
        ),
        "Motorlu Araçlar Teknolojisi" to listOf(
            InterviewQuestion(
                q = "Periyodik bakımda hangi kontroller yapılır?",
                tip = "Yağ, filtre, fren, balata, soğutma sıvısı gibi kalemleri say; iş sırası bilmek puan kazandırır.",
            ),
            InterviewQuestion(
                q = "Araç marş basmıyorsa ilk ne kontrol edilir?",
                tip = "Akü gerilimi ve terminallerle başlamak doğru cevap; sıralı düşünüyorsun.",
            ),
            InterviewQuestion(
                q = "Garajda en çok hangi işte yardımcı oldun / olmak istersin?",
                tip = "Dürüst ol; henüz deneyimin yoksa \"en çok fren sistemi öğrenmek isterim\" gibi hedef söyle.",
            ),
        ),
        "Gıda Teknolojisi" to listOf(
            InterviewQuestion(
                q = "Gıda üretiminde hijyen neden kritiktir, nasıl sağlanır?",
                tip = "El-kıyafet hijyeni, HACCP ve son kullanma takibi gibi somut kurallar söyle.",
            ),
            InterviewQuestion(
                q = "Son kullanma tarihi geçmiş bir ürünle ne yapılır?",
                tip = "Tek cevap: ayrılır ve kaydı tutulur. \"Değerlendiririm\" demek yanlış cevaptır.",
            ),
        ),
        "Yiyecek İçecek Hizmetleri" to listOf(
            InterviewQuestion(
                q = "Mutfakta hijyene nasıl dikkat edersin?",
                tip = "Bıçak/tahta ayırma, el yıkama sıklığı ve soğuk zincir gibi örnekler ver.",
            ),
            InterviewQuestion(
                q = "Misafirin siparişi yanlış geldiyse ne yaparsın?",
                tip = "Özür dilere, hızla düzeltir ve mutfağa bilgi verirsin; soğukkanlılık vurgusu önemli.",
            ),
        ),
        "Çocuk Gelişimi ve Eğitimi" to listOf(
            InterviewQuestion(
                q = "Ağlayan bir çocuğu nasıl sakinleştirirsin?",
                tip = "Dizine inip göz hizasıyla konuşmak, dikkatini oyunla dağıtmak gibi pratik yöntemler anlat.",
            ),
            InterviewQuestion(
                q = "3 yaş grubuna uygun bir etkinlik örneği verir misin?",
                tip = "Yaşa uygunluğu vurgula: küçük kas gelişimi için parmak boyaması gibi kısa bir örnek yeter.",
            ),
        ),
        "Güzellik Hizmetleri" to listOf(
            InterviewQuestion(
                q = "Kullanılan aletlerin temizliği ve sterilizasyonu nasıl yapılır?",
                tip = "Araçların kişiye özel olduğu ve dezenfeksiyon adımlarını bildiğini göster.",
            ),
            InterviewQuestion(
                q = "Memnun olmayan bir müşteriyle nasıl iletişim kurarsın?",
                tip = "Önce dinlemek, sonra düzeltme önerisi; güler yüzlü kalmanın önemini vurgula.",
            ),
        ),
        "Muhasebe ve Finansman" to listOf(
            InterviewQuestion(
                q = "Excel'de bir sütunun toplamını nasıl alırsın?",
                tip = "TOPLAM (SUM) formülü ve hücre aralığı seçimi; pratik yaptıysan örnekle destekle.",
            ),
            InterviewQuestion(
                q = "Fatura ile irsaliye arasındaki fark nedir?",
                tip = "İrsaliye sevkiyatı, fatura bedeli belgelediğini kısaca söyleyebilsen yeterli.",
            ),
        ),
        "Adalet" to listOf(
            InterviewQuestion(
                q = "Adalet alanında gizlilik neden bu kadar önemlidir?",
                tip = "Dosyalardaki kişisel verilerin korunması ve yargı süreçlerinin güvenilirliğiyle bağla.",
            ),
            InterviewQuestion(
                q = "Gelen bir evrakı nasıl düzenli arşivlarsın?",
                tip = "Tarih-no sıralaması ve defter kaydı gibi düzen alışkanlıklarından bahset.",
            ),
        ),
    )

    /** Liste dışındaki alanlar için genel alan soruları. */
    val genericFieldQuestions: List<InterviewQuestion> = listOf(
        InterviewQuestion(
            q = "Bu alanda en temel becerin ne?",
            tip = "Okul atölyesinden somut bir beceri seç ve nasıl öğrendiğini kısaca anlat.",
        ),
        InterviewQuestion(
            q = "Atölye derslerinde en çok ne yaptın?",
            tip = "Haftalık atölye saatlerinde ürettiğin bir işi anlatmak, çalışkan olduğunu gösterir.",
        ),
        InterviewQuestion(
            q = "İş güvenliği kurallarına nasıl uyarsın?",
            tip = "Koruyucu ekipman ve yönergeye uymaktan 1-2 somut örnek ver.",
        ),
    )

    /** Öğrencinin alanına göre ekstra mülakat soruları döner. */
    fun getInterviewQuestions(field: String): List<InterviewQuestion> =
        fieldQuestions[field] ?: genericFieldQuestions
}
