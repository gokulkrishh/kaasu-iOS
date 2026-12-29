# kaasu

A simple, read-only iOS money tracker for one user in India. Planning stage: no app code yet.

Before you design or build anything, read `docs/decisions.md` and `docs/dos-and-donts.md`. If a change goes against an entry marked **[You]**, ask the owner first. When a decision changes, update those files in the same commit.

## Rules that matter most

- Never send the owner's financial data to a cloud AI, and never add one to the app.
- Never open the live database, the owner's inbox or their INDmoney account with AI tools. Use made-up data.
- Never commit real emails, statements, account details, amounts or secret keys. Test samples must have every name, number and amount changed.
- The app is read-only: build no payment, transfer or order feature.
- Create the PlanetScale database in Mumbai (`ap-south`). Its region cannot be changed later.
- Keep it simple: one page, no budgets.
