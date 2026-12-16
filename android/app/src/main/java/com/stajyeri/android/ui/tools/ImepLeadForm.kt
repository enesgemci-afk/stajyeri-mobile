package com.stajyeri.android.ui.tools

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Phone
import androidx.compose.material.icons.rounded.Send
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.stajyeri.android.core.Messages
import com.stajyeri.android.core.formatTrInt
import com.stajyeri.android.data.remote.dto.SimulatorLeadInsert
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.SuccessSoft
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong
import kotlinx.coroutines.launch

/**
 * Ücretsiz İMEP danışmanlığı talep formu.
 *
 * Web karşılığı: `app/tesvik-simulasyon/page.tsx` → "Ücretsiz İMEP danışmanlığı
 * isteyin" kartı. Metinler birebir aynıdır.
 *
 * Canlı veritabanı gerçeği: `simulator_leads` INSERT politikası öğrenci
 * oturumuna kapalıdır (42501). Bu durumda form dürüst bir hata mesajı gösterir
 * ve kullanıcıyı web formuna yönlendirir — sessizce kaydedilmiş gibi davranmaz.
 */
@Composable
fun ImepLeadForm(
    internType: InternType,
    employeeCount: Int,
    inOsb: Boolean,
    result: ImepSimResult,
    onOpenWeb: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    val container = rememberAppContainer()
    val scope = rememberCoroutineScope()

    var companyName by rememberSaveable { mutableStateOf("") }
    var contactName by rememberSaveable { mutableStateOf("") }
    var phone by rememberSaveable { mutableStateOf("") }
    var sending by rememberSaveable { mutableStateOf(false) }
    var sent by rememberSaveable { mutableStateOf(false) }
    var errorMessage by rememberSaveable { mutableStateOf<String?>(null) }

    StajyeriCard(modifier = modifier) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                Icons.Rounded.Phone,
                contentDescription = null,
                tint = Primary,
                modifier = Modifier.size(18.dp),
            )
            Spacer(Modifier.width(8.dp))
            Text(
                text = "Ücretsiz İMEP danışmanlığı isteyin",
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Black),
                color = TextStrong,
            )
        }
        Spacer(Modifier.height(6.dp))
        Text(
            text = "Hesabınızı uzmanımız teyit etsin; 1 iş günü içinde sizi arayalım. Ücretsizdir, taahhüt yoktur.",
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
        )

        if (sent) {
            Spacer(Modifier.height(14.dp))
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(SuccessSoft, RoundedCornerShape(Dimens.radiusMd))
                    .padding(12.dp),
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(
                        Icons.Rounded.CheckCircle,
                        contentDescription = null,
                        tint = Success,
                        modifier = Modifier.size(20.dp),
                    )
                    Spacer(Modifier.width(10.dp))
                    Text(
                        text = Messages.IMEP_LEAD_SENT,
                        style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),
                        color = Success,
                    )
                }
            }
            return@StajyeriCard
        }

        Spacer(Modifier.height(14.dp))
        StajyeriTextField(
            value = companyName,
            onValueChange = { companyName = it },
            label = "İşletme adı (opsiyonel)",
            placeholder = "Örn: Eren Otomotiv Ltd. Şti.",
        )
        Spacer(Modifier.height(10.dp))
        StajyeriTextField(
            value = contactName,
            onValueChange = { contactName = it },
            label = "Ad Soyad *",
            placeholder = "Örn: Ahmet Yılmaz",
        )
        Spacer(Modifier.height(10.dp))
        StajyeriTextField(
            value = phone,
            onValueChange = { phone = it },
            label = "Telefon *",
            placeholder = "05XX XXX XX XX",
            keyboardType = KeyboardType.Phone,
        )

        errorMessage?.let { message ->
            Spacer(Modifier.height(12.dp))
            NoticeCard(
                text = message,
                icon = Icons.Rounded.Phone,
                containerColor = DangerSoft,
                contentColor = Danger,
            )
        }

        Spacer(Modifier.height(14.dp))
        PrimaryButton(
            text = if (sending) "Gönderiliyor…" else "Beni Arayın — Ücretsiz",
            onClick = {
                val name = contactName.trim()
                val phoneValue = phone.trim()
                if (name.isEmpty() || phoneValue.isEmpty()) {
                    errorMessage = Messages.IMEP_LEAD_FORM_INVALID
                    return@PrimaryButton
                }
                errorMessage = null
                sending = true
                scope.launch {
                    val lead = SimulatorLeadInsert(
                        companyName = companyName.trim().ifEmpty { null },
                        contactName = name,
                        phone = phoneValue,
                        employeeCount = employeeCount,
                        internType = internType.wire,
                        inOsb = inOsb,
                        estimatedSupport = "Aylık ${formatTrInt(result.imepSupport)} TL/öğrenci · " +
                            "yıllık en fazla ${formatTrInt(result.yearlySupportMax)} TL",
                    )
                    container.imepRepository.submitLead(lead)
                        .onSuccess {
                            sending = false
                            sent = true
                            errorMessage = null
                        }
                        .onFailure {
                            sending = false
                            errorMessage = it.message ?: Messages.GENERIC
                        }
                }
            },
            enabled = !sending,
            loading = sending,
            leadingIcon = Icons.Rounded.Send,
        )

        if (errorMessage != null) {
            Spacer(Modifier.height(8.dp))
            SecondaryButton(
                text = "Web'den talep oluştur",
                onClick = { onOpenWeb("/tesvik-simulasyon") },
                leadingIcon = Icons.Rounded.Phone,
            )
        }

        Spacer(Modifier.height(12.dp))
        Text(
            text = "Bilgileriniz yalnızca danışmanlık talebiniz için kullanılır, KVKK kapsamında korunur.",
            style = MaterialTheme.typography.bodySmall,
            color = TextMuted,
        )
    }
}
