// Normalize the verified complete DF export snapshot; no DF API or XLSX writes.
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
function normalize(input,schema){
 const fail=(m)=>{throw Error(m)};
 if(typeof input.sourceWorkbook!=="string"||!input.sheets||Object.keys(input.sheets).length!==Object.keys(schema.sheets).length)fail("Expected complete known export");
 const tables={};
 for(const [sheet,def] of Object.entries(schema.sheets)){
  const s=input.sheets[sheet];
  if(!s||JSON.stringify(s.columns)!==JSON.stringify(def.columns.map(c=>c[0]))||JSON.stringify(s.columnAliases||{})!==JSON.stringify(def.columnAliases||{})||!Array.isArray(s.rows))fail("Unknown export layout: "+sheet);
  const lookup=new Map(def.columns.map(c=>[c[0],c]));
  const rows=s.rows.map((r,i)=>{
   const out={};
   for(const k of Object.keys(r)){if(!lookup.has(k))fail(sheet+"["+i+"] unknown field "+k)}
   for(const [header,field,type] of def.columns){
    if(!Object.hasOwn(r,header))continue;
    const v=r[header],ctx=sheet+"["+i+"]."+header;
    if(!field)fail(ctx+": unresolved export field");
    if(v===null){out[field]=null;continue}
    if(type==="integer"||type==="smallint"||type==="bigint"){
     if(typeof v!=="string"&&!(typeof v==="number"&&Number.isSafeInteger(v)))fail(ctx+": expected exact integer");
     if(!/^[+-]?\d+(?:\.0+)?$/.test(String(v)))fail(ctx+": non-integral value");
     const n=BigInt(String(v).replace(/\.0+$/,"")),bits=type==="bigint"?64n:type==="smallint"?16n:32n;
     if(n<-(1n<<(bits-1n))||n>=(1n<<(bits-1n)))fail(ctx+": integer out of range");
     out[field]=type==="bigint"?String(n):Number(n);
    }else if(type==="varchar"||type==="text"||type==="timestamp"){
     if(typeof v!=="string")fail(ctx+": expected string");
     out[field]=v;
    }else fail(ctx+": unsupported type "+type);
   }
   return out;
  });
  if(rows.length)tables[def.table]=rows;
 }
 return {schemaVersion:schema.schemaVersion,sourceWorkbook:input.sourceWorkbook,tables};
}
function restore(input,schema){
 if(input.schemaVersion!==schema.schemaVersion||typeof input.sourceWorkbook!=="string"||!input.tables)throw Error("Unknown normalized schema");
 const known=new Set(Object.values(schema.sheets).map(d=>d.table));
 for(const t of Object.keys(input.tables))if(!known.has(t))throw Error("Unknown table "+t);
 const sheets={};
 for(const [sheet,d] of Object.entries(schema.sheets)){
  const rows=(input.tables[d.table]||[]).map((row,i)=>{
   const r={};const keys=new Set(d.columns.map(c=>c[1]).filter(Boolean));
   for(const k of Object.keys(row))if(!keys.has(k))throw Error(d.table+"["+i+"] unknown field "+k);
   for(const [h,f] of d.columns)if(f&&Object.hasOwn(row,f))r[h]=row[f];
   return r;
  });
  sheets[sheet]={columns:d.columns.map(c=>c[0]),...(d.columnAliases?{columnAliases:d.columnAliases}:{}),rows};
 }
 return {sourceWorkbook:input.sourceWorkbook,sheets};
}
function format(input){
 return '{\n  "schemaVersion": '+input.schemaVersion+',\n  "sourceWorkbook": '+JSON.stringify(input.sourceWorkbook)+',\n  "tables": {\n'+Object.entries(input.tables).map(([t,rows])=>'    '+JSON.stringify(t)+': [\n'+rows.map(r=>'      '+JSON.stringify(r)).join(',\n')+'\n    ]').join(',\n')+'\n  }\n}\n';
}
export { normalize, restore, format };
if(process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]){
 const [mode,input,output]=process.argv.slice(2);
 if(!['normalize','restore'].includes(mode)||!input||!output)throw Error('Usage: node normalize_export.mjs normalize|restore input.json output.json');
 const schema=JSON.parse(readFileSync(new URL('../../../../08-knowledge/df/models/export-schema.json',import.meta.url),'utf8'));
 const data=JSON.parse(readFileSync(input,'utf8'));
 const result=mode==='normalize'?normalize(data,schema):restore(data,schema);
 if(mode==='restore'){
  const canonical=normalize(result,schema);
  for(const [table,rows] of Object.entries(data.tables)){
   if(!Array.isArray(rows))throw Error('Expected array: '+table);
   for(let i=0;i<rows.length;i++){
    for(const [field,value] of Object.entries(rows[i])){
     if(value!==canonical.tables[table][i][field])throw Error('Noncanonical field: '+table+'['+i+'].'+field);
    }
   }
  }
 }
 writeFileSync(output,mode==='normalize'?format(result):JSON.stringify(result,null,2)+'\n',{flag:'wx'});
}
