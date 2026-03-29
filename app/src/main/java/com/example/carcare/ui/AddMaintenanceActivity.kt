package com.example.carcare.ui

import android.app.DatePickerDialog
import android.os.Bundle
import android.widget.ArrayAdapter
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.example.carcare.R
import com.example.carcare.data.AppDatabase
import com.example.carcare.data.Maintenance
import com.example.carcare.databinding.ActivityAddMaintenanceBinding
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.util.Calendar

class AddMaintenanceActivity : AppCompatActivity() {

    private lateinit var binding: ActivityAddMaintenanceBinding
    private val db by lazy { AppDatabase.getInstance(this) }
    private var carId: Int = -1
    private var selectedDate: Long = System.currentTimeMillis()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityAddMaintenanceBinding.inflate(layoutInflater)
        setContentView(binding.root)

        setSupportActionBar(binding.toolbar)
        supportActionBar?.setDisplayHomeAsUpEnabled(true)

        carId = intent.getIntExtra(HomeActivity.EXTRA_CAR_ID, -1)
        if (carId == -1) {
            finish()
            return
        }

        setupSpinner()
        binding.etDate.setText(getString(R.string.today_label))

        binding.etDate.setOnClickListener { showDatePicker() }
        binding.btnSaveMaintenance.setOnClickListener { saveMaintenance() }
    }

    override fun onSupportNavigateUp(): Boolean {
        finish()
        return true
    }

    private fun setupSpinner() {
        val adapter = ArrayAdapter.createFromResource(
            this,
            R.array.maintenance_types,
            android.R.layout.simple_spinner_item,
        )
        adapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item)
        binding.spinnerType.adapter = adapter
    }

    private fun showDatePicker() {
        val calendar = Calendar.getInstance()
        calendar.timeInMillis = selectedDate

        val dialog = DatePickerDialog(
            this,
            { _, year, month, dayOfMonth ->
                val picked = Calendar.getInstance()
                picked.set(year, month, dayOfMonth, 0, 0, 0)
                selectedDate = picked.timeInMillis
                binding.etDate.setText(String.format("%02d.%02d.%d", dayOfMonth, month + 1, year))
            },
            calendar.get(Calendar.YEAR),
            calendar.get(Calendar.MONTH),
            calendar.get(Calendar.DAY_OF_MONTH),
        )
        dialog.show()
    }

    private fun saveMaintenance() {
        val type = binding.spinnerType.selectedItem?.toString().orEmpty()
        val mileage = binding.etMileage.text.toString().trim().toIntOrNull()
        val cost = binding.etCost.text.toString().trim().replace(',', '.').toDoubleOrNull()

        if (type.isEmpty() || mileage == null || cost == null) {
            Toast.makeText(this, "Заполните все поля корректно", Toast.LENGTH_SHORT).show()
            return
        }

        val item = Maintenance(
            carId = carId,
            type = type,
            mileage = mileage,
            date = selectedDate,
            cost = cost,
        )

        lifecycleScope.launch {
            withContext(Dispatchers.IO) { db.maintenanceDao().insert(item) }
            Toast.makeText(this@AddMaintenanceActivity, "ТО добавлено", Toast.LENGTH_SHORT).show()
            finish()
        }
    }
}
