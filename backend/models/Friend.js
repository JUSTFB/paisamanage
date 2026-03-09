const mongoose = require('mongoose');

const Schema = mongoose.Schema;

const friendSchema = new Schema({
    userId: { type: String, required: true },
    name: { type: String, required: true },
    phone: { type: String, required: true },
    balance: { type: Number, default: 0 },
    totalGiven: { type: Number, default: 0 },
    totalReturned: { type: Number, default: 0 },
    expectedReturnDate: { type: Date },
}, {
    timestamps: true,
});

const Friend = mongoose.model('Friend', friendSchema);

module.exports = Friend;
