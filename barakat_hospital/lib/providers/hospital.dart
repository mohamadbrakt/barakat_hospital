import 'package:flutter/foundation.dart';
import '../models/models.dart';

const departments = ['العظمية', 'القلبية', 'الداخلية', 'الجراحة العامة', 'الأطفال',
  'النسائية والتوليد', 'العينية', 'الأذنية', 'الأسنان', 'الطوارئ', 'الأشعة والتحاليل'];

class Hospital extends ChangeNotifier {
  User? user;
  final users = [User('المدير', 'admin@barakat.sy', '0900000000', 'admin123', 'إداري')];
  int _next = 100;
  String newId(String p) => '$p${_next++}';

  final doctors = <Doctor>[
    for (var i = 0; i < departments.length; i++)
      Doctor('D${i + 1}', 'د. ${['سامر', 'ليلى', 'حسان', 'رنا', 'مازن', 'هبة', 'فادي', 'نور', 'ريم', 'طارق', 'دانا'][i]}',
          departments[i], '0000000${i + 10}', 'دمشق', 'إجازة في الطب البشري، اختصاص ${departments[i]}، خبرة ${5 + i} سنوات', 100 + i * 10),
  ];

  final patients = <Patient>[
    Patient('P1', 'أحمد الخطيب', '45', '000000101', 'حمص', 'ارتفاع ضغط الشريان', '2: 2026-10-03، 2026-11-10', 'مراجعة شهرية وتخطيط قلب', 'D2'),
    Patient('P2', 'سلمى حداد', '8', '000000102', 'دمشق', 'التهاب قصبات', '1: 2026-12-01', 'إكمال الدواء ثم مراجعة', 'D5'),
    Patient('P3', 'خالد يوسف', '33', '000000103', 'حلب', 'كسر في الساعد', '1: 2026-11-20', 'صورة متابعة وعلاج فيزيائي', 'D1'),
  ];

  final devices = [
    Device('الطبقي المحوري CT', '128 مقطع', 600),
    Device('الرنين المغناطيسي MRI', '1.5 تسلا', 900),
    Device('الإيكو', 'دوبلر ملون', 200),
    Device('الأشعة السينية', 'رقمي', 100),
    Device('غسيل الكلى', 'تصفية عالية التدفق', 350, available: false),
  ];

  final bookings = <Booking>[];
  // مصاريف ورواتب شهرية افتراضية
  final int salaries = 900, operating = 400;
  // إيرادات سابقة (عمليات) حسب القسم
  final base = <String, int>{'الجراحة العامة': 1500, 'النسائية والتوليد': 800, 'القلبية': 600};

  String? login(String email, String pass) {
    for (final u in users) {
      if (u.email == email && u.password == pass) {
        user = u;
        notifyListeners();
        return null;
      }
    }
    return 'البريد أو كلمة المرور غير صحيحة';
  }

  String? signUp(User u) {
    if (users.any((x) => x.email == u.email)) return 'البريد مسجل مسبقاً';
    users.add(u);
    notifyListeners();
    return null;
  }

  void change(VoidCallback f) {
    f();
    notifyListeners();
  }

  void removeDoctor(Doctor d) => change(() {
        doctors.remove(d);
        for (final p in patients) {
          if (p.doctorId == d.id) p.doctorId = null;
        }
      });

  // كل موعد مدته 30 دقيقة
  bool isFree(String resource, DateTime t) => !bookings.any(
      (b) => b.resource == resource && b.start.difference(t).inMinutes.abs() < 30);

  List<DateTime> suggest(String resource, DateTime day) {
    final open = DateTime(day.year, day.month, day.day, 9);
    return List.generate(16, (i) => open.add(Duration(minutes: 30 * i)))
        .where((t) => t.isAfter(DateTime.now()) && isFree(resource, t))
        .take(4)
        .toList();
  }

  int revenue(String dept) =>
      (base[dept] ?? 0) + bookings.where((b) => b.dept == dept).fold(0, (s, b) => s + b.price);
  int get total => departments.fold(0, (s, d) => s + revenue(d));
  int get net => total - salaries - operating;
}
