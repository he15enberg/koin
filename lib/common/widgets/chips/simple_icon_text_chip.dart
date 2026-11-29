import 'package:flutter/material.dart';

class KSimpleIconTextChip extends StatelessWidget {
  const KSimpleIconTextChip({
    super.key,
    required this.icon,
    required this.text,
  });
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(children: [Icon(icon), const SizedBox(width: 7.5), Text(text)]);
  }
}
