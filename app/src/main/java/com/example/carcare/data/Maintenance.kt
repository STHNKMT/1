package com.example.carcare.data

import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.Index
import androidx.room.PrimaryKey

@Entity(
    tableName = "maintenance",
    foreignKeys = [
        ForeignKey(
            entity = Car::class,
            parentColumns = ["id"],
            childColumns = ["carId"],
            onDelete = ForeignKey.CASCADE,
        ),
    ],
    indices = [Index("carId")],
)
data class Maintenance(
    @PrimaryKey(autoGenerate = true) val id: Int = 0,
    val carId: Int,
    val type: String,
    val mileage: Int,
    val date: Long,
    val cost: Double,
)
