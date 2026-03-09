import 'package:flutter/material.dart';
import '../../models/friend_model.dart';
import 'package:intl/intl.dart';


class FriendCard extends StatelessWidget {
  final FriendModel friend;
  final VoidCallback onTap;

  const FriendCard({super.key, required this.friend, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹');
    final isOwedToMe = friend.balance > 0;
    final isOwedByMe = friend.balance < 0;
    
    final balanceColor = friend.balance == 0 
        ? Colors.grey 
        : (isOwedToMe ? Colors.red : Colors.green);
        
    String statusText = 'Settled up';
    if (isOwedToMe) statusText = 'To get back';
    if (isOwedByMe) statusText = 'To give back';
    
    final signText = friend.balance > 0 ? '+' : (friend.balance < 0 ? '-' : '');
    final formattedBalance = '$signText${currencyFormat.format(friend.balance.abs())}';
    
    // Check for reminder (5 days passed and they owe money)

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.5),
                  child: Text(
                    friend.name.isNotEmpty ? friend.name[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        friend.name,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      if (friend.phone.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          friend.phone,
                          style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, fontSize: 13),
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      statusText,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formattedBalance,
                      style: TextStyle(
                        color: balanceColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    if (isOwedToMe && friend.expectedReturnDate != null) ...[
                      const SizedBox(height: 4),
                      Builder(
                        builder: (context) {
                          final now = DateTime.now();
                          final diff = friend.expectedReturnDate!.difference(now);
                          
                          if (diff.isNegative) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  'Overdue',
                                  style: TextStyle(
                                    color: Colors.orange.shade700,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            );
                          } else if (diff.inDays == 0) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.timer_rounded, color: Colors.amber.shade700, size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  'Due today',
                                  style: TextStyle(
                                    color: Colors.amber.shade700,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            );
                          } else {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.calendar_today_rounded, color: Colors.blue, size: 10),
                                const SizedBox(width: 4),
                                Text(
                                  '${diff.inDays} days left',
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            );
                          }
                        },
                      ),
                    ],
                  ],
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
