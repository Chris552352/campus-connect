import http from 'http';
import path from 'path';
import { fileURLToPath } from 'url';
import cors from 'cors';
import dotenv from 'dotenv';
import express from 'express';
import jwt from 'jsonwebtoken';
import { Server } from 'socket.io';
import { jwtSecret } from './auth.js';
import { initDb } from './db.js';
import { isOnline, markOffline, markOnline } from './presence.js';
import { apiRoutes, authRoutes } from './routes.js';

const here = path.dirname(fileURLToPath(import.meta.url));
dotenv.config({ path: path.join(here, '..', '.env') });

const app = express();
app.use(cors());
app.use(express.json());

app.get('/health', (_req, res) => {
  res.json({ ok: true });
});
app.use('/auth', authRoutes);
app.use(apiRoutes);

app.use((error, _req, res, _next) => {
  console.error(error);
  if (error.code === '22P02') {
    res.status(400).json({ error: 'Invalid id' });
    return;
  }
  res.status(500).json({ error: 'Server error' });
});

const server = http.createServer(app);
const io = new Server(server, { cors: { origin: true } });
app.set('io', io);

io.use((socket, next) => {
  try {
    const token = socket.handshake.auth?.token;
    socket.user = jwt.verify(token, jwtSecret());
    next();
  } catch {
    next(new Error('unauthorized'));
  }
});

io.on('connection', (socket) => {
  const userId = socket.user.id;
  socket.join(`user:${userId}`);
  const wasOnline = isOnline(userId);
  markOnline(userId);
  if (!wasOnline) {
    io.emit('presence', { userId, online: true });
  }

  socket.on('disconnect', () => {
    markOffline(userId);
    if (!isOnline(userId)) {
      io.emit('presence', { userId, online: false });
    }
  });
});

const port = Number(process.env.PORT || 4000);

initDb()
  .then(() => {
    server.listen(port, '0.0.0.0', () => {
      console.log(`Messaging API listening on http://localhost:${port}`);
    });
  })
  .catch((error) => {
    console.error('Cannot start messaging API', error);
    process.exit(1);
  });
