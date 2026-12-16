package com.stajyeri.android.data.remote.dto

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

/**
 * `simulator_leads` — web `/tesvik-simulasyon` danışmanlık formu ile birebir.
 *
 * Canlı veritabanında bu tablonun INSERT politikası yalnızca
 * `authenticated` rolüne (ve işveren tipine) açıktır; öğrenci oturumuyla
 * yazma denemesi 42501 alır. Mobil bu durumda kullanıcıya dürüst bir mesaj
 * gösterir ve web formuna yönlendirir (bkz. `ImepRepository`).
 */
@Serializable
data class SimulatorLeadInsert(
    @SerialName("company_name") val companyName: String? = null,
    @SerialName("contact_name") val contactName: String,
    val phone: String,
    @SerialName("employee_count") val employeeCount: Int? = null,
    @SerialName("intern_type") val internType: String? = null,
    @SerialName("in_osb") val inOsb: Boolean = true,
    @SerialName("estimated_support") val estimatedSupport: String? = null,
)
