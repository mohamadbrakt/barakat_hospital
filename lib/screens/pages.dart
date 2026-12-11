import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/hospital.dart';
import '../utils/theme.dart';
import '../widgets/common.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});
  @override
  Widget build(BuildContext context) {
    final h = context.watch<Hospital>();
    final today = h.bookings.where((b) => DateUtils.isSameDay(b.start, DateTime.now())).length;
    final stats = {
      'الأقسام': departments.length,
      'الأطباء': h.doctors.length,
      'المرضى الحاليون': h.patients.where((p) => !p.cured).length,
      'مواعيد اليوم': today,
    };
    return Container(
        decoration: const BoxDecoration(image: DecorationImage(image: AssetImage('assets/day.jpg'), fit: BoxFit.cover)),
        child: page([
      const Card(child: Padding(padding: EdgeInsets.all(12), child: Text('مشفى البركات: رعاية طبية متكاملة على مدار الساعة', style: TextStyle(fontSize: 22, color: deep)))),
      Wrap(children: [
        for (final s in stats.entries)
          SizedBox(width: 170, child: tile('${s.value}', s.key)),
      ]),
      for (final d in departments)
        tile(d, 'عدد الأطباء: ${h.doctors.where((x) => x.dept == d).length}',
            onTap: () => info(context, d,
                h.doctors.where((x) => x.dept == d).map((x) => x.name).join('\n'))),
    ]));
  }
}

class Doctors extends StatefulWidget {
  const Doctors({super.key});
  @override
  State<Doctors> createState() => _DoctorsState();
}

class _DoctorsState extends State<Doctors> {
  String? dept;

  Future<void> add(Hospital h) async {
    final v = await ask(context, 'طبيب في قسم $dept',
        ['الاسم', 'الرقم الوطني', 'السكن', 'الشهادات والخبرات']);
    if (v != null) h.change(() => h.doctors.add(Doctor(h.newId('D'), v[0], dept!, v[1], v[2], v[3], 150)));
  }

  @override
  Widget build(BuildContext context) {
    final h = context.watch<Hospital>();
    return page([
      DropdownButton<String?>(
        value: dept,
        isExpanded: true,
        items: [
          const DropdownMenuItem(value: null, child: Text('كل الأقسام')),
          for (final d in departments) DropdownMenuItem(value: d, child: Text(d)),
        ],
        onChanged: (v) => setState(() => dept = v),
      ),
      FilledButton(
          onPressed: dept == null ? null : () => add(h),
          child: Text(dept == null ? 'اختر قسماً لإضافة طبيب' : 'إضافة طبيب')),
      for (final d in h.doctors.where((x) => dept == null || x.dept == dept))
        tile(d.name, d.dept, onTap: () {
          final mine = h.patients.where((p) => p.doctorId == d.id).toList();
          info(context, d.name,
              'المعرف: ${d.id}\nالرقم الوطني: ${d.nationalId}\nالسكن: ${d.address}\n${d.cv}\n'
              'المرضى (${mine.length}): ${mine.map((p) => p.name).join('، ')}');
        }, trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => h.removeDoctor(d))),
    ]);
  }
}

class Patients extends StatelessWidget {
  const Patients({super.key});

  Future<void> add(BuildContext context, Hospital h) async {
    final v = await ask(context, 'مريض جديد', ['الاسم', 'العمر', 'الرقم الشخصي', 'السكن',
      'الحالة المرضية', 'العلاجات السابقة وتواريخها', 'خطة العلاج', 'معرف الطبيب (مثل D1)']);
    if (v == null || !context.mounted) return;
    if (!h.doctors.any((d) => d.id == v[7])) {
      toast(context, 'لا يوجد طبيب بهذا المعرف');
      return;
    }
    h.change(() => h.patients.add(Patient(h.newId('P'), v[0], v[1], v[2], v[3], v[4], v[5], v[6], v[7])));
  }

  @override
  Widget build(BuildContext context) {
    final h = context.watch<Hospital>();
    return page([
      FilledButton(onPressed: () => add(context, h), child: const Text('إضافة مريض')),
      for (final p in h.patients)
        tile(p.name, p.cured ? 'تم الشفاء' : 'قيد العلاج',
            onTap: () => info(context, p.name,
                'العمر: ${p.age}\nالرقم: ${p.nationalId}\nالسكن: ${p.address}\nالحالة: ${p.condition}\n'
                'العلاجات السابقة: ${p.history}\nالمتبقي: ${p.plan}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Switch(value: p.cured, activeColor: Colors.green, onChanged: (v) => h.change(() => p.cured = v)),
              IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => h.change(() => h.patients.remove(p))),
            ])),
    ]);
  }
}

class Finance extends StatelessWidget {
  const Finance({super.key});
  @override
  Widget build(BuildContext context) {
    final h = context.watch<Hospital>();
    return page([
      tile('إجمالي الإيرادات', money(h.total)),
      tile('الرواتب', money(h.salaries)),
      tile('المصاريف التشغيلية', money(h.operating)),
      Card(
          color: h.net >= 0 ? Colors.green.shade50 : Colors.red.shade50,
          child: ListTile(title: const Text('صافي الربح'), subtitle: Text(money(h.net)))),
      for (final d in departments) tile(d, money(h.revenue(d))),
    ]);
  }
}

class Contact extends StatelessWidget {
  const Contact({super.key});
  @override
  Widget build(BuildContext context) => page([
        tile('العنوان', 'دمشق (عنوان تجريبي)'),
        tile('الطوارئ', '110'),
        tile('البريد', 'info@barakat.example'),
        FilledButton(
            onPressed: () async {
              final v = await ask(context, 'استفسار أو شكوى', ['الاسم', 'الرسالة']);
              if (v != null && context.mounted) toast(context, 'تم استلام رسالتك (تجريبي)');
            },
            child: const Text('إرسال استفسار أو شكوى')),
      ]);
}
