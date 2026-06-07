package com.example.kiosk.settings

import android.content.Context
import androidx.room.Room
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
object DatabaseModule {

    @Provides
    @Singleton
    fun provideDatabase(@ApplicationContext context: Context): KioskDatabase {
        return Room.databaseBuilder(
            context,
            KioskDatabase::class.java,
            "kiosk_database"
        ).fallbackToDestructiveMigration().build()
    }

    @Provides
    fun provideSettingsDao(database: KioskDatabase): SettingsDao {
        return database.settingsDao()
    }
}
