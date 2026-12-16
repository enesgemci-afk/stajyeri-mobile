package com.stajyeri.android.ui.tools

import com.stajyeri.android.core.formatTrInt
import kotlin.math.floor
import kotlin.math.roundToInt

/**
 * 3308 / İMEP Teşvik ve Maliyet Motoru (B2B Simülatörü).
 *
 * Web kaynağı: `lib/incentiveEngine.ts` — metinler, sabitler ve hesaplama
 * **birebir** aynıdır (web paritesi kuralı).
 *
 * Mevzuat temeli:
 *  - 4857/3308 MD20: Çırak ücreti asgari ücretin %30'undan (işyerinde
 *    eğitilenler için %50 - kalfa), az olamaz.
 *  - İMEP (İşletmelerde Mesleki Eğitim Programı): çırak öğrenci başına
 *    aylık brüt asgari ücretin %30'u kadar işletmeye destek ödemesi;
 *    SGK primleri Hazine tarafından karşılanır.
 *  - Mesleki Eğitim Yönetmeliği MD 17/E: işletme çalışan sayısının
 *    en az %5'i, en fazla %10'u kadar MESEM öğrencisi alınabilir.
 *
 * Sabitler yıllık güncellenmelidir (asgari ücret zamları).
 */

/** 2025 brüt asgari ücret (TL/ay) */
const val GROSS_MIN_WAGE = 22_104

/** Hesaplamanın dayandığı asgari ücret yılı. */
const val WAGE_YEAR = 2025

/** Stajyer türü — web `InternType` ile birebir. */
enum class InternType(val wire: String, val label: String, val desc: String) {
    CIRAK(
        "cirak",
        "MESEM Çırağı (4+1 modeli)",
        "3308 kapsamında çıraklık sözleşmeli öğrenci. Ücret asgari ücretin %30’u; İMEP desteği tamamen karşılar.",
    ),
    KALFA(
        "kalfa",
        "MESEM Kalfası",
        "Kalfalık dönemi öğrencisi. Ücret asgari ücretin %50’si; %30’u İMEP’ten, %20’si işverenden.",
    ),
    MTAL(
        "mtal",
        "MTAL 12. Sınıf Stajyeri",
        "Meslek lisesi 3 gün staj modeli. Ücret zorunlu değil (önerilir); SGK primi devletçe karşılanır.",
    ),
    SUMMER(
        "summer",
        "Yaz Stajı / Beceri Eğitimi",
        "Okul sigortalı yaz stajı. Ücret tamamen isteğe bağlı; SGK primi devletçe karşılanır.",
    ),
}

/** Simülatör girdileri — web `SimInput` ile birebir. */
data class ImepSimInput(
    val internType: InternType,
    val employeeCount: Int,
    val inOsb: Boolean,
    /** İşverenin asgari ücret üzerinde ödemek istediği oran (0-100). */
    val extraWagePct: Int = 30,
)

/** Simülatör sonucu — web `SimResult` ile birebir. */
data class ImepSimResult(
    /** Öğrenci başına aylık brüt ücret (TL) */
    val wagePerIntern: Int,
    /** Devletten aylık destek (İMEP) — öğrenci başına (TL) */
    val imepSupport: Int,
    /** İşverene kalan aylık net maliyet — öğrenci başına (TL) */
    val employerCost: Int,
    /** İşveren maliyetinin ücrete oranı (%) */
    val employerCostPct: Int,
    /** SGK primi devletçe karşılanıyor mu */
    val sgkCovered: Boolean,
    /** Alınabilecek öğrenci alt/üst sınırı */
    val quotaMin: Int,
    val quotaMax: Int,
    /** Önerilen öğrenci sayısı kadar toplam aylık devlet desteği */
    val monthlySupportMax: Int,
    /** Yıllık toplam devlet desteği (12 ay) */
    val yearlySupportMax: Int,
    /** Güncel maliyet-dekompozisyon notları */
    val notes: List<String>,
)

/**
 * Kural motoru: girdiyi 3308/İMEP tablolarına göre hesaplar.
 * Web `simulateIncentives()` fonksiyonunun birebir karşılığıdır.
 */
object ImepSimulator {

    fun simulate(input: ImepSimInput): ImepSimResult {
        val employees = maxOf(1, input.employeeCount)
        val extra = input.extraWagePct.coerceIn(0, 100)

        // Çalışan sayısının %5 - %10’u arası öğrenci (Mesleki Eğitim Yönetmeliği 17/E)
        val quotaMin = maxOf(1, floor(employees * 0.05).toInt())
        val quotaMax = maxOf(quotaMin, floor(employees * 0.1).toInt())

        var wagePct = 0 // asgari ücretin yüzde olarak ücreti
        var imepPct = 0 // İMEP desteği (asgari ücretin %'si)
        val sgkCovered = true
        val notes = mutableListOf<String>()

        when (input.internType) {
            InternType.CIRAK -> {
                wagePct = 30
                imepPct = 30
                notes += "Çırak ücreti (asgari ücretin %30’u) İMEP desteğiyle birebir karşılanır — işverene aylık maliyeti 0 TL."
                notes += "SGK prim, iş kazası ve meslek hastalığı primleri Hazine tarafından ödenir."
            }

            InternType.KALFA -> {
                wagePct = 50
                imepPct = 30
                notes += "Kalfa ücretinin %30’u İMEP’den karşılanır; kalan %20’lik kısım işverene aittir."
                notes += "SGK primleri devletçe karşılanır."
            }

            InternType.MTAL -> {
                wagePct = extra // ücret zorunlu değil; öderse asgari üzerinden yüzde belirler
                imepPct = 0
                notes += "MTAL stajında ücret ödenmesi zorunlu değildir; öderseniz siz belirlersiniz."
                notes += "Öğrencünün SGK primi Mesleki ve Teknik Eğitimden Sorumlu Müsteşarlık bütçesinden karşılanır."
            }

            InternType.SUMMER -> {
                wagePct = extra
                imepPct = 0
                notes += "Yaz stajı/beceri eğitiminde ücret tamamen isteğe bağlıdır."
                notes += "SGK primi devlet tarafından karşılanır — öğrenci sigortalı olarak çalışır."
            }
        }

        val wagePerIntern = (GROSS_MIN_WAGE * wagePct / 100.0).roundToInt()
        val imepSupport = (GROSS_MIN_WAGE * imepPct / 100.0).roundToInt()
        val employerCost = maxOf(0, wagePerIntern - imepSupport)
        val employerCostPct =
            if (wagePerIntern > 0) (employerCost * 100.0 / wagePerIntern).roundToInt() else 0

        if (input.inOsb) {
            notes += "OSB üyesi işletmeler MESEM işbirliği başvurularında öncelikli değerlendirilir; OSB yönetimleri ek destek programları yürütebilir."
        } else {
            notes += "OSB dışı işletmeler de İMEP’den eşit şartlarla yararlanır; OSB üyeliği avantajı değerlendirme önceliğidir."
        }
        notes += "$WAGE_YEAR brüt asgari ücret baz alınmıştır: ${formatTrInt(GROSS_MIN_WAGE)} TL/ay."
        notes += "Hesaplama bilgilendirme amaçlıdır; kesin tutar için SGK/MEB biriminizden teyit alın."

        return ImepSimResult(
            wagePerIntern = wagePerIntern,
            imepSupport = imepSupport,
            employerCost = employerCost,
            employerCostPct = employerCostPct,
            sgkCovered = sgkCovered,
            quotaMin = quotaMin,
            quotaMax = quotaMax,
            monthlySupportMax = imepSupport * quotaMax,
            yearlySupportMax = imepSupport * quotaMax * 12,
            notes = notes,
        )
    }
}
