const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Treatment = sequelize.define('Treatment', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true,
    },
    animal_id: {
        type: DataTypes.UUID,
        allowNull: false,
        references: {
            model: 'animals',
            key: 'id',
        },
        onUpdate: 'CASCADE',
        onDelete: 'CASCADE',
    },
    user_id: {
        type: DataTypes.UUID,
        allowNull: false,
        references: {
            model: 'profile',
            key: 'id',
        },
        onUpdate: 'CASCADE',
        onDelete: 'CASCADE',
        comment: 'User who created this record',
    },
    treatment_date: {
        type: DataTypes.DATEONLY,
        allowNull: true,
        defaultValue: DataTypes.NOW,
    },
    tentative_diagnosis: {
        type: DataTypes.STRING(500),
        allowNull: true,
    },
    drugs: {
        type: DataTypes.JSON,
        allowNull: true,
        comment: 'Array of {drug_name, quantity}',
    },
    notes: {
        type: DataTypes.TEXT,
        allowNull: true,
    },
    doctor_name: {
        type: DataTypes.STRING(200),
        allowNull: true,
    },
}, {
    tableName: 'treatments',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at',
    underscored: true,
});

module.exports = Treatment;
