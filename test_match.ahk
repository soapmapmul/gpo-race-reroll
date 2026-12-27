; Self-check for Lib\match.ahk. Run: AutoHotkey64.exe /ErrorStdOut test_match.ahk
#Requires AutoHotkey v2.0
#Include Lib\OCR.ahk
#Include Lib\match.ahk
#Include Lib\read.ahk
cases := [
    ["Skyp)ian", ["Skypian"], "Skypian"],
    ["YOU are a SKYP)AN", ["Skypian"], "Skypian"],   ; real OCR output from the game
    ["You are a SKYP)AM", ["Skypian"], "Skypian"],
    ["You are a HUMAN", ["Skypian", "Du"], ""],
    ["You ere a m)NK", ["Mink"], "Mink"],            ; real OCR output from the game
    ["You ere a m)NK", ["Dullahan"], ""],
    ["You are a DulIahan", ["Dullahan"], "Dullahan"],
    ["You are a FISHMAN", ["Human"], ""],             ; "hman" inside must not count as Human
    ["Skypiaan", ["Skypian"], "Skypian"],     ; one extra letter
    ["Fishman", ["Skypian", "Dullahan"], ""],
    ["Human", ["Fishman"], ""],
    ["Mlnk", ["Mink"], "Mink"],              ; i/l fold
    ["Monk", ["Mink"], "Mink"],              ; 4-letter names: 1 OCR mistake allowed
    ["You are a HUMAN", ["Mink"], ""],
    ["You are a LUNARIAN", ["Lunarian"], "Lunarian"],
    ["You are a LUNARJAM", ["Lunarian"], "Lunarian"],  ; same "IAN" noise as SKYPJAM
    ["You are a SKYPJAM", ["Lunarian"], ""],
    ["You are a HUMAN", ["Lunarian"], ""],
    ["You are a DULLAHAN", ["Lunarian"], ""],
    ["You are a LUNARIAN", ["Human", "Skypian", "Fishman", "Mink", "Vampire", "Cyborg", "Dullahan"], ""],
    ["You are a HUPNAM", ["Human"], "Human"],         ; real OCR output from the game
    ["You are a HUPNAM", ["Lunarian", "Skypian", "Fishman", "Mink", "Vampire", "Cyborg", "Dullahan"], ""],
    ["", ["Skypian"], ""],
]
fails := 0
for c in cases {
    got := Match(c[1], c[2])
    if got != c[3]
        fails++, FileAppend("FAIL: '" c[1] "' -> '" got "' expected '" c[3] "'`n", "*")
}
for t in [["You ere a m)NK", 1], ["YOU are a CYBORG", 1], ["You are a HUMAN", 1], ["Skypian", 0], ["HUman", 0], ["", 0]]
    if IsFinal(t[1]) != t[2]
        fails++, FileAppend("FAIL IsFinal: '" t[1] "'`n", "*")
; Real screenshot of the dialog.
d := FindDialog(OCR.NormalizeCoordinates(OCR.FromFile("test_dialog.png", {lang: "en-US", scale: 2, grayscale: 1}), 2))  ; FromRect normalizes itself
if !d || Match(d.race, ["Cyborg"]) != "Cyborg" || Abs(d.x - 626) > 15 || Abs(d.y - 130) > 10
    fails++, FileAppend("FAIL dialog: " (d ? d.race " " d.x "," d.y : "not found") "`n", "*")
; test_human.png is a real screenshot, test_lunarian.png is drawn with the game's font.
for race in ["Human", "Lunarian"] {
    bmp := LoadPicture("test_" StrLower(race) ".png"), info := Buffer(32, 0)
    DllCall("GetObject", "ptr", bmp, "int", 32, "ptr", info)
    got := ReadByFont(bmp, NumGet(info, 4, "int"), NumGet(info, 8, "int"))
    if got != race
        fails++, FileAppend("FAIL font: " race " -> '" got "'`n", "*")
}
; Plain OCR must need at least 3 more mistakes than it forgives to turn LUNARIAN into another race.
for race in TEMPLATES
    if race != "Lunarian" && Dist(Norm("Lunarian"), Norm(race)) - (StrLen(race) >= 7 ? 2 : 1) < 3
        fails++, FileAppend("FAIL: Lunarian is too close to " race "`n", "*")
FileAppend(fails ? fails " failed`n" : "all " cases.Length " ok`n", "*")
ExitApp fails
