"use client";
import {useState} from "react";
import JSZip from "jszip";
import {createClient} from "@/lib/supabase/client";
type Row={id:string;slug?:string;sku?:string;series_id?:string;chapter_number?:number};
type Task={entry:JSZip.JSZipObject;bucket:string;path:string;kind:"cover"|"page"|"asset";meta:Record<string,unknown>};
const COVER:Record<string,string>={"blade-of-the-last-dawn.png":"blade-of-the-last-dawn","starlight-cafe-diaries.png":"starlight-cafe-diaries","neon-circuit-zero.png":"neon-circuit-zero","ghost-hunters-club.png":"ghost-hunters-club","pixel-kingdom-champions.png":"pixel-kingdom-champions","clockwork-tide.svg":"the-clockwork-tide-demo-series","last-star.svg":"letters-from-the-last-star-demo-series"};
const SKU:Record<string,string>={"blade-of-the-last-dawn-vol1":"MANGA-001","starlight-cafe-diaries-vol1":"MANGA-002","neon-circuit-zero-vol1":"MANGA-003","ghost-hunters-club-vol1":"MANGA-004","pixel-kingdom-champions-vol1":"MANGA-005","clockwork-tide":"DEMO-MANGA-001","letters-last-star":"DEMO-NOVEL-001"};
const mime=(n:string)=>n.endsWith(".pdf")?"application/pdf":n.endsWith(".epub")?"application/epub+zip":n.endsWith(".cbz")?"application/zip":n.endsWith(".svg")?"image/svg+xml":"image/png";
export default function ImportWizard(){
 const [file,setFile]=useState<File|null>(null),[busy,setBusy]=useState(false),[done,setDone]=useState(0),[total,setTotal]=useState(0),[label,setLabel]=useState(""),[message,setMessage]=useState(""),[error,setError]=useState("");
 async function run(){
  if(!file)return;setBusy(true);setError("");setMessage("");setDone(0);setLabel("Reading ZIP archive…");
  try{
   if(file.size>120*1024*1024)throw new Error("ZIP is larger than the 120 MB limit.");
   const zip=await JSZip.loadAsync(file),response=await fetch("/api/admin/import/prepare",{method:"POST"}),prepared=await response.json();
   if(!response.ok)throw new Error(prepared.error||"Could not prepare import.");
   const products:Row[]=prepared.products||[],series:Row[]=prepared.series||[],chapters:Row[]=prepared.chapters||[];
   const productMap=new Map(products.map(x=>[x.sku!,x] as const)),seriesMap=new Map(series.map(x=>[x.slug!,x] as const)),slugMap=new Map(series.map(x=>[x.id,x.slug!] as const));
   const chapterMap=new Map(chapters.map(x=>[(slugMap.get(x.series_id||"")||"")+":"+Number(x.chapter_number),x] as const));
   const tasks:Task[]=[];
   for(const entry of Object.values(zip.files)){
    if(entry.dir)continue;const name=entry.name.replaceAll("\\","/");
    const cover=name.split("uploads/covers/").pop();
    if(cover&&cover!==name&&COVER[cover]){const slug=COVER[cover],s=seriesMap.get(slug);if(!s)throw new Error("Missing series for cover "+cover);const path=prepared.userId+"/covers/"+cover;tasks.push({entry,bucket:"manga-covers",path,kind:"cover",meta:{series_id:s.id,series_slug:slug,path}});continue;}
    const page=name.split("uploads/pages/").pop();
    if(page&&page!==name){let slug="",number=0,filename="";const nested=page.match(/^([^/]+)\/chapter-(\d+)\/([^/]+)$/),clock=page.match(/^clockwork_tide_(\d+)\.png$/i);if(nested){slug=nested[1];number=Number(nested[2]);filename=nested[3];}else if(clock){slug="the-clockwork-tide-demo-series";number=1;filename="page-"+clock[1].padStart(2,"0")+".png";}else continue;const s=seriesMap.get(slug),c=chapterMap.get(slug+":"+number);if(!s||!c)throw new Error("No chapter mapping for "+page);const pageNo=Number(filename.match(/page-(\d+)/i)?.[1]||0);if(!pageNo)throw new Error("Invalid page name "+filename);const path=s.id+"/"+c.id+"/"+filename;tasks.push({entry,bucket:"manga-pages",path,kind:"page",meta:{chapter_id:c.id,page_number:pageNo,image_path:path,series_id:s.id}});continue;}
    const download=name.split("private_downloads/").pop();
    if(download&&download!==name&&/\.(pdf|cbz|epub)$/i.test(download)){const stem=download.replace(/\.(pdf|cbz|epub)$/i,""),sku=SKU[stem],p=sku?productMap.get(sku):undefined;if(!p)throw new Error("No product mapping for "+download);const path=p.id+"/"+download;tasks.push({entry,bucket:"digital-downloads",path,kind:"asset",meta:{product_id:p.id,sku,format:download.split(".").pop()!.toUpperCase(),file_path:path}});}
   }
   const covers=tasks.filter(x=>x.kind==="cover"),pages=tasks.filter(x=>x.kind==="page"),assets=tasks.filter(x=>x.kind==="asset");
   if(covers.length!==7||pages.length!==253||assets.length!==14)throw new Error("ZIP contents mismatch. Found "+covers.length+" covers, "+pages.length+" pages and "+assets.length+" downloads. Expected 7 / 253 / 14.");
   const storage=createClient();setTotal(tasks.length);setLabel("Uploading to Supabase Storage…");
   let cursor=0,completed=0;const failures:string[]=[];
   async function worker(){while(cursor<tasks.length){const i=cursor++,task=tasks[i];try{const blob=await task.entry.async("blob");const {error:e}=await storage.storage.from(task.bucket).upload(task.path,blob,{upsert:true,contentType:mime(task.entry.name),cacheControl:"3600"});if(e)throw e;}catch(e){failures.push(task.entry.name+": "+(e instanceof Error?e.message:String(e)));}completed++;setDone(completed);}}
   await Promise.all(Array.from({length:4},()=>worker()));if(failures.length)throw new Error(failures.length+" uploads failed. First: "+failures[0]);
   setLabel("Saving paths and publishing manga chapters…");
   const response2=await fetch("/api/admin/import/finalize",{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({pages:pages.map(x=>x.meta),assets:assets.map(x=>x.meta),covers:covers.map(x=>x.meta)})});
   const result=await response2.json();if(!response2.ok)throw new Error(result.error||"Could not finalize media records.");
   setMessage("Complete: "+covers.length+" covers, "+pages.length+" page images and "+assets.length+" digital files uploaded. "+result.publishedChapters+" manga chapters published.");setLabel("Import complete");
  }catch(e){setError(e instanceof Error?e.message:String(e));}finally{setBusy(false);}
 }
 return <section className="rounded-2xl border bg-white p-6 shadow-sm"><h2 className="text-lg font-semibold">Select the original ZIP</h2><p className="mt-1 text-sm text-slate-500">Choose loxada-books-updated.zip. Files upload individually to their appropriate buckets.</p><input type="file" accept=".zip,application/zip" disabled={busy} onChange={e=>setFile(e.target.files?.[0]||null)} className="mt-5 block w-full rounded-xl border border-dashed border-slate-300 bg-slate-50 p-4 text-sm file:mr-4 file:rounded-lg file:border-0 file:bg-indigo-600 file:px-4 file:py-2 file:font-semibold file:text-white"/>{file&&<p className="mt-2 text-xs text-slate-500">{file.name} · {(file.size/1024/1024).toFixed(1)} MB</p>}{busy&&<div className="mt-5"><div className="flex justify-between text-xs text-slate-500"><span>{label}</span><b>{done}/{total}</b></div><div className="mt-2 h-2 overflow-hidden rounded-full bg-slate-100"><div className="h-full rounded-full bg-indigo-600" style={{width:(total?done/total*100:0)+"%"}}/></div></div>}{error&&<p role="alert" className="mt-4 rounded-xl bg-rose-50 p-3 text-sm text-rose-700">{error}</p>}{message&&<p role="status" className="mt-4 rounded-xl bg-emerald-50 p-3 text-sm text-emerald-800">{message}</p>}<button disabled={!file||busy} onClick={run} className="mt-5 rounded-xl bg-indigo-600 px-5 py-3 text-sm font-semibold text-white disabled:opacity-50">{busy?"Importing…":"Start ZIP migration"}</button></section>;
}
