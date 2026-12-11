import 'package:flutter/material.dart';
import '../utils/theme.dart';

class Logo extends StatelessWidget {
  const Logo({super.key});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [deep, teal]),
              borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.local_hospital, color: Colors.white),
        ),
        const SizedBox(width: 8),
        const Text('Barakat Hospital', textDirection: TextDirection.ltr,
            style: TextStyle(color: deep, fontWeight: FontWeight.bold, fontSize: 18)),
      ]);
}

void toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

Widget page(List<Widget> children) => ListView(padding: const EdgeInsets.all(16), children: children);

Widget tile(String title, String sub, {VoidCallback? onTap, Widget? trailing}) => Card(
    child: ListTile(title: Text(title), subtitle: Text(sub), onTap: onTap, trailing: trailing));

void info(BuildContext c, String title, String body) => showDialog(
    context: c,
    builder: (_) => AlertDialog(title: Text(title), content: SingleChildScrollView(child: Text(body))));

/// نافذة إدخال عامة: ترجع القيم أو null عند الإلغاء
Future<List<String>?> ask(BuildContext c, String title, List<String> labels) {
  final values = List.filled(labels.length, '');
  final key = GlobalKey<FormState>();
  return showDialog<List<String>>(
    context: c,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: key,
            child: Column(children: [
              for (var i = 0; i < labels.length; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextFormField(
                    decoration: InputDecoration(labelText: labels[i]),
                    onChanged: (v) => values[i] = v.trim(),
                    validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null,
                  ),
                ),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
        FilledButton(
          onPressed: () {
            if (key.currentState!.validate()) Navigator.pop(ctx, values);
          },
          child: const Text('حفظ'),
        ),
      ],
    ),
  );
}
