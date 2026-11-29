import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:koin/common/widgets/button/simple_circular_icon_button.dart';

class KScreenAppBar extends StatelessWidget implements PreferredSizeWidget {
  const KScreenAppBar({super.key, this.text, this.child, this.action});
  final String? text;
  final Widget? child;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: preferredSize.height,
      margin: const EdgeInsets.only(top: 40),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        spacing: 10,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const KSimpleCircularIconButton(
              icon: Iconsax.arrow_left,
              iconsize: 20,
              padding: 5,
            ),
          ),
          child ??
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        text ?? 'App Bar',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    action ?? Container(),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}
