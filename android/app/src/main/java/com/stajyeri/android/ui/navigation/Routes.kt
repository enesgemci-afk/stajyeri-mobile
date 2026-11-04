package com.stajyeri.android.ui.navigation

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

    const val JOB_DETAIL = "job_detail/{jobId}"
    const val APPLY = "apply/{jobId}"
    const val STAJ_ENTRIES = "staj_entries/{applicationId}/{studentId}"

    fun jobDetail(jobId: String) = "job_detail/$jobId"
    fun apply(jobId: String) = "apply/$jobId"
    fun stajEntries(applicationId: String, studentId: String) =
        "staj_entries/$applicationId/$studentId"

    /** Alt sekme çubuğunun gösterildiği rotalar. */
    val tabRoutes = listOf(HOME, JOBS, FAVORITES, APPLICATIONS, PROFILE)

    /** Rota bir alt sekme mi? (ör. "jobs?query={query}" deseni için) */
    fun isTabRoute(route: String?): Boolean {
        if (route == null) return false
        return tabRoutes.any { tab -> route == tab || route.startsWith("$tab?") }
    }
}