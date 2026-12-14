const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
// Compose les captures des stores à partir des écrans bruts (raw/).
// Usage : voir store/README.md.
const D = __dirname;
const ROOT = path.join(D, '..');
const uri = (f, mime = 'image/png') => `data:${mime};base64,${fs.readFileSync(path.join(D, f)).toString('base64')}`;
const FONT = uri('mulish-latin.woff2', 'font/woff2');
const ICON = uri('../../assets/icon/icon.png');

const SHOTS = [
  { id: '1-suivi', raw: 'home', time: '22:26',
    h: 'Votre alcoolémie estimée, en direct',
    s: 'Le taux le plus probable et jusqu\'où il peut aller, mis à jour chaque seconde.' },
  { id: '2-courbe', raw: 'chart', time: '22:26',
    h: 'Chaque verre et chaque repas comptent',
    s: 'La courbe suit vos prises dans le temps, même espacées, et l\'effet du repas.' },
  { id: '3-notification', raw: 'notif', time: '22:26', notif: true,
    h: 'Prévenu quand vous repassez sous le seuil',
    s: '0,5 g/L de sang, soit 0,25 mg/L d\'air. Une estimation : en cas de doute, ne prenez pas le volant.' },
  { id: '4-ajout', raw: 'adjust', time: '22:26', finger: true,
    h: 'Un verre ajouté en un geste',
    s: 'Appui simple : 1 unité. Appui long puis glisser : au dixième près.' },
  { id: '5-profil', raw: 'profile', time: '22:26',
    h: 'Un calcul adapté à vous',
    s: 'Sexe, âge, taille et poids. Seuil de 0,5 ou 0,2 g/L pour les jeunes permis.' },
  { id: '6-sombre', raw: 'home_dark', time: '22:26', dark: true,
    h: 'Lisible de jour comme de nuit',
    s: 'Mode sombre automatique. Vos données restent sur votre téléphone.' },
];

const statusBar = (time, dark) => {
  const c = dark ? '#E8ECEA' : '#171A19';
  return `<div class="sb" style="color:${c}"><span>${time}</span><span class="ic">
  <svg viewBox="0 0 34 14" height="0.9em"><rect x="0" y="9" width="5" height="5" rx="1" fill="${c}"/><rect x="8" y="6" width="5" height="8" rx="1" fill="${c}"/><rect x="16" y="3" width="5" height="11" rx="1" fill="${c}"/><rect x="24" y="0" width="5" height="14" rx="1" fill="${c}"/></svg>
  <svg viewBox="0 0 30 14" height="0.9em"><rect x="0.8" y="0.8" width="24" height="12.4" rx="3" fill="none" stroke="${c}" stroke-width="1.6"/><rect x="3" y="3" width="16" height="8" rx="1.5" fill="${c}"/><rect x="26.5" y="4.5" width="2.5" height="5" rx="1" fill="${c}"/></svg></span></div>`;
};

function page(shot, W, H) {
  const u = W / 1080;
  return `<!doctype html><html><head><style>
@font-face{font-family:Mulish;src:url(${FONT}) format('woff2');font-weight:200 1000}
*{box-sizing:border-box;margin:0}
body{width:${W}px;height:${H}px;overflow:hidden;font-family:Mulish,sans-serif;
 background:linear-gradient(160deg,#6C4BFF 0%,#C64BD9 60%,#FF6B8B 100%);position:relative}
.txt{position:absolute;left:${70 * u}px;right:${70 * u}px;top:${100 * u}px;text-align:center;color:#fff}
h1{font-size:${68 * u}px;font-weight:800;line-height:1.1;letter-spacing:-0.01em;text-wrap:balance}
p{font-size:${34 * u}px;font-weight:500;line-height:1.35;margin-top:${24 * u}px;opacity:.92;text-wrap:balance}
.phone{position:absolute;background:#0E0F12;border-radius:var(--r);padding:var(--b);
 box-shadow:0 ${30 * u}px ${80 * u}px rgba(30,10,60,.45)}
.screen{position:relative;border-radius:calc(var(--r) - var(--b));overflow:hidden;background:${shot.dark ? '#16191C' : '#F7F7F5'}}
.sb{display:flex;justify-content:space-between;align-items:center;font-weight:700;padding:0 6%;height:var(--sb);font-size:calc(var(--sb)*.42)}
.sb .ic{display:flex;gap:.4em;align-items:center}
.screen img.raw{display:block;width:100%}
.notif{position:absolute;left:3%;right:3%;top:calc(var(--sb) + 1%);background:#FFFFFF;border-radius:calc(var(--sw)*.05);
 padding:calc(var(--sw)*.04);box-shadow:0 calc(var(--sw)*.02) calc(var(--sw)*.06) rgba(0,0,0,.25);font-size:calc(var(--sw)*.036);color:#171A19;font-family:Roboto,Mulish,sans-serif}
.notif .hd{display:flex;align-items:center;gap:.5em;color:#555;font-size:.85em}
.notif .hd img{width:1.6em;height:1.6em;border-radius:.4em}
.notif b{display:block;margin-top:.5em;font-size:1.08em}
.notif .bd{margin-top:.25em;line-height:1.35;color:#333}
.finger{position:absolute;border-radius:50%;background:rgba(255,255,255,.5);border:calc(var(--sw)*.006) solid rgba(255,255,255,.95);box-shadow:0 0 0 calc(var(--sw)*.02) rgba(108,75,255,.25)}
.trail{position:absolute;width:calc(var(--sw)*.012);border-radius:99px;background:linear-gradient(to top,rgba(108,75,255,.0),rgba(108,75,255,.75))}
</style></head><body>
<div class="txt"><h1>${shot.h}</h1><p>${shot.s}</p></div>
<div class="phone" id="phone"><div class="screen" id="screen">${statusBar(shot.time, shot.dark)}
<img class="raw" src="${uri('raw/' + shot.raw + '.png')}">
${shot.notif ? `<div class="notif"><div class="hd"><img src="${ICON}"><span>Drink Alert · 22:22</span></div>
<b>Sous le seuil légal</b><div class="bd">Alcoolémie estimée sous 0,50 g/L (0,25 mg/L d'air). Au plus tard : 23:36. C'est une estimation : en cas de doute, ne prenez pas le volant.</div></div>` : ''}
${shot.finger ? '<div class="finger" id="finger"></div>' : ''}
</div></div>
<script>
(function(){const W=${W},H=${H},u=${u};
// Position fixe : même taille de téléphone sur toutes les captures.
const y0=440*u, avail=H-y0-50*u;
const ratio=2556/1179;
// phone = bezel*2 + statusbar + screen ; bezel=0.03w, sb=0.07 screenW
let pw=Math.min(0.80*W, avail/(ratio*0.94+0.07*0.94+0.06));
const b=pw*0.03, sw=pw-2*b, sb=sw*0.075;
const ph=2*b+sb+sw*ratio;
const el=document.getElementById('phone');
el.style.cssText+=';--r:'+(pw*0.12)+'px;--b:'+b+'px;--sb:'+sb+'px;--sw:'+sw+'px;width:'+pw+'px;left:'+(W-pw)/2+'px;top:'+(y0+(avail-ph)/2)+'px';
const f=document.getElementById('finger');
if(f){const d=sw*0.12, cx=sw*0.14, start=sb+sw*ratio*0.864, cy=start;
 f.style.cssText+=';width:'+d+'px;height:'+d+'px;left:'+(cx-d/2)+'px;top:'+(cy-d/2)+'px';
}
})();</script></body></html>`;
}

function feature() {
  return `<!doctype html><html><head><style>
@font-face{font-family:Mulish;src:url(${FONT}) format('woff2');font-weight:200 1000}
*{margin:0;box-sizing:border-box}
body{width:1024px;height:500px;overflow:hidden;font-family:Mulish,sans-serif;position:relative;
 background:linear-gradient(120deg,#6C4BFF 0%,#C64BD9 60%,#FF6B8B 100%)}
.ic{position:absolute;left:64px;top:110px;width:170px;height:170px;border-radius:38px;box-shadow:0 18px 40px rgba(30,10,60,.35)}
.t{position:absolute;left:64px;top:312px;color:#fff}
h1{font-size:64px;font-weight:800;letter-spacing:-.01em}
p{font-size:26px;font-weight:600;opacity:.92;margin-top:6px}
.ph{position:absolute;right:70px;top:60px;width:300px;background:#0E0F12;border-radius:40px;padding:10px;box-shadow:0 24px 60px rgba(30,10,60,.45)}
.ph div{border-radius:30px;overflow:hidden;background:#F7F7F5;padding-top:14px}
.ph img{display:block;width:100%}
</style></head><body>
<img class="ic" src="${ICON}">
<div class="t"><h1>Drink Alert</h1><p>Votre alcoolémie estimée, verre après verre</p></div>
<div class="ph"><div><img src="${uri('raw/home.png')}"></div></div>
</body></html>`;
}

(async () => {
  const b = await chromium.launch();
  const p = await b.newPage();
  const out = ROOT;
  for (const [dir, W, H] of [['google-play', 1080, 1920], [path.join('app-store', 'iphone-6.9'), 1320, 2868]]) {
    fs.mkdirSync(path.join(out, dir), { recursive: true });
    await p.setViewportSize({ width: W, height: H });
    for (const s of SHOTS) {
      await p.setContent(page(s, W, H));
      await p.evaluate(() => document.fonts.ready);
      await p.screenshot({ path: path.join(out, dir, s.id + '.png') });
    }
  }
  await p.setViewportSize({ width: 1024, height: 500 });
  await p.setContent(feature());
  await p.evaluate(() => document.fonts.ready);
  await p.screenshot({ path: path.join(out, 'google-play', 'banniere-1024x500.png') });
  await b.close();
})();
