# Hourly auto build (what Claude does on each check)

1. `git fetch origin main` in a clone of yomama-photos; list `inbox/*.json`
   (not `inbox/done/`). None: stop quietly, no message.
2. For each batch, oldest first, read the manifest:
   * `items[].sku` and `items[].photos` are final. The photos are already
     uploaded under `<date_folder>/<SKU>_1.jpg` / `_2.jpg`. Don't renumber
     or re-upload.
   * `mode: fronts_only` means PicURL = front|banner.
   * `notes` are Christian's own notes for the batch (condition overrides,
     prices). Apply them for this batch only.
   * `flags` such as "blank side" or "straightened" go in the check list.
3. Orientation check (photos are uploaded exactly as scanned: since
   2026-12-02 the agent no longer trims or straightens, so expect some
   scanner background and a slight tilt; never crop them. The scanner can't
   tell up from down): look at every front and back. Any photo upside down or
   sideways (a horizontal card should stay landscape) gets
   `python tools/listing/fix_orientation.py <90|180|270> <files>` and is
   committed back to main under the same name before building. Also make sure
   the batch isn't a rescan of an already-listed batch (compare a few photos
   with the previous date folders); if it is, move the manifest to
   `inbox/skipped/` and tell Christian.
4. Follow the project instructions and the `ebay-scheduled-listings` skill
   exactly as for a hand-sent batch (inspection checklists, pricing, groups
   of 10, file names, summary), except the photo push step. Before
   identifying each card, run
   `python tools/listing/zoom_crops.py <tmp> --manifest inbox/<batch>.json`
   and read the enlarged crops, not only the full scan.
   ScheduleTime is 7 days after the CSV is built, rounded up to the next
   full hour, in GMT (standing rule since 2026-12-24; it was 48 hours).
   Description (Christian, 2026-12-29): the bold summary line says what the
   item is (title details, number, set, maker, year, language) and nothing
   about condition: no tier, grade or flaw. Condition goes only in
   ConditionID / Card Condition, and in the summary table for Christian.
5. Run `python tools/listing/check_listing_csv.py <group CSVs> <ALL CSV> --check-urls`.
   It must exit 0. Fix every FAIL; justify every BLANK line in the check list.
6. Save the CSVs and summary under `/mnt/project-files/listings/`, post them
   in the "Automate scanner-to-listing pipeline" thread with the go-live time
   in Eastern time.
7. `git mv inbox/<batch>.json inbox/done/` and push to main, so the batch is
   never built twice. If a batch can't be finished in one run, leave the
   manifest in `inbox/` and say what's left.
