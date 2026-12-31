// Draws what is struck on the two sides of the coin on an empty card's page, white on black, for coin.py to read:
// coin-front.png has காசு in the app's own Tamil font, coin-back.png a kolam, one line that loops round five dots.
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

const line = [];
for (let i = 0; i <= 720; i++) {
  const t = (i / 720) * 2 * Math.PI;
  const x = 512 + 172 * (Math.cos(t) + 0.85 * Math.cos(3 * t));
  const y = 512 + 172 * (Math.sin(t) - 0.85 * Math.sin(3 * t));
  line.push(`${x.toFixed(1)},${y.toFixed(1)}`);
}
const dots = [[0, 0], [232, 0], [-232, 0], [0, 232], [0, -232]]
  .map(([x, y]) => `<circle cx="${512 + x}" cy="${512 + y}" r="19"/>`).join('');

(async () => {
  const browser = await chromium.launch();
  const tab = await browser.newPage({ viewport: { width: 1024, height: 1024 } });
  for (const [name, drawing] of [
    ['coin-front.png', '<text x="512" y="600" font-family="T" font-size="330" text-anchor="middle">காசு</text>'],
    ['coin-back.png', `<polyline points="${line.join(' ')}" fill="none" stroke="#fff" stroke-width="24"/>${dots}`],
  ]) {
    await tab.setContent(page(drawing));
    await tab.evaluate(() => document.fonts.ready);
    await tab.waitForTimeout(200);
    await tab.screenshot({ path: path.join(__dirname, name) });
  }
  await browser.close();
})();
