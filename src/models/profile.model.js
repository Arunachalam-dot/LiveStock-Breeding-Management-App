// src/models/profile/profile.model.js
const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Profile = sequelize.define('Profile', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  name_title: {
    type: DataTypes.ENUM('Mr.', 'Miss.', 'Mrs.', 'Dr.'),
    allowNull: true,
    defaultValue: null,
  },
  display_name: {
    type: DataTypes.STRING(100),
    allowNull: false,
    validate: {
      notEmpty: {
        msg: 'Display name is required',
      },
      len: {
        args: [2, 100],
        msg: 'Display name must be between 2 and 100 characters',
      },
    },
  },
  first_name: {
    type: DataTypes.STRING(100),
    allowNull: false,
    validate: {
      notEmpty: {
        msg: 'First name is required',
      },
    },
  },
  last_name: {
    type: DataTypes.STRING(100),
    allowNull: true,
  },
  email: {
    type: DataTypes.STRING(255),
    allowNull: false,
    unique: {
      msg: 'Email address already exists',
    },
    validate: {
      isEmail: {
        msg: 'Please provide a valid email address',
      },
      notEmpty: {
        msg: 'Email is required',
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
      is: {
        args: /^[0-9+\-\s()]+$/,
        msg: 'Please provide a valid mobile number',
      },
    },
  },
  education: {
    type: DataTypes.STRING(255),
    allowNull: true,
  },
  profile_image: {
    type: DataTypes.STRING(500),
    allowNull: true,
  },
  address: {
    type: DataTypes.TEXT,
    allowNull: true,
  },
  district: {
    type: DataTypes.STRING(100),
    allowNull: true,
  },
  state: {
    type: DataTypes.STRING(100),
    allowNull: true,
  },
  dob: {
    type: DataTypes.DATEONLY,
    allowNull: true,
  },
  gender: {
    type: DataTypes.STRING(20),
    allowNull: true,
  },
  registered_number: {
    type: DataTypes.STRING(50),
    allowNull: true,
    unique: {
      msg: 'Registered number already exists',
    },
  },
  veterinary_degree_certificate: {
    type: DataTypes.STRING(500),
    allowNull: true,
  },
  additional_certificates: {
    type: DataTypes.STRING(500),
    allowNull: true,
  },
  specialization: {
    type: DataTypes.STRING(255),
    allowNull: true,
  },
  address_line_1: {
    type: DataTypes.STRING(255),
    allowNull: true,
  },
  address_line_2: {
    type: DataTypes.STRING(255),
    allowNull: true,
  },
  pincode: {
    type: DataTypes.STRING(10),
    allowNull: true,
  },
  employed_in: {
    type: DataTypes.STRING(100),
    allowNull: true,
  },
  business_name: {
    type: DataTypes.STRING(255),
    allowNull: true,
  },
  business_gstin: {
    type: DataTypes.STRING(20),
    allowNull: true,
  },
  status: {
    type: DataTypes.ENUM('incomplete', 'under_review', 'active', 'rejected', 'revoked'),
    defaultValue: 'incomplete',
    allowNull: false,
  },
  is_profile_filled: {
    type: DataTypes.BOOLEAN,
    defaultValue: false,
  },
  is_verified: {
    type: DataTypes.BOOLEAN,
    defaultValue: false,
  },
  is_active: {
    type: DataTypes.BOOLEAN,
    defaultValue: true,
  },
  last_login: {
    type: DataTypes.DATE,
    allowNull: true,
  },
  role: {
    type: DataTypes.ENUM('doctor', 'admin', 'ai_practitioner'),
    defaultValue: 'doctor',
    allowNull: false,
  },
  approval_status: {
    type: DataTypes.ENUM('pending', 'approved', 'rejected', 'revoked'),
    defaultValue: 'pending',
    allowNull: false,
  },
  fcm_token: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Firebase Cloud Messaging token for push notifications',
  },
  has_seen_approval_notification: {
    type: DataTypes.BOOLEAN,
    defaultValue: false,
    comment: 'Tracks if the user has seen the account approval success screen',
  },
  rejection_reason: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Reason for rejection if the profile is rejected',
  },
  revocation_reason: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Reason for revoking access if the profile is revoked',
  },
}, {
  tableName: 'profile',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at',
  underscored: true,
});

// Instance method to get JWT payload
Profile.prototype.getJWTPayload = function () {
  return {
    id: this.id,
    mobile: this.mobile,
    email: this.email,
    display_name: this.display_name,
    role: this.role,
    approval_status: this.approval_status,
  };
};

module.exports = Profile;