# GPO Race Reroll

Автореролл расы для Grand Piece Online (Roblox). Жмёт реролл, читает расу с экрана и останавливается, когда выпала нужная.

**[Скачать последнюю версию](https://github.com/soapmapmul/gpo-race-reroll/releases/latest)** (Windows 10/11)

[English below](#english)

> Каждая прокрутка тратит реролл, а первый же клик меняет текущую расу.
> Это автокликер: за него могут забанить. Используешь на свой риск.

## Настройка

1. Распакуй архив в отдельную папку и запусти exe.
2. В GPO открой Customization → реролл расы. Окно игры дальше не двигай.
3. Нажми «Кнопка реролла» и кликни по кнопке реролла в игре. Клик настоящий, он может потратить реролл.
4. Поставь оранжевую рамку на надпись «You are a ...». Строка «РАСА:» должна показать твою текущую расу.
5. Отметь галочками расы, на которых надо остановиться. Нет в списке — впиши название по-английски и нажми «Добавить».
6. Жми F5.

| Клавиша | Действие |
|---|---|
| F5 | старт / стоп |
| F4 | показать / спрятать рамку |
| F8 | выход |

## Как ведёт себя

- На расе с галочкой останавливается и подаёт сигнал.
- Если расу не удалось прочитать, тоже останавливается и не крутит дальше.
- В окне «Are you sure you want to reroll your ... race?» сам жмёт Reroll, но только если на этой расе нет галочки. **Cyborg и Dullahan без галочки он прокрутит.**

## Если не работает

- **Всегда «???»:** подвинь рамку, чтобы в ней была только надпись. Проверь, что в Windows добавлен английский язык (Параметры → Время и язык → Язык и регион).
- **«Текст не сменился»:** увеличь паузу после клика.
- **Windows предупреждает о неизвестном издателе:** у exe нет подписи. Можно прочитать код и собрать самому.

## Что он делает с компьютером

Читает экран и двигает мышь. Память игры не трогает, в сеть не выходит. Рядом с собой пишет `reroll.ini` (настройки) и `rolls.txt` (история).

## Сборка из исходников

Нужен [AutoHotkey v2](https://www.autohotkey.com/). Можно запускать `reroll.ahk` напрямую или собрать exe через Ahk2Exe.

Тесты: `AutoHotkey64.exe /ErrorStdOut test_match.ahk`

## English

Auto race reroll for Grand Piece Online. It clicks reroll, reads the race off the screen with Windows OCR and stops on the one you want. The interface is in Russian.

1. Unzip and run the exe. In GPO open Customization → race reroll and keep the window still.
2. Press «Кнопка реролла» (reroll button), then click the reroll button in the game. This is a real click and may spend a reroll.
3. Drag the orange frame over the "You are a ..." text.
4. Tick the races to stop on. To add one, type its name and press «Добавить» (add).
5. F5 starts and stops, F4 toggles the frame, F8 quits.

It confirms the "Are you sure you want to reroll" dialog by itself for any race that is **not** ticked, Cyborg and Dullahan included. It does not read game memory or use the network. It is an autoclicker, so your account can be banned; use it at your own risk.

## Лицензия

MIT. Распознавание текста: [OCR](https://github.com/Descolada/OCR) от Descolada, тоже MIT. Проект не связан с Roblox и разработчиками Grand Piece Online.
