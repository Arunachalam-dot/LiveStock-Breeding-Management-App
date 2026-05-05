const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Animal = sequelize.define('Animal', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true,
    },
    pet_id: {
        type: DataTypes.STRING(50),
        allowNull: false,
        unique: {
            msg: 'Pet ID must be unique',
        },
        validate: {
            notEmpty: {
                msg: 'Pet ID is required',
            },
        },
        comment: 'Custom ID like P-1001',
    },
    species: {
        type: DataTypes.STRING(100),
        allowNull: false,
        validate: {
            notEmpty: {
                msg: 'Species is required',
            },
        },
    },
    name: {
        type: DataTypes.STRING(100),
        allowNull: true,
    },
    breed: {
        type: DataTypes.STRING(100),
        allowNull: true,
    },
    milk_yield: {
        type: DataTypes.STRING(100),
        allowNull: true,
    },

    animal_photo: {
        type: DataTypes.STRING(500),
        allowNull: true,
        // Removed isUrl validation to support S3 keys (paths)
    },
    animal_id: {
        type: DataTypes.STRING(100),
        allowNull: true,
        comment: 'Additional Animal ID if needed',
    },
    notes: {
        type: DataTypes.TEXT,
        allowNull: true,
    },
    farmer_id: {
        type: DataTypes.UUID,
        allowNull: false,
        references: {
            model: 'farmers',
            key: 'id',
        },
        onUpdate: 'CASCADE',
        onDelete: 'CASCADE',
    },
    practitioner_id: {
        type: DataTypes.UUID,
        allowNull: true,
        references: {
            model: 'profile',
            key: 'id',
        },
        onUpdate: 'CASCADE',
        onDelete: 'SET NULL',
    },
}, {
    tableName: 'animals',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at',
    underscored: true,
});

module.exports = Animal;
