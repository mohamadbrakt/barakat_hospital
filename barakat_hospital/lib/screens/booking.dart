import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/hospital.dart';
import '../utils/theme.dart';
import '../widgets/common.dart';

class BookingPage extends StatefulWidget {
  final bool devices;
  const BookingPage({super.key, required this.devices});
  @override
  State<BookingPage> createState() => _BookingState();
}

class _BookingState extends State<BookingPage> {
  String? resource, patient;

  String stamp(DateTime t) =>
      '${t.year}-${t.month}-${t.day}  ${t.hour}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> book(Hospital h, String dept, int price) async {
    final now = DateTime.now();
    final day = await showDatePicker(
        context: context, initialDate: now, firstDate: now, lastDate: now.add(const Duration(days: 90)));
    if (day == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
    if (time == null || !mounted) return;
    final start = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    if (start.isBefore(DateTime.now())) {
      toast(context, 'لا يمكن الحجز في وقت مضى');
    } else if (!h.isFree(resource!, start)) {
      final free = h.suggest(resource!, day).map(stamp).join('\n');
      info(context, 'يوجد تضارب في الموعد', free.isEmpty ? 'لا أوقات متاحة هذا اليوم' : 'أوقات بديلة:\n$free');
    } else {
      h.change(() => h.bookings.add(Booking(resource!, patient!, dept, start, price)));
      toast(context, 'تم الحجز');
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = context.watch<Hospital>();
    final options = <String, (String, String, int)>{
      if (widget.devices)
        for (final d in h.devices.where((d) => d.available)) d.name: (d.name, 'الأشعة والتحاليل', d.price)
      else
        for (final d in h.doctors) d.id: ('${d.name} - ${d.dept}', d.dept, d.fee),
    };
    final chosen = options[resource];
    final names = h.patients.map((p) => p.name).toSet();
    return page([
      if (widget.devices)
        for (final d in h.devices)
          tile(d.name, '${d.specs} | ${money(d.price)}',
              trailing: Text(d.available ? 'متاح' : 'قيد الصيانة',
                  style: TextStyle(color: d.available ? Colors.green : Colors.red))),
      DropdownButton<String>(
        hint: Text(widget.devices ? 'اختر الجهاز' : 'اختر الطبيب'),
        value: chosen == null ? null : resource,
        isExpanded: true,
        items: [for (final o in options.entries) DropdownMenuItem(value: o.key, child: Text(o.value.$1))],
        onChanged: (v) => setState(() => resource = v),
      ),
      DropdownButton<String>(
        hint: const Text('اختر المريض'),
        value: names.contains(patient) ? patient : null,
        isExpanded: true,
        items: [for (final n in names) DropdownMenuItem(value: n, child: Text(n))],
        onChanged: (v) => setState(() => patient = v),
      ),
      if (chosen != null) Text('التكلفة: ${money(chosen.$3)}'),
      FilledButton(
          onPressed: chosen == null || !names.contains(patient) ? null : () => book(h, chosen.$2, chosen.$3),
          child: const Text('اختيار الموعد والحجز')),
      for (final b in h.bookings.where((b) => options.containsKey(b.resource)))
        tile('${b.patient} | ${options[b.resource]!.$1}', stamp(b.start)),
    ]);
  }
}
