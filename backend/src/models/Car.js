const mongoose = require('mongoose');

const carSchema = new mongoose.Schema({
    name: { type: String, required: true },
    brand: { type: String, required: true },
    model: { type: String, required: true },
    pricePerDay: { type: Number, required: true },
    availabilityStatus: { type: String, enum: ['available', 'rented', 'maintenance'], default: 'available' },
    imageUrl: { type: String, required: true }
}, { timestamps: true });

module.exports = mongoose.model('Car', carSchema);
