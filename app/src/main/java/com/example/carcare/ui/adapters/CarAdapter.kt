package com.example.carcare.ui.adapters

import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.ImageView
import android.widget.TextView
import androidx.recyclerview.widget.RecyclerView
import com.example.carcare.R
import com.example.carcare.data.Car

class CarAdapter(
    private val onClick: (Car) -> Unit,
) : RecyclerView.Adapter<CarAdapter.CarViewHolder>() {

    private val items = mutableListOf<Car>()

    fun submitList(newItems: List<Car>) {
        items.clear()
        items.addAll(newItems)
        notifyDataSetChanged()
    }

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): CarViewHolder {
        val view = LayoutInflater.from(parent.context).inflate(R.layout.item_car, parent, false)
        return CarViewHolder(view)
    }

    override fun onBindViewHolder(holder: CarViewHolder, position: Int) {
        holder.bind(items[position])
    }

    override fun getItemCount(): Int = items.size

    inner class CarViewHolder(itemView: View) : RecyclerView.ViewHolder(itemView) {
        private val title: TextView = itemView.findViewById(R.id.tvCarTitle)
        private val subtitle: TextView = itemView.findViewById(R.id.tvCarSubtitle)
        private val icon: ImageView = itemView.findViewById(R.id.ivCar)

        fun bind(car: Car) {
            title.text = "${car.brand} ${car.model}"
            subtitle.text = "Год: ${car.year} • Пробег: ${car.mileage} км"
            icon.setImageResource(R.drawable.ic_car)
            itemView.setOnClickListener { onClick(car) }
        }
    }
}
