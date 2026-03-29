package com.example.carcare.data

import androidx.room.Dao
import androidx.room.Delete
import androidx.room.Insert
import androidx.room.Query
import androidx.room.Update

@Dao
interface MaintenanceDao {
    @Insert
    suspend fun insert(item: Maintenance): Long

    @Update
    suspend fun update(item: Maintenance)

    @Delete
    suspend fun delete(item: Maintenance)

    @Query("SELECT * FROM maintenance WHERE carId = :carId ORDER BY date DESC, id DESC")
    suspend fun getByCarId(carId: Int): List<Maintenance>

    @Query("SELECT COALESCE(SUM(cost), 0) FROM maintenance WHERE carId = :carId")
    suspend fun getTotalCostByCarId(carId: Int): Double
}
