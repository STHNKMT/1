package com.example.carcare.ui

import android.content.Intent
import android.os.Bundle
import android.view.View
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import androidx.recyclerview.widget.LinearLayoutManager
import com.example.carcare.R
import com.example.carcare.data.AppDatabase
import com.example.carcare.databinding.ActivityCarDetailBinding
import com.example.carcare.ui.adapters.MaintenanceAdapter
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class CarDetailActivity : AppCompatActivity() {

    private lateinit var binding: ActivityCarDetailBinding
    private lateinit var adapter: MaintenanceAdapter
    private val db by lazy { AppDatabase.getInstance(this) }
    private var carId: Int = -1

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityCarDetailBinding.inflate(layoutInflater)
        setContentView(binding.root)

        setSupportActionBar(binding.toolbar)
        supportActionBar?.setDisplayHomeAsUpEnabled(true)

        carId = intent.getIntExtra(HomeActivity.EXTRA_CAR_ID, -1)
        if (carId == -1) {
            finish()
            return
        }

        adapter = MaintenanceAdapter()
        binding.recyclerMaintenance.layoutManager = LinearLayoutManager(this)
        binding.recyclerMaintenance.adapter = adapter

        binding.fabAddMaintenance.setOnClickListener {
            startActivity(
                Intent(this, AddMaintenanceActivity::class.java).putExtra(
                    HomeActivity.EXTRA_CAR_ID,
                    carId,
                ),
            )
            overridePendingTransition(R.anim.slide_in_right, R.anim.slide_out_left)
        }
    }

    override fun onResume() {
        super.onResume()
        loadData()
    }

    override fun onSupportNavigateUp(): Boolean {
        finish()
        return true
    }

    private fun loadData() {
        lifecycleScope.launch {
            val car = withContext(Dispatchers.IO) { db.carDao().getCarById(carId) } ?: return@launch
            val maintenance = withContext(Dispatchers.IO) { db.maintenanceDao().getByCarId(carId) }
            val total = withContext(Dispatchers.IO) { db.maintenanceDao().getTotalCostByCarId(carId) }

            binding.tvCarTitle.text = "${car.brand} ${car.model}"
            binding.tvCarInfo.text = "Год: ${car.year} • Пробег: ${car.mileage} км"
            binding.tvTotalCost.text = String.format("Общие расходы: %.2f ₽", total)

            adapter.submitList(maintenance)
            binding.tvEmptyMaintenance.visibility =
                if (maintenance.isEmpty()) View.VISIBLE else View.GONE
        }
    }
}
