package com.stajyeri.android.data.repository

import com.stajyeri.android.core.ApiException
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.data.remote.StudentApi
import com.stajyeri.android.data.remote.dto.SimulatorLeadInsert

/**
 * İMEP / 3308 Teşvik Simülatörü — danışmanlık talebi (lead) gönderimi.
 *
 * Web karşılığı: `app/tesvik-simulasyon/page.tsx` → `simulator_leads` insert.
 *
 * ⚠️ Canlı veritabanı gerçeği (2026-12-16): `simulator_leads` tablosunda
 * INSERT politikası yalnızca işveren tipindeki `authenticated` rollere açık.
 * Öğrenci oturumuyla (ve anon ile) yazma denemesi **42501** ile reddedilir.
 * Mobil bu durumda hata mesajını gizlemez; kullanıcıya durumu açıkça söyler ve
 * web formuna yönlendirir. Sözleşme: `shared/API_CONTRACT.md` §3.4.
 */
class ImepRepository(
    private val studentApi: StudentApi,
) {

    /**
     * Danışmanlık talebini gönderir.
     *
     * @return başarılıysa `Result.success(Unit)`, yetki hatasında
     *         [Messages.IMEP_LEAD_FORBIDDEN] mesajlı hata.
     */
    suspend fun submitLead(lead: SimulatorLeadInsert): Result<Unit> {
        return try {
            studentApi.createSimulatorLead(lead)
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(mapLeadError(t))
        }
    }

    private fun mapLeadError(t: Throwable): ApiException {
        val error = ErrorMapper.from(t)
        val raw = error.rawMessage.orEmpty()
        val isPolicyError = error.apiCode == "42501" ||
            raw.contains("row-level security", ignoreCase = true) ||
            raw.contains("permission denied", ignoreCase = true)
        return if (isPolicyError) {
            ApiException(
                httpCode = error.httpCode,
                apiCode = error.apiCode,
                rawMessage = error.rawMessage,
                message = com.stajyeri.android.core.Messages.IMEP_LEAD_FORBIDDEN,
                cause = t,
            )
        } else {
            error
        }
    }
}
