# YoMama scan-to-listing tools

```
scanner (PaperStream profile "YoMama Cards")
   -> E:\Scans\Claude Scans
   -> Scan Agent on the PC (pair, SKUs, upload the scans exactly as saved, leave them in place)
   -> yomama-photos: <YYYY-MM-DD>/<SKU>_1.jpg, _2.jpg  +  inbox/<batch>.json
   -> hourly Claude check: identify, price, build CSV, run build checks
   -> CSV in the project thread -> Seller Hub > Reports > Upload (one file)
```

| Folder | Runs on | What |
|---|---|---|
| `scan-agent/` | Christian's PC | background program + `setup.cmd` |
| `listing/check_listing_csv.py` | Claude | every build check from `ebay-build-checks.md`, fails the build |
| `listing/zoom_crops.py` | Claude | enlarged crops of the collector line, artist line and corner |
| `AUTO_BUILD.md` | Claude | the steps the hourly check follows |

## 1. Scanner profile (do once on each scanner)

Open **PaperStream Capture**, make a new profile named **YoMama Cards** (copy an
existing color profile), and set these. Menu names can differ a little between
PaperStream versions; the setting is what matters.

| Setting | fi-8170 | fi-800R | Why |
|---|---|---|---|
| Image type | Color | Color | |
| Resolution | 600 dpi | 600 dpi | small print (artist, set code, 1st Ed stamp) stays readable |
| Paper source | ADF / Feeder (Duplex) | Duplex (U-turn), or Return path for thick/sleeved cards | front then back, every time |
| Paper size | Automatic Detection **with Overscan / a crop margin on**, or a fixed size bigger than the card (e.g. A6) | same | keeps every card edge in the photo; a tight auto crop can shave the edges you need to judge condition |
| Blank page skip | **OFF** | **OFF** | a skipped blank back would shift every pair after it |
| Rotation | 0 / None (not Automatic) | 0 / None | automatic rotation reads card art badly; feed cards the same way up |
| Multifeed detection | On if the cards aren't sleeved; Off if it stops on every sleeved card | same | a double feed is caught by the agent's odd-count check anyway |
| File format | JPEG, high quality / low compression | JPEG, high quality | |
| Save to | `E:\Scans\Claude Scans` | `E:\Scans\Claude Scans` | |
| File name | prefix `fi8170_` + 4-digit counter, counter never resets | prefix `fi800_` + 4-digit counter | the prefix keeps each scanner's stack separate; the counter keeps scan order |

Assign the profile to the scanner's front button so one press scans the stack.

## 2. Scan Agent (do once)

1. Download the `scan-agent` folder (the zip Claude sends) and unzip it to
   `Documents\YoMama Scan Agent`.
2. Make a GitHub key: github.com > Settings > Developer settings >
   Fine-grained tokens > Generate. Repository access: **Only select
   repositories > yomama-photos**. Permissions: **Contents: Read and write**.
   Expiration: 1 year. Copy it.
3. Double-click `setup.cmd`, paste the key when asked. It installs what it
   needs, saves the key in Windows Credential Manager, and starts the agent
   every time you sign in.

### Using it

* Scan as usual. About 90 seconds after the last page, the photos go up
  exactly as the scanner saved them (no trimming or straightening). The scans
  **stay in the scan folder** so you can look at them while listing; move
  them to `do not scan` yourself whenever you like. The agent remembers what
  it uploaded (`uploaded.json`), so nothing goes up twice, and writes
  `Scan Agent batches\<batch>.txt` listing which scan became which SKU.
* Don't copy old, already-listed scans back into the top of the scan folder
  under a new name: anything with a name the agent hasn't seen is uploaded
  as a new batch.
* `config.json`: `"auto_crop": true` brings back the agent's own trim and
  straighten; `"move_after_upload": true` brings back moving scans to
  `do not scan\<batch>`.
* **Notes for a batch:** drop any `.txt` file in the scan folder before or
  while scanning, e.g. `notes.txt` with "all lightly played" or "Charizard
  $40". It travels with the batch.
* **Fronts only:** add a file named `fronts only.txt`; each scan becomes one
  item with front + banner.
* **Problems:** an odd number of scans or a blank front stops that stack and
  writes `SCAN AGENT - CHECK THIS.txt` in the scan folder. Nothing is
  uploaded until it's fixed; then it carries on by itself.
* `stop-agent.cmd` / `start-agent.cmd` pause and restart it (auto-start is a scheduled task, or a Startup-folder shortcut when Windows refuses the task);
  `uninstall.cmd` removes it. Its diary is `scan_agent.log`.
* Update: double-click `update.cmd`. It fetches the newest agent, keeps your
  settings and key, and restarts it.
* Test without uploading: `py -3 scan_agent.py --dry-run C:\temp\test`.

## 3. Listings

Claude checks `inbox/` in the photo repo every hour and builds the listings
for any new batch (see `AUTO_BUILD.md`). The CSV and summary arrive in the
project thread; upload only the `_ALL_` file.
