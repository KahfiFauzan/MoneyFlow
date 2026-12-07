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
      for (const screen of ['home','assistant','bills','subscriptions','installments','reports','transactions','wallet','wallet-picker','nfc','calendar','profile','welcome','explore','login','register','reset','reviews']) cases.push({width:390,height:844,theme,screen});
    }
    for (const theme of ['light','dark']) {
      for (const screen of ['home','assistant','wallet','bills','subscriptions','installments','reports','nfc','calendar']) cases.push({width:1440,height:900,theme,screen,desktop:true});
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
        // The normal screenshots are deterministic; record the real running
        // animation separately below.
        params.set('motion','off');
        await page.goto('http://127.0.0.1:8788/?'+params,{waitUntil:'domcontentloaded'});
        await page.waitForFunction(()=>window.__mfFirstFrame===true,{},{timeout:60000});
        await page.evaluate(()=>document.fonts.ready);
        await page.waitForTimeout(850); // settle bounded entry, chart and editor transitions
        await page.screenshot({path:path.join(out,width+'x'+height+'-'+theme+(gallery?'-'+gallery:screen?'-'+screen:'')+'.png')});
        await page.close();
        if (failures.length) throw Error(failures.join('\n'));
    }
    // Capture the real interaction, not a generated animation. First open the
    // isolated demo home, then press the centered record control and dismiss it.
    const interactionContext=await browser.newContext({viewport:{width:390,height:844},deviceScaleFactor:1,
      recordVideo:{dir:path.join(out,'interaction-video'),size:{width:390,height:844}}});
    const interaction=await interactionContext.newPage();
    const interactionErrors=[];
    interaction.on('pageerror',error=>interactionErrors.push(error.message));
    await interaction.addInitScript(()=>{window.__mfFirstFrame=false;window.addEventListener('flutter-first-frame',()=>{window.__mfFirstFrame=true;},{once:true});});
    await interaction.goto('http://127.0.0.1:8788/?theme=dark&page=home&guide=off&motion=off',{waitUntil:'domcontentloaded'});
    await interaction.waitForFunction(()=>window.__mfFirstFrame===true,{},{timeout:60000});
    await interaction.evaluate(()=>document.fonts.ready);
    await interaction.waitForTimeout(700);
    await interaction.mouse.click(195,802);
    await interaction.waitForTimeout(900);
    await interaction.screenshot({path:path.join(out,'390x844-dark-record.png')});
    await interaction.mouse.click(28,28);
    await interaction.waitForTimeout(700);
    await interaction.screenshot({path:path.join(out,'390x844-dark-record-closed.png')});
    await interactionContext.close();
    if(interactionErrors.length)throw Error(interactionErrors.join('\n'));
    const motion = await browser.newPage({viewport:{width:390,height:844},deviceScaleFactor:1});
    const motionFailures = [];
    motion.on('pageerror',error=>motionFailures.push(error.message));
    await motion.addInitScript(()=>{
      window.__mfFirstFrame=false;
      window.addEventListener('flutter-first-frame',()=>{window.__mfFirstFrame=true;},{once:true});
    });
    await motion.goto('http://127.0.0.1:8788/?theme=dark&page=home&guide=off',{waitUntil:'domcontentloaded'});
    await motion.waitForFunction(()=>window.__mfFirstFrame===true,{},{timeout:60000});
    await motion.evaluate(()=>document.fonts.ready);
    const frames = path.join(out,'ambient-motion-frames');
    fs.mkdirSync(frames,{recursive:true});
    await motion.waitForTimeout(300);
    // Capture real Flutter-rendered frames, including one complete color cycle.
    const start = Date.now();
    for(let frame=0;frame<48;frame++){
      const delay = start + frame*250 - Date.now();
      if(delay>0) await motion.waitForTimeout(delay);
      await motion.screenshot({path:path.join(frames,String(frame).padStart(3,'0')+'.png')});
    }
    await motion.close();
    if(motionFailures.length) throw Error(motionFailures.join('\n'));
  } finally { await browser.close(); }
}
main().catch(error=>{console.error(error);process.exitCode=1;});
