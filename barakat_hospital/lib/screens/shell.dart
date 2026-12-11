import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hospital.dart';
import '../widgets/common.dart';
import 'booking.dart';
import 'pages.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final h = context.watch<Hospital>();
    final admin = h.user!.role == 'إداري';
    final staff = h.user!.role != 'مريض';
    final items = <(String, IconData, Widget)>[
      ('الرئيسية', Icons.dashboard, const Dashboard()),
      if (staff) ('الأطباء', Icons.medical_services, const Doctors()),
      if (staff) ('المرضى', Icons.people, const Patients()),
      ('المواعيد', Icons.event, const BookingPage(key: ValueKey('doc'), devices: false)),
      ('الأجهزة', Icons.monitor_heart, const BookingPage(key: ValueKey('dev'), devices: true)),
      if (admin) ('المالية', Icons.payments, const Finance()),
      ('تواصل معنا', Icons.call, const Contact()),
    ];
    final wide = MediaQuery.sizeOf(context).width > 800;
    Widget menu(bool drawer) => ListView(children: [
          for (var i = 0; i < items.length; i++)
            ListTile(
              leading: Icon(items[i].$2),
              title: Text(items[i].$1),
              selected: i == index,
              onTap: () {
                setState(() => index = i);
                if (drawer) Navigator.pop(context);
              },
            ),
        ]);
    return Scaffold(
      appBar: AppBar(title: const Logo(), actions: [
        IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout),
            onPressed: () => h.change(() => h.user = null)),
      ]),
      drawer: wide ? null : Drawer(child: menu(true)),
      body: Row(children: [
        if (wide) SizedBox(width: 210, child: menu(false)),
        Expanded(child: items[index].$3),
      ]),
    );
  }
}
