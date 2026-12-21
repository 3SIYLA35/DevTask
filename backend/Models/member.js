const mongoose = require('mongoose');

const memberSchema = new mongoose.Schema(
  {
    id: { type: String, required: true, unique: true, index: true },
    name: { type: String, required: true, trim: true },
    role: { type: String, default: 'Développeur' },
    colorValue: { type: Number, default: 0xFF6E5BE4 },
  },
  {
    timestamps: true,
    toJSON: {
      virtuals: false,
      transform: (_, ret) => {
        delete ret._id;
        delete ret.__v;
        return ret;
      },
    },
  }
);

module.exports = mongoose.model('Member', memberSchema);