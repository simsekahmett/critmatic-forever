# Changelog

## 1.2.0

- Other players' crits on your target no longer show as yours. Every hit on the target now uses up the cast it belongs to, crit or not, so a cast cannot wait for someone else's crit. A miss or resist uses it up too.
- Auto Attack: a crit counts only when one of your weapons is due, from its swing speed. A crit between your swings is someone else's.
- Damage over time and channels: a crit counts only when your next tick is due.
- Thorns and other reactive auras count only right after you are hit, not for every nature crit on your target.

## 1.1.1

- First release on CurseForge. Same addon as 1.1.0.

## 1.1.0

- Personal best records are off. The client never gives the hit number as a plain integer, so nothing is saved.
- Every crit is shown as it lands, from UNIT_COMBAT. Ticks and heal over time are shown only when they crit.
- Automatic sharing to party, guild, and raid is off, and its settings are hidden. The client refuses to send a line that holds the hidden amount.
- A crit on your target is only yours when it matches your own cast on that target, one of your damage over time spells on it, or your own auto attack. Party members' crits no longer show as your Auto Attack.
- A late damage over time or bleed tick is matched to your spell on the target instead of Auto Attack.
- Heals count only on you and your pet, and only from a heal you just cast or your heal over time still on that unit. Other healers' crits no longer show as yours.
- The on-screen alert is plain text, with no box.
- Fight totals from the damage meter are no longer recorded or shown.
- Settings pages are drawn in the window itself. A hidden scroll box left the tabs up and the page blank.
- `/cmf probe` shows what the client exposes, for troubleshooting.
- Records are stored per "Name-Realm" in the account file. Existing per-character records are imported once. `/cmf status` shows which character the records belong to.
- Alert bar: width is measured from the full text, so a reused bar can grow again. Height, icon and stacking follow the text size.
- Record window: the spell name column follows the window width, and rows update while resizing.

## 1.0.0

- First Forever release for interface 16001.
- Per-spell crit and normal hit records, including heals and pets, when the combat log is readable.
- The combat log event is never registered. Forever treats that registration as a protected action.
- Fight totals are read from the built-in damage meter after combat and saved separately from crits.
- Record window, spell tooltips, alert popups, sounds, chat lines, ignore lists, and a minimap button.
- English and Turkish text.
