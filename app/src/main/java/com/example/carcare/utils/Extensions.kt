package com.example.carcare.utils

import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

fun Long.toRuDate(): String {
    val formatter = SimpleDateFormat("dd.MM.yyyy", Locale("ru", "RU"))
    return formatter.format(Date(this))
}
