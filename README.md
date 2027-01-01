# PnL Enforcer (Beta) — Schwab & Webull Edition

An external, real-time PnL circuit breaker and discipline enforcer for **Charles Schwab (Thinkorswim)** and **Webull** traders on Windows 10/11.

*Built by a trader who needed it. PnL Enforcer runs outside your trading platform and holds you to the limits you set with a clear head — especially on the days you'd rather it didn't.*

## Screenshots

### Pre-Flight & Risk Rulebook
![Pre-Flight & Risk Rulebook](docs/screenshots/preflight-rulebook.png)

### Always-On-Top Floating HUD (Armed & In-Trade)
![Always-On-Top Floating HUD](docs/screenshots/live-hud-states.png)

### Plain-English Flight Plan Preview
![Plain-English Flight Plan Preview](docs/screenshots/flight-plan-preview.png)

### $25,000 Demo Simulator Sandbox (No API Keys Needed)
![Demo Simulator Sandbox](docs/screenshots/demo-simulator.png)

---

## 🧪 Try It in 10 Seconds (No API Keys Needed Yet)
Waiting on Schwab or Webull API approval, or want to see how every guardrail behaves before connecting a live account?
1. **Download & Unzip:** Click the green **`<> Code`** button at the top of this GitHub page -> **`Download ZIP`**, then right-click the downloaded `.zip` file and choose **`Extract All...`** to unzip the folder *(do **not** run directly from inside an unextracted ZIP preview)*.
2. **Launch:** Open the unzipped folder and double-click **`Launch_Enforcer.bat`** to open the Pre-Flight Rulebook.
3. Click the broker selector in the top-left bar and select **`🧪 DEMO (SIMULATOR)`**.
4. Click **`🧪 Launch & Pad`** (or **`LAUNCH DEMO SIMULATOR >>`**) to open the live HUD alongside the interactive **`$25,000` Paper Simulator Controls** — where you can open simulated positions (`+100 NVDA`, `-100 TSLA`, `+2 SPY Calls`), nudge PnL, and rehearse Single-Trade Stops, Daily & Weekly Stops, Profit Ratchets, Tilt Streaks, Session Pacing, and LULD Halts with **zero real orders** and **Windows OS locks disabled** (`100%` isolated from your live account baselines).

---

## ⚠️ IMPORTANT BETA DISCLAIMER & ASSUMPTION OF RISK
This software is **experimental beta software** provided strictly **"AS IS"** without warranty of any kind (see [`LICENSE.txt`](LICENSE.txt)). By installing, configuring, or running this software, you agree that you assume **100% sole responsibility** for your trading account, order executions, and risk management, and agree to indemnify and hold harmless the authors from any trading losses or claims.
* **Not Financial Advice & No Guarantee of Loss Prevention:** This tool is a self-directed client-side mechanical utility, not a registered investment advisor, broker-dealer, or broker-side account block. **It does NOT and CANNOT guarantee that losses will be limited to your configured thresholds.** API outages, network latency, rate limits, rejected orders, illiquid spreads, market gaps, or trading halts can cause actual losses to significantly exceed your configured limits.
* **No Broker Affiliation:** This project is an independent tool and is **not** affiliated with, endorsed by, or sponsored by Charles Schwab, Thinkorswim, or Webull.
* **Test Safely First (`Alarms Only`):** On your first live day, toggle **`Alarms Only`** ON in the bottom launch bar next to **`🚀 SAVE & LAUNCH ENFORCER >>`** to verify live PnL tracking and warning sirens passively before testing live Auto-Flatten with **1 share**.
* **Equities vs. Options:**
  * **Equities (Stocks):** Tracked in real-time for HUD display, warning sirens, **and** automated Market (`9:30 AM – 4:00 PM ET`) / Extended-Hours (`GTC_EXT`) Limit liquidation across stops, Post-Breach Force-Flatten, `Done Today`, and `HOLD 2s: FLATTEN`.
  * **Options Contracts (Siren-Only by Default; Optional Experimental BETA Auto-Flatten):** Tracked in real-time (`100x` multiplier via Mark/Last price) for **HUD Display and Warning Sirens by default** (`Include Options in Auto-Flatten (BETA)` is **OFF** by default).
    * **Default Mode (Siren-Only):** By default, Enforcer never submits orders on Option contracts. If a stop, `Done Today`, or `HOLD 2s: FLATTEN` fires while you hold open options, equities flatten first while an explicit manual-options warning/siren alerts you to close your options manually (and defers any OS Lock or App Kill until flat).
    * **Opt-In `Include Options in Auto-Flatten (BETA — RTH Market Orders)` Toggle (Card 2):** Traders who want automated option liquidation during Regular Trading Hours (`9:30 AM – 4:00 PM ET`) can check **`└─ Include Options in Auto-Flatten (BETA — RTH Market Orders)`** inside Card 2 and accept the mandatory **BETA Options Auto-Flatten Risk Waiver** (recorded in `enforcer_log.txt` and `enforcer_config.json` with a SHA-256 audit hash). When armed during RTH (`9:30 AM – 4:00 PM ET`), Enforcer cancels working orders and submits single-leg RTH **MARKET** orders (`BUY_TO_CLOSE` on short legs first to prevent naked-short margin rejections, followed by `SELL_TO_CLOSE` on long legs). **⚠️ EXTREME SLIPPAGE & SPREAD WARNING:** Option Market orders have no price protection and fill at whatever Bid/Ask liquidity exists at that millisecond; wide bid-ask spreads, illiquid strikes, or fast gamma moves can cause actual realized losses to **substantially exceed** your configured stop threshold. Multi-leg spreads/condors are liquidated leg-by-leg as individual Market orders. Options cannot be auto-flattened outside `9:30 AM – 4:00 PM ET` (the manual siren sounds instead).

---

## Step 1: Get Your Broker API Credentials (Schwab OR Webull)
Your API credentials and tokens stay `100%` local on your computer inside `C:\Users\<YourUsername>\.pnl_enforcer\` (`enforcer_config.json`, `schwab_token.json`, `enforcer_daily_ledger.json`, and `logs\`). Never share your Client ID / App Key or Secret with anyone.

### Option A: If Your Broker is Charles Schwab (Thinkorswim)
1. Go to [developer.schwab.com](https://developer.schwab.com/) and register a free **Individual Developer** account.
   * *(Note: Your regular Schwab/Thinkorswim brokerage login does not log into the Developer Portal—click **Register** on `developer.schwab.com` to create a separate free developer login first. You will link your brokerage account later during the browser login step.)*
2. Once logged into the Developer Portal, go to **Dashboard -> Apps -> Create App**:
   * **API Product:** Select `Accounts and Trading Production`
   * **Order Limit:** Enter `120` *(the maximum calls per minute allowed for Individual Developers)*
   * **App Name:** `PnL Enforcer` (or any name)
   * **Callback URL:** `https://127.0.0.1` *(Must match this exact URL—use `https` and do **not** add a trailing `/` slash at the end)*
3. Wait for your app status to change from *Approved - Pending* to **`Ready for Use`** (typically takes 2–5 business days).
4. Once `Ready for Use`, click **View Details** on your app and copy your **`Client ID`** and **`Client Secret`**.

### Option B: If Your Broker is Webull (Webull US)
1. Go to [webull.com/developer/center](https://www.webull.com/developer/center), switch the top-left environment toggle to **`live`** *(not `paperTrade`)*, and confirm your **API Application** is approved (typically approved in 1–2 business days).
2. **IP Whitelist:** Leave the IP Whitelist **blank / unrestricted** if you are on a residential or dynamic home ISP (otherwise your changing home IP will trigger `HTTP 403` rejections).
3. Under **`Access Credentials -> API Keys`**, generate your **`App Key`** and **`App Secret`** with these scopes checked:
   * **`Trading`** *(Required for PnL Enforcer account monitoring & automated flatten orders)*.
   * **`Market Data`** *(Optional for PnL Enforcer Extended-Hours live bid/ask snapshots; **Recommended** if you also use linked **PnL Journal** 1m execution charts via `Use PnL Enforcer Credentials`)*.
4. *(Optional — Free Live Quotes)*: Under **`Overview -> Advanced Quotes -> Market Data`** (`?mode=openApi`), claim the free **`Nasdaq Basic Non-Display`** pass. *(Note: Webull Desktop/Mobile app quotes are separate from OpenAPI entitlements, paid `OPRA`/`TotalView` feeds are unnecessary, and the free `Nasdaq Basic Non-Display` pass renews free annually.)*
5. Paste your **`App Key`** and **`App Secret`** into Enforcer's **Webull API Setup Wizard** and click **`✓ Verify Connection`** to confirm Live connectivity, Trading scope, and Quote entitlement before saving (approve Mobile App / SMS 2FA on first connect if prompted).
6. *(Note for Webull Canada Users)*: Direct self-serve Retail OpenAPI keys (`App Key` / `App Secret`) are currently only offered by **Webull US** (*Webull Financial LLC*). **Webull Canada** (*Webull Securities (Canada) Limited*) does not currently issue direct individual OpenAPI keys and only supports third-party OAuth aggregators (such as SnapTrade), which are not natively supported out of the box due to aggregator refresh/caching latency.

---

## Step 2: Launch the App (Automatic One-Click Setup)
1. **Download, Unzip & Double-Click `Launch_Enforcer.bat`:**
   * **Download & Unzip First:** If you haven't already downloaded the folder, click the green **`<> Code`** button at the top of this GitHub page -> **`Download ZIP`**, then right-click the downloaded `.zip` file and select **`Extract All...`** to unzip it *(do **not** run directly from inside an unextracted ZIP preview)*.
   * **Launch:** Open the unzipped folder and double-click **`Launch_Enforcer.bat`**.
   * *(Windows SmartScreen Note: Because `.bat` scripts downloaded from the internet are unsigned, Windows 10/11 may show a blue **"Windows protected your PC"** prompt the first time you run it. Click **`More info`** -> **`Run anyway`**.)*
2. **Automatic Python & Library Setup:**
   * If Python is not already installed on your PC, `Launch_Enforcer.bat` will prompt (`[Y/n]`) to install **Python 3.12** automatically via Windows `winget` and configure your system `PATH` (click **Yes** if a Windows permission prompt appears).
   * It will then install the required broker & UI libraries (`schwab-py`, `webull-openapi-python-sdk`, `pillow`, and pinned dependencies) and launch the Pre-Flight Setup Wizard.
3. Accept the **Beta Liability Waiver**, select your broker (**Schwab**, **Webull**, or **Demo Simulator**), and paste your **Schwab `Client ID` & `Client Secret`** (or **Webull `App Key` & `App Secret`**) into the first-time setup prompt (or click the top-left broker selector anytime and choose **`🔑 API Keys & Renew 7-Day Token...`** / **`🔑 Configure Webull API Keys...`**).
4. **Schwab Browser Login Step (First Time & Every 7 Days):**
   * When connecting **Schwab**, your browser will open to the official Charles Schwab login page:
     1. **Log in** to Charles Schwab with your regular brokerage credentials.
     2. Scroll down, check the box to approve, click **`Continue`**, then click **`Accept`**.
     3. If you have more than one account, check the box for the account you **Day Trade** in, then click **`Continue`**.
     4. Click **`Done`** — your browser will redirect to a blank **`This site can't be reached (127.0.0.1)`** page (**100% normal!**).
     5. Copy the **entire URL** from your browser's address bar (starting with `https://127.0.0.1/?code=...`), click **`📋 Paste from Clipboard`** (or press `Ctrl+V` in the URL box) inside the **Schwab 7-Day Security Login** popup window, then click **`Complete Schwab Login >>`**.
   * *(Note: Schwab security tokens last 7 days. You don't need to track this yourself — the app displays your remaining token days in Card 3, **automatically walks you through this renewal early at startup** whenever `< 14 hours` remain so it never expires mid-session, and lets you renew it manually anytime by clicking **`Token: X.Xd ↻`** in Card 3 or **`🔑 API Keys & Renew 7-Day Token...`** in the top-left broker menu.)*
5. Choose which sub-account you want to monitor from the account selector in the top-left bar (and optionally save custom day-type rulebooks like `Fed Day` or `Small Size` under **`Preset: ... ▾`** or mask account labels via **`Privacy`**).
6. **⏰ Launch Before Your First Trade of the Day:** As recommended best practice, launch the app **before taking your first trade of the day** (or before **9:30 AM ET** if trading Regular Hours) so it can snapshot your clean starting account equity baseline (`$0.00` Daily PnL) upfront — once captured, **that baseline is automatically saved for the rest of the day** across restarts without resetting to zero. If you launch mid-session after already trading today, PnL Enforcer automatically reconstructs your start-of-day baseline, realized PnL, `W/L` count, and profit-ratchet high-water mark from today's Schwab/Webull fills (or **fails closed** and prompts for explicit confirmation if broker history is incomplete).

---

## Step 3: Quick Guide to Pre-Flight Settings & the Live HUD
* **Card 1 — Trade & Tilt Stops (`Intraday Penalty Box`):**
  * **Single-Trade Stop (`Open PnL`):** Flattens open tracked equity shares (and RTH option contracts if **BETA Options Auto-Flatten** in Card 2 is armed) if an active trade wave—including partial scale-out losses plus remaining Open PnL—goes against you by your configured dollar limit, with an optional **Penalty Box OS Lock Cooldown** (enforced even on fast manual dumps past `-Open Max Loss`).
  * **Consecutive Loss Cooldown (`Tilt Streak Stop`):** If you close **`X` consecutive losing trades** (each at or beyond your **`Min Loss ($)`** filter in **`⚙ Filter`**, e.g. `-$25`) within **`Y` minutes**, Enforcer cancels working orders, confirms flat, and triggers the **Penalty Box OS Lock Cooldown** so you step away from the mouse instead of revenge-trading. While an active streak is underway (`1/X` or higher), cooldown settings automatically lock (`🔒 Locks on active streak`) until the rolling window expires or you close a qualifying win (`>= +Win Reset $`).
  * **`Pacing: OFF ▸` (Session Pacing):** Optional **Allowed Trading Window (ET)** and **Max Trades Per Day** cap—keeps you from overtrading the chop or trading outside your A+ hours (enforced via daytrade auto-flatten with zero Windows OS lock).
* **Card 2 — Daily Stop Actions (`Max Loss & Profit Lock`):**
  * Controls what happens when Net PnL hits your active Daily Stop in Card 4 or Card 5: **Auto-Flatten Equities**, optional **`└─ Include Options in Auto-Flatten (BETA — RTH Market Orders)`**, **Kill Thinkorswim / Webull Desktop** (only after the Triple / 15-Second Flat Check confirms `0` open tracked positions), and **Lock Windows OS** (preceded by a multi-monitor Penalty Box briefing card showing exact status).
  * **`Weekly: OFF ▸` (Rolling Weekly Loss Limit):** Optional Monday `00:00 ET` rolling weekly cap (`Net From $0` or `Trail Weekly Peak`), one-time **`📥 Backfill Past Logs...`** historical importer, and optional **`🔒 Lock Weekly Limit Until Monday`** commitment.
  * **Post-Breach Force-Flatten:** After a Daily or Weekly Stop breach (when Auto-Flatten is ON and Alarms Only is OFF), the HUD enters crimson **`🚨 DAILY / WEEKLY STOP BREACHED — NEW POSITIONS WILL BE FORCE-FLATTENED`** mode so impulse revenge trades opened later are closed automatically (with a `3s` / `10s` **Quit Check** if you try to close the app mid-lockout).
  * **Smart LULD Trading Halt Handling:** If a stock enters a trading halt with **no** risk rule breached, Enforcer posts a calm status notice with `0` orders sent. If a stop breaches *during* a halt, Enforcer keeps your exit order queued at the broker (preserving time priority) and pauses App Kill / Windows OS Lock until `100%` flat is triple-confirmed.
* **Card 3 — Today's Session, Discipline Locks & Baseline:**
  * **`🔒 Done Today` (Walk Away Green):** Voluntarily lock in a green session (or call a choppy morning early). Cancels working daytrade orders, flattens open tracked equities right now (even if `Alarms Only` is ON; options only if Options Auto-Flatten is armed during `9:30–4:00 ET`), and auto-flattens impulse re-entries until `00:00 Midnight ET` (with a 5-second cooling-off check if you try to unlock early).
  * **`🔒 Commit Today` (Freeze Your Rulebook):** Optional one-way commitment until `00:00 Midnight ET`—locks your stops, ratchets, presets, pacing, `Alarms Only`, `Re-Zero`, and broker/account switching on disk (even across restarts) so mid-session tilt can't move the goalposts. Pair with **`🔒 Done Today`** when you want zero option to unlock early.
  * **`Trade API` Permission Check:** 1-click point-in-time check in Card 3 (`✓ Verified`, `✗ Blocked`, or `Unconfirmed` during broker rate-limits/timeouts) to confirm your API credentials have live order-routing permission before the bell.
  * **`Positions (N)` Swing Filter & `↺ Re-Zero Baseline`:** Pre-session/overnight swing and long-term holdings default to **`[ ✓ Ignore (Swing) ]`** on launch (`$0.00` daytrade PnL impact and never touched by flatten sweeps, while intraday positions opened today remain tracked; switch any ticker to **`[ Track (Daytrade) ]`** anytime when flat). Use **`↺ Re-Zero Baseline`** after a cash transfer or for a planned fresh afternoon anchor (tamper-locked during open trades, active tilt streaks, or committed sessions).
  * **`Early Alerts: OFF ▸` (`Pre-Stop Early Alerts`):** Optional advisory **Ping**, **Voice**, or **Both** heads-up cues as you approach Tilt Cooldown, Session Pacing, Open PnL Stop, Daily / Ratchet Stop, or Weekly Loss Limit—complete with custom callouts (Privacy-safe auto-masking), live previews, and anytime editability with zero orders sent.
  * **`⚙ Preferences & Audio...`, Master Volume & Mobile Push:** Configure 9:30 AM / 4:00 PM ratchet resets, **`0%–100%` Master Alarm Volume** (`75%` default), **`Mute All Sounds & Voice Callouts`** (`🔇`), Windows OneCore/SAPI voice callouts with **`🔊 Test`** previews, optional **1-Way Mobile Push Alerts** (`ntfy` / `Pushover` with **`Privacy Push Text`**), poll interval, optional **`Start Automatically with Windows`** (`OFF` by default), **Release Channel** (`Stable` vs `Experimental Beta`), and **`✦ Quick Tour`** (`Spotlight New Controls`).
* **Cards 4 & 5 — Extended Hours vs. Regular Hours (`9:30 AM – 4:00 PM ET`) Rulebooks:**
  * Syncs automatically to **US Eastern Time (New York)** regardless of your PC's local timezone (Market orders in RTH `9:30–4:00 ET`; marketable `GTC_EXT` Limit orders in Pre-Market / After-Hours), ratcheting your Daily Stop upward through Tiers 2, 3, and 4 as realized profit grows.
  * **`Fence Pre-Market → 9:30 AM` (Optional Card 4 Lock):** Opt-in toggle that contains a Pre-Market Daily Stop breach until the opening bell—auto-flattening equities, locking Card 4 & Re-Zero (while keeping Card 5 Regular Hours editable), sweeping resting unfilled orders at `9:30 AM ET`, and lifting cleanly under a wider RTH limit.
  * **Live `FLIGHT PLAN` Summary Strip:** Right above the bottom launch bar, a plain-English readout updates live as you adjust limits — hover or click **`ⓘ Full plan`** to view the complete two-column breakdown of warnings, active stops, options handling, profit lock floor math, and 9:30 AM transitions before launching.
* **Live HUD Controls & Multi-Monitor Ergonomics:**
  * **`🚨 HOLD 2s: FLATTEN` (Manual 2-Second Bailout):** Press and hold for 2.0 full seconds on the HUD anytime to cancel working daytrade orders and flatten tracked equities immediately (plus RTH options if armed; alerts you if unarmed options remain open)—even if `Alarms Only` is ON. Releasing early cancels cleanly.
  * **11 Customizable Metrics (`📊 HUD Columns`):** Toggle and reorder `REALIZED PnL`, `OPEN PnL`, `NET PnL`, `DAILY STOP`, `$ TO STOP`, `SESSION HIGH`, `SESSION LOW`, `FROM HIGH`, `TRADES (W/L)`, `LOSS STREAK`, and `WEEKLY PnL` (or switch between **Standard 5-Col** and **Compact 3-Col** layouts).
  * **Multi-Monitor Memory & Non-Modal Settings:** Drag both the **HUD** and the **Pre-Flight / Settings** window anywhere across your monitors—both remember their positions across restarts, and the HUD stays draggable and interactive even while Settings is open.

---

## Step 4: Report Bugs, Share Safe Logs & Roll Back Updates (`🐞 Report Bug` & `📜 Logs ▾`)
Real session logs from fellow traders are what make edge-case fixes fast and rock-solid:
* **Built-In Bug Report (`🐞 Report Bug`) & Safe Logs (`📜 Logs ▾`):** Submit a bug report in one click or enable **`Auto-Share Daily Safe Logs`** (`OFF` by default). Every shared log automatically scrubs total account balances (`$[REDACTED]`), Windows/external drive paths (`~` / `<APP_DIR>`), account digits (`[Acct-1]`), and full order IDs while preserving traded symbols, share/contract sizes, fill prices, timestamps, relative PnL ticks, guardrail events, and a pseudonymous 6-char Tester ID—with a **`🔍 Preview Safe Log`** button so you can inspect every line first. Your local `~/.pnl_enforcer/enforcer_daily_ledger.json` and API credentials are never attached to uploads, and Enforcer makes zero background version-counting pings.
* **1-Click Version Rollback (`📜 Logs ▾ -> ↺ Revert to Previous Version...`):** Every update automatically backs up your prior working `enforcer.py` and `CHANGELOG.md` as `.prev`. If a new build ever acts up, click **`↺ Revert to Previous Version...`** (available when flat with no active session/weekly lock or streak; restores code files while keeping your `~/.pnl_enforcer/enforcer_config.json` settings, ledger, tokens, and session baselines intact—and automatically restores files to legacy `~/` if reverting via the built-in rollback button to an older pre-`~/.pnl_enforcer/` release; manual file downgrades leave your data safely preserved inside `~/.pnl_enforcer/`).

---

## Support Free Development

PnL Enforcer is 100% free, local-first, and open source — with zero subscriptions, ads, or remote tracking badges. If it helps protect your account and you'd like to support continued development:

* **Buy Me a Coffee:** https://buymeacoffee.com/dbcodez
* **Also Check Out PnL Journal:** If you enjoy PnL Enforcer, check out my other free, local-first trading project — **PnL Journal**: https://github.com/DBCodez/pnl-journal

---

## License, Disclaimer & Trademark Notice

* **License:** Source code is licensed under the [MIT License](LICENSE.txt) (`SPDX-License-Identifier: MIT`).
* **Disclaimer:** Please review [LICENSE.txt](LICENSE.txt) (and the Beta Disclaimer above) regarding non-financial/non-tax advice, no guarantee of loss prevention, and independent non-affiliation with Charles Schwab, Thinkorswim, or Webull.
* **Trademark Notice:** This license does not grant permission to use the **PnL Enforcer™** or **PnL Journal™** project names, logos, or branding for endorsement or redistribution of modified versions. Public forks or redistributed modified builds should use a distinct name and update the updater repository URLs in `enforcer.py` and `Launch_Enforcer.bat` so their users do not receive upstream OTA updates; factual attribution to this repository is always welcome.
