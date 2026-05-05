const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const AIRecord = sequelize.define('AIRecord', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true,
    },
    ai_id: {
        type: DataTypes.STRING(50),
        allowNull: false,
        unique: {
            msg: 'AI ID must be unique',
        },
        comment: 'Auto-generated ID like AI-001',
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
    veterinarian_name: {
        type: DataTypes.STRING(200),
        allowNull: true,
    },
    veterinarian_image: {
        type: DataTypes.STRING(500),
        allowNull: true,
    },
    date_of_ai: {
        type: DataTypes.DATE,
        allowNull: false,
    },
    oestrus_from_date: {
        type: DataTypes.DATE,
        allowNull: true,
    },
    oestrus_to_date: {
        type: DataTypes.DATE,
        allowNull: true,
    },
    calving_from_date: {
        type: DataTypes.DATE,
        allowNull: true,
    },
    calving_to_date: {
        type: DataTypes.DATE,
        allowNull: true,
    },
    diagnosis_date: {
        type: DataTypes.DATE,
        allowNull: true,
    },
    status: {
        type: DataTypes.STRING(100),
        defaultValue: 'Injected',
        allowNull: false,
    },
    status_update_date: {
        type: DataTypes.DATE,
        allowNull: true,
        comment: 'Last time the status was updated',
    },
    is_previously_inseminated: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
    },
    last_calving_date: {
        type: DataTypes.DATEONLY,
        allowNull: true,
    },
    service_fee: {
        type: DataTypes.DECIMAL(10, 2),
        allowNull: true,
        defaultValue: 0,
    },
    straw_type: {
        type: DataTypes.ENUM('Jersey', 'HF', 'Sahiwal', 'Gir'),
        allowNull: true,
    },
    straw_used: {
        type: DataTypes.ENUM('1', '2', '3'),
        allowNull: true,
    },
    discharge_nature: {
        type: DataTypes.ENUM('Scanty', 'Good', 'Excess'),
        allowNull: true,
    },
    ai_experience: {
        type: DataTypes.ENUM('Easy', 'Difficult'),
        allowNull: true,
    },
    diagnosis_interval: {
        type: DataTypes.INTEGER,
        allowNull: true,
        comment: 'Days: 60, 90, or 240',
    },
    notes: {
        type: DataTypes.TEXT,
        allowNull: true,
    },
    doctor_name: {
        type: DataTypes.STRING(200),
        allowNull: true,
    },
    last_calving_reminder_sent: {
        type: DataTypes.DATEONLY,
        allowNull: true,
    },
    last_heat_reminder_sent: {
        type: DataTypes.DATEONLY,
        allowNull: true,
    },
}, {
    tableName: 'ai_records',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at',
    underscored: true,
    toJSON: { virtuals: true },
    toObject: { virtuals: true }
});

module.exports = AIRecord;
