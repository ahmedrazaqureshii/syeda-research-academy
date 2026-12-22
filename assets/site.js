(function(){
"use strict";
var CFG=window.SRA_CONFIG||{};
var BASE=CFG.base||"";
function $(s,r){return (r||document).querySelector(s)}
function $$(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))}
function esc(s){return String(s==null?"":s).replace(/[&<>"']/g,function(c){return{"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]})}
function sbReady(){return CFG.supabaseUrl&&CFG.supabaseAnonKey&&CFG.supabaseAnonKey.indexOf("PASTE_")!==0}
function sbGet(table,query){
  return fetch(CFG.supabaseUrl+"/rest/v1/"+table+"?"+query,{headers:{apikey:CFG.supabaseAnonKey,Authorization:"Bearer "+CFG.supabaseAnonKey}})
    .then(function(r){if(!r.ok)throw new Error(r.status);return r.json()});
}
/* header */
var burger=$(".burger"),nav=$("nav.main");
if(burger&&nav){
  burger.addEventListener("click",function(e){e.stopPropagation();
    var open=nav.classList.toggle("open");
    burger.setAttribute("aria-expanded",open?"true":"false");});
  $$("a",nav).forEach(function(a){a.addEventListener("click",function(){
    nav.classList.remove("open");burger.setAttribute("aria-expanded","false");})});
  document.addEventListener("click",function(e){
    if(nav.classList.contains("open")&&!nav.contains(e.target)){
      nav.classList.remove("open");burger.setAttribute("aria-expanded","false");}});
}
var ann=$(".announce button");
if(ann)ann.addEventListener("click",function(){ann.parentNode.remove()});
$$("[data-scroll]").forEach(function(b){b.addEventListener("click",function(){
  var t=document.getElementById(b.getAttribute("data-scroll"));
  if(t)t.scrollIntoView({behavior:"smooth"});else location.href=BASE+"/";
})});
/* settings from Supabase, embedded fallback stays if empty */
function applySettings(s){
  if(!s)return;
  $$("[data-setting]").forEach(function(el){
    var k=el.getAttribute("data-setting");
    if(s[k])el.textContent=s[k];
  });
  $$("[data-setting-href]").forEach(function(el){
    var k=el.getAttribute("data-setting-href");
    if(s[k])el.href=s[k];
  });
  if(s.founderPhotoUrl){var p=$("#founderPhoto");if(p)p.src=s.founderPhotoUrl;}
}
if(sbReady()){
  sbGet("site_content_qatar","select=key,value").then(function(rows){
    if(!rows||!rows.length)return;
    var s={};rows.forEach(function(r){s[r.key]=typeof r.value==="string"?r.value:(r.value&&r.value.text)||r.value});
    applySettings(s);
  }).catch(function(){});
}
/* contact form */
var form=$("#contactForm");
if(form)form.addEventListener("submit",function(e){
  e.preventDefault();
  var fd=new FormData(form),msg=$("#formMsg");
  var payload={name:fd.get("name"),email:fd.get("email"),subject:fd.get("subject")||"",message:fd.get("message")};
  function mailto(){
    location.href="mailto:contact@sra.com?subject="+encodeURIComponent(payload.subject||"Website message")+
      "&body="+encodeURIComponent(payload.message+"\n\n"+payload.name+" ("+payload.email+")");
    if(msg)msg.textContent="Opening your email app to send this message to contact@sra.com.";
  }
  if(!sbReady()){mailto();return}
  fetch(CFG.supabaseUrl+"/rest/v1/messages_qatar",{method:"POST",
    headers:{apikey:CFG.supabaseAnonKey,Authorization:"Bearer "+CFG.supabaseAnonKey,"Content-Type":"application/json",Prefer:"return=minimal"},
    body:JSON.stringify(payload)})
    .then(function(r){if(!r.ok)throw new Error(r.status);
      form.reset();if(msg)msg.textContent="Thank you. Your message has been sent.";})
    .catch(mailto);
});
/* home app */
var grid=$("#grid");if(!grid)return;
var state={q:"",field:[],org:[],entry:[],shown:8};
var ALL=[];
function fmtDate(iso){var d=new Date(iso+"T00:00:00");return d.toLocaleDateString("en-GB",{day:"numeric",month:"short",year:"numeric"})}
function dateLine(c){
  var days=Math.round((new Date(c.endDate)-new Date(c.startDate))/86400000)+1;
  var s=fmtDate(c.startDate);
  if(c.endDate!==c.startDate){
    var a=new Date(c.startDate+"T00:00:00"),b=new Date(c.endDate+"T00:00:00");
    if(a.getMonth()===b.getMonth()&&a.getFullYear()===b.getFullYear())
      s=a.getDate()+" to "+fmtDate(c.endDate);
    else s=fmtDate(c.startDate)+" to "+fmtDate(c.endDate);
  }
  return s+" <span>· "+days+(days===1?" day":" days")+"</span>";
}
function addedLine(c){
  var d=new Date(c.addedAt),today=new Date();
  var same=d.toDateString()===today.toDateString();
  return "Added "+(same?"today · ":"")+d.toLocaleDateString("en-GB",{day:"numeric",month:"short",year:"numeric"});
}
function isNew(c){return (Date.now()-new Date(c.addedAt).getTime())<30*86400000}
function entryOf(c){return c.entryType||"Entry not stated"}
function card(c){
  var badges='<span class="badge">QATAR</span>'+(c.entryType?'<span class="badge">'+esc(c.entryType.toUpperCase())+'</span>':'')+(isNew(c)?'<span class="badge new">NEW</span>':'');
  return '<article class="card"><div class="cover"><img src="'+BASE+"/"+esc(c.cover)+'" alt="'+esc(c.title)+'" loading="lazy">'+
  '<div class="badges">'+badges+'</div><span class="fieldlab">'+esc(c.field)+"</span></div>"+
  '<div class="body"><h3>'+esc(c.title)+'</h3><div class="org">'+esc(c.organizer)+'</div>'+
  '<div class="added">'+addedLine(c)+'</div><div class="date">'+dateLine(c)+"</div>"+
  '<div class="chips"><span class="chip">'+esc(c.format)+'</span><span class="chip">'+esc(c.field)+'</span><span class="chip">City: '+esc(c.city)+"</span></div>"+
  '<div class="loc">'+esc(c.venue)+"</div>"+
  (c.entryType?'<div class="entry">Entry: '+esc(c.entryType)+(c.priceNote?" · "+esc(c.priceNote):"")+"</div>":"")+
  '<a class="btn" href="'+esc(c.url)+'" target="_blank" rel="noopener">View conference ↗</a>'+
  '<div class="opens">Opens on the official organizer site in a new tab.</div></div></article>';
}
function rowItem(c){
  return '<li><a href="'+esc(c.url)+'" target="_blank" rel="noopener"><img src="'+BASE+"/"+esc(c.cover)+'" alt="" loading="lazy">'+
  '<span><span class="t">'+esc(c.title)+(isNew(c)?'<span class="newtag">NEW</span>':"")+"</span><br>"+
  '<span class="m">'+esc(c.field)+" · "+esc(c.city)+" · "+esc(c.format)+" · "+dateLine(c).replace(/<[^>]+>/g,"")+" · "+addedLine(c)+"</span></span>"+
  '<span class="arr">›</span></a></li>';
}
function counts(keyFn){
  var m={};ALL.forEach(function(c){var k=keyFn(c);m[k]=(m[k]||0)+1});return m;
}
function buildFilter(id,label,options,stateKey){
  var box=document.getElementById(id);if(!box)return;
  var vals=Object.keys(options).sort();
  box.innerHTML='<button type="button" aria-haspopup="true"><span class="lab">'+label+'</span><span class="val"><span class="vtext">All</span><span>▾</span></span></button>'+
  '<div class="fpanel">'+vals.map(function(v){
    return '<label><input type="checkbox" value="'+esc(v)+'"> '+esc(v)+'<span class="cnt">'+options[v]+"</span></label>";
  }).join("")+'<div class="acts"><button type="button" class="linkbtn clear">Clear</button><button type="button" class="btn small done">Done</button></div></div>';
  var btn=box.querySelector("button"),panel=box.querySelector(".fpanel");
  btn.addEventListener("click",function(e){e.stopPropagation();
    $$(".fpanel.open").forEach(function(p){if(p!==panel)p.classList.remove("open")});
    panel.classList.toggle("open")});
  panel.addEventListener("click",function(e){e.stopPropagation()});
  panel.querySelector(".done").addEventListener("click",function(){panel.classList.remove("open")});
  panel.querySelector(".clear").addEventListener("click",function(){
    $$("input",panel).forEach(function(i){i.checked=false});sync()});
  $$("input",panel).forEach(function(i){i.addEventListener("change",sync)});
  function sync(){
    state[stateKey]=$$("input:checked",panel).map(function(i){return i.value});
    box.querySelector(".vtext").textContent=state[stateKey].length?state[stateKey].join(", "):"All";
    state.shown=8;render();
  }
  box._reset=function(){$$("input",panel).forEach(function(i){i.checked=false});
    state[stateKey]=[];box.querySelector(".vtext").textContent="All";};
}
document.addEventListener("click",function(){$$(".fpanel.open,.menu.open").forEach(function(p){p.classList.remove("open")})});
function filtered(){
  var q=state.q.toLowerCase();
  return ALL.filter(function(c){
    if(state.field.length&&state.field.indexOf(c.field)<0)return false;
    if(state.org.length&&state.org.indexOf(c.city)<0&&state.org.indexOf(c.organizer)<0)return false;
    if(state.entry.length&&state.entry.indexOf(entryOf(c))<0)return false;
    if(q&&(c.title+" "+c.organizer+" "+c.field+" "+c.city+" "+c.venue).toLowerCase().indexOf(q)<0)return false;
    return true;
  }).sort(function(a,b){return a.startDate<b.startDate?-1:1});
}
function render(){
  var list=filtered();
  $("#resultCount").textContent=list.length+(list.length===1?" conference":" conferences")+" Listed Right Now";
  grid.innerHTML=list.slice(0,state.shown).map(card).join("");
  $("#empty").style.display=list.length?"none":"block";
  $("#loadMore").style.display=list.length>state.shown?"inline-block":"none";
}
function buildExplore(){
  var m=counts(function(c){return c.field}),menu=$("#exploreMenu");if(!menu)return;
  menu.innerHTML=Object.keys(m).sort().map(function(f){
    return '<button type="button" data-field="'+esc(f)+'">'+esc(f)+'<span class="cnt">'+m[f]+"</span></button>";
  }).join("")+'<button type="button" data-go="newest">Newest conferences<span class="cnt">›</span></button>'+
  '<button type="button" data-go="updated">Updated conferences<span class="cnt">›</span></button>';
  $$("button",menu).forEach(function(b){b.addEventListener("click",function(){
    menu.classList.remove("open");
    if(b.getAttribute("data-field")){
      var box=$("#fField");box._reset();
      var input=$$("input",box).filter(function(i){return i.value===b.getAttribute("data-field")})[0];
      if(input){input.checked=true;input.dispatchEvent(new Event("change"))}
      document.getElementById("browse").scrollIntoView({behavior:"smooth"});
    }else{
      var t=document.getElementById(b.getAttribute("data-go"));
      if(t)t.scrollIntoView({behavior:"smooth"});
    }
  })});
  var eb=$("#exploreBtn");
  if(eb)eb.addEventListener("click",function(e){e.stopPropagation();menu.classList.toggle("open")});
}
function init(data){
  ALL=data.filter(function(c){return new Date(c.endDate)>=new Date(new Date().toDateString())})
    .sort(function(a,b){return a.startDate<b.startDate?-1:1});
  var orgCounts=counts(function(c){return c.city});
  ALL.forEach(function(c){orgCounts[c.organizer]=(orgCounts[c.organizer]||0)+1});
  buildFilter("fField","Field",counts(function(c){return c.field}),"field");
  buildFilter("fOrg","Organizer / City",orgCounts,"org");
  buildFilter("fEntry","Entry type",counts(entryOf),"entry");
  buildExplore();render();
  var newest=ALL.slice().sort(function(a,b){return new Date(b.addedAt)-new Date(a.addedAt)||(a.startDate<b.startDate?-1:1)}).slice(0,8);
  $("#newestList").innerHTML=newest.map(rowItem).join("");
  var updated=ALL.filter(isNew).sort(function(a,b){return a.startDate>b.startDate?-1:1}).slice(0,6);
  $("#updatedList").innerHTML=updated.map(rowItem).join("");
}
var search=$("#searchInput");
if(search)search.addEventListener("input",function(){state.q=search.value;state.shown=8;render()});
var lm=$("#loadMore");
if(lm)lm.addEventListener("click",function(){state.shown+=8;render()});
var ca=$("#clearAll");
if(ca)ca.addEventListener("click",function(){
  ["fField","fOrg","fEntry"].forEach(function(id){var b=document.getElementById(id);if(b&&b._reset)b._reset()});
  state.q="";if(search)search.value="";state.shown=8;render();
});
function normalize(r){
  return {id:r.id,title:r.title,organizer:r.organizer,field:r.field,city:r.city,venue:r.venue,
  format:r.format,entryType:r.entry_type,priceNote:r.price_note,startDate:r.start_date,endDate:r.end_date,
  url:r.url,cover:r.cover,addedAt:r.added_at,source:r.source};
}
function fallback(){
  fetch(BASE+"/conferences.json").then(function(r){return r.json()}).then(init)
  .catch(function(){grid.innerHTML='<div class="empty">Conferences could not be loaded. Please refresh the page.</div>'});
}
if(sbReady()){
  sbGet("conferences_qatar","select=*&order=start_date.asc").then(function(rows){
    if(rows&&rows.length)init(rows.map(normalize));else fallback();
  }).catch(fallback);
}else fallback();
})();
