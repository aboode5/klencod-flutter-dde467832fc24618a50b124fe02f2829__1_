import 'package:flutter/material.dart';

/// المهن والأعمال المتوفرة على المنصة
const List<String> kProfessions = [
  'بنّاء',
  'نجّار',
  'كهربائي',
  'سباك (تمديدات مياه)',
  'حدّاد',
  'دهّان',
  'بلاط وسيراميك',
  'جبّاص (جبصين)',
  'فني تكييف وتبريد',
  'ألمنيوم وزجاج',
  'ميكانيكي سيارات',
  'كهربائي سيارات',
  'لحّام',
  'سائق',
  'طبّاخ',
  'خيّاط',
  'بستاني (حدائق)',
  'عامل نظافة',
  'عامل عام',
  'مصمم ديكور',
  'تركيب أثاث',
  'حلاق',
];

/// المحافظات العراقية
const List<String> kCities = [
  'بغداد',
  'البصرة',
  'الموصل',
  'أربيل',
  'النجف',
  'كربلاء',
  'كركوك',
  'السليمانية',
  'دهوك',
  'الأنبار',
  'ديالى',
  'بابل',
  'واسط',
  'صلاح الدين',
  'ذي قار',
  'ميسان',
  'القادسية',
  'المثنى',
];

/// أنواع الأجرة
const List<String> kSalaryTypes = ['يومي', 'شهري', 'عن المهمة'];

/// حالة الوظيفة
const String kJobOpen = 'open';
const String kJobAssigned = 'assigned';
const String kJobDone = 'done';

/// حالة طلب التقديم
const String kAppPending = 'pending';
const String kAppAccepted = 'accepted';
const String kAppRejected = 'rejected';

const Map<String, String> kJobStatusLabels = {
  kJobOpen: 'متاحة',
  kJobAssigned: 'تم التعاقد',
  kJobDone: 'منجزة',
};

const Map<String, String> kAppStatusLabels = {
  kAppPending: 'قيد المراجعة',
  kAppAccepted: 'مقبول ✅',
  kAppRejected: 'مرفوض',
};

IconData professionIcon(String profession) {
  switch (profession) {
    case 'بنّاء':
      return Icons.construction;
    case 'نجّار':
      return Icons.carpenter;
    case 'كهربائي':
      return Icons.electrical_services;
    case 'سباك (تمديدات مياه)':
      return Icons.plumbing;
    case 'حدّاد':
      return Icons.hardware;
    case 'دهّان':
      return Icons.format_paint;
    case 'بلاط وسيراميك':
      return Icons.grid_on;
    case 'جبّاص (جبصين)':
      return Icons.view_agenda;
    case 'فني تكييف وتبريد':
      return Icons.ac_unit;
    case 'ألمنيوم وزجاج':
      return Icons.window;
    case 'ميكانيكي سيارات':
      return Icons.build;
    case 'كهربائي سيارات':
      return Icons.battery_charging_full;
    case 'لحّام':
      return Icons.local_fire_department;
    case 'سائق':
      return Icons.local_taxi;
    case 'طبّاخ':
      return Icons.restaurant;
    case 'خيّاط':
      return Icons.checkroom;
    case 'بستاني (حدائق)':
      return Icons.grass;
    case 'عامل نظافة':
      return Icons.cleaning_services;
    case 'مصمم ديكور':
      return Icons.chair;
    case 'تركيب أثاث':
      return Icons.weekend;
    case 'حلاق':
      return Icons.content_cut;
    default:
      return Icons.handyman;
  }
}

/// تنسيق الوقت النسبي بالعربية
String timeAgo(DateTime? date) {
  if (date == null) return '';
  final diff = DateTime.now().difference(date);
  if (diff.inSeconds < 60) return 'الآن';
  if (diff.inMinutes < 60) return 'قبل ${diff.inMinutes} دقيقة';
  if (diff.inHours < 24) return 'قبل ${diff.inHours} ساعة';
  if (diff.inDays < 7) return 'قبل ${diff.inDays} يوم';
  if (diff.inDays < 30) return 'قبل ${(diff.inDays / 7).floor()} أسبوع';
  if (diff.inDays < 365) return 'قبل ${(diff.inDays / 30).floor()} شهر';
  return 'قبل ${(diff.inDays / 365).floor()} سنة';
}

/// تنسيق الأجرة بالدينار العراقي
String formatSalary(num salary, String salaryType) {
  final s = salary % 1 == 0 ? salary.toInt().toString() : salary.toString();
  return '$s د.ع ($salaryType)';
}
