package com.stajyeri.android

import android.app.Application
import com.stajyeri.android.di.AppContainer

class StajyeriApplication : Application() {

    lateinit var container: AppContainer
        private set

    override fun onCreate() {
        super.onCreate()
        container = AppContainer(this)
    }
}