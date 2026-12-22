const express = require('express');
const path = require('node:path');

const app = express();
const backend = process.env.BACKEND_URL || 'http://127.0.0.1:5000';
const port = Number(process.env.PORT || 3000);

app.disable('x-powered-by');
app.get('/health', (_req, res) => res.json({status: 'ok', service: 'express-frontend'}));
for (const endpoint of ['health', 'message']) {
  app.get(`/api/${endpoint}`, async (_req, res) => {
    try {
      const response = await fetch(`${backend}/api/${endpoint}`, {signal: AbortSignal.timeout(5000)});
      if (!response.ok) throw new Error('Backend request failed');
      res.json(await response.json());
    } catch {
      res.status(502).json({error: 'Backend unavailable. Please try again.'});
    }
  });
}
app.use(express.static(path.join(__dirname, 'public')));
app.listen(port, process.env.HOST || '127.0.0.1', () => console.log(`Express listening on port ${port}`));
