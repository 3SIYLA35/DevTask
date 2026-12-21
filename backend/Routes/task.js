const express = require('express');
const mongoose = require('mongoose');
const Task = require('../Models/task');
const Project = require('../Models/project');

const router = express.Router();

const STATUS_CYCLE = {
  todo: 'inProgress',
  inProgress: 'done',
  done: 'todo',
};

const isValidId = (id) => mongoose.Types.ObjectId.isValid(id);

router.get('/', async (req, res) => {
  try {
    const filter = {};
    if (req.query.projectId) {
      if (!isValidId(req.query.projectId)) {
        return res.status(400).json({ message: 'Invalid projectId' });
      }
      filter.projectId = req.query.projectId;
    }
    if (req.query.status) filter.status = req.query.status;
    if (req.query.assigneeId) filter.assigneeId = req.query.assigneeId;

    const tasks = await Task.find(filter).sort({ createdAt: -1 });
    return res.json(tasks);
  } catch (err) {
    return res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.post('/', async (req, res) => {
  try {
    const { projectId, title, description, assigneeId, priority, status, estimatedHours } = req.body;

    if (!title || !String(title).trim()) {
      return res.status(400).json({ message: 'Task title is required.' });
    }
    if (!projectId || !isValidId(projectId)) {
      return res.status(400).json({ message: 'Valid projectId is required.' });
    }

    const parentProject = await Project.findById(projectId);
    if (!parentProject) {
      return res.status(404).json({ message: 'Parent project not found.' });
    }

    const task = await Task.create({
      projectId,
      title: String(title).trim(),
      description: description ? String(description).trim() : '',
      assigneeId: assigneeId || '',
      priority: priority || 'medium',
      status: status || 'todo',
      estimatedHours: estimatedHours ?? 2,
    });

    return res.status(201).json(task);
  } catch (err) {
    return res.status(400).json({ message: 'Invalid data', error: err.message });
  }
});

router.put('/:id', async (req, res) => {
  try {
    if (!isValidId(req.params.id)) {
      return res.status(400).json({ message: 'Invalid task id' });
    }
    const { title, description, assigneeId, priority, status, estimatedHours } = req.body;
    const updates = {};

    if (title !== undefined) {
      if (!String(title).trim()) {
        return res.status(400).json({ message: 'Task title is required.' });
      }
      updates.title = String(title).trim();
    }
    if (description !== undefined) updates.description = String(description).trim();
    if (assigneeId !== undefined) updates.assigneeId = assigneeId;
    if (priority !== undefined) updates.priority = priority;
    if (status !== undefined) updates.status = status;
    if (estimatedHours !== undefined) updates.estimatedHours = estimatedHours;

    const updated = await Task.findByIdAndUpdate(
      req.params.id,
      { $set: updates },
      { new: true, runValidators: true }
    );

    if (!updated) return res.status(404).json({ message: 'Task not found' });
    return res.json(updated);
  } catch (err) {
    return res.status(400).json({ message: 'Update error', error: err.message });
  }
});

router.patch('/:id/cycle-status', async (req, res) => {
  try {
    if (!isValidId(req.params.id)) {
      return res.status(400).json({ message: 'Invalid task id' });
    }
    const task = await Task.findById(req.params.id);
    if (!task) return res.status(404).json({ message: 'Task not found' });

    task.status = STATUS_CYCLE[task.status] || 'todo';
    await task.save();
    return res.json(task);
  } catch (err) {
    return res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    if (!isValidId(id)) {
      return res.status(400).json({ message: 'Invalid task id' });
    }
    const deleted = await Task.findByIdAndDelete(id);
    if (!deleted) return res.status(404).json({ message: 'Task not found' });
    return res.json({ deletedTaskId: id });
  } catch (err) {
    return res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;