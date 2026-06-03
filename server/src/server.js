import 'dotenv/config';
import http from 'http';
import app from './app.js';
import { connectDb } from './config/db.js';
import { initSocket } from './sockets/index.js';
import { seedDummyData } from './dummyData/seed.js';

const port = process.env.PORT || 4000;

await connectDb();
await seedDummyData();

const server = http.createServer(app);
const io = initSocket(server);
app.set('io', io);

server.listen(port, () => {
  console.log(`RideTrack API running on http://localhost:${port}`);
});
