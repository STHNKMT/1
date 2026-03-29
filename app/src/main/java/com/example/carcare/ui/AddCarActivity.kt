package com.example.carcare.ui

import android.os.Bundle
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.example.carcare.data.AppDatabase
import com.example.carcare.data.Car
import com.example.carcare.databinding.ActivityAddCarBinding
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class AddCarActivity : AppCompatActivity() {

    private lateinit var binding: ActivityAddCarBinding
    private val db by lazy { AppDatabase.getInstance(this) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityAddCarBinding.inflate(layoutInflater)
        setContentView(binding.root)

        setSupportActionBar(binding.toolbar)
        supportActionBar?.setDisplayHomeAsUpEnabled(true)

        binding.btnSaveCar.setOnClickListener { saveCar() }
    }

    override fun onSupportNavigateUp(): Boolean {
        finish()
        return true
    }

    private fun saveCar() {
        val brand = binding.etBrand.text.toString().trim()
        val model = binding.etModel.text.toString().trim()
        val year = binding.etYear.text.toString().trim().toIntOrNull()
        val mileage = binding.etMileage.text.toString().trim().toIntOrNull()

        if (brand.isEmpty() || model.isEmpty() || year == null || mileage == null) {
            Toast.makeText(this, "Заполните все поля корректно", Toast.LENGTH_SHORT).show()
            return
        }

        val car = Car(brand = brand, model = model, year = year, mileage = mileage)

        lifecycleScope.launch {
            withContext(Dispatchers.IO) { db.carDao().insert(car) }
            Toast.makeText(this@AddCarActivity, "Автомобиль добавлен", Toast.LENGTH_SHORT).show()
            finish()
        }
    }
}
