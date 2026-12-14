import 'package:flutter/material.dart';
import 'package:weather_app/src/common_widgets/styled_text.dart';
import 'package:weather_app/src/constant/app_size.dart';
import 'package:weather_app/src/theme/theme.dart';

class Header extends StatelessWidget implements PreferredSizeWidget {
  const Header({super.key});

  @override
  Size get preferredSize => Size.fromHeight(Sizes.p100);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.blue,
      flexibleSpace: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Sizes.p16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [StyledTitle("Météo École", color: AppColors.white)],
          ),
        ),
      ),
    );
  }
}
