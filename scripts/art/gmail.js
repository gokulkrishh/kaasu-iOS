// Draws Gmail's logo for the knob of the "slide to connect" control: GmailLogo, 64 points square, at 2 and 3 pixels a
// point. The drawing is gmail.svg beside this file: Google's own artwork of May 2026 (gmail_2026, version 2, the file
// at www.gstatic.com/images/branding/productlogos/gmail_2026/v2/web/192px.svg), unchanged, with the clear space Google
// gives it: the mark is 176 of the picture's 192 units wide. It is Google's trademark, so it is never redrawn,
// recoloured or cropped, and it shows only where Gmail is being connected (docs/decisions/design.md).
//
//   node scripts/art/gmail.js        (needs Playwright with Chromium)
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const svg = fs.readFileSync(path.join(__dirname, 'gmail.svg'), 'utf8');
const set = path.join(__dirname, '../../App/Resources/Assets.xcassets/GmailLogo.imageset');

(async () => {
  const browser = await chromium.launch();
  for (const scale of [2, 3]) {
    const tab = await browser.newPage({ viewport: { width: 64, height: 64 }, deviceScaleFactor: scale });
    await tab.setContent(`<!doctype html><style>body { margin: 0 } svg { display: block; width: 64px; height: 64px }</style>${svg}`);
    await tab.screenshot({ path: path.join(set, `GmailLogo@${scale}x.png`), omitBackground: true });
    await tab.close();
  }
  await browser.close();
})();
