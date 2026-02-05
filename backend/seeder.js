require('dotenv').config();
const mongoose = require('mongoose');
const User = require('./src/models/User');
const Car = require('./src/models/Car');
const connectDB = require('./src/config/db');

const seedData = async () => {
    try {
        await connectDB();

        await User.deleteMany();
        await Car.deleteMany();

        await User.create({
            name: 'Admin User',
            email: 'admin@example.com',
            password: 'admin123',
            role: 'admin'
        });

        await User.create({
            name: 'John Doe',
            email: 'john@example.com',
            password: 'password123',
            role: 'user'
        });

        await Car.create([
            {
                name: 'Model S',
                brand: 'Tesla',
                model: '2023',
                pricePerDay: 150,
                imageUrl: 'https://images.unsplash.com/photo-1560958089-b8a1929cea89?auto=format&fit=crop&q=80&w=800'
            },
            {
                name: '911 Carrera',
                brand: 'Porsche',
                model: '2022',
                pricePerDay: 250,
                imageUrl: 'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&q=80&w=800'
            },
            {
                name: 'Civic',
                brand: 'Honda',
                model: '2021',
                pricePerDay: 50,
                imageUrl: 'https://images.unsplash.com/photo-1590362891991-f776e747a588?auto=format&fit=crop&q=80&w=800'
            }
        ]);

        console.log('Data Seeded Successfully');
        process.exit();
    } catch (error) {
        console.error('Error seeding data:', error);
        process.exit(1);
    }
};

seedData();
