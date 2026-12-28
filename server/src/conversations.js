import { pool } from './db.js';
import { isOnline } from './presence.js';

const listSql = `
  SELECT
    c.id,
    other.id AS contact_id,
    other.full_name AS contact_name,
    last_msg.body AS last_message,
    last_msg.created_at AS last_message_at,
    (
      SELECT COUNT(*)::int
      FROM messages unread
      WHERE unread.conversation_id = c.id
        AND unread.sender_id <> $1
        AND (mine.last_read_at IS NULL OR unread.created_at > mine.last_read_at)
    ) AS unread_count
  FROM conversations c
  JOIN conversation_members mine
    ON mine.conversation_id = c.id AND mine.user_id = $1
  JOIN conversation_members theirs
    ON theirs.conversation_id = c.id AND theirs.user_id <> $1
  JOIN users other ON other.id = theirs.user_id
  LEFT JOIN LATERAL (
    SELECT body, created_at
    FROM messages
    WHERE conversation_id = c.id
    ORDER BY created_at DESC
    LIMIT 1
  ) last_msg ON true
`;

export function toConversation(row) {
  return {
    id: row.id,
    contactId: row.contact_id,
    contactName: row.contact_name,
    lastMessage: row.last_message || '',
    lastMessageAt: row.last_message_at,
    unreadCount: row.unread_count,
    isOnline: isOnline(row.contact_id),
  };
}

export async function listConversations(userId) {
  const { rows } = await pool.query(
    `${listSql}
     ORDER BY last_msg.created_at DESC NULLS LAST, c.created_at DESC`,
    [userId],
  );
  return rows.map(toConversation);
}

export async function getConversationForUser(conversationId, userId) {
  const { rows } = await pool.query(`${listSql} WHERE c.id = $2`, [
    userId,
    conversationId,
  ]);
  return rows[0] ? toConversation(rows[0]) : null;
}

export async function memberIds(conversationId) {
  const { rows } = await pool.query(
    'SELECT user_id FROM conversation_members WHERE conversation_id = $1',
    [conversationId],
  );
  return rows.map((row) => row.user_id);
}

export async function findOrCreateDirect(userId, otherUserId) {
  const directKey = [userId, otherUserId].sort().join(':');
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const existing = await client.query(
      'SELECT id FROM conversations WHERE direct_key = $1',
      [directKey],
    );

    if (existing.rows[0]) {
      await client.query('COMMIT');
      return existing.rows[0].id;
    }

    const created = await client.query(
      'INSERT INTO conversations (direct_key) VALUES ($1) RETURNING id',
      [directKey],
    );
    const conversationId = created.rows[0].id;
    await client.query(
      `INSERT INTO conversation_members (conversation_id, user_id)
       VALUES ($1, $2), ($1, $3)`,
      [conversationId, userId, otherUserId],
    );
    await client.query('COMMIT');
    return conversationId;
  } catch (error) {
    await client.query('ROLLBACK');
    if (error.code === '23505') {
      const { rows } = await pool.query(
        'SELECT id FROM conversations WHERE direct_key = $1',
        [directKey],
      );
      if (rows[0]) {
        return rows[0].id;
      }
    }
    throw error;
  } finally {
    client.release();
  }
}
