# Do's and don'ts

Last updated 29 December 2026. The reasons are in [decisions](decisions.md).
**[You]** = the owner decided this. **[Proposed]** = a recommendation that can still change.

## AI and your data

**Do**
- Keep your financial data away from cloud AI. **[You]**
- Read bank emails with fixed rules first, one per bank and email type. Apple's on-device model helps with wording the rules don't know. **[You]** Plain code reads every amount, and what isn't certain is asked about. **[Proposed]**
- Sort expenses with your own corrections first, then a merchant list, then rules. **[Proposed]**
- If a merchant is still unknown, use Apple's on-device model where the iPhone supports it. Otherwise ask with one tap. **[Proposed]**
- Put emails the parser can't read in a "needs review" list. **[Proposed]**

**Don't**
- Don't send emails, statements, balances, names, UPI IDs or account numbers to any cloud AI. **[Proposed]**
- Don't add a cloud AI fallback later without asking the user first. Apple also requires consent before sharing user data with third-party AI. **[Proposed]**
- Don't paste real bank emails into an AI chat while building. Use samples with names, numbers and amounts changed. **[Proposed]**
- Don't give AI coding tools access to the live database. Use a separate test database with made-up data. **[Proposed]**
- Don't add analytics or crash tools that can capture amounts or email text. **[Proposed]**

## Getting the data

**Do**
- Use email as the source for everything, for now. **[You]**
- Start with HDFC, ICICI, Wise and HDFC credit cards. **[You]**
- Import all available history, and let the user choose how far back to go. **[You]**
- Forward only bank and investment emails with a Gmail filter, to a private, hard-to-guess address. **[Proposed]**
- Check that each email really came from the bank before trusting it. **[Proposed]**
- Match each payment once, even if it appears in both an alert and a statement. **[Proposed]**

**Don't**
- Don't require iOS Shortcuts. Set-up must be seamless. **[You]**
- Don't ask for access to the whole inbox. **[Proposed]**
- Don't ask for or store netbanking passwords, UPI PINs, OTPs or CVVs. **[Proposed]**
- Don't log in to bank, EPFO or other sites on the user's behalf. **[Proposed]**

## Storing and protecting it

**Do**
- Use Cloudflare with PlanetScale. **[You]**
- Create the database in Mumbai from the start. The region can't be changed later. **[Proposed]**
- Allow only Sign in with Apple. **[You]**
- With the lock on, keep amounts as asterisks until Face ID unlocks them. It is off until turned on in settings. **[You]**
- Lock the data key behind Face ID too, so the asterisks aren't the only protection. **[Proposed]**
- Encrypt sensitive fields in the database, and keep the key outside the database. **[Proposed]**
- Delete the raw email once it has been read correctly. **[Proposed]**
- For cards, store only the bank, network, last four digits, a nickname, and the card's face as kaasu drew it, with nothing private on it. **[Proposed]**

**Don't**
- Don't put amounts or email text in server logs or push notifications. **[Proposed]**
- Don't show amounts in the app switcher or in widgets while locked. **[Proposed]**
- Don't leave an amount showing inside a sentence or a chart's shape while locked. **[Proposed]**

## What the app shows

**Do**
- Keep it very simple, with everything on one page. **[You]**
- Show rupees as the main currency, with the dollar amount for US stocks and live conversion. **[You]**
- Show the car's current value from the insurance policy. **[You]** Label it as an estimate. **[Proposed]**
- Show both purchase price and estimated value for land. **[You]** Count the purchase price in net worth. **[Proposed]**
- Count a car or land purchase in that month's spending. **[You]**
- Include loans and card dues. **[You]**
- Show 3 items in every list, with Show more and Show less. A month on a card's page shows 5. **[You]**
- Show where each figure came from and when it was last updated. **[Proposed]**
- Design for family accounts later. **[You]**
- Use Apple's Metal for a few really good animations, including on cards and banks. **[You]** See "Animation plan" below.
- Give every animation a simple version for people who turn on Reduce Motion. **[Proposed]**

**Don't**
- Don't move money or pay bills. The app is read-only. **[You]**
- Don't add budgets. **[You]**
- Don't count card bill payments or transfers between your own accounts as spending. **[Proposed]**
- Use Liquid Glass on every button. **[You]** Don't use it on balances, lists or charts. **[Proposed]**
- Don't let an animation delay reading a balance. **[Proposed]**
- Don't redraw, recolour or crop another company's logo, and don't put one in the app's icon. **[Proposed]**

## Animation plan

Everything here is **[Proposed]**, except that cards and banks get animation **[You]**.

| Where | What happens | Built with |
|---|---|---|
| Splash | Three cards drop into the leather wallet, which gives on each landing, then the wallet moves to its place **[You]**. Before sign-in the cards stay standing out of it in a stack **[You]**. A short haptic tap as each card lands **[You]** | Metal |
| Face ID unlock | Amounts take the place of the asterisks at once | None |
| Wallet | Closed, it shows the cards tucked in. Tap it and the cards rise in a stack while the wallet slides down **[You]**. The light on the leather and its stitches moves as the wallet turns **[You]** | Standard SwiftUI, with Metal for the light |
| Credit cards | A soft sheen moves as you tilt the phone or turn the wallet. No band of light crosses them **[You]** | Metal |
| Bank accounts | A soft wash of the bank's colour when a balance updates | Metal |
| Net worth | A light ripple when the total changes | Metal |
| Opening a card or bank | It grows into its detail page and back | Standard SwiftUI |
| Amounts | Digits roll to the new value | Standard SwiftUI |
| Investment charts | Drag a finger to read any day | Standard Swift Charts |
| New expense arrives | The row slides into place with a light tap | Standard SwiftUI |
| Car or land added | The item settles into "Things you own" | Standard SwiftUI |

- Wallet details **[Proposed]**: total card dues stay readable while it is closed; tapping a card opens it; tapping the wallet or dragging down closes it; the animation can be reversed halfway. With Reduce Motion on, the cards fade in instead.
- The wallet's light and the leather's give are the only Metal effects so far. Each stops when nothing is changing: facing you and at rest, the wallet is a plain picture.
- Long lists, forms and error messages get no special effects.
- Test on a real iPhone for smoothness and battery use.

## Before the App Store

- Decide whether to register a company. You have none for now. **[You]** Apple's guidelines expect one for apps like this. **[Proposed]**
- Don't use INDmoney data for other users without its written permission. **[Proposed]**
- Get Google's yes for Gmail's logo on the slide to connect, or put a plain envelope there. The banks' and networks' marks on the cards need the same: permission, or a plainer drawing. **[Proposed]**
- Get legal advice on India's data protection law before other people sign up. **[Proposed]**

## When we create the repo

- Put this list, the research report and the decisions in the repo from the first commit. **[You]**
- Keep real financial data, email samples and secret keys out of the repo. **[Proposed]**
