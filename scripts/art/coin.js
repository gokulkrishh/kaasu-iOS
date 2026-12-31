// Draws the name struck on the coin on an empty card's page, white on black, for coin.py to read: coin-front.png, காசு in
// the app's own Tamil font.
//
//   node scripts/art/coin.js        (needs Playwright with Chromium)
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const font = fs.readFileSync(path.join(__dirname, '../../App/Resources/Fonts/AnekTamil-Bold.ttf'));
const page = (drawing) => `<!doctype html><meta charset="utf-8"><style>
@font-face { font-family: T; src: url(data:font/ttf;base64,${font.toString('base64')}) }
body { margin: 0; background: #000 }
</style><svg width="1024" height="1024" fill="#fff">${drawing}</svg>`;

(async () => {
  const browser = await chromium.launch();
  const tab = await browser.newPage({ viewport: { width: 1024, height: 1024 } });
  await tab.setContent(page('<text x="512" y="600" font-family="T" font-size="330" text-anchor="middle">காசு</text>'));
  await tab.evaluate(() => document.fonts.ready);
  await tab.waitForTimeout(200);
  await tab.screenshot({ path: path.join(__dirname, 'coin-front.png') });
  await browser.close();
})();
