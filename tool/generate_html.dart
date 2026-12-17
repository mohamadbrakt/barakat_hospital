import 'dart:io';
import 'package:barakat_hospital/web_gen/chat_widget.dart';

void main() {
  final page = File('web_version/index.html');
  final data = File('web_version/hospital_data.json').readAsStringSync();
  page.writeAsStringSync(injectChat(page.readAsStringSync(), data));
  print('تم حقن الشات في web_version/index.html');
}
