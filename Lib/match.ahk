; Race-name matching that survives OCR noise ("Skyp)ian", "DulIahan", "Skypain").
Match(text, targets) {
    n := Norm(text)
    if RegExMatch(n, PREFIX, &m)  ; "You are a X" -> compare only X, whole word
        n := SubStr(n, m.Len + 1)
    if n = ""
        return ""
    for t in targets {
        nt := Norm(t), L := StrLen(nt)
        if nt = ""
            continue
        if n = nt
            return t
        ; OCR mistakes allowed: 2 for 7+ letters ("SKYP)AM" vs Skypian), 1 for 4-6 ("m)NK" vs Mink)
        k := L >= 7 ? 2 : L >= 4 ? 1 : 0
        if k && Dist(n, nt) <= k
            return t
    }
    return ""
}

; "You are a" as OCR mangles it ("You ere a", "YOU are a", "Y0u arc a"); spin frames are bare names.
global PREFIX := "^.*?you.{0,2}?[rc].{0,2}?a"
IsFinal(text) => RegExMatch(Norm(text), PREFIX) > 0

; Fold look-alike glyphs; other junk becomes "?" so it costs one edit, not a lost letter:
; "m)NK" -> "m?nk" (1 from "mlnk"), "Skyp)ian" -> "skyp?lan".
Norm(s) {
    s := StrLower(StrReplace(s, " "))
    for a in ["i", "1", "|", "!"]
        s := StrReplace(s, a, "l")
    s := StrReplace(StrReplace(s, "pn", "m"), "m", "n")  ; the game font's M reads as "PN" or "N": "HUPNAM" = HUMAN
    return RegExReplace(StrReplace(s, "0", "o"), "[^a-z]", "?")
}

; Levenshtein distance (names are short, so the plain O(n*m) table is fine).
Dist(a, b) {
    prev := []
    Loop StrLen(b) + 1
        prev.Push(A_Index - 1)
    Loop StrLen(a) {
        i := A_Index, cur := [i], ca := SubStr(a, i, 1)
        Loop StrLen(b)
            cur.Push(Min(prev[A_Index + 1] + 1, cur[A_Index] + 1, prev[A_Index] + (ca != SubStr(b, A_Index, 1))))
        prev := cur
    }
    return prev[prev.Length]
}

; Rare races (1% and below) ask "Are you sure you want to reroll your X race?".
; Returns {race: raw name, x, y: centre of the Reroll button}, or 0 when there is no such dialog.
; OCR often misses the word "Reroll", so the button is Cancel mirrored across the question's centre.
FindDialog(result) {
    mid := 0
    for line in result.Lines
        if RegExMatch(line.Text, "i)\bsure\b.*\byour\s+(.+?)\s+race", &m)
            race := m[1], mid := line.x + line.w / 2
    if mid
        for word in result.Words
            if SubStr(Norm(word.Text), 1, 4) = "canc"
                return {race: race, x: Round(2 * mid - word.x - word.w / 2), y: Round(word.y + word.h / 2)}
    return 0
}
