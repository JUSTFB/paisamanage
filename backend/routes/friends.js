const router = require('express').Router();
const Friend = require('../models/Friend');

// Get all friends for a user
router.route('/:userId').get((req, res) => {
    Friend.find({ userId: req.params.userId })
        .sort({ createdAt: -1 })
        .then(friends => res.json(friends))
        .catch(err => res.status(400).json('Error: ' + err));
});

// Add a new friend
router.route('/add').post((req, res) => {
    const userId = req.body.userId;
    const name = req.body.name;
    const phone = req.body.phone;

    const newFriend = new Friend({
        userId,
        name,
        phone,
        balance: 0,
        totalGiven: 0,
        totalReturned: 0,
    });

    newFriend.save()
        .then(savedFriend => res.json(savedFriend))
        .catch(err => res.status(400).json('Error: ' + err));
});

// Delete a friend
router.route('/:id').delete((req, res) => {
    Friend.findByIdAndDelete(req.params.id)
        .then(() => res.json('Friend deleted.'))
        .catch(err => res.status(400).json('Error: ' + err));
});

module.exports = router;
