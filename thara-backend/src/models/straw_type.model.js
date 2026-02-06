const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const StrawType = sequelize.define('StrawType', {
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
    straw_code: {
        type: DataTypes.STRING(50),
        allowNull: false,
        validate: {
            notEmpty: {
                msg: 'Straw code is required',
            },
        },
    },
    specifications: {
        type: DataTypes.TEXT,
        allowNull: true,
    },
}, {
    tableName: 'straw_types',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at',
    underscored: true,
});

module.exports = StrawType;
