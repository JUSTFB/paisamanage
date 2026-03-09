import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import '../models/friend_model.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';
import 'package:intl/intl.dart';

import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme/app_theme.dart';

class FriendDetailScreen extends StatefulWidget {
  final FriendModel friend;

  const FriendDetailScreen({super.key, required this.friend});

  @override
  State<FriendDetailScreen> createState() => _FriendDetailScreenState();
}

class _FriendDetailScreenState extends State<FriendDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<TransactionProvider>(context, listen: false).loadTransactionsForFriend(widget.friend.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.currency(symbol: '₹');
    final bool isOverdue = widget.friend.expectedReturnDate != null && 
                           widget.friend.expectedReturnDate!.isBefore(DateTime.now()) &&
                           widget.friend.balance > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.friend.name),
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: isOverdue 
                          ? const LinearGradient(colors: [Colors.orange, Colors.red])
                          : (widget.friend.balance > 0 
                              ? const LinearGradient(colors: [Colors.red, Colors.redAccent])
                              : (widget.friend.balance < 0 
                                  ? const LinearGradient(colors: [Colors.green, Colors.greenAccent])
                                  : const LinearGradient(colors: [AppTheme.primaryBlue, Color(0xFF1E3A8A)]))),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Text(
                          widget.friend.balance == 0 
                              ? 'All Settled Up' 
                              : (widget.friend.balance > 0 ? 'To get back' : 'To give back'),
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${widget.friend.balance > 0 ? '+' : (widget.friend.balance < 0 ? '-' : '')}${format.format(widget.friend.balance.abs())}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text('Given', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 16)),
                                const SizedBox(height: 4),
                                Text(
                                  format.format(widget.friend.totalGiven), 
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)
                                ),
                              ],
                            ),
                            Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.3)),
                            Column(
                              children: [
                                Text('Returned', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 16)),
                                const SizedBox(height: 4),
                                Text(
                                  format.format(widget.friend.totalReturned), 
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),
                ),
              ),
              if (isOverdue)
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Overdue: The expected return date of ${DateFormat.yMMMd().format(widget.friend.expectedReturnDate!)} has passed.',
                            style: TextStyle(color: Colors.orange.shade800, fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn().shake(duration: const Duration(milliseconds: 500)),
                ),
              // Action Buttons below the balance card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        HapticFeedback.mediumImpact();
                        if (widget.friend.phone.isEmpty) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No phone number saved for this friend.')));
                          }
                          return;
                        }
                        final Uri phoneUri = Uri(scheme: 'tel', path: widget.friend.phone);
                        try {
                          await launchUrl(phoneUri);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not launch phone dialer. It might be blocked or missing.')));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: const Icon(Icons.call, size: 32),
                      label: const Text('Call Friend', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ).animate().fadeIn(delay: 100.ms),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(
                    'Transaction History',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 24),
                  ),
                ),
              ),
              if (provider.error != null)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.cloud_off_rounded, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(provider.error!, style: const TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                )
              else if (provider.isLoading)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (provider.transactions.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'No transactions yet.',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final tx = provider.transactions[index];
                      return TransactionTile(
                        transaction: tx,
                        onEdit: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddTransactionScreen(
                                friendId: widget.friend.id,
                                existingTransaction: tx,
                              ),
                            ),
                          );
                        },
                        onDelete: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Row(
                                children: [
                                  Icon(Icons.warning_amber_rounded, color: Colors.red, size: 36),
                                  const SizedBox(width: 12),
                                  const Text('Delete Transaction?'),
                                ],
                              ),
                              content: const Text(
                                'Are you sure you want to delete this transaction? Operations and balances will be reverted.',
                                style: TextStyle(fontSize: 16),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: const Text('Cancel', style: TextStyle(fontSize: 16)),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Delete', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            HapticFeedback.heavyImpact();
                            await provider.deleteTransaction(widget.friend.id, tx, widget.friend.balance);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaction Deleted')));
                            }
                          }
                        },
                      ).animate().fadeIn(delay: (30 * index).ms).slideX(begin: 0.05, end: 0);
                    },
                    childCount: provider.transactions.length,
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddTransactionScreen(friendId: widget.friend.id),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Transaction'),
      ).animate().fadeIn(delay: 400.ms),
    );
  }
}
