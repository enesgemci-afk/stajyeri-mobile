package com.stajyeri.android.core

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.jsonPrimitive
import retrofit2.HttpException
import java.io.IOException

/** API'den gelen hata gövdesinin çözümlenmiş hali. */
data class ApiErrorBody(
    val apiCode: String? = null,
    val message: String? = null,
)

/** Uygulama genelinde taşınan, kullanıcıya gösterilebilir API hatası. */
class ApiException(
    val httpCode: Int = 0,
    val apiCode: String? = null,
    val rawMessage: String? = null,
    message: String = Messages.GENERIC,
    cause: Throwable? = null,
) : Exception(message, cause)

/** Oturum geçersiz olduğunda ekranların girişe yönlendirilmesi için. */
class SessionExpiredException(
    message: String = Messages.SESSION_EXPIRED,
) : Exception(message)

object ErrorMapper {

    private val json = Json {
        ignoreUnknownKeys = true
        isLenient = true
        coerceInputValues = true
    }

    /** Hata gövdesini (PostgREST veya GoTrue biçimi) güvenli biçimde okur. */
    fun parseErrorBody(raw: String?): ApiErrorBody {
        if (raw.isNullOrBlank()) return ApiErrorBody()
        return try {
            val element = json.parseToJsonElement(raw)
            if (element is JsonObject) {
                val code = listOfNotNull(
                    element["code"]?.jsonPrimitive?.contentOrNull,
                    element["error_code"]?.jsonPrimitive?.contentOrNull,
                    element["error"]?.jsonPrimitive?.contentOrNull,
                ).firstOrNull { it.isNotBlank() }
                val message = listOfNotNull(
                    element["message"]?.jsonPrimitive?.contentOrNull,
                    element["msg"]?.jsonPrimitive?.contentOrNull,
                    element["error_description"]?.jsonPrimitive?.contentOrNull,
                    element["error"]?.jsonPrimitive?.contentOrNull,
                ).firstOrNull { it.isNotBlank() }
                ApiErrorBody(apiCode = code, message = message)
            } else {
                ApiErrorBody(message = raw)
            }
        } catch (t: Throwable) {
            ApiErrorBody(message = raw)
        }
    }

    fun fromHttp(e: HttpException): ApiException {
        val httpCode = e.code()
        val raw = try {
            e.response()?.errorBody()?.string()
        } catch (t: Throwable) {
            null
        }
        val body = parseErrorBody(raw)
        return ApiException(
            httpCode = httpCode,
            apiCode = body.apiCode,
            rawMessage = body.message,
            message = mapMessage(httpCode, body),
            cause = e,
        )
    }

    /** Herhangi bir throwable'ı kullanıcı mesajı taşıyan ApiException'a çevirir. */
    fun from(throwable: Throwable?): ApiException = when (throwable) {
        null -> ApiException(message = Messages.GENERIC)
        is ApiException -> throwable
        is SessionExpiredException -> ApiException(
            httpCode = 401,
            message = throwable.message ?: Messages.SESSION_EXPIRED,
            cause = throwable,
        )
        is HttpException -> fromHttp(throwable)
        is IOException -> ApiException(message = Messages.NETWORK, cause = throwable)
        is IllegalArgumentException -> ApiException(message = throwable.message ?: Messages.GENERIC, cause = throwable)
        else -> ApiException(message = Messages.GENERIC, cause = throwable)
    }

    fun toUserMessage(throwable: Throwable?): String = from(throwable).message ?: Messages.GENERIC

    private fun mapMessage(httpCode: Int, body: ApiErrorBody): String {
        val text = "${body.message.orEmpty()} ${body.apiCode.orEmpty()}".trLower()
        return when {
            text.contains("already registered") ||
                text.contains("already been registered") ||
                text.contains("user_already_exists") ||
                text.contains("email_exists") ||
                text.contains("email_address_already") -> Messages.EMAIL_ALREADY_REGISTERED

            text.contains("invalid login credentials") ||
                text.contains("invalid_credentials") ||
                text.contains("invalid_grant") ||
                text.contains("invalid credentials") -> Messages.INVALID_CREDENTIALS

            text.contains("email not confirmed") ||
                text.contains("email_not_confirmed") -> Messages.EMAIL_NOT_CONFIRMED

            text.contains("password should be at least") ||
                text.contains("password is too weak") ||
                text.contains("weak_password") -> Messages.WEAK_PASSWORD

            text.contains("unable to validate email") ||
                text.contains("email_address_invalid") ||
                text.contains("invalid email") -> Messages.INVALID_EMAIL

            text.contains("row-level security") ||
                body.apiCode == "42501" -> "Bu işlem için yetkiniz yok."

            text.contains("user not found") -> "Kullanıcı bulunamadı."

            body.apiCode == "23505" -> "Bu kayıt zaten mevcut."

            httpCode == 429 -> "Çok fazla deneme yaptınız. Lütfen bir süre sonra tekrar deneyin."
            httpCode == 401 -> Messages.SESSION_EXPIRED
            httpCode in 500..599 -> "Sunucuda bir sorun oluştu. Lütfen daha sonra tekrar deneyin."
            else -> Messages.GENERIC
        }
    }
}