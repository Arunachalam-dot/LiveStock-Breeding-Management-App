require('dotenv').config();
const { sequelize } = require('./src/config/database');
const Profile = require('./src/models/profile.model');

async function syncDatabase() {
    try {
        console.log('Connecting to database...');
        await sequelize.authenticate();
        console.log('Connected to database successfully.');

        console.log('Synchronizing Profile model (alter: true)...');
        // Using alter: true will add missing columns without dropping existing data
        await Profile.sync({ alter: true });

        console.log('Profile table synchronized successfully.');

        const [results] = await sequelize.query('DESCRIBE profile');
        console.log('\nCurrent Table Structure:');
        results.forEach(col => {
            console.log(`- ${col.Field}: ${col.Type} (Null: ${col.Null})`);
        });

    } catch (error) {
        console.error('Error synchronizing database:', error);
    } finally {
        await sequelize.close();
    }
}

syncDatabase();
