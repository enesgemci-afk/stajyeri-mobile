//
//  ImepSimulator.swift
//  Stajyeri
//
//  3308 / İMEP Teşvik ve Maliyet Motoru (B2B Simülatör).
//
//  Web kaynağı: `lib/incentiveEngine.ts` — metinler, sabitler ve hesaplama
//  **birebir** aynıdır (web paritesi kuralı).
//
//  Mevzuat temeli:
//   - 4857/3308 MD20: Çırak ücreti asgari ücretin %30'undan (işyerinde
//     eğitilenler için %50 - kalfa), az olamaz.
//   - İMEP (İşletmelerde Mesleki Eğitim Programı): çırak öğrenci başına
//     aylık brüt asgari ücretin %30'u kadar işletmeye destek ödemesi;
//     SGK primleri Hazine tarafından karşılanır.
//   - Mesleki Eğitim Yönetmeliği MD 17/E: işletme çalışan sayısının
//     en az %5'i, en fazla %10'u kadar MESEM öğrencisi alınabilir.
//
//  Sabitler yıllık güncellenmelidir (asgari ücret zamları).
//

import Foundation

/// 2025 brüt asgari ücret (TL/ay)
let imepGrossMinWage: Int = 22_104

/// Hesaplamanın dayandığı asgari ücret yılı.
let imepWageYear: Int = 2025

/// Stajyer türü — web `InternType` ile birebir.
enum ImepInternType: String, CaseIterable, Identifiable {
    case cirak
    case kalfa
    case mtal
    case summer

    var id: String { rawValue }

    var label: String {
        switch self {
        case .cirak: return "MESEM Çırağı (4+1 modeli)"
        case .kalfa: return "MESEM Kalfası"
        case .mtal: return "MTAL 12. Sınıf Stajyeri"
        case .summer: return "Yaz Stajı / Beceri Eğitimi"
        }
    }

    var detail: String {
        switch self {
        case .cirak:
            return "3308 kapsamında çıraklık sözleşmeli öğrenci. Ücret asgari ücretin %30’u; İMEP desteği tamamen karşılar."
        case .kalfa:
            return "Kalfalık dönemi öğrencisi. Ücret asgari ücretin %50’si; %30’u İMEP’ten, %20’si işverenden."
        case .mtal:
            return "Meslek lisesi 3 gün staj modeli. Ücret zorunlu değil (önerilir); SGK primi devletçe karşılanır."
        case .summer:
            return "Okul sigortalı yaz stajı. Ücret tamamen isteğe bağlı; SGK primi devletçe karşılanır."
        }
    }
}

/// Simülatör girdileri — web `SimInput` ile birebir.
struct ImepSimInput {
    var internType: ImepInternType
    var employeeCount: Int
    var inOsb: Bool
    /// İşverenin asgari ücret üzerinde ödemek istediği oran (0-100).
    var extraWagePct: Int = 30
}

/// Simülatör sonucu — web `SimResult` ile birebir.
struct ImepSimResult {
    /// Öğrenci başına aylık brüt ücret (TL)
    var wagePerIntern: Int
    /// Devletten aylık destek (İMEP) — öğrenci başına (TL)
    var imepSupport: Int
    /// İşverene kalan aylık net maliyet — öğrenci başına (TL)
    var employerCost: Int
    /// İşveren maliyetinin ücrete oranı (%)
    var employerCostPct: Int
    /// SGK primi devletçe karşılanıyor mu
    var sgkCovered: Bool
    /// Alınabilecek öğrenci alt/üst sınırı
    var quotaMin: Int
    var quotaMax: Int
    /// Önerilen öğrenci sayısı kadar toplam aylık devlet desteği
    var monthlySupportMax: Int
    /// Yıllık toplam devlet desteği (12 ay)
    var yearlySupportMax: Int
    /// Güncel maliyet-dekompozisyon notları
    var notes: [String]
}

/// Kural motoru: girdiyi 3308/İMEP tablolarına göre hesaplar.
/// Web `simulateIncentives()` fonksiyonunun birebir karşılığıdır.
enum ImepSimulator {

    static func simulate(_ input: ImepSimInput) -> ImepSimResult {
        let employees = max(1, input.employeeCount)
        let extra = min(100, max(0, input.extraWagePct))

        // Çalışan sayısının %5 - %10'u arası öğrenci (Mesleki Eğitim Yönetmeliği 17/E)
        let quotaMin = max(1, Int(floor(Double(employees) * 0.05)))
        let quotaMax = max(quotaMin, Int(floor(Double(employees) * 0.1)))

        var wagePct = 0      // asgari ücretin yüzde olarak ücreti
        var imepPct = 0      // İMEP desteği (asgari ücretin %'si)
        let sgkCovered = true
        var notes: [String] = []

        switch input.internType {
        case .cirak:
            wagePct = 30
            imepPct = 30
            notes.append("Çırak ücreti (asgari ücretin %30’u) İMEP desteğiyle birebir karşılanır — işverene aylık maliyeti 0 TL.")
            notes.append("SGK prim, iş kazası ve meslek hastalığı primleri Hazine tarafından ödenir.")
        case .kalfa:
            wagePct = 50
            imepPct = 30
            notes.append("Kalfa ücretinin %30’u İMEP’den karşılanır; kalan %20’lik kısım işverene aittir.")
            notes.append("SGK primleri devletçe karşılanır.")
        case .mtal:
            wagePct = extra
            imepPct = 0
            notes.append("MTAL stajında ücret ödenmesi zorunlu değildir; öderseniz siz belirlersiniz.")
            notes.append("Öğrencünün SGK primi Mesleki ve Teknik Eğitimden Sorumlu Müsteşarlık bütçesinden karşılanır.")
        case .summer:
            wagePct = extra
            imepPct = 0
            notes.append("Yaz stajı/beceri eğitiminde ücret tamamen isteğe bağlıdır.")
            notes.append("SGK primi devlet tarafından karşılanır — öğrenci sigortalı olarak çalışır.")
        }

        let wagePerIntern = Int(round(Double(imepGrossMinWage * wagePct) / 100.0))
        let imepSupport = Int(round(Double(imepGrossMinWage * imepPct) / 100.0))
        let employerCost = max(0, wagePerIntern - imepSupport)
        let employerCostPct = wagePerIntern > 0
            ? Int(round(Double(employerCost) / Double(wagePerIntern) * 100.0))
            : 0

        if input.inOsb {
            notes.append("OSB üyesi işletmeler MESEM işbirliği başvurularında öncelikli değerlendirilir; OSB yönetimleri ek destek programları yürütebilir.")
        } else {
            notes.append("OSB dışı işletmeler de İMEP’den eşit şartlarla yararlanır; OSB üyeliği avantajı değerlendirme önceliğidir.")
        }
        notes.append("\(imepWageYear) brüt asgari ücret baz alınmıştır: \(imepFormatInt(imepGrossMinWage)) TL/ay.")
        notes.append("Hesaplama bilgilendirme amaçlıdır; kesin tutar için SGK/MEB biriminizden teyit alın.")

        return ImepSimResult(wagePerIntern: wagePerIntern,
                              imepSupport: imepSupport,
                              employerCost: employerCost,
                              employerCostPct: employerCostPct,
                              sgkCovered: sgkCovered,
                              quotaMin: quotaMin,
                              quotaMax: quotaMax,
                              monthlySupportMax: imepSupport * quotaMax,
                              yearlySupportMax: imepSupport * quotaMax * 12,
                              notes: notes)
    }
}

/// "22.104" biçiminde Türkçe tam sayı gösterimi.
/// Web'deki `Number.toLocaleString('tr-TR')` ile **birebir** aynı çıktıyı verir.
func imepFormatInt(_ value: Int) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.locale = Locale(identifier: "tr_TR")
    formatter.maximumFractionDigits = 0
    formatter.minimumFractionDigits = 0
    return formatter.string(from: NSNumber(value: value)) ?? String(value)
}
