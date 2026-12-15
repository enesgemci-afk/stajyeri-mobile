package com.stajyeri.android

import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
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
import com.stajyeri.android.ui.tools.FieldTestScreen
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
                    onOpenJournal = { applicationId, studentId ->
                        navController.navigate(Routes.stajEntries(applicationId, studentId))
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
                FieldTestScreen(onBack = { navController.popBackStack() })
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
                ),
            ) { entry ->
                StajEntriesScreen(
                    applicationId = entry.arguments?.getString("applicationId").orEmpty(),
                    studentId = entry.arguments?.getString("studentId").orEmpty(),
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