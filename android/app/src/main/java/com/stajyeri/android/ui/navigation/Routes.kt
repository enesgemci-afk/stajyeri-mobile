package com.stajyeri.android.ui.navigation

import android.net.Uri

/** Uygulama rotaları (Navigation Compose). */
object Routes {
    const val SPLASH = "splash"
    const val LOGIN = "login"
    const val REGISTER = "register"
    const val FORGOT = "forgot"

    const val HOME = "home"
    const val JOBS = "jobs"
    const val FAVORITES = "favorites"
    const val APPLICATIONS = "applications"
    const val PROFILE = "profile"

    const val NOTIFICATIONS = "notifications"
    const val CV = "cv"
    const val WAGE_CALCULATOR = "wage_calculator"
    const val FIELD_TEST = "field_test"

    // Kariyer Araçları
    const val TOOLS_HUB = "tools_hub"
    const val PATIKA = "patika"
    const val INTERVIEW = "interview"
    const val ON_YAZI = "on_yazi"
    const val BLOG = "blog"

    // İşveren aracı — 3308 / İMEP Teşvik Simülatörü (web `/tesvik-simulasyon`)
    const val IMEP_SIMULATOR = "imep_simulator"

    // İşveren Paneli — iki taraflı pazaryerinin işveren tarafı
    const val EMPLOYER_PANEL = "employer_panel"
    const val EMPLOYER_JOB_FORM = "employer_job_form?jobId={jobId}"

    const val JOB_DETAIL = "job_detail/{jobId}"
    const val APPLY = "apply/{jobId}"
    const val STAJ_ENTRIES = "staj_entries/{applicationId}/{studentId}/{status}"
    const val TRAINER_RATING = "trainer_rating/{applicationId}/{companyId}/{studentId}"
    const val BLOG_POST = "blog/{slug}"

    // Argümanlar URL-encode edilir: Navigation string argümanlarını çözer
    // (NavType.StringType → Uri.decode), böylece '/' , '?' ve boşluk gibi
    // karakterler rota desenini bozmaz. Arama sorgusu da aynı şekilde encode
    // edildiği için tutarlı davranış sağlanır.
    fun jobDetail(jobId: String) = "job_detail/${Uri.encode(jobId)}"
    fun apply(jobId: String) = "apply/${Uri.encode(jobId)}"
    fun stajEntries(applicationId: String, studentId: String, status: String) =
        "staj_entries/${Uri.encode(applicationId)}/${Uri.encode(studentId)}/${Uri.encode(status)}"

    /** Staj Kalite Puanı — onaylı başvurudan işletmeyi değerlendirme. */
    fun trainerRating(applicationId: String, companyId: String, studentId: String) =
        "trainer_rating/${Uri.encode(applicationId)}/${Uri.encode(companyId)}/${Uri.encode(studentId)}"

    /** Kariyer blogu yazısı — slug URL-encode edilir. */
    fun blogPost(slug: String) = "blog/${Uri.encode(slug)}"

    /** İşveren ilan formu — jobId boşsa yeni ilan. */
    fun employerJobForm(jobId: String? = null): String =
        if (jobId.isNullOrBlank()) "employer_job_form?jobId=" else "employer_job_form?jobId=${Uri.encode(jobId)}"

    /** Alt sekme çubuğunun gösterildiği rotalar. */
    val tabRoutes = listOf(HOME, JOBS, FAVORITES, APPLICATIONS, PROFILE)

    /** Rota bir alt sekme mi? (ör. "jobs?query={query}" deseni için) */
    fun isTabRoute(route: String?): Boolean {
        if (route == null) return false
        return tabRoutes.any { tab -> route == tab || route.startsWith("$tab?") }
    }
}