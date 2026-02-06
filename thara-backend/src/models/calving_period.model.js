const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const CalvingPeriod = sequelize.define('CalvingPeriod', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true,
    },
    animal_type: {
        type: DataTypes.STRING(100),
        allowNull: false,
        validate: {
            notEmpty: {
                msg: 'Animal type is required',
            },
        },
    },
    oestrus_from: {
        type: DataTypes.INTEGER,
        allowNull: false,
        defaultValue: 0,
    },
    oestrus_to: {
        type: DataTypes.INTEGER,
        allowNull: false,
        defaultValue: 0,
    },
    duration_from: {
        type: DataTypes.INTEGER,
        allowNull: false,
        defaultValue: 0,
    },
    duration_to: {
        type: DataTypes.INTEGER,
        allowNull: false,
        defaultValue: 0,
    },
    first_diagnosis_days: {
        type: DataTypes.INTEGER,
        allowNull: false,
        defaultValue: 0,
    },
    second_diagnosis_days: {
        type: DataTypes.INTEGER,
        allowNull: false,
        defaultValue: 0,
    },
}, {
    tableName: 'calving_periods',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at',
    underscored: true,
});

module.exports = CalvingPeriod;
