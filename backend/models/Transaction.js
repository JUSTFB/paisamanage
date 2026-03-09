const mongoose = require('mongoose');

const Schema = mongoose.Schema;

const transactionSchema = new Schema({
    friendId: { type: mongoose.Schema.Types.ObjectId, ref: 'Friend', required: true },
    amount: { type: Number, required: true },
    note: { type: String },
    date: { type: Date, required: true },
    type: { type: String, enum: ['given', 'returned'], required: true },
}, {
    timestamps: true,
});

const Transaction = mongoose.model('Transaction', transactionSchema);

module.exports = Transaction;
