const socketCounts = new Map();

export function markOnline(userId) {
  socketCounts.set(userId, (socketCounts.get(userId) || 0) + 1);
}

export function markOffline(userId) {
  const next = (socketCounts.get(userId) || 0) - 1;
  if (next <= 0) {
    socketCounts.delete(userId);
    return;
  }
  socketCounts.set(userId, next);
}

export function isOnline(userId) {
  return socketCounts.has(userId);
}
