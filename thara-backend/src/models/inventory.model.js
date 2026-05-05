const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Inventory = sequelize.define('Inventory', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  product_name: {
    type: DataTypes.STRING(255),
    allowNull: false,
    validate: {
      notEmpty: {
        msg: 'Product name is required',
      },
      len: {
        args: [1, 255],
        msg: 'Product name must be between 1 and 255 characters',
      },
    },
  },
  product_type: {
    type: DataTypes.STRING(100),
    allowNull: false,
    validate: {
      notEmpty: {
        msg: 'Product type is required',
      },
      len: {
        args: [1, 100],
        msg: 'Product type must be between 1 and 100 characters',
      },
    },
  },
  quantity: {
    type: DataTypes.INTEGER,
    allowNull: false,
    defaultValue: 0,
    validate: {
      isInt: {
        msg: 'Quantity must be an integer',
      },
      min: {
        args: [0],
        msg: 'Quantity cannot be negative',
      },
    },
  },
  profile_id: {
    type: DataTypes.UUID,
    allowNull: true, // Optional for now, assuming existing items might not have it
    references: {
      model: 'profile',
      key: 'id',
    },
    onUpdate: 'CASCADE',
    onDelete: 'SET NULL',
  },
}, {
  tableName: 'inventory',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at',
  underscored: true,
});

module.exports = Inventory;