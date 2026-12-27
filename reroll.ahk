; GPO Race Reroll (AutoHotkey v2). Windows OCR via Lib\OCR.ahk.
;   F5 - старт / стоп     F4 - показать / спрятать рамку     F8 - выход
#Requires AutoHotkey v2.0
#SingleInstance Force
#Include Lib\OCR.ahk
#Include Lib\match.ahk
CoordMode "Mouse", "Screen"
SendMode "Event"  ; Roblox often ignores the default SendInput clicks
SetDefaultMouseSpeed 2

global INI := A_ScriptDir "\reroll.ini", LOGFILE := A_ScriptDir "\rolls.txt"
global HANDLE_H := 18, CLEAR := "FF00FE"
; Races the game can roll (from its odds list). Anything else read = unknown = stop, never reroll.
global KNOWN_RACES := ["Human", "Skypian", "Fishman", "Mink", "Vampire", "Cyborg", "Dullahan", "Lunarian"]
global clicks := ParseClicks(IniRead(INI, "cfg", "clicks", ""))
global delay := Integer(IniRead(INI, "cfg", "delay", 1500))
global running := false, capturing := false, rolls := 0, stats := Map()

; ---------- main window ----------
win := Gui("+AlwaysOnTop", "GPO Race Reroll")
win.BackColor := "121212"
win.SetFont("s9 cWhite", "Segoe UI")
win.AddText("w270 Center c888888", "— КНОПКИ —")
clickInfo := win.AddText("w270 Center", ClickText())
win.AddButton("xm w133 h26", "Кнопка реролла").OnEvent("Click", (*) => StartCapture(true))
win.AddButton("x+4 w133 h26", "+ Подтверждение").OnEvent("Click", (*) => StartCapture(false))
win.AddText("xm y+12 w150", "Пауза после клика (мс):")
edDelay := win.AddEdit("x+5 w60 h20 Number Background1E1E1E cWhite", delay)
edDelay.OnEvent("Change", SetDelay)
SetDelay(*) {
    global delay := Integer(edDelay.Value || 0)
    Save()
}
win.AddText("xm y+14 w270 Center c888888", "— РАСЫ (галочка = ловить) —")
lv := win.AddListView("xm r6 w270 Background1E1E1E cWhite +Checked -Multi -Hdr", ["Раса"])
lv.OnEvent("ItemCheck", (*) => Save())
for pair in StrSplit(IniRead(INI, "cfg", "races", "Lunarian:1|Dullahan:1"), "|")
    if (p := StrSplit(pair, ":")).Length = 2
        lv.Add(p[2] = "1" ? "Check" : "", p[1])
edRace := win.AddEdit("xm w190 Background1E1E1E cWhite")
win.AddButton("x+5 w75 h22 Default", "Добавить").OnEvent("Click", AddRace)
win.AddButton("xm w270 h22", "Удалить выбранную").OnEvent("Click", DelRace)
win.SetFont("s10 Bold")
seenText := win.AddText("xm y+10 w270 Center", "ВИЖУ: ---")
btnRun := win.AddButton("xm w270 h34", "СТАРТ (F5)")
btnRun.OnEvent("Click", (*) => Toggle())
win.SetFont("s9 Norm")
statusText := win.AddText("xm w270 r2 Center c888888", "Поставь рамку на надпись с расой")
win.SetFont("s8 c888888")
win.AddText("xm w270 Center", "F4 рамка  |  F5 старт/стоп  |  F8 выход")
win.OnEvent("Close", (*) => ExitApp())
win.Show("x" IniRead(INI, "win", "x", 20) " y" IniRead(INI, "win", "y", 60))

; ---------- scan frame: orange handle on top, hollow (see-through) body ----------
frame := Gui("+AlwaysOnTop -Caption +ToolWindow +Resize -DPIScale +E0x08000000", "RaceFrame")
frame.BackColor := CLEAR
frame.MarginX := frame.MarginY := 0
frame.SetFont("s8 Bold c000000", "Segoe UI")
handle := frame.AddText("x0 y0 w300 h" HANDLE_H " Center BackgroundFF9900", "↕ сюда надпись расы — тяни / растягивай")
handle.OnEvent("Click", (*) => PostMessage(0xA1, 2, , , frame))  ; drag by the handle
frame.OnEvent("Size", (g, mm, w, h) => handle.Move(, , w))
frame.Show("NoActivate x" IniRead(INI, "frame", "x", 400) " y" IniRead(INI, "frame", "y", 300)
    " w" IniRead(INI, "frame", "w", 300) " h" IniRead(INI, "frame", "h", 70))
WinSetTransColor(CLEAR, frame)  ; body is transparent: OCR sees the game, not a dark tint
SetTimer Preview, 500
OnExit (*) => SaveWindows()

F4:: (WinGetStyle(frame) & 0x10000000) ? frame.Hide() : frame.Show("NoActivate")
F5:: Toggle()
F8:: ExitApp()

~LButton:: {
    global capturing, clicks
    if !capturing
        return
    MouseGetPos &x, &y, &hwnd
    if hwnd = win.Hwnd  ; ignore the click on our own button
        return
    if capturing = "reset"
        clicks := []
    clicks.Push([x, y]), capturing := false
    clickInfo.Value := ClickText()
    Save()
}

StartCapture(reset) {
    global capturing := reset ? "reset" : "add"
    clickInfo.Value := reset ? "КЛИКНИ ПО КНОПКЕ РЕРОЛЛА В ИГРЕ..." : "КЛИКНИ ПО КНОПКЕ ПОДТВЕРЖДЕНИЯ..."
}

; Loop runs in a timer thread so the button / F5 stay responsive and can stop it.
Toggle() {
    global running
    if running
        running := false
    else
        SetTimer RunLoop, -1
}

RunLoop() {
    global running, rolls, stats
    if !clicks.Length
        return Status("Сначала задай кнопку реролла", "FF5555")
    if !Targets().Length
        return Status("Отметь галочкой хотя бы одну расу", "FF5555")
    running := true, rolls := 0, stats := Map()
    btnRun.Text := "СТОП (F5)"
    Status("Работает...", "FFCC00")
    Sleep 400
    while running {
        prev := ReadRace()
        for p in clicks {
            MouseMove p[1], p[2] + 3
            MouseMove p[1], p[2]
            Click
            Sleep 250
        }
        Sleep delay
        text := WaitResult()
        rolls++
        stats[text] := stats.Get(text, 0) + 1
        race := Match(text, AllRaces())
        seenText.Value := "РАСА: " (race = "" ? "???" : race) "   (OCR: " SubStr(text, 1, 18) ")"
        FileAppend FormatTime(, "HH:mm:ss") "`t" rolls "`t" (race = "" ? "?" : race) "`t" text "`n", LOGFILE, "UTF-8"
        if race = "" {  ; never reroll what we couldn't identify: it might be the one you want
            running := false
            btnRun.Text := "СТАРТ (F5)"
            Status("НЕ УЗНАЛ расу — стоп на всякий случай. Глянь сам и жми Старт.", "FF5555")
            Loop 2
                SoundBeep 600, 250
            return
        }
        if hit := Match(text, Targets()) {
            running := false
            btnRun.Text := "СТАРТ (F5)"
            Status("ВЫПАЛО: " hit "  (ролл #" rolls ")", "55FF55")
            Loop 3
                SoundBeep 1200, 180
            TrayTip "Выпало: " hit, "GPO Race Reroll"
            return
        }
        Status("Ролл #" rolls (text = prev && text != "" ? "  (текст не сменился — увеличь паузу?)" : ""), "FFCC00")
    }
    btnRun.Text := "СТАРТ (F5)"
    Status("Остановлено на ролле #" rolls, "888888")
}

; The game spins bare race names ("Human", "Skypian") before settling on "You are a X";
; only the final line counts, or a spin frame gets taken for the result.
WaitResult() {
    spin := A_TickCount + 2000  ; first let the old "You are a X" go away, so it isn't re-read
    while running && A_TickCount < spin && ((confirmed := ConfirmReroll()) || IsFinal(ReadRace())) {
        if confirmed
            spin := A_TickCount + 2000  ; the roll starts only now
        Sleep 100
    }
    end := A_TickCount + 6000
    while running && A_TickCount < end {
        if ConfirmReroll()
            end := A_TickCount + 6000
        text := ReadRace()
        if IsFinal(text) && Match(text, AllRaces()) != ""
            return text
        last := IsFinal(text) ? text : last ?? ""
        Sleep 200
    }
    return last ?? ""  ; final line OCR couldn't place, caller stops on it
}

; Presses Reroll in the "Are you sure" dialog, but only for a known race that isn't ticked.
; Any other race there: leave the dialog open, WaitResult times out and the loop stops.
ConfirmReroll() {
    try {
        WinGetClientPos(&x, &y, &w, &h, "ahk_exe RobloxPlayerBeta.exe")
        d := FindDialog(OCR.FromRect(x + w // 4, y + h * 2 // 5, w // 2, h // 5, {lang: "en-US", scale: 2, grayscale: 1}))
    } catch
        return false
    if !d || Match(d.race, Targets()) != "" || Match(d.race, KNOWN_RACES) = ""
        return false
    MouseMove d.x, d.y + 3
    MouseMove d.x, d.y
    Click
    Sleep 500  ; let it close, so it isn't clicked twice
    return true
}

AllRaces() {
    all := Targets()
    for r in KNOWN_RACES
        all.Push(r)
    return all
}

Preview() {
    if !running
        seenText.Value := "РАСА: " ((r := Match(t := ReadRace(), AllRaces())) = "" ? "???" : r) "   (OCR: " SubStr(t, 1, 18) ")"
}

ReadRace() {
    try {
        frame.GetClientPos(&x, &y, &w, &h)
        if h - HANDLE_H < 10
            return ""
        r := OCR.FromRect(x, y + HANDLE_H, w, h - HANDLE_H, {lang: "en-US", scale: 3, grayscale: 1})
        return Trim(StrReplace(r.Text, "`n", " "))
    }
    return ""
}

Targets() {
    out := [], row := 0
    while row := lv.GetNext(row, "Checked")
        out.Push(lv.GetText(row))
    return out
}

AddRace(*) {
    if (v := Trim(edRace.Value)) != "" {
        lv.Add("Check", v), edRace.Value := ""
        Save()
    }
}
DelRace(*) {
    if row := lv.GetNext()
        lv.Delete(row), Save()
}

Status(msg, color) {
    statusText.Opt("c" color)
    statusText.Value := msg
}

ClickText() {
    if !clicks.Length
        return "КНОПКА РЕРОЛЛА: НЕ ЗАДАНА"
    s := ""
    for p in clicks
        s .= (A_Index = 1 ? "Реролл: " : "  →  ") p[1] "," p[2]
    return s
}

ParseClicks(s) {
    out := []
    for pair in StrSplit(s, "|")
        if (xy := StrSplit(pair, ",")).Length = 2
            out.Push([Integer(xy[1]), Integer(xy[2])])
    return out
}

Save() {
    s := ""
    for p in clicks
        s .= (s = "" ? "" : "|") p[1] "," p[2]
    IniWrite s, INI, "cfg", "clicks"
    IniWrite delay, INI, "cfg", "delay"
    r := ""
    Loop lv.GetCount()
        r .= (A_Index = 1 ? "" : "|") lv.GetText(A_Index) ":" (lv.GetNext(A_Index - 1, "Checked") = A_Index ? 1 : 0)
    IniWrite r, INI, "cfg", "races"
}

SaveWindows() {
    try {
        win.GetPos(&x, &y)
        IniWrite x, INI, "win", "x"
        IniWrite y, INI, "win", "y"
        frame.GetPos(&x, &y, &w, &h)
        IniWrite x, INI, "frame", "x"
        IniWrite y, INI, "frame", "y"
        IniWrite w, INI, "frame", "w"
        IniWrite h, INI, "frame", "h"
    }
}
