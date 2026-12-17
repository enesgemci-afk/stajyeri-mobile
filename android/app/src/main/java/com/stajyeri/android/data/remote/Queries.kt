package com.stajyeri.android.data.remote

/**
 * PostgREST `select` sorguları — API_CONTRACT.md §4'teki sorgularla birebir.
 */
object Queries {

    // §4.1 İlan listesi
    const val JOB_LIST_SELECT =
        "id,title,field_name,program_type,city,district,quota,has_lunch,has_shuttle,wage_info,created_at," +
            "company_details(company_name,has_master_trainer,logo_url,logo_color)"

    // §4.2 İlan detayı
    const val JOB_DETAIL_SELECT =
        "*,company_details(company_name,has_master_trainer,logo_url,logo_color)"

    // §4.5 Başvurularım
    // company_details(id) eklenir: onaylı başvurudan işletmeyi değerlendirmek için gerekir.
    const val APPLICATION_SELECT =
        "*,job_posts(id,title,field_name,program_type,city,district,created_at,company_details(id,company_name))"

    const val STUDENT_PROFILE_SELECT = "id,profile_id,field_name,education_level,school_name,created_at"
    const val PROFILE_SELECT = "id,full_name,phone,user_type,avatar_url,created_at,is_admin,premium_until"
    const val CV_SELECT = "id,profile_id,full_name,phone,email,city,education_level,field_name,school_name,about,skills,experiences,photo_url,created_at,updated_at"
    const val NOTIFICATION_SELECT = "id,profile_id,type,title,body,link,is_read,created_at"
    const val NOTIFICATION_COUNT_SELECT = "id"
    const val APPLICATION_ID_SELECT = "id"

    /**
     * §4.1.1 Başvuru sayısı — **yalnızca** `job_id`.
     * Gizlilik: telefon / mesaj / doğum yılı hiçbir zaman okunmaz.
     */
    const val APPLICATION_JOB_ID_SELECT = "job_id"

    const val STAJ_ENTRY_SELECT =
        "id,application_id,student_id,entry_date,work_done,hours,created_at"

    // §4.10 Staj Kalite Puanı — yalnızca SAYISAL boyutlar.
    // Gizlilik: yorum / öğrenci adı / usta adı başka öğrencilere gösterilmez.
    const val TRAINER_RATING_DIMENSIONS_SELECT =
        "company_id,safety,education_quality,respect,wage_order,would_recommend"

    // Kendi değerlendirmem (tek kayıt) — yalnızca sahibi okuyabilir.
    const val MY_TRAINER_RATING_SELECT =
        "id,application_id,company_id,created_at,trainer_name," +
            "safety,education_quality,respect,wage_order,comment,would_recommend"
}