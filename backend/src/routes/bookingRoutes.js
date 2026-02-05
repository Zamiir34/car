const express = require('express');
const { addBookingItems, getMyBookings, getBookings, updateBookingStatus, cancelBooking } = require('../controllers/bookingController');
const { protect, admin } = require('../middleware/authMiddleware');
const router = express.Router();

router.post('/', protect, addBookingItems);
router.get('/mybookings', protect, getMyBookings);
router.get('/', protect, admin, getBookings);
router.put('/:id/status', protect, admin, updateBookingStatus);
router.delete('/:id', protect, protect, cancelBooking);

module.exports = router;
