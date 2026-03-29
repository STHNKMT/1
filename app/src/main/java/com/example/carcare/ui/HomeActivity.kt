package com.example.carcare.ui

import android.content.Intent
import android.os.Bundle
import android.view.View
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import androidx.recyclerview.widget.LinearLayoutManager
import com.example.carcare.R
import com.example.carcare.data.AppDatabase
import com.example.carcare.databinding.ActivityHomeBinding
import com.example.carcare.ui.adapters.CarAdapter
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class HomeActivity : AppCompatActivity() {

    private lateinit var binding: ActivityHomeBinding
    private lateinit var adapter: CarAdapter
    private val db by lazy { AppDatabase.getInstance(this) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityHomeBinding.inflate(layoutInflater)
        setContentView(binding.root)

        setSupportActionBar(binding.toolbar)

        adapter = CarAdapter { car ->
            startActivity(Intent(this, CarDetailActivity::class.java).putExtra(EXTRA_CAR_ID, car.id))
            overridePendingTransition(android.R.anim.fade_in, android.R.anim.fade_out)
        }

        binding.recyclerCars.layoutManager = LinearLayoutManager(this)
        binding.recyclerCars.adapter = adapter

        binding.fabAddCar.setOnClickListener {
            startActivity(Intent(this, AddCarActivity::class.java))
            overridePendingTransition(R.anim.slide_in_right, R.anim.slide_out_left)
        }
    }

    override fun onResume() {
        super.onResume()
        loadCars()
    }

    private fun loadCars() {
        lifecycleScope.launch {
            val cars = withContext(Dispatchers.IO) { db.carDao().getAllCars() }
            adapter.submitList(cars)
            binding.emptyState.visibility = if (cars.isEmpty()) View.VISIBLE else View.GONE
        }
    }

    companion object {
        const val EXTRA_CAR_ID = "extra_car_id"
    }
}
