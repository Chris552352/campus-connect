import bcrypt from 'bcryptjs';
import { Router } from 'express';
import { pool } from './db.js';
import { publicUser, requireAuth, signUser } from './auth.js';
import {
  findOrCreateDirect,
  getConversationForUser,
  listConversations,
  memberIds,
} from './conversations.js';

export const authRoutes = Router();
export const apiRoutes = Router();

function wrap(handler) {
  return (req, res, next) => {
    Promise.resolve(handler(req, res, next)).catch(next);
  };
}

authRoutes.post('/register', wrap(async (req, res) => {
  const fullName = String(req.body.fullName || '').trim();
  const matricule = String(req.body.matricule || '').trim();
  const university = String(req.body.university || '').trim();
  const department = String(req.body.department || '').trim();
  const password = String(req.body.password || '');

  if (!fullName || !matricule || !university || !department || password.length < 6) {
    res.status(400).json({
      error: 'Full name, matricule, university, department and a password of at least 6 characters are required',
    });
    return;
  }

  const passwordHash = await bcrypt.hash(password, 10);
  try {
    const { rows } = await pool.query(
      `INSERT INTO users (full_name, matricule, university, department, password_hash)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING id, full_name, matricule, university, department`,
      [fullName, matricule, university, department, passwordHash],
    );
    const user = publicUser(rows[0]);
    res.status(201).json({ token: signUser(rows[0]), user });
  } catch (error) {
    if (error.code === '23505') {
      res.status(409).json({ error: 'This matricule is already registered' });
      return;
    }
    throw error;
  }
}));

authRoutes.post('/login', wrap(async (req, res) => {
  const matricule = String(req.body.matricule || '').trim();
  const password = String(req.body.password || '');
  const { rows } = await pool.query(
    `SELECT id, full_name, matricule, university, department, password_hash
     FROM users WHERE matricule = $1`,
    [matricule],
  );
  const user = rows[0];
  if (!user || !(await bcrypt.compare(password, user.password_hash))) {
    res.status(401).json({ error: 'Invalid matricule or password' });
    return;
  }
  res.json({ token: signUser(user), user: publicUser(user) });
}));

apiRoutes.use(requireAuth);

apiRoutes.get('/users', wrap(async (req, res) => {
  const query = String(req.query.q || '').trim();
  const { rows } = await pool.query(
    `SELECT id, full_name, matricule, university, department
     FROM users
     WHERE id <> $1
       AND ($2 = '' OR full_name ILIKE $3 OR matricule ILIKE $3)
     ORDER BY full_name
     LIMIT 50`,
    [req.user.id, query, `%${query}%`],
  );
  res.json(rows.map(publicUser));
}));

apiRoutes.get('/conversations', wrap(async (req, res) => {
  res.json(await listConversations(req.user.id));
}));

apiRoutes.post('/conversations', wrap(async (req, res) => {
  const otherUserId = String(req.body.userId || '');
  if (!otherUserId || otherUserId === req.user.id) {
    res.status(400).json({ error: 'Choose another student' });
    return;
  }

  const found = await pool.query('SELECT id FROM users WHERE id = $1', [otherUserId]);
  if (!found.rows[0]) {
    res.status(404).json({ error: 'Student not found' });
    return;
  }

  const conversationId = await findOrCreateDirect(req.user.id, otherUserId);
  const conversation = await getConversationForUser(conversationId, req.user.id);
  res.status(201).json(conversation);
}));

apiRoutes.get('/conversations/:id/messages', wrap(async (req, res) => {
  const members = await memberIds(req.params.id);
  if (!members.includes(req.user.id)) {
    res.status(403).json({ error: 'Not a member of this conversation' });
    return;
  }

  const { rows } = await pool.query(
    `SELECT id, conversation_id, sender_id, body, created_at
     FROM (
       SELECT id, conversation_id, sender_id, body, created_at
       FROM messages
       WHERE conversation_id = $1
       ORDER BY created_at DESC
       LIMIT 200
     ) recent
     ORDER BY created_at ASC`,
    [req.params.id],
  );
  res.json(rows.map(toMessage));
}));

apiRoutes.post('/conversations/:id/messages', wrap(async (req, res) => {
  const body = String(req.body.body || '').trim();
  if (!body || body.length > 4000) {
    res.status(400).json({ error: 'Message must be between 1 and 4000 characters' });
    return;
  }

  const members = await memberIds(req.params.id);
  if (!members.includes(req.user.id)) {
    res.status(403).json({ error: 'Not a member of this conversation' });
    return;
  }

  const { rows } = await pool.query(
    `INSERT INTO messages (conversation_id, sender_id, body)
     VALUES ($1, $2, $3)
     RETURNING id, conversation_id, sender_id, body, created_at`,
    [req.params.id, req.user.id, body],
  );
  const message = toMessage(rows[0]);
  const io = req.app.get('io');
  for (const userId of members) {
    io.to(`user:${userId}`).emit('message:new', message);
  }
  res.status(201).json(message);
}));

apiRoutes.post('/conversations/:id/read', wrap(async (req, res) => {
  const result = await pool.query(
    `UPDATE conversation_members
     SET last_read_at = now()
     WHERE conversation_id = $1 AND user_id = $2`,
    [req.params.id, req.user.id],
  );
  if (result.rowCount === 0) {
    res.status(403).json({ error: 'Not a member of this conversation' });
    return;
  }
  res.json({ ok: true });
}));

function toMessage(row) {
  return {
    id: row.id,
    conversationId: row.conversation_id,
    senderId: row.sender_id,
    body: row.body,
    createdAt: row.created_at,
  };
}
