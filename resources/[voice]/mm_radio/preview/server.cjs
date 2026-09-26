const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '../build');
const notes = path.join(__dirname, 'comments.json');
const types = {'.html':'text/html; charset=utf-8','.js':'text/javascript; charset=utf-8','.css':'text/css; charset=utf-8','.png':'image/png','.webp':'image/webp','.ogg':'audio/ogg'};
http.createServer(async (req,res) => {
  const url = new URL(req.url,'http://127.0.0.1');
  res.setHeader('Cache-Control','no-store');
  if(url.pathname === '/comments') {
    res.setHeader('Content-Type','application/json; charset=utf-8');
    if(req.method === 'POST') {
      if(req.headers.origin !== 'http://127.0.0.1:4317') {res.writeHead(403); return res.end();}
      let body=''; for await(const chunk of req) {body += chunk; if(body.length > 100000) {res.writeHead(413);return res.end();}}
      try {const data=JSON.parse(body); if(!Array.isArray(data)) throw Error(); fs.writeFileSync(notes,JSON.stringify(data,null,2));} catch {res.writeHead(400);return res.end('{}');}
    }
    return res.end(fs.existsSync(notes)?fs.readFileSync(notes):'[]');
  }
  if(url.pathname === '/version') return res.end(JSON.stringify(fs.readdirSync(root).map(f=>fs.statSync(path.join(root,f)).mtimeMs)));
  let file = url.pathname === '/' ? path.join(__dirname,'index.html') : url.pathname === '/locale' ? path.resolve(__dirname,'../locales/no.json') : path.resolve(root,'.'+decodeURIComponent(url.pathname));
  if(url.pathname !== '/' && url.pathname !== '/locale' && !file.startsWith(root+path.sep)) {res.writeHead(403);return res.end();}
  fs.readFile(file,(err,data)=>{if(err){res.writeHead(404);return res.end('Not found');}res.setHeader('Content-Type',types[path.extname(file)]||'application/json');res.end(data);});
}).listen(4317,'127.0.0.1',()=>console.log('Radio preview: http://127.0.0.1:4317'));
