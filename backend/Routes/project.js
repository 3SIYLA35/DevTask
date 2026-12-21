const express = require('express');
const mongoose = require('mongoose');
const Project = require('../Models/project');
const Task = require('../Models/task');

const router = express.Router();

const isValidId = (id) => mongoose.Types.ObjectId.isValid(id);

router.get('/', async (req, res) => {
  try {
    const filter = {};
    if (req.query.status) filter.status = req.query.status;
    const projects = await Project.find(filter).sort({ createdAt: -1 });
    return res.json(projects);
  } catch (err) {
    return res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.get('/:id', async (req, res) => {
  try {
    if (!isValidId(req.params.id)) {
      return res.status(400).json({ message: 'Invalid project id' });
    }
    const project = await Project.findById(req.params.id);
    if (!project) return res.status(404).json({ message: 'Project not found' });
    return res.json(project);
  } catch (err) {
    return res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.post('/', async (req, res) => {
  try {
    const { name, description, dueDate, status, tag } = req.body;
    if (!name || !String(name).trim()) {
      return res.status(400).json({ message: 'Project title is required.' });
    }
    if (!dueDate) {
      return res.status(400).json({ message: 'Due date is required.' });
    }

    const project = await Project.create({
      name: String(name).trim(),
      description: description ? String(description).trim() : '',
      dueDate: new Date(dueDate),
      status: status || 'active',
      tag: tag || 'Mobile',
    });

    return res.status(201).json(project);
  } catch (err) {
    return res.status(400).json({ message: 'Invalid data', error: err.message });
  }
});

router.put('/:id', async (req, res) => {
  try {
    if (!isValidId(req.params.id)) {
      return res.status(400).json({ message: 'Invalid project id' });
    }
    const { name, description, dueDate, status, tag } = req.body;
    const updates = {};

    if (name !== undefined) {
      if (!String(name).trim()) {
        return res.status(400).json({ message: 'Project title is required.' });
      }
      updates.name = String(name).trim();
    }
    if (description !== undefined) updates.description = String(description).trim();
    if (dueDate !== undefined) updates.dueDate = new Date(dueDate);
    if (status !== undefined) updates.status = status;
    if (tag !== undefined) updates.tag = tag;

    const updated = await Project.findByIdAndUpdate(
      req.params.id,
      { $set: updates },
      { new: true, runValidators: true }
    );

    if (!updated) return res.status(404).json({ message: 'Project not found' });
    return res.json(updated);
  } catch (err) {
    return res.status(400).json({ message: 'Update error', error: err.message });
  }
});

router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    if (!isValidId(id)) {
      return res.status(400).json({ message: 'Invalid project id' });
    }
    const deletedProject = await Project.findByIdAndDelete(id);
    if (!deletedProject) {
      return res.status(404).json({ message: 'Project not found' });
    }
    const taskResult = await Task.deleteMany({ projectId: id });
    return res.json({
      deletedProjectId: id,
      deletedTasksCount: taskResult.deletedCount,
    });
  } catch (err) {
    return res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;