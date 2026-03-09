import 'package:flutter/material.dart';
import '../../models/transaction_model.dart';
import 'package:intl/intl.dart';


import 'package:flutter/services.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  
  const TransactionTile({
    super.key, 
    required this.transaction,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isGiven = transaction.type == TransactionType.given;
    final currencyFormat = NumberFormat.currency(symbol: '₹');
    final dateFormat = DateFormat.yMMMd();

    final bgColor = isGiven ? Colors.red.shade50 : Colors.green.shade50;
    final iconColor = isGiven ? Colors.red.shade700 : Colors.green.shade700;
    final amountColor = isGiven ? Colors.red.shade700 : Colors.green.shade700;
    final signText = isGiven ? '-' : '+';
    final typeText = isGiven ? 'SENT' : 'RECEIVED';
    final arrowIcon = isGiven ? Icons.arrow_outward_rounded : Icons.south_west_rounded;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        child: Row(
          children: [
            // Big, clear icon to denote direction of money
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                arrowIcon,
                color: iconColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            // Middle section for Amount and Subtext
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$signText${currencyFormat.format(transaction.amount)}',
                    style: TextStyle(
                      color: amountColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 18, // High visibility but smaller
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: iconColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          typeText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          transaction.note.isNotEmpty 
                              ? transaction.note 
                              : dateFormat.format(transaction.date),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Actions (Edit/Delete)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (onEdit != null)
                  IconButton(
                    icon: Icon(Icons.edit_rounded, color: Colors.blue.shade700, size: 24),
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      onEdit!();
                    },
                    tooltip: 'Edit',
                  ),
                if (onEdit != null && onDelete != null)
                  const SizedBox(height: 4),
                if (onDelete != null)
                  IconButton(
                    icon: Icon(Icons.delete_forever_rounded, color: Colors.red.shade700, size: 24),
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      HapticFeedback.heavyImpact();
                      onDelete!();
                    },
                    tooltip: 'Delete',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
