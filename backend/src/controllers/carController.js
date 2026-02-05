const Car = require('../models/Car');

// @desc    Get all cars
// @route   GET /api/cars
exports.getCars = async (req, res, next) => {
    try {
        const cars = await Car.find({});
        res.json(cars);
    } catch (error) {
        next(error);
    }
};

// @desc    Get single car
// @route   GET /api/cars/:id
exports.getCarById = async (req, res, next) => {
    try {
        const car = await Car.findById(req.params.id);
        if (car) res.json(car);
        else {
            res.status(404);
            throw new Error('Car not found');
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Create a car
// @route   POST /api/cars
// @access  Private/Admin
exports.createCar = async (req, res, next) => {
    try {
        const { name, brand, model, pricePerDay, imageUrl } = req.body;
        const car = new Car({
            name, brand, model, pricePerDay, imageUrl, availabilityStatus: 'available'
        });
        const createdCar = await car.save();
        res.status(201).json(createdCar);
    } catch (error) {
        next(error);
    }
};

// @desc    Update a car
// @route   PUT /api/cars/:id
// @access  Private/Admin
exports.updateCar = async (req, res, next) => {
    try {
        const { name, brand, model, pricePerDay, availabilityStatus, imageUrl } = req.body;
        const car = await Car.findById(req.params.id);

        if (car) {
            car.name = name || car.name;
            car.brand = brand || car.brand;
            car.model = model || car.model;
            car.pricePerDay = pricePerDay || car.pricePerDay;
            car.availabilityStatus = availabilityStatus || car.availabilityStatus;
            car.imageUrl = imageUrl || car.imageUrl;

            const updatedCar = await car.save();
            res.json(updatedCar);
        } else {
            res.status(404);
            throw new Error('Car not found');
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Delete a car
// @route   DELETE /api/cars/:id
// @access  Private/Admin
exports.deleteCar = async (req, res, next) => {
    try {
        const car = await Car.findById(req.params.id);
        if (car) {
            await car.deleteOne();
            res.json({ message: 'Car removed' });
        } else {
            res.status(404);
            throw new Error('Car not found');
        }
    } catch (error) {
        next(error);
    }
};
