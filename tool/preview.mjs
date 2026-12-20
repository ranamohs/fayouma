import http from 'node:http';
import {createReadStream, existsSync, statSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {extname, resolve, sep} from 'node:path';

const root = fileURLToPath(new URL('../build/web/', import.meta.url));
const demo = [
  ['ورشة الخزف','تجارب','قرية تونس',29.397,30.489,4.9,'اتعرّف على صناعة الفخار وجرّب تشكيل قطعة بإيدك.'],
  ['بيت البحيرة','إقامة','بحيرة قارون',29.469,30.711,4.6,'استراحة بإطلالة على البحيرة وجلسات في الهواء الطلق.'],
  ['مطبخ الدار','مطاعم','مدينة الفيوم',29.309,30.841,4.8,'أكلات ريفية من مطبخ الفيوم.'],
  ['رحلة الشلالات','رحلات','وادي الريان',29.208,30.431,4.7,'جولة بين البحيرات والشلالات مع وقت للتصوير.'],
].map(([name,category,area,latitude,longitude,rating,description],i) => ({
  id:i+1,name,category,area,city:'الفيوم',latitude,longitude,rating,count:12+i,description,
  logo:'',photos:[],coverage:[],reviews:[],hours:'٩ صباحًا – ٥ مساءً',features:[],
  menu:i===2?[{name:'الأطباق',items:[{name:'فطير مشلتت',price:120,available:true}]}]:[]
}));
const types = {'.html':'text/html; charset=utf-8','.js':'text/javascript','.mjs':'text/javascript','.json':'application/json','.wasm':'application/wasm','.png':'image/png','.jpg':'image/jpeg','.jpeg':'image/jpeg','.svg':'image/svg+xml','.ttf':'font/ttf','.css':'text/css'};
const server = http.createServer(async (req,res)=>{
  const end=(code,body,type='text/plain')=>{res.writeHead(code,{'Content-Type':type,'Cache-Control':'no-store'});res.end(body)};
  if(!['127.0.0.1:8181','localhost:8181'].includes(req.headers.host) || req.method!=='GET') return end(403,'Forbidden');
  const url = new URL(req.url,'http://127.0.0.1:8181');
  const path=url.pathname;
  if(path==='/') return createReadStream(new URL('preview.html',import.meta.url)).pipe(res.writeHead(200,{'Content-Type':types['.html']}));
  if(/^\/(demo|api)\/(listings(\/\d+)?|categories|banners)$/.test(path)){
    if(path.startsWith('/demo/')){
      const asset = name => 'http://'+req.headers.host+'/phone/assets/assets/png/'+name+'.png';
      if(path==='/demo/categories'){
        const names=[['Safari','سفاري'],['Lakes','بحيرات'],['Heritage','تراث'],['Nature','طبيعة'],['Food','مطاعم'],['Activities','أنشطة']];
        const data=names.map(([en,ar],i)=>({id:i+1,name:{en,ar},image:asset(['boarding3','boarding1','boarding2','boarding1','boarding2','boarding3'][i])}));
        return end(200,JSON.stringify({data}),'application/json');
      }
      if(path==='/demo/banners')return end(200,JSON.stringify({data:[{id:1,name:{ar:'وادي الريان',en:'Wadi El Rayan'},image:asset('boarding1')}]}),'application/json');
      const row=demo.find(x=>path.endsWith('/'+x.id));
      return end(200,JSON.stringify(row?{listing:row}:{listings:demo,more:false}),'application/json');
    }
    try {
      const response=await fetch('http://127.0.0.1:8000'+path+url.search,{headers:{Accept:'application/json','Accept-Language':'ar'},redirect:'error',signal:AbortSignal.timeout(8000)});
      if(!response.ok) return end(response.status,'API error');
      return end(200,JSON.stringify(await response.json()),'application/json');
    } catch {return end(502,'Start Laravel on port 8000')}
  }
  if(!path.startsWith('/phone/')) return end(404,'Missing');
  let file;
  try{file=resolve(root,decodeURIComponent(path.slice(7))||'index.html')}catch{return end(400,'Bad path')}
  if(!file.startsWith(resolve(root)+sep)||!existsSync(file)||!statSync(file).isFile())return end(404,'Missing build file');
  res.setHeader('Content-Type',types[extname(file)]||'application/octet-stream');
  createReadStream(file).pipe(res);
});
server.listen(8181,'127.0.0.1',()=>console.log('http://127.0.0.1:8181'));
