const Booking = require('../models/Booking');
const Car = require('../models/Car');

// @desc    Create new booking
// @route   POST /api/bookings
// @access  Private
exports.addBookingItems = async (req, res, next) => {
    try {
        const { carId, startDate, endDate, totalPrice } = req.body;

        const car = await Car.findById(carId);
        if (!car) {
            res.status(404);
            throw new Error('Car not found');
        }

        if (car.availabilityStatus !== 'available') {
            res.status(400);
            throw new Error('Car is not available for booking');
        }

        const booking = new Booking({
            user: req.user.id,
            car: carId,
            startDate,
            endDate,
            totalPrice,
            status: 'confirmed'
        });

        const createdBooking = await booking.save();

        // Update car status
        car.availabilityStatus = 'rented';
        await car.save();

        res.status(201).json(createdBooking);
    } catch (error) {
        next(error);
    }
};

// @desc    Get logged in user bookings
// @route   GET /api/bookings/mybookings
// @access  Private
exports.getMyBookings = async (req, res, next) => {
    try {
        const bookings = await Booking.find({ user: req.user.id }).populate('car');
        res.json(bookings);
    } catch (error) {
        next(error);
    }
};

// @desc    Get all bookings
// @route   GET /api/bookings
// @access  Private/Admin
exports.getBookings = async (req, res, next) => {
    try {
        const bookings = await Booking.find({}).populate('user', 'id name email role').populate('car');
        res.json(bookings);
    } catch (error) {
        next(error);
    }
};

// @desc    Update booking status
// @route   PUT /api/bookings/:id/status
// @access  Private/Admin
exports.updateBookingStatus = async (req, res, next) => {
    try {
        const booking = await Booking.findById(req.params.id);
        if (booking) {
            booking.status = req.body.status || booking.status;
            const updatedBooking = await booking.save();

            // If booking is completed or cancelled, make car available again
            if (['completed', 'cancelled'].includes(updatedBooking.status)) {
                const car = await Car.findById(booking.car);
                if (car) {
                    car.availabilityStatus = 'available';
                    await car.save();
                }
            }

            res.json(updatedBooking);
        } else {
            res.status(404);
            throw new Error('Booking not found');
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Cancel booking
// @route   DELETE /api/bookings/:id
// @access  Private
exports.cancelBooking = async (req, res, next) => {
    try {
        const booking = await Booking.findById(req.params.id);
        if (booking) {
            if (booking.user.toString() !== req.user.id && req.user.role !== 'admin') {
                res.status(401);
                throw new Error('Not authorized to cancel this booking');
            }

            booking.status = 'cancelled';
            await booking.save();

            const car = await Car.findById(booking.car);
            if (car) {
                car.availabilityStatus = 'available';
                await car.save();
            }

            res.json({ message: 'Booking cancelled' });
        } else {
            res.status(404);
            throw new Error('Booking not found');
        }
    } catch (error) {
        next(error);
    }
};
