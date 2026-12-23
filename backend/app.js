require('dotenv').config();
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');

const projectRoutes = require('./Routes/project');
const taskRoutes = require('./Routes/task');
const memberRoutes = require('./Routes/member');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());;;

app.get('/api/health', (_req, res) => res.json({ status: 'ok' }));
;
app.use('/api/projects', projectRoutes);
app.use('/api/tasks', taskRoutes);
app.use('/api/members', memberRoutes);
;
mongoose
  .connect(process.env.MONGO_URI)
  .then(() => {
    console.log('MongoDB connected');
    app.listen(PORT, '0.0.0.0',() => console.log(`Express server running on http://localhost:${PORT}`));
  })
  .catch((err) => {
    console.error('MongoDB connection error:', err.message);
    process.exit(1);
  });

  module.exports=app