const router = require('express').Router();
const Transaction = require('../models/Transaction');
const Friend = require('../models/Friend');

// Get all transactions for a friend
router.route('/:friendId').get((req, res) => {
    Transaction.find({ friendId: req.params.friendId })
        .sort({ date: -1 })
        .then(transactions => res.json(transactions))
        .catch(err => res.status(400).json('Error: ' + err));
});

// Add new transaction
router.route('/add').post(async (req, res) => {
    const friendId = req.body.friendId;
    const amount = Number(req.body.amount);
    const note = req.body.note;
    const date = Date.parse(req.body.date);
    const type = req.body.type;

    const newTransaction = new Transaction({
        friendId,
        amount,
        note,
        date,
        type,
    });

    try {
        const savedTransaction = await newTransaction.save();

        // Update friend balance
        const friend = await Friend.findById(friendId);
        if (!friend) throw new Error('Friend not found');

        const isGiven = type === 'given';

        if (isGiven) {
            friend.totalGiven += amount;
            friend.balance += amount;
            const expectedDate = new Date(date);
            expectedDate.setDate(expectedDate.getDate() + 5);
            friend.expectedReturnDate = expectedDate;
        } else {
            friend.totalReturned += amount;
            friend.balance -= amount;
            if (friend.balance <= 0) {
                friend.expectedReturnDate = null;
            }
        }

        await friend.save();

        res.json(savedTransaction);
    } catch (err) {
        res.status(400).json('Error: ' + err);
    }
});

module.exports = router;
