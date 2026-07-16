const http = require('http');
const fs = require('fs');
const path = require('path');

const root = path.join(__dirname, 'build/web');
const mime = {
  '.html': 'text/html',
  '.js': 'application/javascript',
  '.wasm': 'application/wasm',
  '.css': 'text/css',
  '.png': 'image/png',
  '.ico': 'image/x-icon',
  '.json': 'application/json',
};

http.createServer((req, res) => {
  const url = req.url === '/' ? '/index.html' : req.url.split('?')[0];
  const file = path.join(root, url);
  fs.readFile(file, (err, data) => {
    if (err) {
      fs.readFile(path.join(root, 'index.html'), (e, d) => {
        if (e) { res.writeHead(404); res.end(); return; }
        res.writeHead(200, {
          'Content-Type': 'text/html',
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
          'Expires': '0',
        });
        res.end(d);
      });
      return;
    }
    const ext = path.extname(file);
    const headers = { 'Content-Type': mime[ext] || 'text/plain' };
    if (ext === '.html' || url.includes('flutter_service_worker') || url.includes('manifest.json')) {
      headers['Cache-Control'] = 'no-cache, no-store, must-revalidate';
      headers['Pragma'] = 'no-cache';
      headers['Expires'] = '0';
    }
    res.writeHead(200, headers);
    res.end(data);
  });
}).listen(8081, '0.0.0.0', () => console.log('Studio app running on :8081  →  http://localhost:8081'));
