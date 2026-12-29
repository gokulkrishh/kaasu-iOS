// Draws the Tamil word that is pressed into the wallet's leather, white on black, for leather.py and icon.py to read:
// stamp.png for the wallet, at 4 pixels a point, and stamp-icon.png, larger, for the icon. It uses the app's own Tamil
// font, so the word on the leather and the name on the first screen are the same letters.
//
//   node scripts/art/stamp.js        (needs Playwright with Chromium)
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const file = process.env.KAASU_FONT || path.join(__dirname, '../../App/Resources/Fonts/AnekTamil-Bold.ttf');
const font = fs.readFileSync(file);
const page = (size, spacing) => `<!doctype html><meta charset="utf-8"><style>
@font-face { font-family: T; src: url(data:font/ttf;base64,${font.toString('base64')}) }
body { margin: 0; background: #000 }
#word { display: inline-block; color: #fff; font: ${size}px/1.5 T; padding: 0 6px; letter-spacing: ${spacing}px }
</style><span id="word">காசு</span>`;

(async () => {
  const browser = await chromium.launch();
  for (const [name, size, spacing, scale] of [['stamp.png', 13, 0.41, 4], ['stamp-icon.png', 64, 2, 4]]) {
    const tab = await browser.newPage({ deviceScaleFactor: scale });
    fs.writeFileSync(path.join(__dirname, 'stamp.html'), page(size, spacing));
    await tab.goto('file://' + path.join(__dirname, 'stamp.html'));
    await tab.evaluate(() => document.fonts.ready);
    await tab.locator('#word').screenshot({ path: path.join(__dirname, name) });
    await tab.close();
  }
  fs.unlinkSync(path.join(__dirname, 'stamp.html'));
  await browser.close();
})();
