# Decisions: Design

The look. The measurements and colours are in `docs/design.md`. Part of `docs/decisions.md`, the index. Oldest first, add new ones at the end.

## Apple's guidelines with Liquid Glass (owner, 29 Dec 2026)

Proposed: never on balances, lists or charts. Which buttons get it: "Every button is Liquid Glass", below.

## The main screen (owner, 29 Dec 2026)

The owner went with the recommended layout ("Lets do with you pick on main screen"): one scrolling page with net worth, wallet, bank accounts, spending this month, investments, things you own and loans. No tab bar. Search and Add float at the bottom.

## The wallet (owner, 29 Dec 2026)

- Closed, the cards are tucked in. A tap brings them up in a stack and the wallet slides down.
- Worn brown leather. The first one, madder red and drawn flat, was turned down: "wallet sucks ... Lets make it legether brown worn out wallet".
- Proposed: rubbed edges, visible stitching and காசு pressed into the leather. Total dues stay readable while it is closed.

## Cards look like the bank's real cards (owner, 29 Dec 2026)

"card should be cards of bank. Make sure it is same card." The three were redrawn from photos of the real cards, with no real name or number on them, and the owner confirmed they are the right ones.

Proposed: nothing is drawn over a card's face, so each card's due is listed on the wallet when it opens.

The drawings carry the banks' and networks' marks. That is fine on the owner's own phone. Before the App Store, permission or a plainer card is needed.

## The accent colour is blue (owner, 29 Dec 2026)

Red was turned down first, then green. The first blue, `#2456C7`, was too dark: "blue color should be ligher imo or use blue which apple uses".

So the accent is Apple's system blue, `#0088FF` in light and `#0091FF` in dark, for buttons and this month's bar. In the app it is the system colour itself, so it follows dark mode and Increase Contrast.

Proposed: small blue words ("Show 4 more", "Which app?") use Apple's own stronger version of it, `#1E6EF4` in light and `#5CB8FF` in dark, in bold. The system blue is only 3.5:1 on white, which is weak for small text; the stronger one is 4.6:1.

## Lists show 3 items (owner, 29 Dec 2026)

"Keep 3 items by default, and if there are more than 3 items, we will do a show more button and hide more." The button reads "Show 4 more", then "Show less".

## Metal for a few animations (owner, 29 Dec 2026)

"some good, really good animations", on cards and banks too. The plan is in `docs/dos-and-donts.md`. Every one has a Reduce Motion version.

## The app icon (owner, 29 Dec 2026)

"lets create a wallet like brown we have as icon too." The same worn leather, close up, with three cards in it. The cards have only their colours, with no bank's name or mark, so the icon carries nobody's logo.

## The splash (owner, 29 Dec 2026)

Made with Metal. The owner's idea was cards falling into the wallet, "just a idea. bu you do something good".

What was built: three cards drop into the empty wallet one after another. The leather gives and springs back on each landing, then the wallet moves to its place on the main screen. It takes 1.4 seconds, a tap skips it, and Reduce Motion gets a fade.

It departs from Apple's "Launching" page, which advises against a launch screen that draws attention to itself. It stays because the owner asked for it. To limit the cost, it is short, plays only on a cold start, and ends on the real screen, which is laid out behind it.

## UPI with no app named (proposed, 29 Dec 2026)

A bank's UPI message often doesn't say which app paid. The row shows a small "Which app?" button and doesn't guess.

## The other screens (owner, 29 Dec 2026)

"Build the new screens": sign-up, the Face ID step, card page, Search, Add, Needs review and dark mode, as drawn on the canvas. What building them settled (proposed):

- **Card page:** opens from a card in the open wallet, and the card grows into its page. A tap on the leather still closes the wallet.
- **Search:** the system's own search field at the bottom. Its X goes back to the page, and so does the standard back button, which the drawing didn't have.
- **Add:** Apple's own segmented control, pickers and date fields. A car or land has no date until one is picked, because a date this month counts it in this month's spending.
- **Needs review:** the drawing had no way in, so the main page has a row, "5 emails to review", under the wallet. It goes when there are none. Answers can't be tapped while amounts are locked.
- **The sliders button** next to the eye opens a small menu, with the Face ID lock and Sign out. There is no Settings screen yet.

## Every button is Liquid Glass (owner, 29 Dec 2026)

"make sure we use liquid glass buttons". Blue glass for a screen's main button, clear glass for the rest, "Show 4 more" and "Which app?" included.

It departs from Apple's guidelines in one way: they keep glass for controls that float over the page, and these small ones sit inside it. The exception is Sign in with Apple, whose rules fix its look.

## Closer cards, and no gap on sign-up (owner, 29 Dec 2026)

"too much space b/w each car when opened": 48 points of each card show in the open wallet, not 88. That keeps the bank's name whole and each strip tall enough to tap.

"why is there so mjch space below this. ? and wording is shit", about sign-up: the words now sit just above the button, with the wallet in the middle of the space left, and there are new ones. The first new words listed what the app covers, and the owner said "this title and subtitle is so bad." They then picked "kaasu" as the title, with one line under it: "Your money, at a glance."

"sign in button is too below": the button now ends 40 points above the bottom safe area, not 10, and the words move up with it.

With Add gone, Search floats alone at the bottom right, by the thumb.

## The wallet opens and turns, on sign-up too (owner, 29 Dec 2026)

"i should be able to tap on wallet and click ot show carsd and roate wallet etc", about sign-up. What was built (the details are proposed):

- **Tap:** on sign-up the wallet opens and closes like the main one. It has no amounts on it, a card opens nothing, and the words and the Apple button stay where they are.
- **Turn:** on both screens a sideways drag turns the wallet in 3D with the finger, up to 35 degrees, and it springs back on release. An up or down drag still scrolls the page, and a drag never counts as a tap.
- **Reduce Motion:** the wallet doesn't turn, and it opens without a spring.
- The back of the wallet isn't drawn, so it can't turn all the way round.

## A smaller "Show more" (owner, 29 Dec 2026)

"show more button should be small in size". Its glass is about 30 points tall with footnote words, less than the 44 points Apple advises for a button. The tap area is still 44 points: it reaches past the glass, above and below. Other small buttons keep their size.

## Direction A, Quiet, one page at a time (owner, 29 Dec 2026)

"I feel the UI, the card UI is fine, but it feels cheap and too many text everywhere. It's hard to read." Three directions were drawn on [a second canvas](https://claude.ai/artifact/R2cdEe4vvFFJDQPYsquZc3): A, Quiet; B, Leather and ink; C, Tiles. The owner picked A.

"Lets do page by page. We will build slapsh screen frist", and "install it on my phone once done". Each page is built, put on the owner's iPhone and tried before the next one starts. The first screen came first: the wallet, the name and Sign in with Apple, with the splash that leads to it. The main page keeps its earlier look until its turn.

## Dark only, for now (owner, 29 Dec 2026)

"There will be only dark mode for now." `Info.plist` says so, which makes the launch picture dark too. Every colour keeps its light version for the day this is undone.

It departs from Apple's "Dark Mode" page, which asks an app to follow the iPhone's setting. It is the owner's choice.

## The first screen starts with the cards out (owner, 29 Dec 2026)

"splash scree should have cards open by default and on click it should close". The splash ends with the three cards standing out of the wallet, and the first screen shows them that way. A tap puts them back, and another brings them out.

Proposed: as the cards go in, the pocket stays where it is and the cards come down into it. The wallet is at most 340 points wide and sits in the middle of the room above the words. The words are at the left edge, as direction A draws them.

## காசு first, then kaasu (owner, 29 Dec 2026)

**Partly replaced the same day by "A tap on the leather's காசு changes the name", near the end of this file.** The Tamil start, the three seconds and the tap on the name are gone. The counter's change, the centring, and the line that follows the name still stand.

"same for title keep tamil title. Show english asfter 3 secs. Kaasu tamil waord should pus ht the tilte". The name on the first screen starts as காசு. Three seconds after the screen is there to be seen, it changes to "kaasu". That happens once.

"Kaasu title should on tap change to tamil workd too." A tap on the name brings the other word, from either one, as often as wanted. After a tap it changes only by hand (proposed): the three seconds no longer count.

"Kaasu and subtitle shold be center aligned": the name and the line under it are centred, under the wallet and above the button.

"subtitle should also change it to tmail": the line under the name follows it. Under காசு it says "உங்கள் பணம், ஒரே பார்வையில்.", and it changes whenever the name does, in the same way, just after it (proposed).

"animation of text is not good in spash sreenm can you maek it like coutere alike animation for word swap?" The words no longer push each other out whole. Each letter rolls over to the next word's, from left to right, as a counter's figures do, and going back to Tamil they roll the other way. It is Apple's own number transition (`numericText`), which works letter by letter in both scripts. Proposed: about 0.6 seconds, and the line is set at a size where both languages fit, so nothing else moves.

Proposed: the two names stand on the same line, and the words under them don't move. VoiceOver reads "kaasu" for both names and the English line for both lines. With Reduce Motion one fades into the other.

## Tan saddle calf, with காசு at the bottom (owner, 29 Dec 2026)

"Right now is good, but I think we can do better", about the worn brown leather. The owner picked tan saddle calf from three leathers drawn for them: smooth tan, white slanted stitches and a dark polished edge, modelled on the Hermès Iliade in Barenia calf. No maker's logo, signature stitch or photo is in the app or the repository.

"Kaasu tamil work should be in bottom of walet not in top of wallet": காசு is pressed in at the bottom centre. "Kaasu word is missing in icon wallet": the icon's wallet carries it too, larger there so it can be read on the Home Screen.

What it changed (proposed): the pocket's mouth is a wider, shallower curve with no stitching along it. The back layer shows 2.6 points under the front one, as the leather's thickness. On the main page, what is written on the leather moved up, clear of the word.

## Geist, with Anek Tamil for காசு (owner, 29 Dec 2026)

"I dontl ie current font", about Apple's own. The first screen was drawn in three typefaces and the owner picked Geist, the one on getuplink.in. Geist has no Tamil, so காசு is set in Anek Tamil. Both are free to ship under the SIL Open Font License, and each licence sits beside the font files.

It departs from Apple's "Typography" page, which recommends the system font. The sizes still grow with the text size setting. Sign in with Apple keeps Apple's font, as its rules require. So far only the first screen uses Geist: each page changes when it is rebuilt.

## The light moves, in Metal (owner, 29 Dec 2026)

"Can we use metal api? to make it better?", "wallet etc". The picture of the leather has a soft window of light on it. A Metal shader moves that window as the wallet is turned with a finger, and reads a map of the leather's surface, so the grain and the stitches glint where they face the lamp. The cards get a sheen that moves the same way. A band of light crossed them too, until "No band of light on the cards".

Proposed: tipping the iPhone moves the light too. That reads the motion sensor, which asks for no permission; nothing is kept or sent. The way the phone is held when the app comes to the front counts as no turn, and the light drifts back there if the phone stays tipped. Facing you and at rest, the picture is drawn as it is and no shader runs. With Reduce Motion the light doesn't move.

## The splash ends on the first screen's wallet (owner, 29 Dec 2026)

"splash screen is average in my opinion. We have to rethink it." For the first screen it is the same idea, slower: it takes 1.5 seconds, and each card is on its way down only as the one before lands, so each landing is seen. The cards end standing out of the wallet, and the wallet then moves to its place on the first screen. A tap still skips it: the first screen then fades in over a quarter of a second, because the wallet is not in its place yet and used to jump there (proposed, 29 Dec 2026). Reduce Motion still gets a fade.

## The cards land as a stack, in sight (owner, 29 Dec 2026)

"card falling is good but it should not hide inside wallet.", "it should stack". Before sign-in the cards fall one after another and stay standing out of the wallet: the back one lands first and each of the others a little lower, 48 points apart. The wallet then moves to its place on the first screen, which has it open from the start. A tap puts the cards in, and another brings them out.

This replaces what the owner asked for earlier the same day, that the cards "should stay hidden, and then after a few seconds, like 1 to 3 seconds, it should pop out again", once they had seen it. Signed in, the splash still ends on the main page's closed wallet, with the cards' tops showing. "Home opens with the cards in, and nothing falls" replaces that last part: signed in, no card falls.

## A tap is felt as each card lands (owner, 29 Dec 2026)

"card fall haptics is needed imo". The iPhone gives one short tap as each card lands in the wallet during the splash, at the moment it is seen to land. Proposed: the last is firmer than the first two. There is none after a skip, and none with Reduce Motion, where nothing falls.

It departs from Apple's "Playing haptics" page, which ties a haptic to something the person did: this one answers nothing. It is three short taps on a cold start, and the iPhone's own haptics switch turns it off.

## A tap on the name is felt (owner, 29 Dec 2026)

**Replaced the same day by "A tap on the leather's காசு changes the name", near the end of this file.** The name takes no taps now. The same short tap is felt when the leather's word is tapped.

"same for kaasu title tap", right after the landings. A tap on the name gives one short tap, as a card's landing does. Nothing is felt when the name changes by itself after three seconds. This one follows Apple's "Playing haptics" page: it answers a touch.

The main page's own splash in direction A, the total rolling in, comes with that page.

## Stitches are modelled thread (owner, 29 Dec 2026)

"sticch in wallet ius not realistic why not use metal api? or something", and "while building do that". The stitches were dashes painted on the leather. Each one is now modelled as a length of waxed linen thread: round, three plies twisted together, lying a little into the leather and going down into a slit at each end. It is lit by the same lamp as the leather and throws its own shadow, and the leather dips where it goes in. The thread's shape is in the map of the surface that the Metal light reads, so it glints as the wallet turns.

They were first laid the way a saddler stitches by hand, each stitch long, leaning, and starting beside the end of the one before it. The owner, shown that beside the painted dashes: "stiches still feel artificial imo", and of the dashes, "i like this one more gap and small stich". So the stitches are small and separate again, with a gap about as long as the stitch: thread 1.45 points thick, a stitch every 8.4 points, each leaning 19 degrees. What makes one read as thread and not paint is how it sits: it comes up out of a hole, lies a little into the leather and goes down into the next hole, so it is shaped like a grain of rice, the leather dimples round each hole, and two plies show faintly winding round it.

Proposed: the thread is drawn once, by `scripts/art/leather.py`, and not while the app runs. A picture lit once costs the phone nothing, and the light that moves over it is what Metal adds. The word on the leather is now set in Anek Tamil, the same letters as the name on the first screen. The size is the owner's pick: of three drawn for them, they chose the middle one, "B · Smaller, more gap".

## Leather that looks real (owner, 29 Dec 2026)

"wallet is not realistic enough.", on the front of the wallet. The leather was a flat face with fine noise on it, evenly lit. It is now drawn as a hide is made (`scripts/art/leather.py`):

- **Grain like skin.** Small uneven cells with hair-fine creases between them, finer wrinkles inside those, and pores, closer in some patches than others. Dye sits a little deeper in the creases.
- **A face with a shape.** It rises from the seam at the sides and the bottom over the cards inside and levels off well in, and it is never quite level anywhere. The first drawing kept the rise to the cards' outline. Turned in the Simulator, that read as a panel set into the face, with a straight edge just inside the stitches, so the same day it was redrawn as a wide, soft rise with no edge.
- **A shine.** Calf this smooth has a satin shine with a brighter middle. The open grain shines less than the smooth tops, the thread hardly at all, the burnished edge most.

The shine moves in Metal (`leatherLight`). The picture is drawn with the shine where the lamp leaves it at rest, and the shader takes it off there and puts it back where a turn of the wallet, or a tip of the iPhone, moves it. Both work the same sum from the same picture of the surface (`WalletBumps`: which way each point leans, and how much it shines), so at rest the app shows the picture unchanged, and the launch picture and the splash still hand over without a jump.

The launch picture needed two things for that, both found in the Simulator the same day. An iPhone that already has kaasu keeps the launch picture it made for that build, even after the app is replaced: so the build number goes up whenever the launch picture changes (`CURRENT_PROJECT_VERSION` in `project.yml`). A new name for the picture was tried first, which is why it is `LaunchWallet2`, and it was not enough: with the build number unchanged, a Simulator that had kaasu showed no launch picture at all. The raised number is needed, but isn't always enough: see "The word on the leather is small". And iOS puts a launch picture's sRGB numbers on the iPhone's wide-colour screen without converting them, which it does do for a picture inside the app, so the same wallet was more orange at launch than a moment later: so the launch picture's colours are stored already converted (`unconverted` in `leather.py`), and nothing else uses that file. Measured in the Simulator afterwards, the launch picture and the splash's first frame agree to within one level of colour. Proposed: both. If a later iOS converts launch pictures as it does the rest, the file goes back to plain sRGB.

Proposed: how strong each of these is. Nothing is copied from a maker's product or photo.

## The icon in the tan leather, with காசு (owner, 29 Dec 2026)

"Kaasu word is missing in icon wallet". The icon is redrawn in the tan saddle calf, with the same modelled stitches and காசு pressed into it. The three cards still carry only their colours.

Shown it, the owner pinned a stitch, "stich is too tall. make it smaller", and the word, "text here should be small too". The icon's stitches are now a little smaller than the app's (a stitch every 7.2 points of a 160-point icon, thread 1.35), and the word is a little over a quarter of the icon's width, low on the leather as on the app's wallet. It was nearly half.

Proposed: the icon's wallet is drawn closer than the app's. The front's lower corners are the Home Screen's own corner, so the stitching runs alongside the icon's edge. On a Home Screen the word is small but can still be made out; any smaller and it would be a smudge. `scripts/art/icon.py` draws it.

## The first screen's wallet sits a little lower (owner, 29 Dec 2026)

"move the position of wallet little down pls". It was in the middle of the space above the name. Proposed: about two thirds of the empty space is now above it and a third below, so on a small iPhone, which has little to spare, it hardly moves and never touches the name. The splash ends where the wallet is, so it follows by itself.

## The light crosses the cards on a turn to the left (owner, 29 Dec 2026)

Replaced the same day by "No band of light on the cards", near the end.

"card glitter is too fast", "when closing and opening wallet", then "shift left for glitter for card pls. It should not every time just omnce". Asked what "shift left" meant, the owner picked "Only when I tip or turn left". So opening and closing the wallet bring no band of light. It crosses each card once when the wallet is turned to the left by hand, or the iPhone is tipped to the left.

Proposed: it starts 8 degrees into a turn by hand, or about 5 degrees into a tip of the phone, and takes 1.4 seconds, each card's 0.1 seconds after the one before. It doesn't play again until the wallet or the phone is back to about level (`LeftGlint`). The soft sheen still follows any turn, and the splash's falling cards keep their light. With Reduce Motion there is no band.

## No bank's name before sign-in (owner, 29 Dec 2026)

"and i am not sure we can use bank names in spash screen?" On the owner's own phone nothing stops it. On the App Store it would not be safe: Apple's guideline 5.2.1 says not to use others' trademarks in an app without permission, and Visa and Mastercard ask for written permission to show their marks. Before sign-in it matters most, because there a bank's logo presents kaasu itself and does not label a card of the owner's.

Asked to choose, the owner picked "No names before sign-in": the splash and the first screen show the same three cards with no bank's, Visa's or Mastercard's mark, and after sign-in the owner's own cards keep theirs. Each card is drawn twice by `scripts/art/shot.js`: with its marks (`CardRegaliaGold`, `CardMillennia`, `CardSwiggy`) and plain (`CardPlainGold`, `CardPlainBlue`, `CardPlainDusk`). A plain card keeps its colours, its pattern, the chip and "YOUR NAME", and loses the bank's logo, the card's name, the network's mark and the contactless sign. Since later that day each also says CREDIT or DEBIT ("Every card says credit or debit", near the end of this file).

The same day, on the Swiggy card: "remove this logo", of Swiggy's, and "move this logo on left", of HDFC BANK. That card now has HDFC BANK at its top left, like the other two.

Proposed: signed in, the splash drops the owner's own cards, with their marks, since they are the ones that then sit in the wallet. (Replaced by "Home opens with the cards in, and nothing falls": they are in the wallet from the start.) The cards after sign-in still need permission or a plainer drawing before the App Store, as "Cards look like the bank's real cards" says.

## The open cards sit further down in the wallet (owner, 29 Dec 2026)

"card is too far up. move to go down in wallet little more", on the open stack. 64 points of the front card stood above the pocket, more than the 48 between the cards. It is now 44, so the whole stack sits 20 points lower in the wallet, on the first screen and on the main page alike. The cards are still 48 points apart. Proposed: on the first screen the wallet itself stays where it was, and only the cards come down.

## Only the icon and the first screen, for now (owner, 29 Dec 2026)

"remove everything on home screen pls. we havre only built spash svreen adn icon so far", "keep only icon and spash screen", "remove the rest pls". So the app shows the icon, the launch picture, the splash and the first screen. The main page, the wallet with its dues, the card page, Search, Needs review, the settings menu and the lock are not shown and can't be reached. Their files stay, so each page can be built again from them.

Proposed: after sign-in the page is empty but for one small glass button, "Sign out", so the owner can get back to the first screen. It signs out at once, without asking, as there is nothing to lose. Opened while signed in, kaasu drops no cards: the launch picture's wallet fades out to the empty page.

The lock counts as off while there is no switch for it. Nothing in the app makes an `AppLock` except Sign out, which clears its setting, so a lock switched on by an earlier build can't hide anything or ask for Face ID. The setting stays saved until then, so if the owner doesn't sign out first, the lock is on again when the main page comes back.

## The cards slide into the wallet by themselves (owner, 29 Dec 2026)

"so card will fall from top and sit like this now and slide it back in.", then "after 1 or 2 secs". This adds to "The cards land as a stack, in sight" and doesn't reverse it: the cards fall and stand as the open stack, and then slide down into the wallet as they do for a tap, with their tops still showing. The wallet itself stays where it is.

"card gonig back into wallet how much delay we have? lets reduce it into half". It was 1.5 seconds from the last landing. Told it would become 0.75: "make 1 sec", then "reduce 0.5". So it is 1 second, half a second less than it was. After a tap that skips the splash it is about two thirds of a second (proposed), where it was about one.

Proposed: a tap or a sideways drag on the wallet before then stops it, so it never closes just after the owner touched it. It happens once each launch. After Sign out the wallet is closed from the start if the cards have already gone in, or if it was touched. The close is felt as a close by tap is. With Reduce Motion the cards go in without moving, as for a tap.

## The wallet is a little worn (owner, 29 Dec 2026)

"wallet needs to be little worn out pls". The front of the wallet was drawn as new leather. It is now drawn as one that has been carried for a few years, with the wear where use puts it (`use` in `scripts/art/leather.py`):

- **Darker and shinier where it is rubbed:** under the mouth, where a thumb pushes the cards out, at the lower corners and the foot, and in patches on the face. The grain is worn a little flatter there.
- **Less flat.** Carried leather lies unevenly, so its shine breaks up softly.
- **A few hairline scratches,** paler than the leather, most too faint to see until the light crosses them, and a graze or two. None crosses காசு.
- **Fine folds** at the two ends of the mouth and under it, where the leather bends.
- **An edge worn through** at the lower corners, a little dirt in the seam, and thread that is no longer new linen.

All of it is in the surface's height, colour and shine, so the light that moves in Metal finds it too, and at rest the app still shows the picture unchanged.

Proposed: how much. `wear` in `leather.py` is one number, now 1. At 0 the script draws the wallet new, exactly as before, and 1.6 was drawn as "more worn" for the owner to compare. The lining is not worn, as nothing reaches it. The icon stays new: on a Home Screen this wear is too fine to see, and drawn that close its scratches would be out of scale.

## A tap on the leather's காசு changes the name (owner, 29 Dec 2026)

"title should change only if press tamil title word in wallet", then "like sneak peak". This was first built as a peek, in Tamil only while the word was held. The owner tried it: "word change should only happen if itap tmila waord in wallet and revert back to endgish on tap of it again. otherwise itshouldjn't".

So the first screen's name is "kaasu" at every launch, with "Your money, at a glance." under it. A tap on the காசு in the wallet's leather changes both to Tamil, and they stay. A tap on it again changes them back. Nothing else changes them: no timer, no hold, no tap on the name. The change is the same counter as before, and it works with the cards out or in. This replaces the Tamil start and the three seconds of "காசு first, then kaasu", and the tap on the name.

Proposed: the word takes a tap over an area of at least 44 by 44 points, and a tap there doesn't open or close the wallet. Each change is felt as a short tap. A tap on the word before the cards have slid in stops them, as any touch on the wallet does. VoiceOver reads the name once, as "kaasu", and isn't told of the change.

## A sign-in problem is written under the button (owner, 29 Dec 2026)

"sgould be below button and layotu shift should npot happen", on "Sign in with Apple didn't work. Try again." It was above the button and pushed the page up as it appeared. It is now in the 40 points already kept under the button, so nothing moves. It fades in and out, with no slide. Proposed: large text takes two lines there, then shrinks to fit.

## Signing in is felt (owner, 29 Dec 2026)

"sign in button haptics is not there". A press on the Sign in with Apple button gives the same short tap as the others on the first screen. The button itself is still Apple's own.

Proposed: the result is felt too, as Apple's "Playing haptics" page describes for the outcome of a task: the success haptic when it worked, and the error haptic as the "didn't work" line appears. Nothing is felt on a cancel. The line goes away when the button is pressed again.

## Every card says credit or debit (owner, 29 Dec 2026)

"in card add debit or credit card info when opened", then "right now i only see credit text in blue card". Only the blue card said what it was. Every card now carries CREDIT or DEBIT at its top right, in the strip that shows when the wallet is open, ending at the same place on each so the three line up. With the cards in, it is out of sight like the rest of the card's face. The word is part of each card's picture (`scripts/art/shot.js`, `kind`), in the lettering the blue card already had: white on the blue and the dusk card, the card's dark brown on the gold card's band.

The owner's own three are credit cards, so with their marks all three say CREDIT.

Proposed: before sign-in the dusk card, at the front, says DEBIT, so the wallet shows both kinds, and the gold and the blue say CREDIT. When debit cards come from the owner's banks, the word follows the card.

## The word on the leather is small (owner, 29 Dec 2026)

"make this small", then "i mena text sixze", on a picture of காசு on the wallet. The word is now 30 points wide where it was about 44, in the same letters: `scripts/art/stamp.js` draws it at 13 points, down from 19. Its middle is where it was, 28.4 points above the bottom edge, so the area that takes a tap hasn't moved and is still at least 44 by 44 points. It is pressed as deep and as dark as before, and nothing else on the leather changed.

The launch picture shows the wallet, so it changed too, and the build number went up to 4. On a Simulator updated from build 3 that was not enough: iOS made a new launch picture for build 4, but from an old copy of the app's pictures, so the wallet opened with the big word and changed to the small one a moment later. Restarting the Simulator and installing build 4 again put it right. A new name for the picture with a new build number was tried too, and gave an empty launch frame, so the name stays `LaunchWallet2`. Whether an iPhone does the same hasn't been seen.

The icon's word was already made small at the owner's word, and stays as it is.

## No band of light on the cards (owner, 29 Dec 2026)

"cards are glittering from left to right continuyous lest remove it pls", from build 4 on the iPhone. In the hand an iPhone is always tipping a little, and the light settles back to level by itself, so the band that was to cross the cards once kept coming back. It is gone: nothing crosses the cards on a tip, a turn by hand, an open or a close, or as they fall in the splash. This replaces "The light crosses the cards on a turn to the left".

Proposed: the leather's shine and the cards' wide, soft sheen stay, and move with a turn or a tip as before. `App/Core/LeftGlint.swift` and its tests stay where they are, unused, as no file is deleted without the owner's yes.

## Slide to connect Gmail, a sample for now (owner, 29 Dec 2026)

"I want a slider like iPhone lock screen, like how it used to be, or the one we have when you press and hold the button, right? The power button, where the SOS like that. I need one for connecting Gmail.", "using gmail logo". And how much of it is real: "For now, the Gmail page is just will be a dummy page. It's fine. You don't have to do a real", "ignore how its going to work for now", "Build the ui".

So the page after sign-in, which was empty but for Sign out, is now "Connect Gmail" with a slider under it. It is a dummy: there is no real Google sign-in, nothing is asked for and no mail is read. How the connection will work is left for later. The page only knows `MailConnecting`, so a real sign-in can take the place of `SampleMailConnector` without a change to the page.

Proposed:

- **The words:** "Connect Gmail", "kaasu finds what you spent in your bank's emails.", "slide to connect". A line under the slider said it was only a sample, until the owner took it out ("No 'Sample only' line", below). The line under the title is shorter since the owner asked for one line ("The wallet stays on the Connect Gmail page", below).
- **The sizes:** a Liquid Glass track 64 points tall with a white knob of 56, where the first screen has the Apple button, until the owner asked for the power-off slider's ("The slider follows slide to power off", below). Sign out was at the top trailing corner, and is now behind the three dots there ("The three dots are on the Connect Gmail page too", below).
- **The slide** (`SlideToConfirm`): the knob follows the finger, and the label, which has the old lock screen's moving highlight, fades over the first third of the way. Let go before 85% of the way and the knob goes back, with a soft tap as it lands. What is felt on the way is in "The slider is felt while it slides", below.
- **After it:** "Connecting" for about 1.2 seconds, then "Connected" and a small "Start again". If it doesn't connect, the knob goes back and the line under the slider says why until the knob is next touched.
- **Reduce Motion:** no highlight, and the knob fades to where it goes.

Where it departs from Apple's guidelines: they would use a button here, and this is a control of our own. It is kept because the owner asked for it. VoiceOver gets a plain button, "Connect Gmail", which a double tap presses.

**Gmail's logo is on the knob**, as the owner asked: "using gmail logo". It is Gmail's logo since May 2026, when Google redrew its Workspace icons, so the red M of 2020 would be out of date. `GmailLogo` is Google's own drawing, unchanged, with the clear space Google gives it, drawn by `scripts/art/gmail.js` from `scripts/art/gmail.svg`. Google keeps the file at `www.gstatic.com/images/branding/productlogos/gmail_2026/v2/web/192px.svg`. The copy here came from the `@thesvg/icons` package (4.1.11), which says it is that file, and it has not been compared with Google's letter for letter. The logo is never redrawn, recoloured, cropped or turned. It shows only on this knob, and never in the app's icon or launch picture.

That is fine on the owner's own phone. As it stands it does not follow Google's rules, read on 29 Dec 2026, so it has to be cleared or changed before anyone else gets the app:

- **The button that starts Google sign-in is meant to be Google's:** "Sign in with Google" or "Continue with Google", with the Google "G" on it. A button of our own must still carry the "G", and Google lists using its icon "by itself without the button boundary and without text" among the things not to do. A slider with Gmail's logo is neither. ([Sign in with Google branding guidelines](https://developers.google.com/identity/branding-guidelines))
- **A Google product's icon needs Google's yes.** Google asks for a request through its approval form, and says the app's own brand must be more prominent than the icon, the icon must not be used out of context, and nothing may suggest that Google is a partner. Naming Gmail in plain words is allowed. ([How to show Google's brand](https://partnermarketinghub.withgoogle.com/brands/google/branding-guidelines/how-to-show-googles-brand/), [product co-branding](https://partnermarketinghub.withgoogle.com/brands/google/use-cases/product-co-branding/), [brand guidance](https://about.google/brand-resource-center/guidance/))
- **Apple's guideline 5.2.1** says the same of any company's marks, as "No bank's name before sign-in" records.

Proposed, for before a public release: ask Google, or put a plain envelope on the knob and keep the name Gmail in words, with the real sign-in opening Google's own page. Until then kaasu's own name and wallet stay more in sight than the logo, which is one small mark on one control.

## A demo that works on made-up data, starting with the main page (owner, 30 Dec 2026)

"lets build a demo app. We will think of gmail and how to get data later", "nothing will connect to gmail for now", "we will keep the page", "after login which will simply work in local", "no db or anything for now".

So kaasu works from the first screen to the main page on the made-up data, page by page as before. There is no server, no database and no Gmail. After Sign in with Apple comes the Connect Gmail page, and after its slide the main page. This replaces "Only the icon and the first screen, for now".

The five lines are replaced by "Home is one number under the wallet".

The main page is in direction A, Quiet, which the owner picked from the canvas: one number, the wallet, and five lines that open. It is dark only and in Geist, the words on the leather too.

Proposed:

- **What is on it, from the top:** net worth with this month's change, in green with an arrow when it went up (`Gain`), the wallet with its dues, then Bank, Spent in December, Investments, Things you own and Loans. No card is drawn behind anything: the page is black, with words and hairlines.
- **A line opens in place** to its items and one note on where the figures came from. Several can be open at once. The rule of 3 items and "Show more" holds, and Spent shows the latest five expenses. Opening is felt as a selection tick, and with Reduce Motion nothing moves.
- **What is left out for now:** the emails to review, Search, the card page, the bars by month and the figure for bank and investments after dues. A tap opens and closes the wallet, and a card in it opens nothing yet. The files of the other pages stay.
- **The notes' wording,** made up like the figures, in `SampleData`. A note that names an amount is hidden with the rest, which hides its dates too.
- **Two more made-up expenses,** Rent, ₹18,000 on 1 December, and Electricity, ₹4,772 on 6 December, so the month's expenses add up to the ₹48,320 the page says. A test keeps it so, and another that net worth is the sum of its parts.
- **At the largest text sizes** a line's name goes above its total, and a Card dues line comes first, since the words on the leather don't grow.
- **The menu and the lock are back** as they were: the eye, "Lock with Face ID", and Sign out, which asks first. Amounts are asterisks while they are hidden and whenever the app isn't in front.

Proposed, for the way in:

- **From Connected to the main page:** "Connected" stays for 0.9 seconds, then the main page fades in. The page moves on by itself, so "Start again" is gone. This replaces what "Slide to connect Gmail, a sample for now" says about it.
- **How the slide feels:** letting go at the end is a firm tap, and the success haptic now comes with "Connected".
- **It is asked once.** One switch saved on the iPhone says the page has been passed, so the next launch goes to the main page. Nothing else is saved. Signing out clears it and the lock, and so does Apple saying the owner no longer uses their sign-in here.
- **The splash** ends on the main page's wallet, with the owner's own cards tucked in. For the Connect Gmail page it still only fades. "Home opens with the cards in, and nothing falls" replaces the fall on the way there.

## The slider's words are in the middle of the track (owner, 30 Dec 2026)

"connecting etc in gmail page is not center aligned". The words were centred in the part of the track beside the knob, so "Connecting" and "Connected" sat left of the page's middle. They are now in the middle of the whole track. Proposed: "slide to connect" too, so the words stay in one place as they change. That lasted until the slider took the power-off slider's look, where those words sit beside the knob ("The slider follows slide to power off", below). "Connecting" and "Connected" stay in the middle. Neither is written since the slider closes to a circle ("The slider closes to a circle with a tick", below). VoiceOver still says both.

## No Face ID lock for now (owner, 30 Dec 2026)

"remvoe lock with face id for now". The settings menu on the main page has only Sign out, and nothing in kaasu asks for Face ID. This replaces "the menu and the lock are back" in the demo's section above. The menu also has Settings since the same day.

Proposed: the eye stays, and hides or shows the amounts with a tap. Amounts are still asterisks whenever the app isn't in front. A lock switched on in an earlier build counts for nothing, so no one is locked out with no switch to turn it off. The lock's code stays, and one line in `AppLock` (`isOffered`) brings it back.

## The open wallet's leather has room (owner, 30 Dec 2026)

"space is cramped here", on the open wallet's leather: three cards' rows, a line, the "Card dues" total and காசு right under it. Proposed: the total and the line above it are gone from the open wallet, as the closed one says the total. Each card's row is 34 points tall where it was 30, with the words the same size, and the space from the mouth's dip to the first row is the same as from the last row to காசு.

## The look first, large text and VoiceOver later (owner, 30 Dec 2026)

"forget about accessbility or big text. Just focus on UI for now". What is already there for large text and VoiceOver stays, but nothing is added or checked for them until the look is settled.

## Home is one number under the wallet (owner, 30 Dec 2026)

"Home screen sucks. UI is bad", "Rethink the home screen. it should be super simple screeen imo".

Three were drawn: A, one number under the wallet; B, the number and then the wallet; C, three answers. The owner picked "A · One number" (30 Dec 2026).

Its paging is replaced by "Home is three numbers": the pages, the dots and the change when the wallet opens are gone. The wallet's place stays.

What A is:

- The wallet where the first screen has it, with nothing written on it while closed, and one number under it with a line that says what it is. Nothing scrolls.
- A swipe or a tap on the number goes through seven pages, with a dot for each: net worth, card dues, spent, bank, investments, things you own, loans. The figure and the line roll over like a counter, or fade with Reduce Motion.
- Opening the wallet shows Card dues, and closing it goes back to the page before.
- The eye and the menu share one piece of glass at the top right.

The five lines that open are gone from home. Their file, `LedgerList.swift`, is kept and not used.

## Settings sits above Sign out in the menu (owner, 30 Dec 2026)

"lets show settings icon here pls" (on the three dots in the drawing), "wait", "revert to prvious icon", "* show settings above signout". So the button keeps its three dots, and its menu has Settings and then Sign out, which still asks first.

No line stands between the two: "and remove the line in setting butotn popover" (owner, 30 Dec 2026).

The menu is gone since "The top right is a Settings button", below: the button is a gear that opens Settings, and Sign out is only in Settings.

Proposed, what Settings holds: a sheet at half height that can be pulled to full, so the wallet stays in sight. It has Gmail ("Connected") and the version with its build number, with "Every amount here is made up." under it, which was the menu's header. The Face ID switch moves here from the menu, for when the lock is offered again. Sign out is only in the menu.

**Settings follows Apple's guidelines, and the sheet is the glass** (owner, 30 Dec 2026): "For details page, for settings page, you can follow the standard Apple recommended guidelines. For settings page, everything should have a liquid glass style, or you decide based on Apple human interface design guidelines."

At half height the system's own sheet is Liquid Glass, with home showing through it, and it has no background of ours. The close button is the system's glass too, as the lock's switch will be. The rows keep the standard grouped background and are not glass: Apple's Materials page says "Don't use Liquid Glass in the content layer".

## Settings is a full sheet (owner, 30 Dec 2026)

"Settings will be a full sheet drawer, right? And we'll have account and some info about the app and the logo of the app in the bottom with some bill numbers, etc., privacy, terms and condition links, etc., etc. You can follow Apple's design guidelines. Make it proper settings for app. We can work on the settings. The details of the settings later, but settings page will be there and whatever I told you."

This replaces the half height above, and two drawings made the same day, a short sheet and a half sheet. "Bill numbers" is read as build numbers.

Proposed, what it holds, in Apple's own grouped form:

- **Account:** Apple Account, "Connected" (owner: "connected not signed in"), as kaasu asks Apple for no name or email. Gmail, "Connected".
- **Privacy:** Hide amounts.
- **About:** Privacy Policy and Terms and Conditions. Neither is written, so each opens a page that says "Not written yet".
- **At the bottom:** the wallet, "kaasu", its line, and the version with the build number. "Every amount here is made up." is gone.

At full height the system makes the sheet solid instead of clear glass. The X on it is still Liquid Glass.

**The owner's corrections to its picture** (owner, 30 Dec 2026):

- "wallet should be closed here and on top it should open", on the logo, read as "on tap". The logo was the app's icon, whose cards stand out. Now it is the wallet itself (`LogoWallet`), shut, with only the mouth's dip showing a card. A tap brings the cards up and, proposed, another puts them back. Its cards are the icon's, with no bank's mark. The picture made for it, `AppLogo`, is no longer used. That it rests shut is replaced by the next line.
- "cards shold be little out.", on that wallet. It rests closed as on the main page, with the cards' tops showing. A tap still brings them up.
- "alignment is missing in apple account", on the arrows in Gmail's row. The two rows' "Connected" end at the same point: Apple Account keeps the arrows' width, with nothing drawn there and nothing to tap.
- "keep this small pls", on that wallet once it was built, 112 points wide. Proposed: 72, the width the icon had there.
- "this is bad", pinned on the red Sign out row, which sat under Gmail with an icon. Proposed: it is a group of its own after About, in plain red words in the middle, with no icon. Apple Fitness's account sheet has its actions in groups of their own like this, in coloured words with no icon. It still asks first, and it is in the menu on the main page too.
- "should move down", on the logo. It sits at the bottom of the page, with the space above it. On a small iPhone it comes after the rows and scrolls with them.
- "Hide amounts", on the switch that said "Hide amounts at start". Proposed: it is one setting with the eye on the main page. What either does, the other shows, and it is remembered when kaasu closes. It asks for no Face ID, and signing out clears it.
- "i dont like this button here. how can we make it better?", on Disconnect. Proposed: there is no button. Gmail is a row like Apple Account, with Apple's sign for a menu after "Connected". A tap on the row opens the menu, which has Disconnect Gmail in red. It doesn't ask again: opening the menu is already a step, and a slide connects Gmail again. As a sample, it disconnects nothing real.

## A tap on a card's name tucks it into the wallet (owner, 30 Dec 2026)

"i should be able to hide a card here by tapping on n ame and that card should tuck below in wallet too", "so i can see each card seperately". With the wallet open, a tap on a card's row on the leather puts that card down in the pocket, where it rests when the wallet is closed, so the card behind is seen. Another tap brings it back up.

Proposed:

- The other cards and the wallet stay where they are. Any number can be down, all three too. A row whose card is down is dimmed to 40%.
- It moves with the same spring as the slide into the wallet, and is felt as a card landing is.
- Closing the wallet puts them all back. The number under it stays the total of all the cards, as this is for looking and not a sum.
- The leather outside the rows still closes the wallet.

Where it departs from Apple's guidelines: a row is 34 points tall, under their 44, because the leather has no room for more. The whole width of the row takes the tap.

## Apple's symbols for every icon (owner, 30 Dec 2026)

"make sure to use apple symbols ioncs everywhere", about the tick in "Connected". Every icon is an SF Symbol: no typed character and no drawn shape stands in for one. The app was looked through that day, and the tick and the others already were. Pictures are not icons and stay: Gmail's logo, the cards and the wallet. "≈" and "₹" are part of a figure's text.

## No 'Sample only' line (owner, 30 Dec 2026)

"remove this text", about "Sample only. No mail is read." under the Gmail slider. Nothing takes its place, and the rest of the page stays where it was. A problem with connecting is still written there. Settings doesn't say it either. "Every amount here is made up." stayed in Settings under the version, until Settings became a full sheet ("Settings is a full sheet", above).

## The details page is the card, what is due, and its history (owner, 30 Dec 2026)

Changed in part the same day: see "A card's page has the three sums and its activity" for the due line, the title, where search, sort and filter are, the rows, and how one card changes to the next.

"how do i see details of a card? if i tap the card in wallet it should take me to details of that card ?" A tap on a card standing in the open wallet opens its page.

What the owner asked for, in their words:

- **The card turns over.** "Show details page should have card i should be able to tap the card details and flip the card too. May be tap should flip?" A tap turns it, and another turns it back.
- **The back is about the card, not the money.** "it should show card details not apayment or due here", on a drawing whose back had the due, the statement date and the spending. It has the number as far as kaasu knows it, "•••• •••• •••• 4021", and under it Bank, Card, Kind and Network, two by two. kaasu keeps only the last four digits, so there is no full number, expiry, name or CVV.
- **A swipe goes to the next card.** "like this i should be able to move to next card with swipe right. Show show main card and next card liek this so i csn swipe to move next card dertails", with a picture of the card row in Wise. The edges of the cards on either side show, and everything under the row changes with the card.
- **What is due is one big figure** with its date under it: "but this should A like cost and due date".
- **The history is every expense on that card**, newest first: "History search, filter and sort", "list of history ertc". Each month now shows its first 5: "A month on a card's page shows 5".
- **The list fades at the bottom of the screen**: "i lke the progressive blur here."

**Where the controls sit.** The owner picked "A · Search at the bottom", and then moved two of its buttons: "actually elts move this filter and sort top top and keep the search bar at the bottom".

- **Search is alone at the bottom**, in Apple's own field. It narrows the history as you type, by merchant and category.
- **Sort and Filter are two buttons at the top right**, in one piece of glass: "can do sort and filter seperately?" Sort has Newest, Oldest, Largest and Smallest first. Filter has All, and then only the categories that card has.
- **A row is one plain line**: the merchant, the date and the amount. There is no "History" title.

This is where Apple's guidelines for iOS 26 put them: search at the bottom on iPhone, and the page's buttons grouped at the top.

Proposed:

- The page slides in as Apple's own pages do, with the system's back button and swipe from the edge. Growing it out of the wallet's card was tried and dropped: the page faded in over a second, larger copy of the card.
- A card is the screen's width less 72 points, with 12 between two and about 24 of the next one showing. The turn takes half a second and is felt lightly. A card swiped away comes back front up.
- The back is one dark tone from the card's picture, with a dark stripe. Its words are in the ink of the card's front: gold on Regalia Gold, white on the other two.
- While the search field is in use, the card and what is due fold away upwards in a quarter of a second, so the results start at the top of the page. They come back when the search is closed. Before this the keyboard left room for one or two results. Apple hides Sort and Filter while the field is in use, and what was chosen in them still applies.
- Regalia Gold's made-up history has 15 expenses, so the page scrolls. The ones from 24 November to 23 December add up to what is due.
- The fade is the system's own soft edge, under the search field. The last expense scrolls clear of the field.
- While a filter is on, its button is in the accent colour. When nothing matches, the list's place says "Nothing matches."
- Swiping to another card keeps the order, and clears the search and the filter, as the categories differ from card to card.
- With Reduce Motion the figure and the list fade instead of rolling, and a search fades the card out where it is.

## The slider is felt while it slides (owner, 30 Dec 2026)

"I do like slide to conenct but haptis is missing for sliding". The Gmail slider was felt only near its end.

Proposed:

- Taking hold of the knob is one soft tap.
- While the finger slides, either way, there is a light tick at each twelfth of the way, about every 24 points. The ticks grow stronger towards the end, from 0.4 to 0.9. A knob going back by itself gives none.
- At 85%, where letting go counts, there is a firmer bump than the ticks.
- The rest is as before: a firm tap as it confirms, the success haptic with "Connected", and a soft tap as the knob lands back.

This follows Apple's "Playing haptics" page: each one answers the finger. The Simulator plays no haptics, so the strengths are to be judged on the iPhone.

## Home opens with the cards in, and nothing falls (owner, 30 Dec 2026)

"Also, the animation whenever I open the home page after login should not happen every time. So it should happen only once in the splash screen. That's it. The card falling animation should not happen in the home page. Home page directly show me the cards".

So the cards fall only on the way to the first screen, signed out. A launch that lands on home has the owner's cards in the wallet from its first frame: nothing falls or leans, the leather isn't pressed, and no landing is felt.

Proposed:

- The wallet still moves from the launch picture's place to home's, in 0.42 seconds. The rest of home fades in as it lands. Proposed (31 Dec 2026), found by filming a launch: since the five latest spends, home's wallet stands 60 points higher than the launch picture's, not 6. It set off while iOS was still fading the launch picture, so two wallets were seen, and drawing the figures stopped it halfway, in front of them. So it now stands for 0.2 seconds first, and the figures wait for it (`Motion.arrival`). Home is whole about 0.6 seconds later than before. A tap no longer skips it: home's wallet can only take over in its place. See "Home never fades its wallet".
- The launch picture is the empty wallet. iOS fades it into the app's first frame, which brings the cards' tops in softly, so they have no fade of their own.
- Home's figures are there at once too. They are hidden until the app is in front, and used to roll in as they showed. After that they still roll from one figure to the next.

From Connect Gmail to home nothing fell before either, and Reduce Motion is unchanged.

## Signing out is confirmed with "Confirm" (owner, 30 Dec 2026)

"confirm button not signout again", on the question "Sign out of kaasu?" with a red "Sign out" under it. The question stays, and its one button reads "Confirm", still in red. So does the question from home's menu. The row in Settings and the line in the menu that lead to it still read "Sign out". Since "The top right is a Settings button", below, there is no menu, and only Settings asks.

It departs from Apple's guidance, which is to name a button after what it does. The owner chose "Confirm" so the words aren't said twice.

## An added card is drawn from its photo, like the other cards (owner, 30 Dec 2026)

After scanning a real card: "scannign u9 is good but i dont like after. UI is not aligned and button should always be shown but disable." "add it to wallet animation is good but card shold be same as other cads , i mean we should ubild card ui based on image. like in others cards". And: "when you are scanning a card, the UI should be like the 3 example card, but it should use the image to construct that UI for the card."

- **The face is drawn, not photographed** (`CardDrawing`), when the card is plain. Since "A scanned card looks like the real one", below, a card with a pattern or a picture keeps its own artwork. The card's large shapes are found in the photo and filled again with their own colours, with clean edges (`Outline`). The bank's words are cut out of the photo as flat ink. The chip, the contactless sign and Mastercard's circles are kaasu's own drawings, put where the photo has them. The light and the thin edge are those of the example cards.
- It works for any card. The drawings of the three example cards aren't used for a scanned one.
- **What it is stands in a list** under the card: Bank, Card, Kind, Network, Last four digits. The loose grid is out: "I dont like this ui, its bad i guess. i mean how e represt the values". What is missing says "Add" in blue.
- **One left edge** for the card, the list and the button.
- **The button is always there**, and disabled until it can be used: "Add to wallet". "Skip the back" on the scanner was one too, and is now a small "Skip" at the top right ("skip back should be shown diff imo there butotn in ottom its not good", below).
- **One line, under the button** (above it at first; "The scanner is steady, and its button says what is happening", below): "text above button should be 1 liner". It says "Photos are processed on device", in the owner's words.
- **The back is used too.** A tap on the card turns it over, as on its own page. The back's colour is from the photo of the back, and a number printed there gives the last four digits.
- The scanning and the drop into the wallet stay as they were: both were liked.

Proposed:

- The last four digits aren't on the face, as they aren't on the example cards. They are in the list and on the back.
- CREDIT or DEBIT is at the top right when the card doesn't print it, or at the lower left when something is there (`FacePlan`).
- A bank or a card name kaasu doesn't know is left off the face, as it can't be told from a person's name. When the owner types it in the list, the card is drawn again with it. The photos stay in memory until the page closes, for this.
- A word on a plain card whose letters can't be cut out cleanly is set in Geist.
- The network is found from the scan, not asked for: "asking me whether it's Maestro or Visa or anything like that, but it should be easy to identify as well when it's scanning" (owner, 30 Dec 2026). First what is plain on the front: its word, or Mastercard's circles. Then the number's first digits, on either side, also of a worn number of which only the start was read (`CardNumber.network`). Then the mark, looked for closely in the corners of both sides, with a letter allowed to be off (`CardWords.mark`). It is asked for only when all of these fail. Small print on the back doesn't count. A number that can't belong to the network seen was misread, and the last four digits are asked for. The first real scan said Visa on a Mastercard.

## A scanned card looks like the real one, in its real colours (owner, 30 Dec 2026)

After a real card with build 23: "And the construction of card is not good. I mean, how you are constructing, it's broken. How can we make it better?" "so that the image construction for the card is good and the app creates a realistic color, everything from the car in app as realistic?" And on a board of three ways: "I want the exact card uh, from the photo in the palette."

What was wrong: the room's light was drawn as if it were the card's colour, the table's edge was in the picture, a reflection became a shape, and flat shapes can't hold a pattern or a picture.

- **The light comes out first** (`CardLight`). What a camera sees is the card's own colour, plus the room mirrored in it, times the light. Mastercard's inks and the chip's metal have known colours, so both can be worked out from them. A black card in a blue room is black again.
- **The table's edge is trimmed**, and everything on the card moves with it.

Proposed:

- **kaasu picks the way for each card.** A plain card, in a few flat colours, is drawn again, as before. A card with a pattern, a picture or colours that run into each other keeps the bank's own artwork, cleaned. It is artwork when more than a twentieth of the card differs from its flat drawing, or when a large shape isn't one hue.
- **Up to five photos are joined** (`CardFrames`): a reflection is in another place in each, and the darkest three at a place are the card.
- Gold on a dark card has a metal sheen, as the example card has. Silver looks the same as white or grey in a photo, so it gets none.
- The chip, Mastercard's circles and the contactless sign are kaasu's drawings on both kinds. A small mark without words is kept on a plain card.
- With no Mastercard circles, only the chip tells the light, and a colour can be a little off. With neither, the light stays as it was.
- **A pattern is put back where the number was** (`PatternRepair`): "some circles are missed. why cant you use Ai to fix them up?" (owner, 30 Dec 2026). Researched on their ask ("Can we use some hugging face model that can do this on device?"), and most patterns need no model. One that repeats is moved over itself, and overlapping circles are each worked out from the arcs still visible. It measures how well that explains what can be seen, and steps aside when it doesn't, so it never guesses. On the Mac the rings still broke (31 Dec 2026): with the date and the name wiped too, some circles show only short arcs, and one that wasn't found threw away all the rest. Now short arcs are paired up at the sizes the other circles have, and most of the circles are enough: an arc nobody can place ends where it is. The ground under the circles is taken as it is near each place, so a reflection or a shadow goes on across the hole and no patch shows.
- **A picture's shapes run on where the number was** (`EdgeRepair`): "see here image is wrong and see the photo of 1st image taken. its not perferct." (owner, 31 Dec 2026), on a valley under the sun that came out jagged. The old fill smeared colours over the edges. Now each edge that runs into the number's place is followed back over the card, to learn where it was heading and how it was bending. The edges are joined up inside: straight on, round the same bend, at a corner, or ending at another edge. Each side then takes its own colour. An edge without a partner runs on until it meets another, as a cloud does behind a hill, and a way of joining them that would let two colours run together is dropped. Boxes that nearly touch are one hole in their own shape, so what can be seen beside a shorter one is used: on the Mac that was thrown away, and left a ledge under the sun. When too many edges can't be followed, as on a real photograph, it steps aside.
- On a kept picture, the outermost pixels, where the table may show, are covered by stretching the last few millimetres beside them. They were the nearest pixel repeated, so a slope went flat just before the edge.
- What can't be seen can't be known: a shape that lies wholly under the number is lost, and a hill's rounded top can come out as a point.
- A real photograph, a pattern that is neither of the above, or a strong reflection in all five photos is still filled from what is beside it (`PictureWipe`), and the patch can be seen. For these a small model on the iPhone is the next step: LaMa (Apache 2.0, 187 MB), or MI-GAN (MIT, about 16 MB) if it does as well. Neither has been run on a card yet.
- The whole box of the number is wiped, not only its ink. With only the ink wiped, 76 of 96 made-up digits could be read back from where the photo's grain was missing.

## The scanner is steady, and its button says what is happening (owner, 30 Dec 2026)

After scanning with build 23: "The scanning is like bit of wobbly, even though the camera is pointed and not shaking. The lines forming the card is very thin. Maybe we can make it thick or different color." "Let's make the camera stable even if I shake, so that scanning is easy." And on the page after it: "Add to wallet should be reading card and proiessing and change to add to wallet it shoudl counter like sniamaiton to move up or down". "Maybe somewhat yellowish to green once it's processed, and then it changes to blue. And photos are processed on device. Should be below the add wallet button."

- **The line stands still on the card** (`SteadyQuad`): it takes the middle of the last five frames, hardly moves for a small change, follows a real one, and ignores a frame that shows something else or nothing.
- **It is thick**: white, turning green as it closes, with a dark edge so it shows on a white card.
- **The camera's picture is held steady** by the system's own video stabilisation.
- **One button says how far the card is**: "Reading card", "Processing", then "Add to wallet". It is white all the way, with dark words: "lets keep it as whyite only no other colors". It was yellow, green and blue in build 25, as first asked. The colour `Busy` is no longer used. The system's spinner turns beside the words until then. The old words roll up and out as the new ones come from below.
- **The note is under the button.** On the scanner it is the last line too.
- **The scanner has no button at the bottom**: "skip back should be shown diff imo there butotn in ottom its not good." "Skip" is at the top right, small, and only once the front is taken. Skipping is the lesser choice, as the back often has the number.

Proposed:

- Shaking no longer takes the line back, it only waits. The sharpest frame from while the line closed is the picture, not the last one (`CardCatch.Verdict`). It waits 1.2 seconds at most for the camera to be in focus.
- Up to five pictures of a side are taken, the sharpest of each fifth of the 0.9 seconds it is held, with the light and white balance locked meanwhile (`CardSide.frames`). A reflection is in another place in each, so the drawing can leave it out. Like the photo, they stay in memory only until the page closes.
- An exposure is 1/60 second at most, against blur. In a dark room the picture has more grain.
- The page shows the same frames the card is looked for in (`AVSampleBufferDisplayLayer`), not Apple's preview layer, so the line can't be beside the card. Stabilisation is "low latency" where the camera has it, else "standard", which Apple says adds some delay. The cinematic ones are left out for theirs.
- A card with something missing ends with a grey "Add to wallet", which can't be pressed.

## The back is the other side, and the card says its kind (owner, 30 Dec 2026)

From the owner's first scan with build 25: "The scanning is so fast it scanned the same card twice for front and back." And: "the card says whether it's credit or debit in the image itself, so it should try to autofill from there."

- **What went wrong.** The front was told from the back by its average colours. A reflection or a change of light made the front different enough, and it was taken again. A pause wouldn't help: a card held still would be taken after it.
- **The drawing is compared, not the light** (`CardGlance.likeness`): small squares of the card, each with its own light taken out, either way up. The middle one of the last five looks decides. A card that never left the camera's sight can't have been turned over, so it has to look more different.
- **Then the words.** Before a picture is kept as the back, its words are read. Most of the front's words in the same places means it is the front, and the scanner looks on (`CardWords.isOneSide`). The bank's name alone in one corner of both sides doesn't count.
- **It says so.** "Turn the card over", with no line round the card, until the other side is in sight. Then "Now the back". Skip stays for a back that can't be told from the front.
- **The kind is read more closely** (`CardWords.kind`, `CardEyes.kind`): letters set apart, "CreditCard" as one word, a letter misread, and beside a date, which used to hide it. If neither side has said it, both are searched for smaller print, also up the side: Vision passes over anything lower than a thirty-second of the picture unless it is asked.
- **A back that names both kinds** goes by its own name ("HDFC Bank Credit Card"), then "this credit card".
- **Then the card's name**, only when the bank gives that card out as one kind: Regalia Gold is credit. Millennia is both, so it is asked for. The list is short on purpose, and the on-device model has no say.

## Add card is a scanner for both sides (owner, 30 Dec 2026)

"An added card is drawn from its photo" above replaces the face, the page after the scan and the skipping described here.

"they should just take a picture of both the sides, right? Add card functionality, and the app should automatically make that card up." "Use the real-time image and Apple's foundational AI model, and come up with the design for the card." On the first drawing: "is this best we can do? we need to use metal api animation to construct the. card". And on being told the card would have the bank's colours and names but not an exact copy of its artwork: "it should".

So this brings back adding a card, which was out for now (29 Dec 2026), as a camera and not a form:

- **The camera fills the screen and takes both sides by itself.** A line closes round the card while it is held still. The front's picture goes to its slot, then it asks for the back.
- **kaasu makes the card** while the owner watches: a line of light reads the photo, and behind it the surface turns to liquid metal and sets as the finished card. One Metal shader (`CardMaking.metal`).
- **The card's face is the bank's own artwork**, taken from the owner's photo and laid flat. No bank's picture is shipped in the app. What is private is wiped out of it (`privacy.md`, "What is kept of a scanned card").
- **The owner checks it.** Bank, card, kind and network are under the card, and the last four digits are on it. A tap on any of them changes it.
- **Then it drops into the wallet**, in front of the others.

Proposed:

- The way in is a plus at the top right of the main page, by itself ("The plus is a button by itself"). `View.addsCard(isPresented:)` opens it from anywhere.
- The last four digits are set low on the left, where the holder's name was, or on another place the bank's design leaves free (`FacePlan`). CREDIT or DEBIT is added at the top right only when the card doesn't print it.
- What can't be read says "Add" in blue, and "Add to wallet" waits for the bank, the kind and the last four digits. Nothing is guessed: the kind is taken only as printed, and the network as printed or from the number's first digits.
- The back can be skipped, 8 seconds after the front.
- An added card has no statement yet, so what is due is "—" and its page says "No spending yet.". "Remove card" was under it, and is now a bin at the top of the page ("Removing a card stays on its page, from a bin beside Search", below).
- The line of light is only in the making. No band of light crosses the finished card.
- With Reduce Motion the picture doesn't fly, the shader is off, and the finished card fades in.

Where it departs from Apple's guidelines: there is no shutter button, and the card itself is the form instead of a list of rows.

## Home's title is the app's name (owner, 30 Dec 2026)

"Name of app is missing here in title.", pinned at the top left of the home drawing. So "kaasu" stands at the top left of home, level with the eye and the menu at the right.

It departs from Apple's guidelines. Toolbars: "Don't title windows with your app name. Your app's name doesn't provide useful information about your content hierarchy or any window or area in your app, so it doesn't work well as a title." Here the owner asked for it, kaasu has one page, and Apple's own Wallet titles its main page "Wallet" in this same spot.

Proposed:

- Geist Bold at 31 points, a fixed size for now, drawn by the same view as the first screen's name (`AppName`), so the two can't drift apart.
- A tap on காசு on the wallet's leather rolls the name to காசு, and another brings it back, as on the first screen. The owner asked for that there, not here. It rests as "kaasu" at every launch.
- At a launch it fades in with home. It doesn't roll or move.

## The plus is a button by itself, in the same clear glass as the eye and menu (owner, 30 Dec 2026)

First, pinned on the plus in the home drawing: "plus should be diff button i mean not group and add it primary button like blue liquid glass? ?". Then, shown blue and clear side by side: "keep it like this", on the clear one.

So the button that adds a card stands apart from the eye and the menu, and home has no tinted button. This is Apple Wallet's own top bar: its name at the left, the plus by itself, then two buttons in one glass.

Proposed:

- A circle of 44 points, 10 points to the left of the other glass. While it is held it grows and may touch that glass for a moment, as Apple's glass does.

## Home shows every figure at once: no swiping or tapping to see figures (owner, 30 Dec 2026)

The tiles below were in build 12 only. "Home is three numbers" replaces them. That no figure waits behind a swipe or a tap still holds.

"we have slides to see more data (showing dot dot beow), it feels too many interations to see data which is not good.", and again, pinned on the page dots: "i dont like the Ui where i have to tap to see all data i already told you". So no figure on home waits behind a swipe, a tap or a page.

How home looks in the end is not decided: three new drawings were turned down the same day ("None, think again").

Proposed, a plain stand-in until the owner picks a look:

- Net worth and its change this month stay under the wallet. Under them are six outlined tiles in two columns: Card dues, Spent in the month, Bank, Invested, Things, Loans. They are not buttons.
- Opening the wallet changes nothing under it.
- All of it is in sight on an iPhone 17 Pro with three cards. Where it doesn't fit, the page scrolls, and the type stays the same size.

What the stand-in leaves out, to be settled with the final look:

- The tiles don't say where each figure came from or when, which every figure should. One line under them would have said it for bank and prices, but there is no room for it.
- The next due date shows only on the open wallet.
- "below November" is not shown.

`HomeCaptionView`, `HomePage` and `HomeCaption` are kept.

## Home is three numbers: spent today, this week, this month (owner, 30 Dec 2026)

"cI want a kassu app with three numbers * what I spent today * what I spent this week * what I spent this month", then "think along this pls".

So home is the wallet and those three figures, all in sight, with no swiping or tapping to see figures: "we have slides to see more data (showing dot dot beow), it feels too many interations to see data which is not good.", and "i dont like the Ui where i have to tap to see all data i already told you". This replaces the pages of "Home is one number under the wallet" and the tiles above. Opening the wallet changes nothing under it.

Net worth, card dues, bank, investments, things and loans are off home. Their code, data and tests are kept.

Proposed:

- Today led, large, with the week and the month under it. The owner has since put the three in one line: "Home's three sums stand in one line".
- What counts as spent is every expense the app knows: cards, UPI and payments from the bank. A transfer to the owner's own account and a card bill payment don't count. The owner has been asked about these and has not answered.
- The week starts on the day the phone's calendar has it start.
- At the start of a month the week can be more than the month, as it began in the month before. That is correct.

Left out for now, to settle with the owner:

- The three figures don't say where they came from, which every figure should.
- UPI and bank payments count in the sums, but no page lists them.

## The open wallet never passes under the top row (proposed, 30 Dec 2026)

On a small iPhone with four cards, the open wallet's top card ran under the plus and the eye. Now it comes no closer than 12 points to the bottom of that row, on any iPhone and with any number of cards. Where it would, the cards stand closer together, each step shortened by the same amount. The pocket and the closed wallet stay where they are. With three cards nothing changes.

## Home never fades its wallet (proposed, 30 Dec 2026)

At a launch home used to fade in as a whole, wallet and all. On a slow launch its cards could be seen through the leather for a moment, as home's `NavigationStack` fades each of its layers by itself. A compositing group doesn't stop that.

- Home stands unfaded from the first frame, with its wallet hidden. The wallet appears whole, in the frame the splash's own wallet goes, in the same pose and place.
- Only the other parts fade in: the name, the glass and the three numbers (`arrives`, driven by `isIn` in `RootView`).
- After a page that has the name and the Settings button in the same places, `nameAndSettingsAreThere` keeps those two whole too, or they would blink. `RootView` sets it as the Connect Gmail page hands over. It was `nameIsThere` until that page had the button.
- The first screen does the same: its name, its line and the Apple button fade in, and its wallet doesn't.

Left as they were: a tap that skips the splash on the first screen still fades from one wallet to the other, and so does Sign out. The way from Connect Gmail to home no longer does: "The wallet stays on the Connect Gmail page", below.

## A card's page has the three sums and its activity (owner, 30 Dec 2026)

The owner's words, each on a picture of the page on their iPhone:

- 13:17 UTC: "This should also use today, this week, this month. And title is missing, activity, and the icon is also missing."
- 13:18 UTC: "The transition for the text for the card change is not good actually. I mean, the activity for the cards when I swipe to next card is not good. Fix it or make it better."
- 13:19 UTC: "Actually, let's show the sort and filter on the right side of activity title."
- 13:19 UTC: "Sort should be newest, oldest, highest, lowest."
- 13:20 UTC: "and move the search to where sorting and filter is there. I mean, the top right."

So under each card are the same three sums as on home, over that card's own expenses. Under them is the title "Activity" with sort and filter at its right. Each expense has a symbol for its kind. Search is a button at the top right, and nothing sits at the bottom of the page. This replaces the owner's two earlier picks of a search bar at the bottom, and "actually elts move this filter and sort top top".

Search in the top bar is one of Apple's own places for it, so it isn't a departure. Search fields, iOS: "You can include search in a top toolbar, also called a navigation bar, where it appears as a toolbar button." The same page says "Place search at the bottom if there's room."

It departs from Apple's guidelines in one place. Sort and filter are Liquid Glass inside the page's content, and scroll with it. Materials: "Don't use Liquid Glass in the content layer." and "Use Liquid Glass effects sparingly." They are there because the owner asked for them beside the title, and because kaasu puts glass on every button, as `SmallButton` does inside a page. One way to follow Apple later, only if the owner wants it: pin the title row under the top bar once the list scrolls, so the rows pass under the glass.

Proposed:

- What is due is one quiet line, "₹18,460 due on 12 Jan", in place of the large figure.
- The three sums are equal thirds, as a card's today is often ₹0 and shouldn't lead.
- No line says where the sums come from: the rows under them are their source.
- A card's rows travel with the card, under the finger. They fade by how far the card is from the front, so two cards' words are never on top of each other. A light tick is felt as the front card changes. What is over the rows stood on this sheet too in build 16, and stands still since build 17: the next section.
- With Reduce Motion the sheets stay in place: the old one is gone before the new one shows.
- A swipe that ends with the page scrolled down brings it to the top, so a shorter list doesn't make it jump.
- **The list that comes in is in sight from its first row** (31 Dec 2026, the Mac's, for the build after 27). On a page scrolled far down a long list, the next card's list came in at the old one's height, so its first rows were above the bar, and then it hopped. A list that comes in now never stands higher than the bar's end, and once the swipe has landed the page goes to its top frame by frame, in about a third of a second. A finger can't scroll it meanwhile. With Reduce Motion nothing glides: what is under the bar fades out, goes to its top and fades in, as when a card is removed. Both were filmed on the Mac on 31 Dec 2026, the fade as written in a cloud session.
- **A shop's name that nearly fits gets a little smaller before it is cut** (31 Dec 2026, the Mac's, for the build after 27): down to 85 percent of its size. On the small iPhone every name in the made-up data then fits whole.
- A card with no spending says "No spending yet." where its rows would be.
- The system keeps its own search button at the bottom on iPhone, so the button at the top is the app's.

## On a card's page only the rows move, and the figures roll (owner, 30 Dec 2026)

The owner's words on build 16:

- 13:48 UTC, on the "Activity" that came in with the next card: "actiity and soret and filters hould not move only items in acvtivity should move"
- 13:48 UTC, on the Today figure: "where also numbers should use apple coutner animations to move to new numbesr"
- 13:51 UTC: "Swiping down on details page is revealing the search, but we already have the search on the top. Let's remove the one which is there."

So there is one head for all the cards: the due line, the three sums and the title row with sort and filter. In a swipe it stays where it is, and only the rows go with the card. The figures roll to the next card's with Apple's own counter (`numericText`). The button at the top right is the only way to search.

Proposed:

- The figures roll as the next card comes to the front, a little past half way, together with the tick. At the landing they would come late, after the rows are already there. While the finger moves they would never stand still to be read.
- "A little past half way" is 0.55 of a card, going and coming back (`FrontCard`). A finger resting at half way would else roll them back and forth.
- The words around the figures stay. The due line is centred, so its words shift by a few points when the amount is longer or shorter.
- Hidden amounts stay stars, and nothing rolls. With Reduce Motion the figures fade.
- Sort and filter belong to the card the swipe ended on, so they change at the landing.
- A card with no spending keeps the head: a grey "—" for each sum, and sort and filter turned off. Its due line said "No statement yet" until 31 Dec 2026, and is empty since: "A card with nothing to show", below.
- **The search field is the app's own, and this departs from using system components first.** It has Liquid Glass and stands where the top bar was, with its X beside it. Since 31 Dec 2026 the whole top bar is the page's own, and the field is part of it: "A card's page has its own top bar, and blurs into the top", below. Apple's field (`searchable`) always comes with a pull on the page. Two ways to keep it were tried on 30 December 2026. Added only for a search, it went to the bottom of the screen. Through UIKit's search controller it stood at the top, but without the keyboard, and it slid over the card on its way out.
- The X brings the page back to where it was. From the top of the page the cards fold away and come back in a quarter of a second (0.4 seconds, and under the top bar, since the page has its own). From further down they are out of sight, so the change is at once. The card, its due line and its sums fold as one piece, so nothing passes over anything else on the way.

## A card's activity blurs into the bottom of the screen (owner, 30 Dec 2026)

The owner on build 17: "In details page, the blurb in the bottom is missing." Read as the progressive blur they had liked there. It was the system's, and came with the search field. When the field moved to the top it went too, and the rows ran sharp to the edge.

So the last 62 points of the page, a little over one row, blur and dim the rows more the nearer they are to the edge (`softens`, which does the top as well since 31 Dec 2026), with nothing on top. The oldest expense scrolls clear of it. During a search the edge is the top of the keyboard, and rises and falls with it.

- **It is the app's own, drawn with Metal.** The system's soft edge was tried first, with an empty bar at the bottom. A clear bar gets no edge at all, and one with something unseen in it only dims the words, and leaves them sharp.
- **This departs from Apple's guidelines, by the owner's choice.** Scroll views says to use a scroll edge effect only behind floating controls, and that it isn't decoration.
- With Reduce Transparency the rows only dim.

## A card's activity is by month (owner, 30 Dec 2026)

The owner: "list in details should be by month". Read as a heading for each month, "December", then "November", with that month's expenses under it. Each shows 5 and opens to the rest: the next section.

- The heading is small and grey, in line with "Activity". It moves with the rows in a swipe and as the page scrolls.
- A filter or a search leaves out the months with nothing to show.
- Only what follows is a proposal (proposed, 30 Dec 2026):
  - Highest and Lowest are one list with no months, so the largest or the smallest of all comes first.
  - A month has its year only when that isn't this year.
  - The headings have no totals.
  - They aren't pinned to the top, where the back and search buttons are.

## A month on a card's page shows 5, with no lines (owner, 30 Dec 2026)

The owner: "show 5 items by default and add small show more button in cetter to show more items per month". So under Newest and Oldest a month shows its first 5 in the list's order. A longer one has the app's small button centred under it, "Show 3 more" and then "Show less", which opens only that month.

And: "acvtivituy after sowing is showing lines on 1st and last item but not in middle. Reove lines pls or maek sure considetnetli nes are shown for itesm". The lines are gone.

**Why some lines were missing.** A month's last row had no line under it. The list kept its rows as they were when the order changed, so under Highest and Lowest the rows that had ended a month still had none, in the middle of the list. It was the change of order, not the drawing. Nothing in a row goes by its place in the list now, so it can't come back in another form.

Proposed (30 Dec 2026):

- A search or a filter shows every match, with no button. Highest and Lowest stay one whole list.
- The three sums always count every expense, shown or not.
- Removing the lines, of the owner's two ways. The rows keep their 54 points.
- Months opened stay open while the page is, in another order too.
- Glass doesn't draw inside the effect that blurs the list at the bottom, so each month's rows have that effect by themselves. The button blurs and dims as one piece, by how deep it is.

## A swipe on the activity moves the cards (owner, 30 Dec 2026)

"swiping activity shouls also swipe the cards to next one".

It is one movement, from either place. The rows stay under the finger, the cards follow at their own pace (a card is narrower than the page), and the figures, the tick and the landing are the ones a swipe on the cards has. The title, sort and filter stand still.

Proposed (30 Dec 2026):

- It begins anywhere under the cards: the due line, the sums, the title row, the list, and the empty page under a short list. A part that didn't answer, between the cards and the list, would be odd. It can begin on a button, which then isn't pressed.
- Only a clearly sideways movement begins it, at least 1.5 times as far across as down. Anything else scrolls the page, also if the finger turns sideways later.
- Letting go lands on the nearest card. A flick faster than 300 points a second goes to the card it points to. One swipe goes one card, and a second flick can come while the first is landing.
- **Going back.** iOS 26 goes back with a swipe to the right anywhere on a page. Here that brings the previous card when there is one. On the first card it goes back, and so does the left edge (30 points) on every card.
- Not while searching.
- With Reduce Motion the rows fade where they are, as before. The cards still move.
- The glide after letting go is worked out frame by frame, by the same path as the finger. Left to SwiftUI's own animation, the list that came back could stay where the finger had left it.
- The app may now draw 120 frames a second on an iPhone that can (`CADisableMinimumFrameDurationOnPhone`), or the glide would run at half the rate of Apple's own scrolling.

**One swipe moves one card** (owner, the same day): "in card details one swipe shoudl only swipe 1 card. now it acts like scroll." It was so on the activity. The cards' own row was Apple's scrolling, and a hard flick on the first card went to the fourth and took a second to settle, also with Apple's limit of one (`alwaysByOne`). So the page has one swipe now, on the cards as under them: the row no longer scrolls by itself, and lands as the activity does, in about a third of a second. On the cards it is the card that stays under the finger, and with VoiceOver a three-finger swipe still goes one card.

## Home's three sums stand in one line (owner, 30 Dec 2026)

The owner, on the Today figure: "make them in same line pls". Today, This week and This month are side by side, as on a card's page, and none is larger.

Proposed (30 Dec 2026): equal thirds, at the card page's 23 points, so a six figure month still fits and all three stay one size. The line's middle is 45% down the space under the wallet. The wallet doesn't move.

## Disconnect Gmail has no icon (owner, 30 Dec 2026)

13:49 UTC: "remove icon in disconnect gmail in settings when its open". The menu item in Settings is the words alone, still red.

## The wallet stays on the Connect Gmail page (owner, 30 Dec 2026)

"cpnnect gmail looks super blank page. can we rethink and make it better?" The page had a title, one line and the slider, with nothing above them. Three ideas were drawn, each beside the apps it comes from, on [a canvas](https://claude.ai/artifact/HDEJzkcVsvXPtLPEVh4nPR): the wallet stays, emails become lines, and Apple's welcome page. On the first the owner wrote "this is fine".

So the first screen's wallet is on this page too, in the same place (`WalletPlace`), and it never moves. Only its cards do (`ConnectWallet`).

As first built, and as build 21 had it: the page arrived with the cards tucked in, then three blank cards came up and stood in the wallet. The slider pushed them down together. Connected, the owner's own cards came up one by one, stood for a second, and tucked in while the words and the slider faded. The owner then asked for the cards to stay tucked in. What they do now is in "The cards stay tucked in on the Connect Gmail page", below.

Either way, what is left at the end is the main page's closed wallet, the app's name and the Settings button, each where the main page has it. Once the cards are at rest the main page takes their place, whole and in one frame, and its plus, its eye and its three numbers come in around them.

**The app's name is on this page too, and the line under the title is one line** (owner, 30 Dec 2026): "title of app is missing" and "this should be one line.", both written on the drawing of the page as built.

- "kaasu" is at the top left, where the main page has it, at the same size. Sign out was at the other end of that row, and is now in Settings, behind the button there ("The top right is a Settings button", below). The name stays as the main page arrives.
- The line reads "Finds what you spent in bank emails." These words are proposed: the owner asked for one line, not for them. It was "kaasu finds what you spent in your bank's emails.", which took two lines on every iPhone. The name is at the top of the page now, so the line doesn't start with it. Where even this is too wide, it gets a little smaller before it would break.

**How the main page takes over** (proposed, 30 Dec 2026). The first compile showed that the hand-over didn't hold. This page went all at once and home faded in whole, so the wallet dropped to almost black and came back, with the cards showing through the leather on the way. A transition written in the page's own body isn't used as the page goes, so it is written in `RootView`.

- As it starts to leave, the page says so (`leaving`). When its cards are at rest it asks for the main page (`finish`).
- The main page then comes whole, in one frame and with no fade (`handsOver`): its wallet, its name and its Settings button are where this page's are. This page stays a moment more, with the main page's same three over it, so no frame is without a wallet and nothing of it is seen to go.
- The wallet is as tall as the main page's closed one at every step. Filmed on the Mac, the wallet went up one pixel in the frame the main page took over: the open wallet is about 91 points taller than the closed one, each is drawn as a layer of its own because it turns with a finger, and the system puts a layer's top on a whole pixel. So two heights gave two roundings of the same place. Rounding in `WalletPlace` or in `WalletArt` didn't cure it. With one height nothing moves, on the iPhone 17 Pro and on the small iPhone. While cards stood on this page they were drawn standing out above a wallet of that height. Now that they stay tucked in, the wallet is the closed one and needs nothing for it.
- The cards have to be at rest first, because the main page's are. The wallet moves them on a spring, and 0.8 seconds into it a card is within a quarter of a point of its place. At 0.45, which the page waited at first, the card at the back was still nearly 2 points from its place, and would have jumped. How long the page waits now is in "The cards stay tucked in on the Connect Gmail page", below.
- By then the wallet faces front, whatever a finger still on it does.
- The main page's plus, eye and numbers come in right after ("Home never fades its wallet", above).

Left as they are: the page still comes in with a fade of the whole page, after the first screen, after Disconnect Gmail in Settings and at a launch, and goes with one after Sign out. Two wallets fade into each other then, so the wallet dims for a moment. Here it is one picture (a compositing group, with no `NavigationStack` around it), so its cards shouldn't show through. The first screen and home fade their own side of those.

Proposed:

- The title and the slider stay where they were.
- The wallet turns with a finger and takes the light, as on the first screen. A tap on it does nothing: here the slider moves the cards.
- On the drawing the title rolled over into the net worth. As built, the words fade and home's own figures come in with home. So this page knows only where home's wallet is, and home's look, which is still being chosen, can change without a change here.
- A launch that lands on this page fades the launch picture out, as before. Nothing falls.
- With Reduce Motion the cards change place without moving, as in the wallet everywhere else.

This follows Apple's "Onboarding" page: teach through interactivity, and show what people get for what is asked of them.

## The cards stay tucked in on the Connect Gmail page (owner, 30 Dec 2026)

"keep the cards tucked in here", written on a picture of the page in build 21, on its wallet, where three blank cards stood out of it. So the wallet on this page is closed, with only the cards' tops showing: as the first screen leaves it, and as the main page has it. Nothing comes up as the page arrives.

Proposed, for what the slide and "Connected" do now that no card stands:

- The slider pushes the tops the rest of the way in, together, and each card stops once it is in. All are in at 85% of the way, where letting go counts. Let go sooner and they come back up with the knob. It is the move the standing cards made, over 45 points for the card at the back, where it was about 140.
- While Gmail connects, the wallet is shut.
- Connected, the owner's own cards come back up to where the blank ones were tucked, the back one first, each with a light tap. They come no further out.
- Half a second after the last one the words and the slider start to fade, and the main page takes over 0.35 seconds after that (`ConnectWallet.rests`, `ConnectWallet.fades`). The last card is at rest by then. From "Connected" to the main page is about 1.6 seconds with three cards, where it was about 2.7.
- At rest, and with every card up again, it is the main page's closed wallet itself, to the last digit (`ConnectWallet.pose`). So that page takes its place with nothing to tuck in first, and with nothing to round another way.
- With Reduce Motion the cards change place without moving.

The other choice was a wallet that stays still while the knob slides. The sinking tops are kept: they are what the slide does on this page, and they are small. This follows Apple's "Motion" page: "Add motion purposefully, supporting the experience without overshadowing it" and "Aim for brevity and precision in feedback animations". It still departs from that page in one place, as it did before: Apple asks to "let people cancel motion", and from "Connected" the owner waits for the cards and the fade before the main page can be used. It is once for each sign-in, and it is a second shorter than it was.

**A tap on this wallet does nothing** (proposed, 30 Dec 2026), as before. That goes against correction 13, "The wallet responds to touch wherever it is shown: a tap opens it", and the closed wallet here now looks like the one a tap opens on the first screen and on the main page. A sideways drag turns it here as there. It is kept because the owner asked for the cards to stay tucked in here and the page has one thing to do, the slide. The owner has not answered this: a question about it was put to them on 30 Dec 2026 and taken back within a minute, so that they can try the page first. They are told of the difference when the build with this page is on the iPhone. If a tap should open the wallet here too, it is a small change: a tap stands the cards up as on the first screen, and a second tap or the slide tucks them back in.

**The knob rests at the far end** (owner, 30 Dec 2026): "So after sliding to the right, do you think that Gmail, the circle should move to the right, like completely to right?" It does, and did before this was asked. Let go anywhere from 85% of the way and the knob springs on to the end, 5 points inside the track as at the start. It stays there while the track says "Connecting" and "Connected", until the slider fades as the main page arrives. If Gmail doesn't connect it goes back. This is read in the code (`SlideToConfirm`: a let-go that counts calls `confirm`, which moves the knob to the end, and only a phase back at ready moves it away), and the knob is at the end on the Mac's picture of the track saying "Connected" and in the first frame of build 21's hand-over. A let-go just past 85% had not been tried by hand when this was written. Since "The slider closes to a circle with a tick", below, the knob still lands at the far end, and then fades as the track closes round the middle. It no longer stays until the main page arrives.

## The three dots are on the Connect Gmail page too (owner, 30 Dec 2026)

Replaced the same day by "The top right is a Settings button", below: the dots and their menu are a gear that opens Settings. The button's place and glass, what Settings shows from this page, and how the button stays as the main page arrives are as written here.

"show dot doot and settings and sigout here pls", written at the top right of the drawing of the page, where its Sign out button was.

- The button is the main page's three dots, in the same clear glass, at the same place and size (46 by 44, 16 from the edge). The menu is that page's too: Settings, then Sign out, with no line between them, and "Sign out of kaasu?" with "Confirm". It is one view on both pages (`MoreMenu`), so they can't come to differ.
- Sign out now asks first here, as it does on the main page. The button it replaces signed out at once.
- Settings opens as the same full sheet. From this page Gmail's row reads "Not connected" and opens nothing: there is nothing to disconnect yet (`SettingsPage`, `disconnectMail` is nil). Its words end where "Connected" ends in the row above.
- The main page's plus and eye are not on this page: no card is added before Gmail is connected, and no amount is on it to hide.

Proposed:

- The dots stay as the main page arrives, as the wallet and the name do. The main page's glass then starts with only the dots in it. Its eye comes in beside them as the glass grows to take it, and its plus comes in by itself, both with the three numbers. The plus is further from the other glass than the two would need to be to grow out of each other, so it uses Apple's materialize transition, as "Applying Liquid Glass to custom views" asks. At a launch nothing changes: the glass is whole and fades in as one.
- From the slide until the main page is in, the dots open nothing: the page is on its way, and the same dots are on the page it goes to. A sheet or a question opened then would be taken away with the page. The sample takes about a second to connect. The real connection will need a way to stop it.
- They are not dimmed for those few seconds. Apple's guidelines ask that a button that can't be used looks it, and this departs from that: dimming them and lighting them again would be the blink the hand-over is there to avoid.

Seen on the Mac (30 Dec 2026): the button stands still as the main page arrives, the glass grows to take the eye and the plus comes in, with no wobble. For a few frames the eye shows faintly over the button as it slides out from under it.

## The top right is a Settings button (owner, 30 Dec 2026)

"remove signout from dddot ddot dot meny and keep only settings icon", written in the Connect Gmail page's thread, after the drawing of that page with the three dots.

- The three dots and their menu are gone. In their place is one button with a gear (`gearshape`), in the same glass, at the same place and size. A tap opens Settings.
- Sign out is in Settings only, in its group of its own. Settings asks first, with "Sign out of kaasu?" and "Confirm". The pages no longer ask themselves: nothing on them signs out.
- It is so on the main page and on the Connect Gmail page. The owner wrote it about one menu, which was the same on both, and was told that the main page changes too. It is one view on both (`SettingsButton`, which was `MoreMenu`), so they can't come to differ.

It replaces "Settings sits above Sign out in the menu", with its "no line between the two", and the menu in the section above. Earlier the same day the owner asked for a settings icon on this button and took it back while it still held a menu ("lets show settings icon here pls", "wait", "revert to prvious icon").

This follows Apple's "Pull-down buttons" page, which asks for a button where a menu would list only one or two things. It also notes that three dots don't say what they hold. A gear does.

## The slider follows slide to power off (owner, 30 Dec 2026)

"make this slider little bigger pls". Then, with a picture of the iPhone's power-off screen: "follow slide to power off latest ios style. text should simmer", and "size of slideer adn button should be same size as in image".

Measured on that picture, for an iPhone 402 points wide (`SlideToConfirm`):

- **The track** is 336 points by 84, a soft grey: the system's tertiary fill. It was Liquid Glass, 64 tall and up to 375 wide.
- **The knob** is clear glass 74 points across with a light rim, 5 points in from the track's edge. It was a white disc of 56. Gmail's logo is on it in its own colours, 40 points across. Apple's power symbol is 30. Under the glass is the page's own colour, so the knob is darker than the track, as on the picture. Straight on the track it came out lighter, #2A2A2C on #1C1C1F: glass lightens what is under it. The logo lies over the glass.
- **The words** are 20 points and grey, with a band of light crossing them every 2.5 seconds. They are half as bright as the band, as Apple's are: 140 of 250 on the picture. They were two thirds as bright, so the band was hard to see.
- **"slide to connect" sits beside the knob**, as "slide to power off" does: its middle is 31 points past the track's. "Connecting" and "Connected" stay in the middle of the track, which is what the owner asked for ("The slider's words are in the middle of the track", above). The first words have faded out before the others come. Those two are no longer written ("The slider closes to a circle with a tick", below).

Proposed:

- Only the knob is glass. Apple's guidance is not to lay glass on glass, and the track on the picture is a plain fill.
- It keeps one size at every text size, as Apple's does. It used to grow from 64 points to 88.
- The slider tells the page how far the knob is, so the wallet's cards move with it. What is felt is unchanged.
- The knob doesn't have the glass's own answer to a finger. That turned it milky grey, logo and all, and swelled it to the track's height. Under a finger it only grows by 6%, which keeps it inside the track.
- A debug build takes `-knobTint` with a number from 0 to 1, which darkens the glass, and `-knobSwells`, which brings the glass's own answer back, so knobs can be compared in the Simulator. A release build ignores both.

## The slider closes to a circle with a tick (owner, 30 Dec 2026)

"slide to connect should be like this. On sliding to rigth, it should shirk to middle with tick", with a picture of a blue circle holding a white tick. Then, with a film of a "Slide to send" slider by Andrey Rybin (`x.com/rybinandy/status/2138264121757913194`): "Cant we do animations like this?" The film was watched frame by frame at the 21 seconds the owner pointed to.

What the slider does now (`SlideToConfirm`, with its sums and times in `SlideProgress` and `SlideClose`):

- **At rest** it is as it was: the power-off slider, with its shimmering words.
- **The knob leaves blue behind it** as it slides, from the track's end to the knob, faint where it set off and strongest at the knob. The knob sits in the blue's round end. There is none at rest, and it is all there 8% of the way along. Let go before 85% and it shrinks back with the knob.
- **Slid to the end, the track closes.** The knob lands at the far end first, as before. 0.2 seconds after letting go, the track turns blue all over and draws in from both ends to a circle in the middle, 84 points across, as the track is tall. That takes 0.4 seconds. The knob goes to the middle as it closes, and fades on the way (below, 31 Dec 2026). At first the knob was left at the end to fade.
- **The circle holds a spinner while Gmail connects**: the system's own, in white. It comes in as the circle forms.
- **Connected, the tick draws itself** in white, from its short stroke to its long one, in 0.3 seconds as the spinner goes. The success haptic that came with "Connected" comes with it. The tick is Apple's `checkmark` symbol ("Apple's symbols for every icon", above), 34 points.
- **Then the page goes on as before**: the owner's cards come up, the words and the circle fade, and the main page takes over. With three cards the tick is whole for about 0.9 seconds before the fade starts, and with one for 0.45.
- **If Gmail doesn't connect**, the circle opens into the track again and the knob comes back out of it to the start. The line under the slider says why, as before.
- **Nothing is written on the track after the slide.** "Connecting" and "Connected" are gone from the screen. VoiceOver still says both.

This replaces "The knob rests at the far end", above: the knob still goes all the way, and then gives way to the circle.

Proposed:

- **The tick never comes before Gmail is connected.** On the film the slider closes straight to a tick, because sending there takes no time. Here the answer takes about a second, and will take longer once it is real. So the circle waits with a spinner, and the tick is the answer. If connecting ever takes no time, the tick follows the circle at once.
- **The blue is the app's own** (`AccentColor`, Apple's system blue, correction 3), not the picture's, which is a little darker and greyer: 67, 126, 242 against 0, 145, 255. The tick is white, as on the picture.
- **The circle is blue from the moment it forms.** By the end of the slide the whole track is blue behind the knob, so the circle keeps that colour and changes only once more, to the tick. The other choice was a grey circle that turns blue at Connected. That keeps the colour for the news, but the blue would have to drain away as the track closes and come back a second later.
- **Taken from the film:** the blue behind the knob, the track closing from both ends a moment after the knob lands, and the tick drawing itself. Its knob is left at the end to fade. Ours was too at first, and isn't since 31 Dec 2026 (below).
- **Not taken from it:** its knob turns blue and grows a halo under the finger, where ours keeps its clear glass and Gmail's logo in Gmail's own colours. And its circle flashes and throws a ring of light as the next page comes, where ours hands the wallet over with nothing moving.
- **The tick is drawn by uncovering the symbol from its leading side**, not with the system's draw-on effect for symbols (iOS 26). How that effect is switched on couldn't be checked without a Mac, and a thread on Apple's developer forums (802926) reports symbols left undrawn by it. The symbol's stroke runs from left to right all the way, so uncovering it looks the same.
- **The tick is a little taller than the picture's**, which is wide and shallow: it is Apple's symbol, as the owner asked of every icon.
- **The closing has no bounce**, so the circle is never squeezed narrower than it is tall.
- **With Reduce Motion** nothing closes or draws: the slider fades out as a track and comes back as the circle, the tick is there at once, and the same the other way if Gmail doesn't connect. If the work fails while the slider is still fading out, it comes back as the track (31 Dec 2026). As first written it could have come back as the circle with the knob at rest. The sample never answers that fast, so it was never seen.
- **The times** (`SlideClose`). The sample answers 1.2 seconds after letting go. The circle is whole at 0.6, so its spinner is seen for over half a second before the tick. Tests hold these, and that the knob is within 3 points of the end when the track starts to close, even from the furthest let-go that counts.

This follows Apple's "Feedback" page, "When it makes sense, confirm that a significant action or task has completed", and its "Progress indicators" page: "Keep progress indicators moving so people know something is continuing to happen", "Display a progress indicator in a consistent location", and, for a spinner with no words beside it, "Avoid vague terms like loading or authenticating because they seldom add value". And the "Motion" page again: "Aim for brevity and precision in feedback animations".

Where it departs from Apple's guidelines:

- "Connected" is no longer written. Apple asks that feedback doesn't come in one way only. It still comes in three: the tick, the success haptic and VoiceOver's words. And the tick is a shape, not only a colour.
- The work can't be stopped, where Apple writes "When it's feasible, let people halt processing." As before: the sample takes about a second, and the real connection will need a way to stop it.

Not compiled when written. No Mac was used (owner, 30 Dec 2026: "continue everything on cloud sessions"), so the sums and the times are tested, the page's code only parses, and nobody has seen it move on an iPhone. A film of it, drawn from the app's own sizes, springs and times, was made for the owner to judge the motion by.

Compiled on the Mac on 31 Dec 2026 with no fix, and seen on an iPhone 17 Pro Simulator, connecting and failing: the blue, the circle, the spinner and the tick are as written. Two things were seen and left for this page's thread. One is the next section. The other is the Settings button's glass after Disconnect Gmail ("Home lists the latest spends", below).

## The Gmail knob stays inside the track as it closes (proposed, 31 Dec 2026)

Seen on the Mac the first time the slider above ran on a screen: as the track closed, the knob was left at the far end to fade, and for about a tenth of a second Gmail's logo stood outside the track, half faded. The film the owner sent does the same, but its knob is blue on a blue track. Ours is clear glass with Gmail's logo in Gmail's colours, so it showed. It showed again when Gmail didn't connect: the knob came in at the far end, outside the circle, and went back across the opening track on its own spring.

What the slider does now (`SlideToConfirm`, `SlideClose`):

- **The knob goes to the middle as the track closes**, where the circle forms round it. It fades on the way, in 0.15 seconds, and has gone as the spinner starts to come in. It is inside the track in every frame: at the closing end's pace it is 5 points inside that end, as at rest, and in the time its fade takes it is ahead of that end. Which of the two SwiftUI makes of it is for a screen to show (see "Read again" below).
- **If Gmail doesn't connect, the knob comes back out of the circle.** One animation opens the track and sends the knob back, and the knob's own animation is that same one while the track opens, so the knob is 5 points inside the track's leading end all the way to the start. The spinner goes in 0.1 seconds, as it does before a tick.
- **The rest is as it was**: the 0.2 seconds before the track closes, the 0.4 seconds it takes, the spinner and the tick.

The other way was to fade the knob before the track's end reaches it. That end is on the knob 0.02 seconds after it starts to move, so the knob would have to go while it lands, and the landing the owner asked for ("like completely to right?") would hardly be seen.

This follows Apple's "Motion" page, "feedback motion that doesn't make sense can make them feel disoriented": a logo standing outside the control it belongs to is that. Where it departs from the same page, "Strive for realistic feedback motion that follows people's gestures and expectations": for a moment the knob moves back towards the middle, against the slide. It goes with the whole track, which closes from both ends, and it fades as it goes, so it is meant to read as the track closing and not as the knob coming back. That is for a screen to show.

**Read again before any compile, and one fault found (31 Dec 2026, PR 25).** The knob's fade has an animation of its own, put on the knob with `.animation(_:value:)`, which watches whether the track is shut. SwiftUI moves a view where it is drawn, with the animation that reaches it there, whichever modifier outside it asked for the move. Ole Begemann's "When .animation animates more (or less) than it's supposed to" (2022) shows a change of alignment outside such a modifier animated by it, and Apple's talk "Explore SwiftUI animation" (WWDC 2023) says of this modifier that it "works well for leaf components where the entire sub-hierarchy is under your control". The knob's padding and its offset are both outside that modifier, and both are its place. So as first written, when Gmail didn't connect, the knob would have gone back in its fade's 0.15 seconds while the track took 0.4 to open, and stood outside the opening end: by about 45 points a tenth of a second in, by the sums. Now the knob's own animation is the track's while the track opens (`knobGoes`), which is right whichever way SwiftUI splits the move.

Shutting, the same rule may take the knob to the middle in the time its fade takes, and not at the closing end's pace. Both are inside the track, and the knob fades as it goes in both. The film and the pictures for the owner draw it at the closing end's pace: they are drawn again, or replaced by the Mac's own, once a screen shows which it is.

Not compiled when written, and not seen on a screen then: the Mac was stopped (owner, 30 Dec 2026: "continue everything on cloud sessions"), and when the fault was found it could not be reached. The sums are tested: the knob is inside the track at every step of the closing, at either pace, and of the opening. The film for the owner was drawn again with it.

**Compiled and seen since (31 Dec 2026, build 26).** With Xcode it had no error and no warning, and no line of it was changed: the slider, the page and `RootView` in build 26 are as the cloud session wrote them. On the Mac, in the Simulator, Gmail connecting and failing was seen right, and its report says "The logo stays inside the track". The one picture kept is the slider at rest again after Gmail didn't connect, on an iPhone 17 Pro (`build26-gmail-failed.jpg` on `claude/shots-egqr1m`). There is no picture or film of the track closing or opening in this build, so the film for the owner is still the drawn one. After the install the Mac also saw the page right with Reduce Motion, "where the three cards come up one by one without sliding", and Sign out.

Still for a screen to show, on this page:

- Which pace the knob has as the track closes. By the sums it hardly changes what is seen. On a track at its full width the knob has 126 points to go to the middle: in the 0.15 seconds its fade takes it covers about 86 of them at the closing end's pace, and all of them at its own.
- The slider closing on the small iPhone.
- The Settings button's glass after Disconnect Gmail. Its cure was written in the same pull request ("Home lists the latest spends", below) and is in build 26, and the Mac's report says nothing of it.
- All of it on the iPhone itself, where nobody has looked yet.

## Hidden amounts are as big as the numbers (owner, 30 Dec 2026)

"changing start start start  *** change forntt size. Keep the font size same when numbers are hidden. otherwise there is layout shift b/w  *** to numbers".

The font size was the same already, but an asterisk's ink is half as tall as a figure's and hangs from the top of the line. So hidden amounts looked half as big and sat high. They were also narrower, so "due on 12 Jan" and a row's date moved.

- **The amount keeps its own space.** It is laid out whether shown or hidden, so nothing around it can move. While hidden none of its digits is drawn, and VoiceOver says "Hidden".
- **Four stars are drawn over that space** (`PrivateText`, `HiddenStars`), in the amount's own colour. They are the font's own asterisk.

Proposed:

- Each star is 0.70 of a capital's height, with its middle at half that height, and each has the width of a "0". At 0.80 they looked heavy, at 0.60 small.
- They end where the amount's last figure ends. Under Today, This week and This month they are in the middle.
- The eye and the switch in Settings fade figures and stars across in 0.15 seconds, with Reduce Motion too. When the app leaves the front they change at once, so the app switcher's picture can't catch a figure.
- A text that isn't one amount, such as a sentence or one with "≈" or a minus in front, keeps typed asterisks. No page in the app has one now.

## Home lists the latest spends, and the cards' dues while the wallet is open (owner, 30 Dec 2026)

Since 31 Dec 2026 the spends stay under the dues while the wallet is open: "The open wallet's list has the dues and the spends", below. What this section says of one list taking the other's place, and of the cards' rows scrolling under their own title, is as it was built on 30 Dec.

Two of the owner's notes, built together.

"In the home page, when I tap the wallet, it shows the card names, right? Maybe we should show it below the card. Use the space below the card, not in the wallet itself. What do you think? And also the texts are big, so it's kind of pushing out of pushing it to the date region. Maybe we need to fix that?"

"show 5 recetn activity in home page?" The owner was shown a drawing with the wallet closed and open, and chose "Yes, build it": "Five latest spends under the numbers. Opening the wallet keeps the numbers and shows the cards' dues in the list's place. The wallet stands 54 points higher on home."

- **Under the three sums is one list** (`HomeListView`). With the wallet closed it is "Recent activity": the five latest spends from every card, UPI and bank account, the ones the sums add up.
- **While the wallet is open it is "Card dues"**: a row for each card, with its picture, name, last four digits, the day its bill is due and what is due. The three sums stay where they are.
- **Nothing is written on the leather** but காசு. This replaces the rows there ("The open wallet's leather has room", above). A tap on a card's row still puts that card down in the wallet, and another brings it back ("A tap on a card's name tucks it into the wallet", above).
- **The wallet stands higher on home** than on the first screen and the Connect Gmail page: 54 points on an iPhone 17 Pro.
- **Five here, with no "Show more"**, where other lists show three ("Lists show 3 items", above): the owner asked for five, and home has no room to open a longer list.

Proposed:

- The sizes, from the drawing: 26 points from the wallet to the sums, 26 from the sums to the title, the title in Geist Medium 15 in the soft ink, then rows 44 points tall with no lines. In a row: a 30 point circle with the kind's symbol (the card page's, a size smaller), the name in 14, the day in 13 in the soft ink, and the amount in Medium 14 in a column of its own. Only the name is cut short.
- A spend's row opens nothing. Three of the sample's five were paid by UPI, and a UPI spend has no page.
- The wallet goes up only by what the rows need (`HomeList`), and never by more than leaves the open stack of cards 12 points short of its room under the top row. So a larger iPhone lifts it less, 28 points on a Pro Max. With five cards a row goes: four spends, and the cards' rows scroll.
- As many rows as fit whole: five on the owner's iPhone, three on an iPhone with a Home button, where 12 points stay free at the bottom.
- With more cards than rows fit, the cards' rows scroll under their title, and the last in sight fades into the page. That fade is a plain one. It is not the system's scroll edge effect, which Apple means for content under floating controls, and not the card page's blur: this is a short list in the middle of a page that doesn't scroll.
- One list fades out in 0.15 seconds before the other fades in, where it is. Nothing else moves.
- At a launch the wallet is at its place from the first frame, so the splash's wallet flies straight to it. After the Connect Gmail page, home's first frame has the wallet where that page had it, as before. Once that page has gone, the wallet glides up, and the sums and the list come in with it. With Reduce Motion it is there in one step.
- Disconnect Gmail and Sign out go to pages that have the wallet lower. The wallet goes back down first, in 0.3 seconds, and the sums and the list go, so two wallets are never in sight as one page fades into the next.
- Proposed (31 Dec 2026), found by filming both: home can't fade out, because its `NavigationStack` empties the moment it is taken away, and the screen was black for about a tenth of a second. So the next page comes at once, with its wallet where home has just put its own, and only its words and its slider or button fade in. The plus and the eye go first on the way to Connect Gmail, and the whole top row on the way to the first screen. After Sign out from home the first screen's wallet is closed from the start. Left to cure: on Connect Gmail the Settings button's glass forms again, over about a third of a second.
- Written for that on 31 Dec 2026 in a cloud session, and not seen on a screen yet: after home the page changes with no animation (`RootView`), and none reaches Connect Gmail's top row. Apple's page "Applying Liquid Glass to custom views" has glass come in with a transition of its own when it is put in during an animation: its transitions "only affect their content during view hierarchy transitions or animations". Home had the name and the button in the same places a frame before, so the row only has to be there. The same page gives the choice of transition to glass in a `GlassEffectContainer`, which that button isn't in. That may be why `glassEffectTransition(.identity)` changed nothing on the Mac. If the glass still forms, the next to try are that container round the button, and then one button kept by `RootView` for both pages.
- Written in a cloud session on the night of 30 Dec 2026. The logic is tested (`HomeListTests`). The page has not been compiled with Xcode or seen on a screen yet.

## Removing a card stays on its page, from a bin beside Search (owner, 30 Dec 2026)

Two of the owner's notes on build 25, built together.

"When I remove the card, it comes out of the details page. It shouldn't do that. It should move to the next card."

"The remove card button should be on the top of next to the search."

- **The page stays.** Taking a card out no longer goes back to the main page. The card after it in the row comes to the front, with its figures and its activity. The last card of the row has none after it, so the one before it does (`FrontCard.afterRemoving`).
- **The button is in the top bar, beside Search**, and no longer under "No spending yet.". It is there only while a card the owner added is in front. A bank's card can't be taken out.

Proposed:

- **It is a bin**, the system's `trash` symbol, with no words. Apple's toolbar guidance prefers a symbol to a text label, and has the bin for deleting. VoiceOver reads it as "Remove card".
- **It is a piece of glass by itself**, 10 points from Search, as the main page's plus is ("plus should be diff button i mean not group", owner, 30 Dec 2026). So a tap meant for Search can't land on it. Apple allows either: its guidance shows a bin in one group with other buttons, and asks for no more than three groups, which this page now has with the back button.
- **Search stays in the corner.** The bin fades in on its left as a card the owner added comes to the front, a little past half way in a swipe, and fades out as a bank's card does. It is gone while the search is open.
- **It still asks first**: "Remove" and the card's name as a question, with "Its picture is deleted from this iPhone." under it. This is what Apple's guidance on action sheets asks for an intended action that destroys something. The question is tied to the bin, so since iOS 26 it opens right over the bin, with no Cancel button: a tap anywhere else leaves the card in (Apple, WWDC 2025, "Build a UIKit app with the new design").
- **The button under the question reads "Confirm"**, in red, as under "Sign out of kaasu?" ("Signing out is confirmed with "Confirm"", above). It read "Remove card" before. That one was the owner's choice for signing out, and it is carried over here so the app asks in one way. It departs from Apple's guidance in the same way: Apple names the button after what it does.
- **The card that goes** gets a little smaller and fades, in a quarter of a second, and its activity fades with it. The row closes over its place in 0.35 seconds, the next card's figures roll in, its activity comes in from the right as after a swipe, and the page goes to its top.
- **The last card** has none after it, so the row goes back to the card before it, in the same movement.
- **With only that card in the wallet** there is none to move to, so the page goes back as it did before, and the card is taken out as it does. It can't happen yet: the made-up cards are always there, so this is the one path nobody has seen.
- The bin is in the page's own top bar (the next section), in the place it had in the system's.
- With Reduce Motion nothing moves: the page under the bar fades out, changes, and fades in on the next card.
- Written twice on the night of 30 Dec 2026: on the Mac, in the page's own bar, and in a cloud session, in the system's. The Mac's is the one kept, because it had run on a screen. Which card comes next is tested (`FrontCardTests`). Seen in the Simulator on an iPhone 17 Pro, on a card at the end of the row and, in build 26, on one in the middle. Not seen yet: the small iPhone, Reduce Motion.
- **The card that goes is the one the question was about** (31 Dec 2026). In build 26 it was whichever card was in front when Confirm's action ran, and iOS runs that only once the question has closed. So a swipe within about half a second of Confirm took out the added card swiped to, and a swipe to a bank's card took out none. The Mac found it in the Simulator with made-up cards, after the build was on the iPhone. The card is now remembered when the question opens, and after such a swipe the page stays on the card swiped to. The question is no longer on the bin but on a clear place right behind it, which is always there: the bin goes when a bank's card comes to the front, and a question on it went too, before Confirm was heard. It opens where it did.

## A card's page has its own top bar, and blurs into the top (owner, 30 Dec 2026)

The owner on build 25: "When clicking the search, cards are moving up. Maybe we need to add a blur on the top so that the cards moving up is smooth."

Until then the system's bar held Back and Search. On Search it went away and the app's field took its place. The page under them jumped, and the cards went up in the open.

- **The bar is the page's own** (`CardTopBar`), where the system's stood and as tall: 44 points of glass and 10 under it. It is always there, so the page under it never changes its height, and at rest everything is where build 25 has it. The system's bar is hidden on this page.
- **Back is at the left and Search at the right**, each a circle of glass, with the bin left of Search for a card the owner added.
- **On Search, Back's glass stretches into the field**, and the magnifying glass turns into the cross where it stands. The keyboard comes up at once, and the cross puts it down with the rest.
- **It is one movement of 0.4 seconds**: the glass, the cards and figures going up under the bar, and the list coming up. Closing runs it back. From further down the page the cards are out of sight, so the list changes at once, as before.
- **What goes under the bar blurs and dims into it**, as at the bottom of the page and by the same amounts (`SoftEdge`). The band begins at the lower edge of the bar's glass, grows over 62 points, and stays full above that. It is on the cards, the figures, the Activity row, the months' rows, Show more, and the line that says what a search was read as.
- **The cards keep their height as they go**: the space closes from below, they slide up under the bar, and they are gone in the last part of the way, behind the glass.
- With Reduce Motion the cards fade where they are, the two symbols change with a fade, and the glass takes a quarter of a second. With Reduce Transparency the top only dims, as the bottom does.

Where it leaves Apple's ways, and why:

- **The bar isn't the system's.** `AGENTS.md` asks for system components first, and Apple's Toolbars page says "Prefer using standard components in a toolbar." The system's bar can't turn into the field, and swapping it for the field is what made the page jump. Apple's own search field was tried on 30 Dec 2026 and always comes with a pull on the page, which the owner doesn't want ("On a card's page only the rows move", above). Apple on a Back button of one's own: "make sure it still looks the same, behaves as people expect, and matches the rest of your interface". It is the same symbol in the same place, in a circle of glass.
- **The soft edge at the top is the app's own**, and the system's is hidden there. The place is Apple's: "Only use a scroll edge effect when a scroll view is behind floating interface elements", and the bar floats over the page. The look is the bottom's, which the owner asked for, so the two ends of the page match. Apple: "Prefer the automatic scroll edge effect style."
- **The swipes back** are the next section.

Written on the Mac on 30 Dec 2026 and seen in the Simulator on an iPhone 17 Pro: the search opens and closes in one movement, and at rest everything under the bar is where it was. On 31 Dec it was brought together in a cloud session with the search in plain words and the category menu, which were written without it. That mix passes the logic tests and has not been compiled. Not seen yet: the small iPhone, a search from a scrolled page, Reduce Motion, Reduce Transparency.

## Both swipes back work under the page's own bar (proposed, 30 Dec 2026)

With its bar hidden, iOS stops both of its swipes back on a page: the one from the left edge, and iOS 26's from anywhere on the page. A card's page needs both, as every other page has them. Apple's Gestures page: "many apps also offer a shortcut gesture — such as swiping from the side of a window or touchscreen — while continuing to provide the Back button."

- **The page gives them back** (`swipesBack`). A small UIKit part in the page's background finds the navigation it is in. While the page shows, it answers for the two swipes when they ask whether they may begin: yes, when there is a page to go back to.
- **The swipes themselves are the system's.** They follow the finger and finish or return as on any page. Everything else they ask goes on to the system's own answerer.
- **When the page goes**, both are handed back as they were.
- **This leaves the system's ways.** UIKit gives the two swipes to an app (`interactivePopGestureRecognizer`, `interactiveContentPopGestureRecognizer`), but standing in for their answerer isn't something Apple writes down. Only calls that are in UIKit's public list are passed on, and no private name is used. If a later iOS changes how these swipes ask, they could stop working on this page, and the Back button would still go back. So it is looked at again with each new iOS.
- The other way is the system's bar, which is what made the page jump.

Seen in the Simulator on an iPhone 17 Pro with the bar it was written for. Not tried on an iPhone.

## The open wallet's list has the dues and the spends (owner, 31 Dec 2026)

The owner saw the page in the Simulator's pictures, closed and open, and pinned a note on the empty space under the three cards' dues: "reven t activity sgoykd aks ve shown". It is read as "recent activity should also be shown".

- **Open, the list is "Card dues" and then "Recent activity"**, one under the other. Closed, it is "Recent activity" alone, as before.
- **The two don't fit together, so the open wallet's list scrolls.** This is the one thing on home that scrolls, and only while the wallet is open. Nothing is swiped or tapped to see a figure the closed page shows.

Proposed:

- 16 points between the dues and the spends' title, where the list has 26 over it. On the owner's iPhone that leaves the first spend whole under three cards: two whole under two cards, three under one, and only the title under four.
- The list runs to the bottom edge of the screen, under the home indicator, and fades over that last part: a row going out of sight says there is more. With the wallet closed nothing is there, so the closed page is as it was, to the pixel. On an iPhone with a Home button the fade is the 12 points kept free at the bottom.
- Once a row is under the list's top edge, the top fades over 14 points. Without that a row's words would be cut in half under the three sums.
- **Both fades are the app's own, and this departs from Apple's scroll edge effect.** Apple: "Only use a scroll edge effect when a scroll view is behind floating interface elements". Nothing floats here: the sums stand over the list and the screen ends under it. So it is a plain fade, as the cards' rows had before.
- As the wallet opens the spends move down in 0.4 seconds and the dues fade in over them once there is room. As it closes the dues are gone first and the spends come back up. A list that was scrolled goes back to its top first, in a quarter of a second. With Reduce Motion nothing moves: the list fades out, changes and fades in.
- Not looked at: a second layout that would keep all five spends in sight, with the dues as three small columns like the sums. It is a new look, and would go to the owner as a drawing first.
- Written in a cloud session on 31 Dec 2026, and in build 26. Seen in the Simulator on the Mac that day with three, four and five cards and on the small iPhone, where one fault showed: the last spend stopped under the home indicator. A list that ignores the bottom safe area gets no room from iOS, so the list's own bottom margin has the indicator's height in it.
- In builds 26 and 27, at the list's end the top's fade dims the upper half of the title "Recent activity", and as the wallet closes a fading dues row crosses that title for about a tenth of a second.
- **The spends' title keeps its ink at the list's end** (31 Dec 2026, for the build after 27). The list ends with that title at its top edge, and the fade was on whenever the list was away from its top. Now it is on only while a row is under the edge: between the dues and the spends nothing is, so there the top is plain. As the wallet closes, the spends wait a tenth of a second, until the dues have faded. As it opens, the dues come a quarter of a second in, once the title has passed the last of them, where it was 0.15. Written in a cloud session, and seen right on the Mac on 31 Dec 2026 with four and five cards and on the small iPhone.

## A card with nothing to show (owner, 31 Dec 2026)

Three notes of the owner's on a drawing of an added card's page, which has no statement and no spending.

On "No spending yet.": "move this text to center". It was in the middle from side to side already, so the coordinator read it as from top to bottom too.

On "No statement yet": "Either we say no statements" and "letes remove no statemetns yet or show rfresh icon next to it?" The coordinator picked removing it, and told the owner: there is nothing to refresh until Gmail is connected.

- **"No spending yet." stands half way between the Activity row and the bottom of the screen.** So do "Nothing matches." and "Looking…", above the keyboard during a search.
- **A card with no statement has no line about it.** The three sums show a grey "—" each, which says the same.

Proposed:

- The middle is taken down to the screen's bottom edge, or to the keyboard's top, and it follows the keyboard and the cards folding away, frame by frame. The words are only drawn there: in the page they are still where a first row would be, so the page is no taller and doesn't start to scroll.
- The empty due line keeps its height. Without it the sums and the Activity row would go up by a line as that card comes to the front, and the owner asked that they stand still ("On a card's page only the rows move, and the figures roll", above).
- The small moment for this empty space came after: "The coin on an empty card's page", below.
- Written in a cloud session on 31 Dec 2026, and in build 26. Seen in the Simulator on the Mac that day, also on the small iPhone.

## The coin on an empty card's page (owner, 31 Dec 2026)

The owner pinned two notes on the empty space of an added card's page: "add some little delight here pls. think of something" and "when its empty". They saw an 11-second film and a page to try, and chose "Yes, build it".

- **One unspent brass coin.** kaasu means coin, so a coin that is still there says "no spending yet" without a word more. One side has காசு, the other a vel, Murugan's spear: "Coin back should be this", with a picture of a golden one (owner, 31 Dec 2026; it was a kolam before). Its white lines and red stone keep their colours, everything else is the coin's brass, and the shaft is shorter than the picture's so the head can be read at 100 points (proposed, 31 Dec 2026). The back is struck upside down to the front, as on a real coin, so the vel is upright when a toss lands on it.
- **It rolls in once**, from the left edge, curls round, wobbles and lies down over the words: 2.8 seconds. Then it is still. It never loops.
- **A tap tosses it**, and it lands on either side.
- **Tipping the iPhone moves the light on it**, as on the wallet.
- **Light taps in the hand** as it wobbles, fainter as it lies down.
- **Reduce Motion**: it lies there from the start, and a tap fades to its other side.

Proposed:

- It waits until the page has come to rest on the card, so it never rolls during a swipe. Going to another card and back doesn't bring it in again, unless that card was two or more away: its page is made anew then.
- The coin and the words together stand in the middle of the space, so the words are 32 points lower than without it. During a search the coin fades, and the words go to the middle above the keyboard.
- The coin is 100 points wide. Where the space is under 300 points tall, as on the small iPhone, it is smaller, down to 70, and a toss goes less high. Under 150, as with very large text, there is no coin.
- The movement is worked out from the equations of a rolling disc (`RollingDisc`) and not drawn by hand. The wobble that gets faster as the coin lies down comes out of them.
- VoiceOver doesn't meet the coin: the words say it all, and a toss does nothing.
- Apple's Motion page asks for brief movement that people can do without. This is on a page seen until the first spend arrives, and it plays once.
- Looked at and left: a blank receipt that feeds out of a slot. The owner had turned down a receipt for home.
- For reference: Revolut Business's coin on black, and the coin to insert in (Not Boring)'s apps, both on Mobbin.
- Written in a cloud session on 31 Dec 2026. Its Metal code was run there as C++, and drew the same coin as the film. In build 26: it compiled with Xcode as written, and was seen in the Simulator on the Mac that day, also on the small iPhone and with Reduce Motion. One thing was small and left: the coin starts while the page is still sliding in, so it is cut at the page's left edge for a moment.
