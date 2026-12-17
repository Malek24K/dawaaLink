import 'package:flutter/material.dart';
import '../../core/widgets/empty_state.dart';
import '../search/search_screen.dart';
/// This is an honest availability screen, NOT a medicine recognition model.
class CameraMockScreen extends StatelessWidget {
  const CameraMockScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('البحث بالصورة')),
    body: EmptyState(icon: Icons.no_photography_outlined, title: 'التعرّف على الدواء بالصورة غير مفعّل',
      message: 'لا يمكن التحقق من هوية الدواء اعتماداً على لون العبوة. ابحث بالاسم والتركيز المكتوبين عليها، وراجع الصيدلي عند الشك.',
      actionLabel: 'البحث بالاسم', onAction: () => Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const YouthSearchScreen()))));
}
