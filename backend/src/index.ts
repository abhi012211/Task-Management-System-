import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import { register, login, refresh, logout } from './auth/auth.controller';
import {
  createTask,
  getTasks,
  getTaskById,
  updateTask,
  deleteTask,
  toggleTask,
} from './tasks/tasks.controller';
import { authMiddleware } from './middleware/auth.middleware';

dotenv.config();

const app = express();
const port = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Auth routes
app.post('/auth/register', register);
app.post('/auth/login', login);
app.post('/auth/refresh', refresh);
app.post('/auth/logout', logout);

// Task routes (Protected)
app.use('/tasks', authMiddleware as any);
app.post('/tasks', createTask as any);
app.get('/tasks', getTasks as any);
app.get('/tasks/:id', getTaskById as any);
app.patch('/tasks/:id', updateTask as any);
app.delete('/tasks/:id', deleteTask as any);
app.patch('/tasks/:id/toggle', toggleTask as any);

app.get('/', (req, res) => {
  res.send('Task Management API is running');
});

app.listen(port, () => {
  console.log(`Server is running at http://localhost:${port}`);
});
