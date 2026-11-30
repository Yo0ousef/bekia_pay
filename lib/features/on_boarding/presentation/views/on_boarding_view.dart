import 'package:bekia_pay/features/on_boarding/presentation/views/widgets/on_boarding_view_body.dart';
import 'package:material_ui/material_ui.dart';

class OnBoardingView extends StatelessWidget {
  const OnBoardingView({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(child: OnBoardingViewBody()),
    );
  }
}
