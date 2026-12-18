import http from 'node:http';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const APK_PATH = process.env.APK_PATH || path.join(__dirname, 'TiviStream-FireTV.apk');
const PORT = Number(process.env.PORT || 8088);
const HOST = process.env.HOST || '0.0.0.0';

function getLanIps() {
  const ips = [];
  const ifaces = os.networkInterfaces();
  for (const [name, list] of Object.entries(ifaces)) {
    for (const addr of list || []) {
      if (addr.family === 'IPv4' && !addr.internal && !addr.address.startsWith('169.254.')) {
        ips.push({ name, address: addr.address });
      }
    }
  }
  return ips;
}

const server = http.createServer((req, res) => {
  const reqUrl = new URL(req.url || '/', `http://localhost:${PORT}`);
  const pathname = reqUrl.pathname;

  if (pathname === '/app.apk' || pathname === '/TiviStream-FireTV.apk') {
    if (!fs.existsSync(APK_PATH)) {
      res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
      return res.end('TiviStream-FireTV.apk not built yet. Run Start-Downloader-Server.bat or install-and-build-apk.ps1 first.');
    }
    const stat = fs.statSync(APK_PATH);
    console.log(`[Download] Sending TiviStream-FireTV.apk (${(stat.size / (1024 * 1024)).toFixed(2)} MB) to ${req.socket.remoteAddress}`);
    res.writeHead(200, {
      'Content-Type': 'application/vnd.android.package-archive',
      'Content-Disposition': 'attachment; filename="TiviStream-FireTV.apk"',
      'Content-Length': stat.size,
      'Cache-Control': 'no-store'
    });
    fs.createReadStream(APK_PATH).pipe(res);
    return;
  }

  const exists = fs.existsSync(APK_PATH);
  const sizeMb = exists ? (fs.statSync(APK_PATH).size / (1024 * 1024)).toFixed(2) : null;
  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
  res.end(`<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>TiviStream Fire TV — Downloader</title>
  <style>
    body { font-family: system-ui, sans-serif; background: #080c14; color: #f8fafc; display: flex; align-items: center; justify-content: center; min-height: 100vh; margin: 0; }
    .card { background: #0f172a; border: 1px solid #1e293b; border-radius: 16px; padding: 32px; max-width: 480px; text-align: center; }
    h1 { color: #38bdf8; margin: 0 0 10px; }
    p { color: #94a3b8; font-size: 14px; }
    .dl { display: inline-block; margin-top: 18px; padding: 14px 26px; background: #0284c7; color: #fff; text-decoration: none; border-radius: 10px; font-weight: 700; font-size: 16px; }
  </style>
</head>
<body>
  <div class="card">
    <h1>TiviStream for Fire TV</h1>
    ${exists
      ? `<p>Ready to install (${sizeMb} MB). Click below to download the APK onto your Fire TV.</p>
         <a class="dl" href="/app.apk">Download TiviStream-FireTV.apk</a>`
      : `<p style="color:#f87171">TiviStream-FireTV.apk has not been built yet. Run <code>build-and-serve-downloader.ps1</code> first.</p>`}
  </div>
</body>
</html>`);
});

server.listen(PORT, HOST, () => {
  const ips = getLanIps();
  console.log('');
  console.log('=== TiviStream Fire TV — Downloader App Server ===');
  if (!fs.existsSync(APK_PATH)) {
    console.log('WARNING: TiviStream-FireTV.apk not found yet!');
  }
  if (ips.length === 0) {
    console.log(`Server listening on http://127.0.0.1:${PORT}/app.apk`);
  } else {
    console.log('On your Fire TV, open the "Downloader" app and enter:');
    for (const ip of ips) {
      console.log(`  http://${ip.address}:${PORT}/app.apk   (${ip.name})`);
    }
  }
  console.log('');
  console.log('Keep this window open until Fire TV finishes installing. Press Ctrl+C to stop.');
});
