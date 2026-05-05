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
    profile_id: {
        type: DataTypes.UUID,
        allowNull: false,
        references: {
            model: 'profile',
            key: 'id',
        },
        onUpdate: 'CASCADE',
        onDelete: 'CASCADE',
    },
    farmer_photo: {
        type: DataTypes.STRING(500),
        allowNull: true,
    },
    whatsapp_mobile: {
        type: DataTypes.STRING(20),
        allowNull: true,
    },
}, {
    tableName: 'farmers',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at',
    underscored: true,
});

module.exports = Farmer;
