const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Farmer = sequelize.define('Farmer', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true,
    },
    owner_name: {
        type: DataTypes.STRING(100),
        allowNull: false,
        validate: {
            notEmpty: {
                msg: 'Owner name is required',
            },
        },
    },
    mobile: {
        type: DataTypes.STRING(20),
        allowNull: false,
        unique: {
            msg: 'Mobile number already exists',
        },
        validate: {
            notEmpty: {
                msg: 'Mobile number is required',
            },
        },
    },
    address: {
        type: DataTypes.TEXT,
        allowNull: true,
    },
    email: {
        type: DataTypes.STRING(255),
        allowNull: true,
        validate: {
            isEmail: {
                msg: 'Please provide a valid email address',
            },
        },
    },
    farmer_photo: {
        type: DataTypes.STRING(500),
        allowNull: true,
        // We removed isUrl validation because we might store relative paths/keys like "uploads/..."
        // which might not strictly validate as URL depending on Sequelize version/validator.
        // But let's keep it simple string for S3 key storage.
    },
}, {
    tableName: 'farmers',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at',
    underscored: true,
});

module.exports = Farmer;
