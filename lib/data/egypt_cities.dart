/// Egyptian governorates (capital coordinates) for the manual city picker.
class City {
  const City(this.ar, this.en, this.lat, this.lng);
  final String ar;
  final String en;
  final double lat;
  final double lng;
  String name(String locale) => locale == 'ar' ? ar : en;
}

const List<City> egyptCities = [
  City('القاهرة', 'Cairo', 30.0444, 31.2357),
  City('الجيزة', 'Giza', 30.0131, 31.2089),
  City('الإسكندرية', 'Alexandria', 31.2001, 29.9187),
  City('القليوبية (بنها)', 'Qalyubia (Banha)', 30.4660, 31.1848),
  City('الشرقية (الزقازيق)', 'Sharqia (Zagazig)', 30.5877, 31.5020),
  City('الدقهلية (المنصورة)', 'Dakahlia (Mansoura)', 31.0409, 31.3785),
  City('الغربية (طنطا)', 'Gharbia (Tanta)', 30.7865, 31.0004),
  City('المنوفية (شبين الكوم)', 'Monufia (Shibin El Kom)', 30.5526, 31.0090),
  City('البحيرة (دمنهور)', 'Beheira (Damanhur)', 31.0341, 30.4682),
  City('كفر الشيخ', 'Kafr El Sheikh', 31.1107, 30.9388),
  City('دمياط', 'Damietta', 31.4165, 31.8133),
  City('بورسعيد', 'Port Said', 31.2653, 32.3019),
  City('الإسماعيلية', 'Ismailia', 30.5965, 32.2715),
  City('السويس', 'Suez', 29.9668, 32.5498),
  City('شمال سيناء (العريش)', 'North Sinai (Arish)', 31.1316, 33.7984),
  City('جنوب سيناء (الطور)', 'South Sinai (El Tor)', 28.2410, 33.6222),
  City('الفيوم', 'Faiyum', 29.3084, 30.8428),
  City('بني سويف', 'Beni Suef', 29.0661, 31.0994),
  City('المنيا', 'Minya', 28.1099, 30.7503),
  City('أسيوط', 'Asyut', 27.1783, 31.1859),
  City('سوهاج', 'Sohag', 26.5591, 31.6957),
  City('قنا', 'Qena', 26.1551, 32.7160),
  City('الأقصر', 'Luxor', 25.6872, 32.6396),
  City('أسوان', 'Aswan', 24.0889, 32.8998),
  City('البحر الأحمر (الغردقة)', 'Red Sea (Hurghada)', 27.2579, 33.8116),
  City('الوادي الجديد (الخارجة)', 'New Valley (Kharga)', 25.4390, 30.5586),
  City('مطروح (مرسى مطروح)', 'Matrouh (Marsa Matrouh)', 31.3543, 27.2373),
];
