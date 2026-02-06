const Booking = require('../models/Booking');
const Car = require('../models/Car');
const User = require('../models/User');

exports.getSummaryReport = async (req, res) => {
    try {
        const totalBookings = await Booking.countDocuments();
        const totalCars = await Car.countDocuments();
        const totalUsers = await User.countDocuments();

        // Calculate total revenue from confirmed and completed bookings
        const revenueData = await Booking.aggregate([
            { $match: { status: { $in: ['confirmed', 'completed'] } } },
            { $group: { _id: null, total: { $sum: '$totalPrice' } } }
        ]);
        const totalRevenue = revenueData.length > 0 ? revenueData[0].total : 0;

        // Booking status breakdown
        const statusBreakdown = await Booking.aggregate([
            { $group: { _id: '$status', count: { $sum: 1 } } }
        ]);

        // Top 5 most booked cars
        const topCars = await Booking.aggregate([
            { $group: { _id: '$car', bookingCount: { $sum: 1 } } },
            { $sort: { bookingCount: -1 } },
            { $limit: 5 },
            {
                $lookup: {
                    from: 'cars',
                    localField: '_id',
                    foreignField: '_id',
                    as: 'carDetails'
                }
            },
            { $unwind: '$carDetails' },
            {
                $project: {
                    name: '$carDetails.name',
                    brand: '$carDetails.brand',
                    bookingCount: 1
                }
            }
        ]);

        res.status(200).json({
            success: true,
            data: {
                totalBookings,
                totalCars,
                totalUsers,
                totalRevenue,
                statusBreakdown,
                topCars
            }
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Error generating report',
            error: error.message
        });
    }
};
