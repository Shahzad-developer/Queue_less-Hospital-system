import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/queue_ticket.dart';

class TicketStatusBadge extends StatelessWidget {
  final TicketStatus status;

  const TicketStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (status) {
      case TicketStatus.waiting:
        bg = const Color(0xFFFEF3C7); // Amber 100
        fg = const Color(0xFFB45309); // Amber 700
        break;
      case TicketStatus.called:
        bg = const Color(0xFFE0E7FF); // Indigo 100
        fg = const Color(0xFF4338CA); // Indigo 700
        break;
      case TicketStatus.serving:
        bg = const Color(0xFFE0F2FE); // Sky 100
        fg = const Color(0xFF0369A1); // Sky 700
        break;
      case TicketStatus.completed:
        bg = const Color(0xFFDCFCE7); // Green 100
        fg = const Color(0xFF15803D); // Green 700
        break;
      case TicketStatus.cancelled:
      case TicketStatus.skipped:
      case TicketStatus.noShow:
        bg = const Color(0xFFFEE2E2); // Red 100
        fg = const Color(0xFFB91C1C); // Red 700
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.displayName.toUpperCase(),
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
