# Dialogue UI - UALL

[Українською](README.uk.md)

A World of Warcraft: Forever addon: [Dialogue UI](https://www.curseforge.com/wow/addons/dialogueui)'s quest and
NPC window in Ukrainian, with the translations of
[UALL Forever](https://www.curseforge.com/wow/addons/uall-forever-ukrainian-localization) or
[ClassicUA](https://www.curseforge.com/wow/addons/classicua).

![Before and after: Dialogue UI's NPC window in English and in Ukrainian](docs/media/before-after.png)

UALL Forever and ClassicUA translate the game's own quest and NPC windows. Dialogue UI replaces those windows with
its own, so the quest window stayed in English. This small bridge addon brings their Ukrainian text into Dialogue
UI. It adds no translations of its own: every word you see comes from UALL Forever or ClassicUA.

With both installed, quest and NPC talk come from UALL Forever, and NPC, item and spell names from ClassicUA.
Whatever one lacks, the other fills in.

[▶ Video (Ukrainian, 19 s)](docs/media/short-ua.mp4) · [longer explainer (53 s)](docs/media/promo-ua.mp4)

## Install

**One click (recommended):** [install with the CurseForge app](https://www.curseforge.com/wow/addons/dialogue-ui-uall/install).
The app also installs Dialogue UI and UALL Forever for you. ClassicUA works too, next to UALL Forever or in its
place.

Ukrainian quest voiceover, optional: [UALL Forever: Ukrainian quest voiceover](https://www.curseforge.com/wow/addons/uall-forever-ukrainian-quest-voiceover-levels-140/install)
(the app adds Forever Voiceover by itself).

**Manual:** a manual download doesn't include the other addons, so get Dialogue UI, UALL Forever or ClassicUA (or
both), and this addon, and put the folders into `World of Warcraft\_forever_\Interface\AddOns\`. `install.bat`
copies this one.

Nothing to set up: log in and talk to an NPC, and the window is already in Ukrainian. The commands are only for
checking a problem: `/duall` (status), `/duall test` (with a quest window open).

## What is translated

- Quest title, description, objectives, progress and completion (through Dialogue UI's official translator
  API), Ukrainian only by default.
- What the NPC says, reply options, quest names in the NPC's list, the NPC's name, buttons, section headers and
  reward labels.
- Names of reward and required items and spells, and the objective lines on the progress page.
- UALL Forever's and ClassicUA's own settings apply: what you switch off in one, this addon doesn't take from it.
  UALL Forever's original-text key and its reversed mode work as usual; without UALL Forever, the original-text
  key is ClassicUA's tooltip key (Alt by default).

Stays English: anything neither of them has a translation for (e.g. the "Trivial" tag); with ClassicUA alone, the
buttons and section headers; a button label that wouldn't fit on one line.

## How it works

ClassicUA has an interface for other addons, so this addon asks it directly. UALL Forever rewrites the text of the
game's own windows (hidden while Dialogue UI is on). When Dialogue UI is about to draw a text, this addon briefly writes the English
into such a hidden text field, takes the Ukrainian line UALL Forever puts there and restores the field, all
before anything appears on screen. Quest text goes through Dialogue UI's translator API; the rest of the window
is swapped just before Dialogue UI lays it out. Details: the headers of
[`Core.lua`](DialogueUI_UALL/Core.lua), [`Sources.lua`](DialogueUI_UALL/Sources.lua) and
[`Window.lua`](DialogueUI_UALL/Window.lua),
[`docs/research-dui-hooks.md`](docs/research-dui-hooks.md), [`docs/research-uallf-oracles.md`](docs/research-uallf-oracles.md).

## Repository

- `DialogueUI_UALL/`: the addon (what ships).
- `docs/`: in-game test steps (`TESTING.md`), publishing (`UPLOAD.md`, `curseforge-description.md`,
  `PUBLIC-CHECKLIST.md`), research notes, logo sources, media.
- `tools/make_zip.py`: builds the CurseForge zip into `dist/`. `.pkgmeta`: BigWigs packager config;
  `.github/workflows/release.yml` uploads a tagged release.
- `install.bat`: copies the addon into a WoW client (other clients get their interface number added to the
  installed copy, for testing).

Bugs in showing the text: [open an issue](../../issues). Translation mistakes: the team whose text it is (UALL
Forever or ClassicUA, on their pages).

## Credits

- [Dialogue UI](https://www.curseforge.com/wow/addons/dialogueui) by Peterodox (with Raenore): the window this
  addon translates, through its public translator API.
- [UALL Forever](https://www.curseforge.com/wow/addons/uall-forever-ukrainian-localization) by the UALL Forever
  team (Pekelnyj, ne_multik) and [ClassicUA](https://www.curseforge.com/wow/addons/classicua) by greenya: every
  Ukrainian word shown.
- No code, art or text of these addons is included here.

Unofficial: not affiliated with or endorsed by Blizzard Entertainment, the Dialogue UI authors, the UALL team or
the ClassicUA authors.
World of Warcraft and Warcraft are trademarks or registered trademarks of Blizzard Entertainment, Inc. in the
U.S. and/or other countries.

MIT license. If you'd like to support the author:
[Patreon](https://www.patreon.com/hotbar) (optional, nothing is locked behind it).
