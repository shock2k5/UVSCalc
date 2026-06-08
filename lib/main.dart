import 'package:code_name_maverick/screens/calc_face_1.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OperationPhoenix());
}

class OperationPhoenix extends StatelessWidget {
  const OperationPhoenix({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
    return const MaterialApp(
      home: CalcFace1(),
    );
  }
}

