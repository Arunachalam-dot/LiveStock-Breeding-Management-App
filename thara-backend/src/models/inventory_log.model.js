const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const InventoryLog = sequelize.define('InventoryLog', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
    },
    inventory_item_id: {
        type: DataTypes.INTEGER,
        allowNull: true, // Can be null if the item was deleted
        references: {
            model: 'inventory',
            key: 'id',
        },
        onUpdate: 'CASCADE',
        onDelete: 'SET NULL', // Per requirement: keep logs when item is deleted
    },
    product_name: {
        type: DataTypes.STRING(255),
        allowNull: false,
    },
    product_type: {
        type: DataTypes.STRING(100),
        allowNull: true,
    },
    action_type: {
        type: DataTypes.ENUM('CREATE', 'UPDATE', 'DELETE', 'ADD_QUANTITY'),
        allowNull: false,
    },
    old_quantity: {
        type: DataTypes.INTEGER,
        allowNull: true, // Null for CREATE
    },
    new_quantity: {
        type: DataTypes.INTEGER,
        allowNull: true, // Null for DELETE
    },
    quantity_changed: {
        type: DataTypes.INTEGER,
        allowNull: false,
    },
    changed_by_user_id: {
        type: DataTypes.UUID,
        allowNull: false,
        references: {
            model: 'profile',
            key: 'id',
        },
        onUpdate: 'CASCADE',
        onDelete: 'CASCADE',
    },
    changed_by_user_name: {
        type: DataTypes.STRING(255),
        allowNull: true,
    },
    notes: {
        type: DataTypes.TEXT,
        allowNull: true,
    },
}, {
    tableName: 'inventory_logs',
    timestamps: true,
    createdAt: 'timestamp',
    updatedAt: false, // We only care about when it happened
    underscored: true,
});

module.exports = InventoryLog;
