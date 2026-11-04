package com.stajyeri.android.data.remote

import com.stajyeri.android.data.remote.dto.AuthSessionResponse
import com.stajyeri.android.data.remote.dto.AuthUserDto
import com.stajyeri.android.data.remote.dto.LoginRequest
import com.stajyeri.android.data.remote.dto.RecoverRequest
import com.stajyeri.android.data.remote.dto.RefreshRequest
import com.stajyeri.android.data.remote.dto.SignupRequest
import retrofit2.http.Body
import retrofit2.http.GET
import retrofit2.http.Headers
import retrofit2.http.POST

/** GoTrue (auth/v1) uçları — API_CONTRACT.md §1. */
interface AuthApi {

    @POST("auth/v1/token?grant_type=password")
    suspend fun login(@Body body: LoginRequest): AuthSessionResponse

    @Headers("Prefer: return=representation")
    @POST("auth/v1/signup")
    suspend fun signup(@Body body: SignupRequest): AuthSessionResponse

    @POST("auth/v1/token?grant_type=refresh_token")
    suspend fun refresh(@Body body: RefreshRequest): AuthSessionResponse

    @POST("auth/v1/recover")
    suspend fun recover(@Body body: RecoverRequest)

    @POST("auth/v1/logout")
    suspend fun logout()

    @GET("auth/v1/user")
    suspend fun getUser(): AuthUserDto
}