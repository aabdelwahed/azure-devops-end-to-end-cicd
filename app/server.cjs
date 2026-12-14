'use strict';
const http=require('node:http');
const fs=require('node:fs');
const path=require('node:path');
const release=require('./release.json');
const {controls,evaluate}=require('./readiness.cjs');
const assets={'/':'index.html','/index.html':'index.html','/style.css':'style.css','/app.js':'app.js'};
const types={html:'text/html; charset=utf-8',css:'text/css; charset=utf-8',js:'text/javascript; charset=utf-8'};
const createServer=()=>{
 const server=http.createServer(async(req,res)=>{
  res.setHeader('X-Content-Type-Options','nosniff');
  res.setHeader('Content-Security-Policy',"default-src 'none'; script-src 'self'; style-src 'self'; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'");
  res.setHeader('Referrer-Policy','no-referrer');res.setHeader('Cache-Control','no-store');
  const send=(code,type,body)=>{res.writeHead(code,{'Content-Type':type});res.end(req.method==='HEAD'?undefined:body);};
  const json=(code,body)=>send(code,'application/json; charset=utf-8',JSON.stringify(body));
  const route=(req.url||'').split('?')[0];
  if(route==='/api/readiness'&&req.method==='POST'){
   if((req.headers['content-type']||'').split(';')[0].trim().toLowerCase()!=='application/json')return json(415,{error:'Use application/json'});
   if(Number(req.headers['content-length'])>4096){res.setHeader('Connection','close');return json(413,{error:'Body too large'});}
   let chunks=[],size=0;
   try{
    for await(const chunk of req){size+=chunk.length;if(size>4096){res.setHeader('Connection','close');json(413,{error:'Body too large'});return;}chunks.push(chunk);}
    return json(200,evaluate(JSON.parse(Buffer.concat(chunks).toString('utf8'))));
   }catch{if(!res.headersSent&&!res.destroyed)return json(400,{error:'Invalid assessment payload'});return;}
  }
  if(!['GET','HEAD'].includes(req.method)||route==='/api/readiness'){res.setHeader('Allow',route==='/api/readiness'?'POST':'GET, HEAD');return json(405,{error:'Method not allowed'});}
  if(route==='/api/health')return json(200,{status:'ok',commit:release.commit});
  if(route==='/api/version')return json(200,{commit:release.commit,version:'1.0.0',nodeMajor:process.versions.node.split('.')[0],uptimeSeconds:Math.floor(process.uptime())});
  if(route==='/api/controls')return json(200,{policy:'1.0',controls});
  if(Object.hasOwn(assets,route)){
   const name=assets[route];try{return send(200,types[name.split('.').pop()],fs.readFileSync(path.join(__dirname,'public',name)));}catch{return json(500,{error:'Asset unavailable'});}
  }
  return json(404,{error:'Not found'});
 });
 server.requestTimeout=10000;server.headersTimeout=5000;server.keepAliveTimeout=5000;return server;
};
if(require.main===module){const server=createServer();server.listen(Number(process.env.PORT||3000),process.env.HOST||'0.0.0.0');for(const signal of ['SIGTERM','SIGINT'])process.on(signal,()=>server.close(()=>process.exit(0)));}
module.exports={createServer};
