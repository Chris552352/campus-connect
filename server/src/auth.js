import jwt from 'jsonwebtoken';

export function jwtSecret() {
  return process.env.JWT_SECRET || 'dev-only-change-me';
}

export function signUser(user) {
  return jwt.sign(
    {
      id: user.id,
      matricule: user.matricule,
      fullName: user.full_name,
    },
    jwtSecret(),
    { expiresIn: '7d' },
  );
}

export function publicUser(user) {
  return {
    id: user.id,
    fullName: user.full_name,
    matricule: user.matricule,
    university: user.university,
    department: user.department,
  };
}

export function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : '';
  if (!token) {
    res.status(401).json({ error: 'Missing token' });
    return;
  }

  try {
    req.user = jwt.verify(token, jwtSecret());
    next();
  } catch {
    res.status(401).json({ error: 'Invalid token' });
  }
}
