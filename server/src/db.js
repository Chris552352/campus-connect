import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import bcrypt from 'bcryptjs';
import pg from 'pg';

const { Pool } = pg;

const here = path.dirname(fileURLToPath(import.meta.url));

export const pool = new Pool({
  connectionString:
    process.env.DATABASE_URL ||
    'postgres://campus:campus_dev@localhost:5432/campus_connect',
});

export async function initDb() {
  const schema = fs.readFileSync(path.join(here, 'schema.sql'), 'utf8');
  await pool.query(schema);
  await seedDemoUsers();
}

async function seedDemoUsers() {
  const { rows } = await pool.query('SELECT COUNT(*)::int AS count FROM users');
  if (rows[0].count > 0) {
    return;
  }

  const passwordHash = await bcrypt.hash('campus123', 10);
  const demos = [
    ['Amara Diallo', 'A001', 'Campus', 'Informatique'],
    ['Lina Bernard', 'L002', 'Campus', 'Informatique'],
  ];

  for (const [fullName, matricule, university, department] of demos) {
    await pool.query(
      `INSERT INTO users (full_name, matricule, university, department, password_hash)
       VALUES ($1, $2, $3, $4, $5)`,
      [fullName, matricule, university, department, passwordHash],
    );
  }
}
