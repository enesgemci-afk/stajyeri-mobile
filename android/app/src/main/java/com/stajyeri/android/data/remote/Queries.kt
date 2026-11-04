package com.stajyeri.android.data.remote

/**
 * PostgREST `select` sorguları — API_CONTRACT.md §4'teki sorgularla birebir.
 */
object Queries {

    // §4.1 İlan listesi
    const val JOB_LIST_SELECT =
        "id,title,field_name,program_type,city,district,quota,has_lunch,has_shuttle,wage_info,created_at," +
            "company_details(company_name,logo_url,logo_color)"

    // §4.2 İlan detayı
    const val JOB_DETAIL_SELECT =
        "*,company_details(company_name,has_master_trainer,logo_url,logo_color)"

    // §4.5 Başvurularım
    const val APPLICATION_SELECT =
        "*,job_posts(id,title,field_name,program_type,city,district,created_at,company_details(company_name))"

    const val STUDENT_PROFILE_SELECT = "id,profile_id,field_name,education_level,school_name,created_at"
    const val PROFILE_SELECT = "id,full_name,phone,user_type,avatar_url,created_at,is_admin,premium_until"
    const val CV_SELECT = "id,profile_id,full_name,phone,email,city,education_level,field_name,school_name,about,skills,experiences,photo_url,created_at,updated_at"
    const val NOTIFICATION_SELECT = "id,profile_id,type,title,body,link,is_read,created_at"
    const val NOTIFICATION_COUNT_SELECT = "id"
    const val FAVORITE_SELECT = "job_id"
    const val JOB_ALERT_SELECT = "field_name,city"
    const val APPLICATION_ID_SELECT = "id"
    const val STAJ_ENTRY_SELECT =
        "id,application_id,student_id,entry_date,work_done,hours,created_at"
}