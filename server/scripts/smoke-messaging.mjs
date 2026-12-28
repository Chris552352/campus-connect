import { io } from 'socket.io-client';

const base = 'http://localhost:4000';

async function login(matricule) {
  const response = await fetch(`${base}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ matricule, password: 'campus123' }),
  });
  if (!response.ok) {
    throw new Error(`login ${matricule} ${response.status} ${await response.text()}`);
  }
  return response.json();
}

const amara = await login('A001');
const lina = await login('L002');
const users = await fetch(`${base}/users`, {
  headers: { Authorization: `Bearer ${amara.token}` },
}).then((response) => response.json());
const linaUser = users.find((user) => user.matricule === 'L002');

const conversation = await fetch(`${base}/conversations`, {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    Authorization: `Bearer ${amara.token}`,
  },
  body: JSON.stringify({ userId: linaUser.id }),
}).then(async (response) => {
  if (!response.ok) {
    throw new Error(await response.text());
  }
  return response.json();
});

const incoming = new Promise((resolve, reject) => {
  const socket = io(base, {
    auth: { token: lina.token },
    transports: ['websocket'],
  });
  const timer = setTimeout(() => reject(new Error('realtime timeout')), 5000);
  socket.on('message:new', (message) => {
    clearTimeout(timer);
    socket.close();
    resolve(message);
  });
});

await new Promise((resolve) => setTimeout(resolve, 400));

const sent = await fetch(`${base}/conversations/${conversation.id}/messages`, {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    Authorization: `Bearer ${amara.token}`,
  },
  body: JSON.stringify({ body: 'Salut Lina' }),
}).then(async (response) => {
  if (!response.ok) {
    throw new Error(await response.text());
  }
  return response.json();
});

const received = await incoming;
const inbox = await fetch(`${base}/conversations`, {
  headers: { Authorization: `Bearer ${lina.token}` },
}).then((response) => response.json());

const again = await fetch(`${base}/conversations`, {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    Authorization: `Bearer ${lina.token}`,
  },
  body: JSON.stringify({ userId: amara.user.id }),
}).then((response) => response.json());

await fetch(`${base}/conversations/${conversation.id}/read`, {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    Authorization: `Bearer ${lina.token}`,
  },
  body: '{}',
});
const afterRead = await fetch(`${base}/conversations`, {
  headers: { Authorization: `Bearer ${lina.token}` },
}).then((response) => response.json());

const history = await fetch(`${base}/conversations/${conversation.id}/messages`, {
  headers: { Authorization: `Bearer ${amara.token}` },
}).then((response) => response.json());
const last = history[history.length - 1];

if (
  received.body !== 'Salut Lina' ||
  inbox[0]?.lastMessage !== 'Salut Lina' ||
  inbox[0]?.unreadCount < 1 ||
  again.id !== conversation.id ||
  afterRead[0]?.unreadCount !== 0 ||
  last?.body !== 'Salut Lina'
) {
  console.error(JSON.stringify({ sent, received, inbox, again, afterRead, last }, null, 2));
  process.exit(1);
}

console.log('messaging ok', conversation.id, received.id, 'unread', inbox[0].unreadCount);
process.exit(0);
