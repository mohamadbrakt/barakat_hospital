// يُنشأ الشات من هنا: عدّل هذا الملف فقط، وأعد التوليد بـ  dart run tool/generate_html.dart
const _start = '<!--BARAKAT-CHAT-->';
const _end = '<!--/BARAKAT-CHAT-->';
const chatCss = r'''.bk-fab{display:grid;place-items:center;padding:0;position:fixed;bottom:calc(16px + env(safe-area-inset-bottom,0px));inset-inline-end:16px;z-index:30;width:74px;height:74px;border-radius:50%;border:2px solid #e3b25d;background:linear-gradient(135deg,#1f5a55,#2c7a72);color:#fff;font-size:28px;cursor:pointer;box-shadow:0 6px 18px #1f5a5599;animation:bkp 2.5s infinite;transition:transform .2s}
.bk-fab:hover{transform:scale(1.1)}.bk-fab svg{position:absolute;inset:0;margin:auto;display:block}@keyframes bkp{50%{box-shadow:0 0 0 10px #2c7a7233}}
.bk-win{display:none;position:fixed;bottom:calc(100px + env(safe-area-inset-bottom,0px));inset-inline-end:16px;z-index:30;width:min(360px,calc(100vw - 32px));height:min(520px,68vh);flex-direction:column;background:var(--bg,#fff);color:var(--fg,#10242e);border:1px solid #2c7a72;border-radius:18px;overflow:hidden;box-shadow:0 10px 30px #0006;font-family:system-ui,sans-serif}
.bk-win.open{display:flex}.bk-win header{display:flex;justify-content:space-between;align-items:center;padding:12px 14px;background:linear-gradient(90deg,#143f3b,#2c7a72);color:#fff;font-weight:700;border:0}
.bk-win header button{background:none;border:0;color:#fff;font-size:18px;cursor:pointer;padding:0 4px}
#bk-chips{display:flex;gap:6px;flex-wrap:wrap;padding:8px}#bk-chips button{border:1px solid #2c7a72;background:none;color:inherit;border-radius:999px;padding:4px 10px;font-size:13px;cursor:pointer}#bk-chips button:hover{background:#2c7a72;color:#fff}
#bk-log{flex:1;overflow-y:auto;padding:8px 12px;display:flex;flex-direction:column;gap:8px}
.bk-m{max-width:85%;padding:8px 12px;border-radius:14px;white-space:pre-wrap;line-height:1.5;font-size:15px}.bk-m.bot{background:#fff;color:#10242e;border:1px solid #2c7a7244;align-self:flex-start;border-end-start-radius:4px}.bk-m.me{background:linear-gradient(135deg,#1f5a55,#2c7a72);color:#fff;align-self:flex-end;border-end-end-radius:4px}
.bk-m.typing{opacity:.7;animation:bkt 1s infinite}@keyframes bkt{50%{opacity:.3}}
.bk-row{display:flex;gap:6px;padding:8px;border-top:1px solid #2c7a724d}.bk-row input{flex:1;min-width:0;font-size:16px}.bk-row button{background:#2c7a72;color:#fff;border:0;border-radius:8px;padding:8px 14px;cursor:pointer}
.bk-win small{text-align:center;opacity:.7;padding:0 8px 6px;font-size:11px}
@media(max-width:500px){.bk-win{inset-inline:8px;width:auto}}
body:has(#gate:not([hidden])) .bk-fab,body:has(#gate:not([hidden])) .bk-win{display:none!important}
#bk-chips button{background:#e6f6f8;color:#143f3b}.bk-row button{background:#e3b25d;color:#10302d;font-weight:700}''';
const chatHtml = r'''<button id="bk-fab" class="bk-fab" aria-label="المساعد الذكي"><svg viewBox="0 0 64 64" width="46" height="46" aria-hidden="true"><path d="M32 7C17.6 7 7 17 7 29.500c0 6.600 2.900 12.400 7.700 16.300L12 57l12.600-5.500c2.400.6 4.900.9 7.400.9 14.400 0 25-10 25-22.400S46.400 7 32 7z" fill="#fff"/><path d="M28 19h8v7.500h7.500v8H36V42h-8v-7.500h-7.500v-8H28z" fill="#c8923a"/><path d="M50 8l1.600 4.400L56 14l-4.400 1.600L50 20l-1.600-4.400L44 14l4.400-1.600z" fill="#e3b25d"/></svg></button>
<section id="bk-win" class="bk-win" dir="rtl" aria-live="polite"><header><span style="display:flex;align-items:center;gap:8px"><svg viewBox="0 0 64 64" width="30" height="30" aria-hidden="true"><path d="M32 7C17.6 7 7 17 7 29.500c0 6.600 2.900 12.400 7.700 16.300L12 57l12.600-5.500c2.400.6 4.900.9 7.400.9 14.400 0 25-10 25-22.400S46.400 7 32 7z" fill="#fff"/><path d="M28 19h8v7.500h7.500v8H36V42h-8v-7.500h-7.500v-8H28z" fill="#c8923a"/><path d="M50 8l1.600 4.400L56 14l-4.400 1.600L50 20l-1.600-4.400L44 14l4.400-1.600z" fill="#e3b25d"/></svg> مساعد مشفى البركات</span><button id="bk-x" aria-label="إغلاق">×</button></header><div id="bk-chips"></div><div id="bk-log"></div><div class="bk-row"><input id="bk-in" placeholder="اكتب سؤالك..." maxlength="300"><button id="bk-go">إرسال</button></div><small>المساعد لا يقدم تشخيصاً طبياً أو وصفات أدوية</small></section>''';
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
  var r=await fetch(URL_,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({userMessage:text,hospitalInfo:d,language:document.documentElement.lang}),signal:ac.signal});
  var raw=await r.text();
  if(!r.ok)throw new Error('HTTP '+r.status+' '+raw.slice(0,100));
  var j;try{j=JSON.parse(raw)}catch(_){j=raw}
  t.remove();add(pick(j)||'عذراً، لم يصلني رد واضح. حاول مرة أخرى.',false);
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
