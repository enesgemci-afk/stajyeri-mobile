//
//  InterviewQuestions.swift
//  Stajyeri
//
//  Mülakat soruları rehberi içerikleri.
//  Web kaynağı: lib/interviewContent.ts.
//

import Foundation

struct InterviewQuestionItem: Identifiable, Hashable {
    let question: String
    let tip: String

    var id: String { question }
}

enum InterviewQuestionsContent {

    /// Tüm alanlar için geçerli genel sorular.
    static let generalQuestions: [InterviewQuestionItem] = [
        InterviewQuestionItem(
            question: "Kendini kısaca tanıtır mısın?",
            tip: "Adın, okulun, alanın ve 1 güçlü özelliğin. 30 saniyede bitir; CV'ni kelime kelime tekrar etme."
        ),
        InterviewQuestionItem(
            question: "Neden bizim işletmemizde staj yapmak istiyorsun?",
            tip: "İlanı okuduğunu göster: işletmenin yaptığı işe, ekip büyüklüğüne ya da öğreneceğin tekniklere değin."
        ),
        InterviewQuestionItem(
            question: "Bu meslek alanını neden seçtin?",
            tip: "Kısa bir hikâye anlat: ne zaman ilgilendin, o zamandan beri ne yaptın."
        ),
        InterviewQuestionItem(
            question: "Güçlü ve geliştirmen gereken yönlerin neler?",
            tip: "Güçlü yönünü örnekle (\"...bu yüzden hocam bana ... görevini verdi\"). Gelişme alanını bir planla bağla."
        ),
        InterviewQuestionItem(
            question: "Daha önce bir işletmede ya da atölyede bulundun mu?",
            tip: "Okuldaki atölye saatleri, aile işi ya da kısa gönüllü işler bile sayılır; orada ne öğrendiğini söyle."
        ),
        InterviewQuestionItem(
            question: "Haftada hangi günler ve saatlerde çalışabilirsin?",
            tip: "3308 kurallarına göre günlük çalışma süresini öğren; net ve gerçekçi bir program söyle."
        ),
        InterviewQuestionItem(
            question: "Bize sormak istediğin bir soru var mı?",
            tip: "Hazırlıklı git: \"İlk aylarımda bana kim eşlik edecek?\" gibi 1-2 soru sor; \"yok\" deme."
        ),
        InterviewQuestionItem(
            question: "Sigorta ve staj sözleşmesi hakkında ne biliyorsun?",
            tip: "3308 kapsamında sigortanın işletme tarafından yapılacağını bildiğini göster; detayı bilmesen de açık konuş."
        )
    ]

    /// Alan bazlı sorular; öğrencinin alanına göre ekstra gösterilir.
    static let fieldQuestions: [String: [InterviewQuestionItem]] = [
        "Elektrik-Elektronik Teknolojisi": [
            InterviewQuestionItem(
                question: "Seri ve paralel bağlamanın farkını açıklayabilir misin?",
                tip: "Okul atölyesinde yaptığın basit bir devre örneğiyle anlat; ezber tanım yerine örnek ver."
            ),
            InterviewQuestionItem(
                question: "Elektrikte en önemli güvenlik kuralı nedir?",
                tip: "Enerjiyi kesmeden çalışmamak, kaçak akım rölesi ve izole eldiven gibi somut kurallar say."
            ),
            InterviewQuestionItem(
                question: "Bir priz çalışmıyor, nasıl bulursun sorunu?",
                tip: "Adım adım mantık yürüttüğünü göster: önce test cihazıyla kontrol, sonra sigorta, sonra bağlantı."
            )
        ],
        "Bilişim Teknolojileri": [
            InterviewQuestionItem(
                question: "Bir bilgisayara Windows kurulumu nasıl yapılır?",
                tip: "USB ile başlatma, disk bölümleme, kurulum sonrası sürücüler şeklinde adımları sıralayabilirsin."
            ),
            InterviewQuestionItem(
                question: "İnterneti olmayan bir müşteri geldi, neyi kontrol edersin?",
                tip: "Modem, kablo, ağ ayarları sırasını söyle; müşteri iletişimini de unutma."
            ),
            InterviewQuestionItem(
                question: "Kendini geliştirmek için neler yapıyorsun?",
                tip: "İzlediğin YouTube kanalları, denediğin küçük projeler ya da ücretsiz kurslar olsa da anlat."
            )
        ],
        "Motorlu Araçlar Teknolojisi": [
            InterviewQuestionItem(
                question: "Periyodik bakımda hangi kontroller yapılır?",
                tip: "Yağ, filtre, fren, balata, soğutma sıvısı gibi kalemleri say; iş sırası bilmek puan kazandırır."
            ),
            InterviewQuestionItem(
                question: "Araç marş basmıyorsa ilk ne kontrol edilir?",
                tip: "Akü gerilimi ve terminallerle başlamak doğru cevap; sıralı düşünüyorsun."
            ),
            InterviewQuestionItem(
                question: "Garajda en çok hangi işte yardımcı oldun / olmak istersin?",
                tip: "Dürüst ol; henüz deneyimin yoksa \"en çok fren sistemi öğrenmek isterim\" gibi hedef söyle."
            )
        ],
        "Gıda Teknolojisi": [
            InterviewQuestionItem(
                question: "Gıda üretiminde hijyen neden kritiktir, nasıl sağlanır?",
                tip: "El-kıyafet hijyeni, HACCP ve son kullanma takibi gibi somut kurallar söyle."
            ),
            InterviewQuestionItem(
                question: "Son kullanma tarihi geçmiş bir ürünle ne yapılır?",
                tip: "Tek cevap: ayrılır ve kaydı tutulur. \"Değerlendiririm\" demek yanlış cevaptır."
            )
        ],
        "Yiyecek İçecek Hizmetleri": [
            InterviewQuestionItem(
                question: "Mutfakta hijyene nasıl dikkat edersin?",
                tip: "Bıçak/tahta ayırma, el yıkama sıklığı ve soğuk zincir gibi örnekler ver."
            ),
            InterviewQuestionItem(
                question: "Misafirin siparişi yanlış geldiyse ne yaparsın?",
                tip: "Özür dilere, hızla düzeltir ve mutfağa bilgi verirsin; soğukkanlılık vurgusu önemli."
            )
        ],
        "Çocuk Gelişimi ve Eğitimi": [
            InterviewQuestionItem(
                question: "Ağlayan bir çocuğu nasıl sakinleştirirsin?",
                tip: "Dizine inip göz hizasıyla konuşmak, dikkatini oyunla dağıtmak gibi pratik yöntemler anlat."
            ),
            InterviewQuestionItem(
                question: "3 yaş grubuna uygun bir etkinlik örneği verir misin?",
                tip: "Yaşa uygunluğu vurgula: küçük kas gelişimi için parmak boyaması gibi kısa bir örnek yeter."
            )
        ],
        "Güzellik Hizmetleri": [
            InterviewQuestionItem(
                question: "Kullanılan aletlerin temizliği ve sterilizasyonu nasıl yapılır?",
                tip: "Araçların kişiye özel olduğu ve dezenfeksiyon adımlarını bildiğini göster."
            ),
            InterviewQuestionItem(
                question: "Memnun olmayan bir müşteriyle nasıl iletişim kurarsın?",
                tip: "Önce dinlemek, sonra düzeltme önerisi; güler yüzlü kalmanın önemini vurgula."
            )
        ],
        "Muhasebe ve Finansman": [
            InterviewQuestionItem(
                question: "Excel'de bir sütunun toplamını nasıl alırsın?",
                tip: "TOPLAM (SUM) formülü ve hücre aralığı seçimi; pratik yaptıysan örnekle destekle."
            ),
            InterviewQuestionItem(
                question: "Fatura ile irsaliye arasındaki fark nedir?",
                tip: "İrsaliye sevkiyatı, fatura bedeli belgelediğini kısaca söyleyebilsen yeterli."
            )
        ],
        "Adalet": [
            InterviewQuestionItem(
                question: "Adalet alanında gizlilik neden bu kadar önemlidir?",
                tip: "Dosyalardaki kişisel verilerin korunması ve yargı süreçlerinin güvenilirliğiyle bağla."
            ),
            InterviewQuestionItem(
                question: "Gelen bir evrakı nasıl düzenli arşivlarsın?",
                tip: "Tarih-no sıralaması ve defter kaydı gibi düzen alışkanlıklarından bahset."
            )
        ]
    ]

    /// Liste dışındaki alanlar için genel alan soruları.
    static let genericFieldQuestions: [InterviewQuestionItem] = [
        InterviewQuestionItem(
            question: "Bu alanda en temel becerin ne?",
            tip: "Okul atölyesinden somut bir beceri seç ve nasıl öğrendiğini kısaca anlat."
        ),
        InterviewQuestionItem(
            question: "Atölye derslerinde en çok ne yaptın?",
            tip: "Haftalık atölye saatlerinde ürettiğin bir işi anlatmak, çalışkan olduğunu gösterir."
        ),
        InterviewQuestionItem(
            question: "İş güvenliği kurallarına nasıl uyarsın?",
            tip: "Koruyucu ekipman ve yönergeye uymaktan 1-2 somut örnek ver."
        )
    ]

    /// Öğrencinin alanına göre ekstra mülakat soruları döner.
    static func questions(for field: String) -> [InterviewQuestionItem] {
        fieldQuestions[field] ?? genericFieldQuestions
    }
}
