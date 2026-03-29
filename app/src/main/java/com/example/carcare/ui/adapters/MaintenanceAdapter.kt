package com.example.carcare.ui.adapters

import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.ImageView
import android.widget.TextView
import androidx.recyclerview.widget.RecyclerView
import com.example.carcare.R
import com.example.carcare.data.Maintenance
import com.example.carcare.utils.toRuDate

class MaintenanceAdapter : RecyclerView.Adapter<MaintenanceAdapter.MaintenanceViewHolder>() {

    private val items = mutableListOf<Maintenance>()

    fun submitList(newItems: List<Maintenance>) {
        items.clear()
        items.addAll(newItems)
        notifyDataSetChanged()
    }

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): MaintenanceViewHolder {
        val view =
            LayoutInflater.from(parent.context).inflate(R.layout.item_maintenance, parent, false)
        return MaintenanceViewHolder(view)
    }

    override fun onBindViewHolder(holder: MaintenanceViewHolder, position: Int) {
        holder.bind(items[position])
    }

    override fun getItemCount(): Int = items.size

    inner class MaintenanceViewHolder(itemView: View) : RecyclerView.ViewHolder(itemView) {
        private val type: TextView = itemView.findViewById(R.id.tvType)
        private val details: TextView = itemView.findViewById(R.id.tvDetails)
        private val cost: TextView = itemView.findViewById(R.id.tvCost)
        private val icon: ImageView = itemView.findViewById(R.id.ivRepair)

        fun bind(item: Maintenance) {
            type.text = item.type
            details.text = "Пробег: ${item.mileage} км\nДата: ${item.date.toRuDate()}"
            cost.text = String.format("%.2f ₽", item.cost)
            icon.setImageResource(R.drawable.ic_repair)
        }
    }
}
