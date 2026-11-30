import 'package:material_ui/material_ui.dart';

extension WidgetExtensions on Widget {
  Widget get center => Center(child: this);

  Widget get expanded => Expanded(child: this);
}
