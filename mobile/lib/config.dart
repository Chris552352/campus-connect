// Address of the messaging API.
// On a phone, replace localhost with the computer's LAN address,
// for example http://192.168.1.20:4000
const String apiBase = String.fromEnvironment(
  'API_BASE',
  defaultValue: 'http://localhost:4000',
);
