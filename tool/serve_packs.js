// Yerel test için paket sunucusu: node tool/serve_packs.js  ->  http://localhost:8790/
const http = require('http');
const fs = require('fs');
const path = require('path');

const DIR = path.join(__dirname, '..', 'packs');
const PORT = Number(process.env.PORT || 8790);

http
  .createServer((req, res) => {
    const name = path.basename(decodeURIComponent(req.url.split('?')[0]));
    const file = path.join(DIR, name || 'index.json');
    res.setHeader('Access-Control-Allow-Origin', '*');
    if (!file.startsWith(DIR) || !fs.existsSync(file)) {
      res.writeHead(404).end('not found');
      return;
    }
    res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
    fs.createReadStream(file).pipe(res);
  })
  .listen(PORT, 'localhost', () => console.log(`packs on http://localhost:${PORT}/`));
