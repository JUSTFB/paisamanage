import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../providers/friend_provider.dart';
import '../services/notification_service.dart';
import '../core/theme/app_theme.dart';
import 'package:uuid/uuid.dart';

class AddTransactionScreen extends StatefulWidget {
  final String friendId;
  final TransactionModel? existingTransaction;

  const AddTransactionScreen({
    super.key, 
    required this.friendId,
    this.existingTransaction,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  TransactionType _selectedType = TransactionType.given;
  DateTime? _selectedDueDate;
  bool _isSaving = false;
  bool _deductFromWallet = true;

  @override
  void initState() {
    super.initState();
    if (widget.existingTransaction != null) {
      _amountController.text = widget.existingTransaction!.amount.toString();
      _noteController.text = widget.existingTransaction!.note;
      _selectedType = widget.existingTransaction!.type;
      _selectedDueDate = widget.existingTransaction!.dueDate;
      _deductFromWallet = false; // We usually don't want to re-deduct when editing
    }
  }

  void _saveTransaction() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        final amount = double.parse(_amountController.text.trim());
        final newTx = TransactionModel(
          id: const Uuid().v4(),
          friendId: widget.friendId,
          amount: amount,
          type: _selectedType,
          date: DateTime.now(),
          note: _noteController.text.trim(),
          dueDate: _selectedType == TransactionType.given 
              ? (_selectedDueDate ?? DateTime.now().add(const Duration(days: 5))) 
              : null,
        );

        final friendProvider = Provider.of<FriendProvider>(context, listen: false);
        final currentFriend = friendProvider.friends.firstWhere((f) => f.id == widget.friendId);
        final currentBalance = currentFriend.balance;

        if (widget.existingTransaction != null) {
          final updatedTx = widget.existingTransaction!.copyWith(
            amount: amount,
            type: _selectedType,
            note: _noteController.text.trim(),
            dueDate: _selectedType == TransactionType.given 
                ? (_selectedDueDate ?? DateTime.now().add(const Duration(days: 5))) 
                : null,
          );
          await Provider.of<TransactionProvider>(context, listen: false)
              .updateTransaction(widget.friendId, widget.existingTransaction!, updatedTx, currentBalance);
        } else {
          await Provider.of<TransactionProvider>(context, listen: false)
              .addTransaction(widget.friendId, newTx, currentBalance, deductFromWallet: _deductFromWallet);
        }

        // Schedule local notification if there is a due date
        if (_selectedType == TransactionType.given && newTx.dueDate != null) {
          await NotificationService().scheduleDebtNotification(
            transactionId: newTx.id,
            friendName: currentFriend.name,
            amount: newTx.amount,
            scheduledDate: newTx.dueDate!,
          );
        }

        // Show immediate notification
        await NotificationService().showImmediateNotification(
          title: 'Transaction Saved',
          body: widget.existingTransaction != null
              ? 'Successfully updated transaction with ${currentFriend.name}'
              : 'Successfully added transaction with ${currentFriend.name}',
        );

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: \$e')));
        }
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGiven = _selectedType == TransactionType.given;
    final isEditing = widget.existingTransaction != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Transaction' : 'Add Transaction')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Transaction type selector
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedType = TransactionType.given),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: isGiven ? AppTheme.alertRed.withValues(alpha: 0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isGiven ? AppTheme.alertRed : Colors.grey.shade300,
                            width: isGiven ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.arrow_outward_rounded, color: isGiven ? AppTheme.alertRed : Colors.grey),
                            const SizedBox(height: 4),
                            Text(
                              'I Gave',
                              style: TextStyle(
                                color: isGiven ? AppTheme.alertRed : Colors.grey,
                                fontWeight: isGiven ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedType = TransactionType.returned),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: !isGiven ? AppTheme.accentGreen.withValues(alpha: 0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: !isGiven ? AppTheme.accentGreen : Colors.grey.shade300,
                            width: !isGiven ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.south_west_rounded, color: !isGiven ? AppTheme.accentGreen : Colors.grey),
                            const SizedBox(height: 4),
                            Text(
                              'They Returned',
                              style: TextStyle(
                                color: !isGiven ? AppTheme.accentGreen : Colors.grey,
                                fontWeight: !isGiven ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (isGiven) ...[
                const SizedBox(height: 28),
                Text('Expected Return Date', style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyLarge?.color)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDueDate ?? DateTime.now().add(const Duration(days: 5)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                    );
                    if (date != null) {
                      if (!context.mounted) return;
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null && context.mounted) {
                        setState(() {
                          _selectedDueDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                        });
                      }
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, color: Colors.grey),
                        const SizedBox(width: 12),
                        Text(
                          _selectedDueDate == null 
                              ? 'Select Date & Time (Optional)' 
                              : '${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year} at ${_selectedDueDate!.hour}:${_selectedDueDate!.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: 16,
                            color: _selectedDueDate == null ? Colors.grey.shade600 : Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_selectedDueDate == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 4),
                    child: Text('Defaults to 5 days from now if left empty.', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  ),
              ],
              const SizedBox(height: 28),
              Text('Amount *', style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyLarge?.color)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  hintText: '0.00',
                  prefixIcon: Icon(Icons.currency_rupee_rounded),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Enter amount';
                  if (double.tryParse(val.trim()) == null) return 'Enter a valid number';
                  if (double.parse(val.trim()) <= 0) return 'Amount must be greater than 0';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text('Note', style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyLarge?.color)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  hintText: 'What was it for? (Optional)',
                  prefixIcon: Icon(Icons.note_alt_outlined),
                ),
                maxLines: 2,
              ),
              if (!isEditing) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.account_balance_wallet_rounded, color: AppTheme.primaryBlue),
                          const SizedBox(width: 12),
                          Text(
                            isGiven ? 'Deduct from Wallet' : 'Add to Wallet',
                            style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyLarge?.color),
                          ),
                        ],
                      ),
                      Switch(
                        value: _deductFromWallet,
                        onChanged: (val) => setState(() => _deductFromWallet = val),
                        activeTrackColor: AppTheme.primaryBlue.withValues(alpha: 0.5),
                        activeThumbColor: AppTheme.primaryBlue,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveTransaction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isGiven ? AppTheme.alertRed : AppTheme.accentGreen,
                  ),
                  child: _isSaving 
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(isEditing 
                          ? 'Save Changes' 
                          : (isGiven ? 'Record Given' : 'Record Returned'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
