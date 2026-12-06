// Run only against the isolated preview build. Never opens an authenticated session.
const {chromium} = require('playwright');
const fs = require('node:fs');
const path = require('node:path');

async function main() {
  const out = path.resolve('preview-screenshots');
  fs.mkdirSync(out,{recursive:true});
  const browser = await chromium.launch({
    executablePath:process.env.CHROME_BIN,
    headless:true,
    args:['--no-sandbox','--disable-dev-shm-usage'],
  });
  try {
    const cases = [];
    for (const [width,height] of [[320,720],[390,844],[430,932]]) {
      for (const theme of ['light','dark']) cases.push({width,height,theme});
    }
    for (const gallery of ['bca-xpresi','mandiri-gold','bni','bri-britama','bsi','bri-tokopedia','shopeepay','gopay','dana','ovo','superbank','maybank','cash']) {
      cases.push({width:390,height:844,theme:'light',gallery});
    }
    for (const theme of ['light','dark']) {
      for (const screen of ['home','assistant','bills','wallet','nfc']) cases.push({width:390,height:844,theme,screen});
    }
    for (const theme of ['light','dark']) {
      for (const screen of ['home','assistant','wallet','bills']) cases.push({width:1440,height:900,theme,screen,desktop:true});
    }
    for (const [width,height] of [[768,1024],[1024,768]]) {
      for (const screen of ['home','wallet','bills','assistant']) cases.push({width,height,theme:'dark',screen,desktop:true});
    }
    for (const {width,height,theme,gallery,screen,desktop} of cases) {
        const page = await browser.newPage({viewport:{width,height},deviceScaleFactor:1});
        const failures = [];
        page.on('pageerror',error=>failures.push(error.message));
        await page.addInitScript(()=>{
          window.__mfFirstFrame=false;
          window.addEventListener('flutter-first-frame',()=>{window.__mfFirstFrame=true;},{once:true});
        });
        const params = new URLSearchParams({theme});
        if (gallery) params.set('gallery',gallery);
        params.set('page',screen || 'wallets');
        params.set('guide','off');
        if (desktop) params.set('layout','desktop');
        await page.goto('http://127.0.0.1:8788/?'+params,{waitUntil:'domcontentloaded'});
        await page.waitForFunction(()=>window.__mfFirstFrame===true,{},{timeout:60000});
        await page.evaluate(()=>document.fonts.ready);
        await page.waitForTimeout(850); // settle bounded entry, chart and editor transitions
        await page.screenshot({path:path.join(out,width+'x'+height+'-'+theme+(gallery?'-'+gallery:screen?'-'+screen:'')+'.png')});
        await page.close();
        if (failures.length) throw Error(failures.join('\n'));
    }
  } finally { await browser.close(); }
}
main().catch(error=>{console.error(error);process.exitCode=1;});
