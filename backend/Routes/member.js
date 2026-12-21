const express = require('express');
const Member = require('../Models/member');

const router = express.Router();

router.get('/', async (_req, res) => {
  try {
    const members = await Member.find().sort({ name: 1 });
    return res.json(members);
  } catch (err) {
    return res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;