// UrgencyBadge: Compact urgency level badge

import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../utils/app_utils.dart';

class UrgencyBadge extends StatelessWidget {
  final UrgencyLevel urgency;
  final bool compact;

  const UrgencyBadge({
    super.key,
    required this.urgency,
    this.compact = false,
  });

  String get _label {
    switch (urgency) {
      case UrgencyLevel.critical:
        return 'Critical';
      case UrgencyLevel.high:
        return 'High';
      case UrgencyLevel.medium:
        return 'Medium';
      case UrgencyLevel.low:
        return 'Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = AppUtils.getUrgencyColor(urgency);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: compact ? 5 : 6,
            width: compact ? 5 : 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            _label,
            style: TextStyle(
              fontSize: compact ? 10 : 11,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
