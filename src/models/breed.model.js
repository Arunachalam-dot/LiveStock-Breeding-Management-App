const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Breed = sequelize.define('Breed', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true,
    },
    name: {
        type: DataTypes.STRING(100),
        allowNull: false,
        validate: {
            notEmpty: {
                msg: 'Breed name is required',
            },
        },
    },
    species_id: {
        type: DataTypes.UUID,
        allowNull: false,
        references: {
            model: 'species',
            key: 'id',
        },
        onUpdate: 'CASCADE',
        onDelete: 'CASCADE',
    },
}, {
    tableName: 'breeds',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at',
    underscored: true,
});

module.exports = Breed;
