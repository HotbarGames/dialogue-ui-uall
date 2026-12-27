# Dialogue UI - UALL

[English](README.md)

Аддон для World of Warcraft: Forever: вікно завдань і розмов
[Dialogue UI](https://www.curseforge.com/wow/addons/dialogueui) українською, з перекладами
[UALL Forever](https://www.curseforge.com/wow/addons/uall-forever-ukrainian-localization) або
[ClassicUA](https://www.curseforge.com/wow/addons/classicua).

![До і після: вікно розмови Dialogue UI англійською та українською](docs/media/before-after.png)

UALL Forever і ClassicUA перекладають стандартні вікна завдань і розмов гри. Dialogue UI замінює їх своїм вікном,
тож усе лишалося англійською. Цей невеликий аддон-місток переносить їхній переклад у вікно Dialogue UI. Власних
перекладів у ньому немає: кожне слово — з UALL Forever або ClassicUA.

Коли стоять обидва, тексти завдань і розмов беруться з UALL Forever, а імена NPC, назви предметів і заклять — з
ClassicUA. Чого бракує одному, підставляє інший.

[▶ Відео (українською, 19 с)](docs/media/short-ua.mp4) · [докладніше (53 с)](docs/media/promo-ua.mp4)

## Встановлення

**Одним кліком (рекомендовано):** [встановити через застосунок CurseForge](https://www.curseforge.com/wow/addons/dialogue-ui-uall/install).
Застосунок сам доставить Dialogue UI та UALL Forever. ClassicUA теж підходить: поруч з UALL Forever або замість
нього.

Українська озвучка завдань, за бажанням: [UALL Forever: українська озвучка завдань](https://www.curseforge.com/wow/addons/uall-forever-ukrainian-quest-voiceover-levels-140/install)
(Forever Voiceover застосунок додасть сам).

**Вручну:** ручне завантаження не містить інших аддонів, тож завантажте Dialogue UI, UALL Forever або ClassicUA (чи
обидва) і цей аддон та покладіть теки в `World of Warcraft\_forever_\Interface\AddOns\`. Цей аддон копіює
`install.bat`.

Налаштовувати нічого не треба: увійдіть у гру й поговоріть з NPC — вікно вже українською. Команди потрібні лише
для перевірки, якщо щось не так: `/duall` (стан), `/duall test` (з відкритим вікном завдання).

## Що перекладається

- Назва, опис, цілі, прогрес і завершення завдання (через офіційний API Dialogue UI для аддонів-перекладачів),
  типово лише українською.
- Репліки NPC, варіанти відповіді, назви завдань у списку NPC, ім'я NPC, кнопки, заголовки розділів і підписи
  нагород.
- Назви предметів і заклять у нагородах і вимогах та рядки цілей на сторінці прогресу.
- Власні налаштування UALL Forever і ClassicUA діють і тут: що ви вимкнули в одному, того аддон з нього не бере.
  Працюють і клавіша показу оригіналу UALL Forever, і його обернений режим; без UALL Forever клавіша показу
  оригіналу — це клавіша підказок ClassicUA (типово Alt).

Лишається англійською: те, чого немає в жодному з них (наприклад, позначка «Trivial»); якщо стоїть лише
ClassicUA — кнопки й заголовки розділів; напис кнопки, що не вміщається в один рядок.

## Як це працює

ClassicUA має інтерфейс для інших аддонів, тож цей аддон питає його напряму. UALL Forever підміняє текст у
стандартних вікнах гри (поки
ввімкнено Dialogue UI, вони сховані). Коли Dialogue UI ось-ось покаже текст, аддон на мить пише англійський рядок
у таке сховане поле, забирає український, який туди ставить UALL Forever, і відновлює поле — усе це ще до того,
як щось з'явиться на екрані. Текст завдань іде через API Dialogue UI для перекладачів; решту вікна аддон
підміняє перед тим, як Dialogue UI розмістить його елементи.

Про помилки показу пишіть [в issues](../../issues), про помилки в самих перекладах — тим, чий це текст (UALL
Forever чи ClassicUA, на їхніх сторінках).

## Подяки

- [Dialogue UI](https://www.curseforge.com/wow/addons/dialogueui) — Peterodox (за участі Raenore): вікно, яке
  перекладає цей аддон, через його публічний API для перекладачів.
- [UALL Forever](https://www.curseforge.com/wow/addons/uall-forever-ukrainian-localization) — команда UALL
  Forever (Pekelnyj, ne_multik) та [ClassicUA](https://www.curseforge.com/wow/addons/classicua) — greenya: кожне
  українське слово.
- Коду, графіки чи текстів цих аддонів тут немає.

Неофіційний: не пов'язаний з Blizzard Entertainment, авторами Dialogue UI, командою UALL чи авторами ClassicUA і не
схвалений ними.
World of Warcraft і Warcraft є торговими марками або зареєстрованими торговими марками Blizzard Entertainment,
Inc. у США та/або інших країнах.

Ліцензія MIT. Підтримати автора можна на
[Patreon](https://www.patreon.com/hotbar) (за бажанням, нічого не закрито за підпискою).
