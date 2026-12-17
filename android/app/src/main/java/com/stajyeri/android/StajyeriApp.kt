package com.stajyeri.android

import android.content.Context
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.navigation.NavController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.stajyeri.android.di.AppContainer
import com.stajyeri.android.ui.applications.ApplicationsScreen
import com.stajyeri.android.ui.auth.ForgotPasswordScreen
import com.stajyeri.android.ui.auth.LoginScreen
import com.stajyeri.android.ui.auth.RegisterScreen
import com.stajyeri.android.ui.components.StajyeriBottomBar
import com.stajyeri.android.ui.employer.EmployerJobFormScreen
import com.stajyeri.android.ui.employer.EmployerPanelScreen
import com.stajyeri.android.ui.favorites.FavoritesScreen
import com.stajyeri.android.ui.home.HomeScreen
import com.stajyeri.android.ui.jobs.JobDetailScreen
import com.stajyeri.android.ui.jobs.JobsScreen
import com.stajyeri.android.ui.apply.ApplyScreen
import com.stajyeri.android.ui.navigation.Routes
import com.stajyeri.android.ui.notifications.NotificationsScreen
import com.stajyeri.android.ui.profile.CvScreen
import com.stajyeri.android.ui.profile.ProfileScreen
import com.stajyeri.android.ui.rating.TrainerRatingScreen
import com.stajyeri.android.ui.splash.SplashScreen
import com.stajyeri.android.ui.staj.StajEntriesScreen
import com.stajyeri.android.ui.tools.BlogListScreen
import com.stajyeri.android.ui.tools.BlogPostScreen
import com.stajyeri.android.ui.tools.FieldTestScreen
import com.stajyeri.android.ui.tools.ImepSimulatorScreen
import com.stajyeri.android.ui.tools.InterviewScreen
import com.stajyeri.android.ui.tools.OnYaziScreen
import com.stajyeri.android.ui.tools.PatikaScreen
import com.stajyeri.android.ui.tools.ToolsHubScreen
import com.stajyeri.android.ui.tools.WageCalculatorScreen

/** Ekranların ViewModel'leri için uygulama konteynerine erişim. */
@Composable
fun rememberAppContainer(): AppContainer {
    val context = LocalContext.current
    return (context.applicationContext as StajyeriApplication).container
}

@Composable
fun StajyeriApp() {
    val navController = rememberNavController()
    val backStackEntry by navController.currentBackStackEntryAsState()
    val currentRoute = backStackEntry?.destination?.route
    val container = rememberAppContainer()

    Scaffold(
        containerColor = MaterialTheme.colorScheme.background,
        bottomBar = {
            if (Routes.isTabRoute(currentRoute)) {
                StajyeriBottomBar(
                    currentRoute = currentRoute?.substringBefore("?"),
                    onTabSelected = { route ->
                        // Taban olarak HOME kullanılır — graph'ın start destination'ı
                        // SPLASH'tır ve splash'ten çıkışta stack'ten SİLİNDİĞİ için
                        // findStartDestination().id ile popUpTo YAPILAMAZ (hedef
                        // stack'te yoksa AndroidX pop işlemini sessizce yok sayar ve
                        // her sekme değişimi yeni bir kayıt eklerdi → yığın şişer).
                        // HOME her zaman stack'tedir: kanonik bottom-nav paterni.
                        navController.navigate(route) {
                            popUpTo(Routes.HOME) {
                                saveState = true
                            }
                            launchSingleTop = true
                            restoreState = true
                        }
                    },
                )
            }
        },
    ) { innerPadding ->
        NavHost(
            navController = navController,
            startDestination = Routes.SPLASH,
            modifier = Modifier.padding(innerPadding),
        ) {
            composable(Routes.SPLASH) {
                SplashScreen(
                    configError = container.configErrorMessage,
                    onNavigateToHome = {
                        navController.navigate(Routes.HOME) {
                            popUpTo(Routes.SPLASH) { inclusive = true }
                        }
                    },
                    onNavigateToLogin = {
                        navController.navigate(Routes.LOGIN) {
                            popUpTo(Routes.SPLASH) { inclusive = true }
                        }
                    },
                )
            }

            composable(Routes.LOGIN) {
                LoginScreen(
                    onLoginSuccess = {
                        // Tüm yığını temizle: eski (misafir) HOME kaydı kalırsa
                        // geri tuşu bayat bir ana sayfaya döner ve üye bilgileri
                        // (isim, alan, CV oranı) eski ViewModel'de kalır.
                        navController.navigate(Routes.HOME) {
                            popUpTo(0) { inclusive = false }
                            launchSingleTop = true
                        }
                    },
                    onRegister = { navController.navigate(Routes.REGISTER) },
                    onForgotPassword = { navController.navigate(Routes.FORGOT) },
                )
            }

            composable(Routes.REGISTER) {
                RegisterScreen(
                    onBack = { navController.popBackStack() },
                    onRegistered = {
                        navController.navigate(Routes.LOGIN) {
                            popUpTo(Routes.LOGIN) { inclusive = true }
                        }
                    },
                )
            }

            composable(Routes.FORGOT) {
                ForgotPasswordScreen(onBack = { navController.popBackStack() })
            }

            composable(
                route = "jobs?query={query}",
                arguments = listOf(
                    navArgument("query") {
                        type = NavType.StringType
                        defaultValue = ""
                    }
                ),
            ) { entry ->
                JobsScreen(
                    initialQuery = entry.arguments?.getString("query").orEmpty(),
                    onOpenJob = { jobId -> navController.navigate(Routes.jobDetail(jobId)) },
                    onOpenFieldTest = { navController.navigate(Routes.FIELD_TEST) },
                    onOpenCv = { navController.navigate(Routes.CV) },
                    onOpenToolsHub = { navController.navigate(Routes.TOOLS_HUB) },
                    onOpenPatika = { navController.navigate(Routes.PATIKA) },
                    onOpenInterview = { navController.navigate(Routes.INTERVIEW) },
                    onRequireLogin = {
                        navController.navigate(Routes.LOGIN) {
                            launchSingleTop = true
                        }
                    },
                    onQuickApply = { jobId -> navController.navigate(Routes.apply(jobId)) },
                )
            }

            composable(Routes.HOME) {
                HomeScreen(
                    onOpenJob = { jobId -> navController.navigate(Routes.jobDetail(jobId)) },
                    onOpenJobs = { query ->
                        navController.navigate("jobs?query=" + android.net.Uri.encode(query))
                    },
                    onOpenNotifications = { navController.navigate(Routes.NOTIFICATIONS) },
                    onOpenWageCalculator = { navController.navigate(Routes.WAGE_CALCULATOR) },
                    onOpenFieldTest = { navController.navigate(Routes.FIELD_TEST) },
                    onOpenCv = { navController.navigate(Routes.CV) },
                    onOpenPatika = { navController.navigate(Routes.PATIKA) },
                    onOpenToolsHub = { navController.navigate(Routes.TOOLS_HUB) },
                    onOpenInterview = { navController.navigate(Routes.INTERVIEW) },
                    onOpenProfile = {
                        // Profil sekmesi — ana sayfadan açılırken de ana sayfa tabanı korunur.
                        navController.navigate(Routes.PROFILE) {
                            popUpTo(Routes.HOME) { saveState = true }
                            launchSingleTop = true
                            restoreState = true
                        }
                    },
                    onRequireLogin = {
                        // Çift tıklama iki giriş ekranı açmasın.
                        navController.navigate(Routes.LOGIN) {
                            launchSingleTop = true
                        }
                    },
                    onQuickApply = { jobId -> navController.navigate(Routes.apply(jobId)) },
                )
            }

            composable(Routes.FAVORITES) {
                FavoritesScreen(
                    onOpenJob = { jobId -> navController.navigate(Routes.jobDetail(jobId)) },
                    onOpenJobs = { navController.navigate("jobs") },
                )
            }

            composable(Routes.APPLICATIONS) {
                ApplicationsScreen(
                    onOpenJob = { jobId -> navController.navigate(Routes.jobDetail(jobId)) },
                    onOpenJournal = { applicationId, studentId, status ->
                        navController.navigate(Routes.stajEntries(applicationId, studentId, status))
                    },
                    onOpenRating = { applicationId, companyId, studentId ->
                        navController.navigate(Routes.trainerRating(applicationId, companyId, studentId))
                    },
                )
            }

            composable(Routes.PROFILE) {
                ProfileScreen(
                    onLogout = {
                        navController.navigate(Routes.LOGIN) {
                            popUpTo(0) { inclusive = true }
                        }
                    },
                    onOpenCv = { navController.navigate(Routes.CV) },
                    onOpenWageCalculator = { navController.navigate(Routes.WAGE_CALCULATOR) },
                    onOpenFieldTest = { navController.navigate(Routes.FIELD_TEST) },
                    onOpenToolsHub = { navController.navigate(Routes.TOOLS_HUB) },
                )
            }

            composable(Routes.NOTIFICATIONS) {
                NotificationsScreen(onBack = { navController.popBackStack() })
            }

            composable(Routes.CV) {
                CvScreen(onBack = { navController.popBackStack() })
            }

            composable(Routes.WAGE_CALCULATOR) {
                WageCalculatorScreen(onBack = { navController.popBackStack() })
            }

            composable(Routes.FIELD_TEST) {
                FieldTestScreen(
                    onBack = { navController.popBackStack() },
                    // Önerilen MESEM alanıyla ilan ekranı (iOS ile birebir aynı).
                    onOpenJobs = { query ->
                        if (query.isBlank()) {
                            navController.navigate(Routes.JOBS)
                        } else {
                            navController.navigate("jobs?query=" + android.net.Uri.encode(query))
                        }
                    },
                )
            }

            // ---------- Kariyer Araçları (web pariteliği) ----------
            composable(Routes.TOOLS_HUB) {
                ToolsHubScreen(
                    onBack = { navController.popBackStack() },
                    onOpenPatika = { navController.navigate(Routes.PATIKA) },
                    onOpenInterview = { navController.navigate(Routes.INTERVIEW) },
                    onOpenOnYazi = { navController.navigate(Routes.ON_YAZI) },
                    onOpenBlog = { navController.navigate(Routes.BLOG) },
                    onOpenImep = { navController.navigate(Routes.IMEP_SIMULATOR) },
                    onOpenEmployer = { navController.navigate(Routes.EMPLOYER_PANEL) },
                )
            }

            composable(Routes.PATIKA) {
                val context = LocalContext.current
                PatikaScreen(
                    onBack = { navController.popBackStack() },
                    onOpenLink = { href -> openContentLink(href, navController, context) },
                    // Seçili alanla filtrelenmiş ilan ekranı (iOS ile birebir aynı).
                    onOpenJobs = { query ->
                        if (query.isBlank()) {
                            navController.navigate(Routes.JOBS)
                        } else {
                            navController.navigate("jobs?query=" + android.net.Uri.encode(query))
                        }
                    },
                )
            }

            composable(Routes.INTERVIEW) {
                InterviewScreen(
                    onBack = { navController.popBackStack() },
                    // Mülkat provası web'de — mobil karşılığı yok, tarayıcıda açılır.
                    onOpenPractice = { context ->
                        openExternal(context, "/rehber/mulakat-provasi")
                    },
                )
            }

            composable(Routes.ON_YAZI) {
                OnYaziScreen(onBack = { navController.popBackStack() })
            }

            composable(Routes.BLOG) {
                BlogListScreen(
                    onBack = { navController.popBackStack() },
                    onOpenPost = { slug -> navController.navigate(Routes.blogPost(slug)) },
                )
            }

            // ---------- İşveren aracı: 3308 / İMEP Teşvik Simülatörü ----------
            composable(Routes.IMEP_SIMULATOR) {
                val context = LocalContext.current
                ImepSimulatorScreen(
                    onBack = { navController.popBackStack() },
                    onOpenLink = { href -> openExternal(context, href) },
                )
            }

            // ---------- İşveren Paneli ----------
            composable(Routes.EMPLOYER_PANEL) {
                val context = LocalContext.current
                EmployerPanelScreen(
                    onBack = { navController.popBackStack() },
                    onCreateJob = { navController.navigate(Routes.employerJobForm()) },
                    onEditJob = { jobId -> navController.navigate(Routes.employerJobForm(jobId)) },
                    onOpenLink = { href -> openExternal(context, href) },
                )
            }

            composable(
                route = Routes.EMPLOYER_JOB_FORM,
                arguments = listOf(
                    navArgument("jobId") {
                        type = NavType.StringType
                        defaultValue = ""
                    },
                ),
            ) { entry ->
                val jobId = entry.arguments?.getString("jobId").orEmpty()
                EmployerJobFormScreen(
                    jobId = jobId.ifBlank { null },
                    onBack = { navController.popBackStack() },
                    onSaved = { navController.popBackStack() },
                )
            }

            composable(
                route = Routes.BLOG_POST,
                arguments = listOf(navArgument("slug") { type = NavType.StringType }),
            ) { entry ->
                val context = LocalContext.current
                BlogPostScreen(
                    slug = entry.arguments?.getString("slug").orEmpty(),
                    onBack = { navController.popBackStack() },
                    onOpenPatika = { navController.navigate(Routes.PATIKA) },
                    onOpenMeslekRehberi = { openExternal(context, "/meslek") },
                    onOpenJobs = { navController.navigate(Routes.JOBS) { launchSingleTop = true } },
                    onOpenPost = { slug -> navController.navigate(Routes.blogPost(slug)) },
                )
            }

            composable(
                route = Routes.JOB_DETAIL,
                arguments = listOf(navArgument("jobId") { type = NavType.StringType }),
            ) { entry ->
                JobDetailScreen(
                    jobId = entry.arguments?.getString("jobId").orEmpty(),
                    onBack = { navController.popBackStack() },
                    onApply = { jobId -> navController.navigate(Routes.apply(jobId)) },
                    onOpenJob = { jobId -> navController.navigate(Routes.jobDetail(jobId)) },
                )
            }

            composable(
                route = Routes.APPLY,
                arguments = listOf(navArgument("jobId") { type = NavType.StringType }),
            ) { entry ->
                ApplyScreen(
                    jobId = entry.arguments?.getString("jobId").orEmpty(),
                    onBack = { navController.popBackStack() },
                    onDone = { navController.popBackStack() },
                )
            }

            composable(
                route = Routes.STAJ_ENTRIES,
                arguments = listOf(
                    navArgument("applicationId") { type = NavType.StringType },
                    navArgument("studentId") { type = NavType.StringType },
                    navArgument("status") { type = NavType.StringType },
                ),
            ) { entry ->
                StajEntriesScreen(
                    applicationId = entry.arguments?.getString("applicationId").orEmpty(),
                    studentId = entry.arguments?.getString("studentId").orEmpty(),
                    applicationStatus = entry.arguments?.getString("status").orEmpty(),
                    onBack = { navController.popBackStack() },
                )
            }

            composable(
                route = Routes.TRAINER_RATING,
                arguments = listOf(
                    navArgument("applicationId") { type = NavType.StringType },
                    navArgument("companyId") { type = NavType.StringType },
                    navArgument("studentId") { type = NavType.StringType },
                ),
            ) { entry ->
                TrainerRatingScreen(
                    applicationId = entry.arguments?.getString("applicationId").orEmpty(),
                    companyId = entry.arguments?.getString("companyId").orEmpty(),
                    studentId = entry.arguments?.getString("studentId").orEmpty(),
                    onBack = { navController.popBackStack() },
                )
            }
        }
    }
}

/**
 * Web içeriğindeki bağlantıyı mobil karşılığına yönlendirir.
 *
 * Staj Patikası / Blog içerikleri web'deki yolları (/ilanlar, /cv-olustur...)
 * referans alır. Mobil karşılığı olan yollar uygulama içinde açılır; karşılığı
 * olmayanlar (ör. teşvik rehberi) tarayıcıda stajyeri.net üzerinde açılır.
 */
private fun openContentLink(href: String, navController: NavController, context: Context) {
    when (href) {
        "/alan-secim" -> navController.navigate(Routes.FIELD_TEST)
        "/ilanlar" -> navController.navigate(Routes.JOBS) { launchSingleTop = true }
        "/cv-olustur" -> navController.navigate(Routes.CV)
        "/staj-ucretleri" -> navController.navigate(Routes.WAGE_CALCULATOR)
        "/patika" -> navController.navigate(Routes.PATIKA) { launchSingleTop = true }
        "/rehber/mulakat-sorulari" -> navController.navigate(Routes.INTERVIEW)
        "/rehber/onyazi" -> navController.navigate(Routes.ON_YAZI)
        "/blog" -> navController.navigate(Routes.BLOG) { launchSingleTop = true }
        else -> openExternal(context, href)
    }
}

/** Web adresini tarayıcıda açar. */
private fun openExternal(context: Context, href: String) {
    val url = if (href.startsWith("http")) href else "https://www.stajyeri.net$href"
    runCatching {
        context.startActivity(
            android.content.Intent(
                android.content.Intent.ACTION_VIEW,
                android.net.Uri.parse(url),
            ),
        )
    }
}