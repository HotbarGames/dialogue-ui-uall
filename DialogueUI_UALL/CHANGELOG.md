# Changelog

## 1.0.2

- Rewards speak Ukrainian too: item and spell names on the reward and required-item buttons come from
  UALL Forever.
- Progress page: lines like "- Linen Cloth: 3/10" get the item's or NPC's name from UALL Forever. The cloth
  still has to be collected by hand.
- Reply options are looked up by the exact text the game sends; Dialogue UI's key label and colour stay as
  it draws them.
- "Show NPC Name On Page" now puts the NPC's name before the translated quest text as well.
- Hold UALL Forever's show-English key and the open quest page switches at once (a picked reward stays picked), no need to close and reopen it.

**Українською:** нагороди теж заговорили українською: назви предметів і заклять на кнопках нагород і потрібних
предметів беруться з UALL Forever. На сторінці прогресу рядки на кшталт «- Linen Cloth: 3/10» отримують назву
предмета чи NPC з UALL Forever (тканину, щоправда, досі треба збирати самому). Варіанти відповіді шукаються точно
за текстом, який надсилає гра; клавіша й колір лишаються такими, як їх малює Dialogue UI. «Show NPC Name On Page» тепер
ставить ім'я NPC і перед перекладеним текстом завдання. Затисніть клавішу UALL Forever для англійського тексту —
і відкрита сторінка завдання перемкнеться одразу (обрана нагорода лишається обраною), без закривання.

## 1.0.1

- Fixed: quest names in the NPC's list stayed English on Forever. Dialogue UI shows the quest's level in front
  of the name (or blank space until the level is known), so the name wasn't found in UALL Forever. Now the
  name is looked up without the level, and the level stays as Dialogue UI shows it.

**Українською:** виправлено: назви завдань у списку NPC лишалися англійською на Forever. Dialogue UI пише перед
назвою рівень завдання (або порожнє місце, поки рівень не відомий), тож UALL Forever не впізнавав назву. Тепер
назва шукається без рівня, а рівень лишається таким, як його показує Dialogue UI.

## 1.0.0

- Quest title, description, objectives, progress and completion from UALL Forever shown in
  Dialogue UI through its translator API; Ukrainian only by default.
- The rest of Dialogue UI's window in Ukrainian with UALL Forever's own texts: window title,
  NPC talk, reply options, quest names in the NPC's list, NPC name, buttons, section headers and
  reward labels. Text UALL Forever doesn't have stays English.
- `/duall` status and `/duall test`; a short log of the last 30 lookups and of texts UALL
  Forever had no translation for is kept in SavedVariables (DialogueUI_UALL_DB) for bug reports.

**Українською:** перший випуск. Назва, опис, цілі, прогрес і завершення завдання у вікні Dialogue UI —
з перекладами UALL Forever, типово лише українською. Решта вікна теж українською: репліки NPC,
варіанти відповіді, назви завдань у списку NPC, ім'я NPC, кнопки, заголовки розділів і підписи нагород.
Чого немає в UALL Forever, лишається англійською. Команди `/duall` і `/duall test`.
