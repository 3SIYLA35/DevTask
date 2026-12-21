const mongoose = require('mongoose');

const projectSchema = new mongoose.Schema(
  {
    id: { type: String, required: true, unique: true, index: true },
    name: { type: String, required: true, trim: true },
    description: { type: String, default: '' },
    dueDate: { type: Date, required: true },
    status: {
      type: String,
      enum: ['active', 'completed'],
      default: 'active',
    },
    tag: { type: String, default: 'Mobile' },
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

module.exports = mongoose.model('Project', projectSchema);