const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Species = sequelize.define('Species', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true,
    },
    name: {
        type: DataTypes.STRING(100),
        allowNull: false,
        unique: {
            msg: 'Species name must be unique',
        },
        validate: {
            notEmpty: {
                msg: 'Species name is required',
            },
        },
    },
}, {
    tableName: 'species',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at',
    underscored: true,
});

module.exports = Species;
