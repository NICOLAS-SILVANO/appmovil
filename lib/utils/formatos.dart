String dateToString(DateTime fecha) {
  return '${fecha.day}/${fecha.month}/${fecha.year}';
}

int comparaFechas(DateTime f1, DateTime f2) {
  if (f1.year == f2.year && f1.month == f2.month && f1.day == f2.day) {
    return 0;
  } else if ((f1.year > f2.year) ||
      (f1.year == f2.year && f1.month > f2.month) ||
      (f1.year == f2.year && f1.month == f2.month && f1.day > f2.day)) {
    return 1;
  } else {
    return -1;
  }
}
