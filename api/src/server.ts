import dotenv from 'dotenv';
import app from './app';
import { populateDatabase } from './db/init';

dotenv.config();

const PORT = process.env.PORT || 5000;

(async () => {
  await populateDatabase().catch(console.error);

  app.listen(PORT, () => {
    console.log(`🚀 Server running at http://localhost:${PORT}`);
  });
})();
