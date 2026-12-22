import 'package:flutter/material.dart';

class CalenderLegendItem extends StatelessWidget {
  const CalenderLegendItem({
    super.key,
    required this.color,
    required this.label,
    this.markerSize = 12,
  });

  final Color color;
  final String label;
  final double markerSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: markerSize,
          height: markerSize,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
