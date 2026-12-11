import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/hospital.dart';
import '../widgets/common.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthState();
}

class _AuthState extends State<AuthScreen> {
  bool signUp = true;
  String role = 'مريض';
  final c = List.generate(4, (_) => TextEditingController());

  @override
  void dispose() {
    for (final x in c) {
      x.dispose();
    }
    super.dispose();
  }

  void submit() {
    final h = context.read<Hospital>();
    final v = c.map((x) => x.text.trim()).toList();
    if (v[0].isEmpty || v[1].isEmpty || (signUp && (v[2].isEmpty || v[3].isEmpty))) {
      toast(context, 'املأ جميع الحقول');
      return;
    }
    final error = signUp ? h.signUp(User(v[2], v[0], v[3], v[1], role)) : h.login(v[0], v[1]);
    if (error != null) {
      toast(context, error);
    } else if (signUp) {
      c[1].clear();
      setState(() => signUp = false);
      toast(context, 'تم إنشاء الحساب، سجّل دخولك الآن');
    }
  }

  Widget field(int i, String label) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: TextField(controller: c[i], obscureText: i == 1, decoration: InputDecoration(labelText: label)));

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(fit: StackFit.expand, children: [
          Image.asset('assets/bg.jpg', fit: BoxFit.cover),
          const ColoredBox(color: Color(0x9906142E)),
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(children: [
                  const Text('Barakat Hospital', textDirection: TextDirection.ltr,
                      style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: Colors.white)),
                  const Text('★★★★★', style: TextStyle(fontSize: 24, color: Colors.amber)),
                  const Text('11 قسماً طبياً، طوارئ 24 ساعة، طبقي محوري ورنين وإيكو وأشعة (معلومات تجريبية)',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white)),
                  Card(clipBehavior: Clip.antiAlias, child: Column(children: [
                    Image.asset('assets/or.jpg', height: 200, width: double.infinity, fit: BoxFit.cover),
                    const ListTile(title: Text('غرف عمليات مجهزة'), subtitle: Text('إضاءة جراحية ومراقبة مستمرة للعلامات الحيوية')),
                  ])),
                  Card(clipBehavior: Clip.antiAlias, child: Column(children: [
                    Image.asset('assets/mri.jpg', height: 200, width: double.infinity, fit: BoxFit.cover),
                    const ListTile(title: Text('الرنين المغناطيسي'), subtitle: Text('تصوير دقيق للدماغ والمفاصل والعمود الفقري')),
                  ])),
                  Card(clipBehavior: Clip.antiAlias, child: Column(children: [
                    Image.asset('assets/xray.jpg', height: 200, width: double.infinity, fit: BoxFit.cover),
                    const ListTile(title: Text('الأشعة والتشخيص'), subtitle: Text('كادر يقرأ الصور على شاشات رقمية')),
                  ])),
                  const Card(child: ListTile(
                    leading: Icon(Icons.event_available, size: 40),
                    title: Text('حجز ذكي'), subtitle: Text('مواعيد بدون تضارب، مع اقتراح أوقات بديلة'))),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(children: [
                if (signUp) field(2, 'الاسم الكامل'),
                field(0, 'البريد الإلكتروني'),
                if (signUp) field(3, 'رقم الهاتف'),
                field(1, 'كلمة المرور'),
                if (signUp)
                  DropdownButton<String>(
                    value: role,
                    isExpanded: true,
                    items: ['مريض', 'طبيب']
                        .map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                    onChanged: (r) => setState(() => role = r!),
                  ),
                const SizedBox(height: 16),
                FilledButton(onPressed: submit, child: Text(signUp ? 'إنشاء حساب' : 'تسجيل الدخول')),
                TextButton(
                    onPressed: () => setState(() => signUp = !signUp),
                    child: Text(signUp ? 'لدي حساب' : 'حساب جديد')),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      );
}
