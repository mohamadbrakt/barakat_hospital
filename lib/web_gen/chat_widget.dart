// يُنشأ الشات من هنا: عدّل هذا الملف فقط، وأعد التوليد بـ  dart run tool/generate_html.dart
const _start = '<!--BARAKAT-CHAT-->';
const _end = '<!--/BARAKAT-CHAT-->';
const chatCss = r'''.bk-fab{position:fixed;bottom:calc(16px + env(safe-area-inset-bottom,0px));inset-inline-end:16px;z-index:30;width:60px;height:60px;border-radius:50%;border:2px solid #ffc83d;background:linear-gradient(135deg,#0a4d68,#088395);color:#fff;font-size:28px;cursor:pointer;box-shadow:0 6px 18px #0a4d6899;animation:bkp 2.5s infinite;transition:transform .2s}
.bk-fab:hover{transform:scale(1.1)}@keyframes bkp{50%{box-shadow:0 0 0 10px #08839533}}
.bk-win{display:none;position:fixed;bottom:calc(88px + env(safe-area-inset-bottom,0px));inset-inline-end:16px;z-index:30;width:min(360px,calc(100vw - 32px));height:min(520px,68vh);flex-direction:column;background:var(--bg,#fff);color:var(--fg,#10242e);border:1px solid #088395;border-radius:18px;overflow:hidden;box-shadow:0 10px 30px #0006;font-family:system-ui,sans-serif}
.bk-win.open{display:flex}.bk-win header{display:flex;justify-content:space-between;align-items:center;padding:12px 14px;background:linear-gradient(90deg,#06344a,#088395);color:#fff;font-weight:700;border:0}
.bk-win header button{background:none;border:0;color:#fff;font-size:18px;cursor:pointer;padding:0 4px}
#bk-chips{display:flex;gap:6px;flex-wrap:wrap;padding:8px}#bk-chips button{border:1px solid #088395;background:none;color:inherit;border-radius:999px;padding:4px 10px;font-size:13px;cursor:pointer}#bk-chips button:hover{background:#088395;color:#fff}
#bk-log{flex:1;overflow-y:auto;padding:8px 12px;display:flex;flex-direction:column;gap:8px}
.bk-m{max-width:85%;padding:8px 12px;border-radius:14px;white-space:pre-wrap;line-height:1.5;font-size:15px}.bk-m.bot{background:#fff;color:#10242e;border:1px solid #08839544;align-self:flex-start;border-end-start-radius:4px}.bk-m.me{background:linear-gradient(135deg,#0a4d68,#088395);color:#fff;align-self:flex-end;border-end-end-radius:4px}
.bk-m.typing{opacity:.7;animation:bkt 1s infinite}@keyframes bkt{50%{opacity:.3}}
.bk-row{display:flex;gap:6px;padding:8px;border-top:1px solid #0883954d}.bk-row input{flex:1;min-width:0;font-size:16px}.bk-row button{background:#088395;color:#fff;border:0;border-radius:8px;padding:8px 14px;cursor:pointer}
.bk-win small{text-align:center;opacity:.7;padding:0 8px 6px;font-size:11px}
@media(max-width:500px){.bk-win{inset-inline:8px;width:auto}}
body:has(#gate:not([hidden])) .bk-fab,body:has(#gate:not([hidden])) .bk-win{display:none!important}
#bk-chips button{background:#e6f6f8;color:#06344a}.bk-row button{background:#ffc83d;color:#06142e;font-weight:700}''';
const chatHtml = r'''<button id="bk-fab" class="bk-fab" aria-label="المساعد الذكي">💬</button>
<section id="bk-win" class="bk-win" dir="rtl" aria-live="polite"><header><span>🏥 مساعد مشفى البركات</span><button id="bk-x" aria-label="إغلاق">✕</button></header><div id="bk-chips"></div><div id="bk-log"></div><div class="bk-row"><input id="bk-in" placeholder="اكتب سؤالك..." maxlength="300"><button id="bk-go">إرسال</button></div><small>المساعد لا يقدم تشخيصاً طبياً أو وصفات أدوية</small></section>''';
const chatJs = r'''(function(){
var d=JSON.parse(document.getElementById('hospital-data').textContent);
var URL_='https://barakat-hospital-bot.mohamad-brakt700.workers.dev';
var $=function(i){return document.getElementById(i)},log=$('bk-log'),inp=$('bk-in'),busy=false;
var EMG=/طوار|نزيف|اختناق|ألم في الصدر|ألم صدر|إغماء|فقدان وعي|جلطة|سكتة/;
function add(t,me,c){var m=document.createElement('div');m.className='bk-m '+(me?'me':'bot')+(c?' '+c:'');m.textContent=t;log.appendChild(m);log.scrollTop=log.scrollHeight;return m}
function open(){$('bk-win').classList.add('open');if(!log.children.length){add(d.welcome,false);d.quickQuestions.forEach(function(q){var b=document.createElement('button');b.textContent=q;b.onclick=function(){send(q)};$('bk-chips').appendChild(b)})}inp.focus()}
$('bk-fab').onclick=function(){$('bk-win').classList.contains('open')?$('bk-win').classList.remove('open'):open()};
$('bk-x').onclick=function(){$('bk-win').classList.remove('open')};
function pick(j){if(typeof j=='string')return j;if(!j)return '';var c=j.choices&&j.choices[0],g=j.candidates&&j.candidates[0];
 var v=j.reply||j.answer||j.response||j.message||j.text||j.output||(j.result&&(j.result.response||j.result.text))||(c&&(c.message?c.message.content:c.text))||(g&&g.content&&g.content.parts&&g.content.parts[0].text);
 return typeof v=='string'?v:''}
async function send(text){
 text=(text||inp.value).trim();if(!text||busy)return;inp.value='';add(text,true);
 if(EMG.test(text))add('للحالات الطارئة اتصل فوراً بالطوارئ: '+d.emergency.phone,false);
 busy=true;var t=add('جاري الكتابة...',false,'typing'),ac=new AbortController(),to=setTimeout(function(){ac.abort()},25000);
 try{
  var r=await fetch(URL_,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({userMessage:text,hospitalInfo:d}),signal:ac.signal});
  var raw=await r.text();
  if(!r.ok)throw new Error('HTTP '+r.status+' '+raw.slice(0,100));
  var j;try{j=JSON.parse(raw)}catch(_){j=raw}
  t.remove();add(pick(j)||'عذراً، ما وصلني رد واضح. جرب مرة تانية.',false);
 }catch(e){console.error('Barakat chat error:',e);t.remove();add('تعذر الاتصال بالمساعد حالياً ('+(e.name=='AbortError'?'انتهت المهلة':e.message)+'). تواصل مع الاستقبال، وللطوارئ: '+d.emergency.phone,false)}
 clearTimeout(to);busy=false;
}
$('bk-go').onclick=function(){send()};inp.addEventListener('keydown',function(e){if(e.key==='Enter')send()});
})();''';

/// يحقن الشات وبيانات المشفى في صفحة HTML. آمن لإعادة التوليد (يستبدل الحقن القديم).
String injectChat(String html, String dataJson) {
  html = html.replaceAll(RegExp('${RegExp.escape(_start)}[\\s\\S]*?${RegExp.escape(_end)}'), '');
  final safe = dataJson.replaceAll('</', '<\\/');
  final block = '$_start<style>$chatCss</style>\n$chatHtml\n'
      '<script type="application/json" id="hospital-data">$safe</script>\n'
      '<script>$chatJs</script>$_end';
  return html.replaceFirstMapped('</body>', (m) => '$block</body>');
}
