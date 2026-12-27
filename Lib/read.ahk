; Reads the race by comparing the picture of the name with the game's own font (Lib\templates.ahk).
#Include templates.ahk

; Race name if the bitmap holds a finished "You are a X" line that clearly matches one race, else "".
; Real screenshots score about 0.94 with the right race; races without a template stay under 0.45.
ReadByFont(hBitmap, w, h) {
    if !(name := NameGrid(hBitmap, w, h))
        return ""
    best := "", top := -9, second := -9
    for race, t in TEMPLATES {
        score := Similarity(name.cells, t.cells) - Abs(Ln(name.aspect / t.aspect))
        if score > top
            second := top, top := score, best := race
        else if score > second
            second := score
    }
    return top >= 0.6 && top - second >= 0.3 ? best : ""
}

; Finds the last word of the line and reduces it to GRID_W x GRID_H cells, 0-15 = share of white pixels.
NameGrid(hBitmap, w, h) {
    bi := Buffer(40, 0), px := Buffer(w * h * 4)
    NumPut("uint", 40, "int", w, "int", -h, "ushort", 1, "ushort", 32, bi)
    hdc := DllCall("GetDC", "ptr", 0, "ptr")
    got := DllCall("GetDIBits", "ptr", hdc, "ptr", hBitmap, "uint", 0, "uint", h, "ptr", px, "ptr", bi, "uint", 0)
    DllCall("ReleaseDC", "ptr", 0, "ptr", hdc)
    if got != h
        return 0
    rows := [], white := []  ; white pixels only: the letters are pure white, the scene is not
    Loop h {
        y := A_Index - 1, line := []
        Loop w {
            c := NumGet(px, (y * w + A_Index - 1) * 4, "uint")
            if (c & 0xFF) > 200 && (c >> 8 & 0xFF) > 200 && (c >> 16 & 0xFF) > 200
                line.Push(A_Index - 1)
        }
        white.Push(line), rows.Push(line.Length)
    }
    ; the tallest band of rows is the text line
    top := 0, size := 0, start := 0
    Loop h + 1 {
        if A_Index <= h && rows[A_Index] >= 3
            start := start || A_Index
        else if start {
            if A_Index - start > size
                top := start, size := A_Index - start
            start := 0
        }
    }
    if size < 10
        return 0
    cols := []
    Loop w
        cols.Push(0)
    Loop size
        for x in white[top + A_Index - 1]
            cols[x + 1]++
    ; word gaps are wide, letter gaps are not; a finished line has 4 words, a spinning name has 1
    left := 0, right := 0, gaps := 0
    Loop w {
        if cols[A_Index] < 2  ; a lone pixel is a spark in the scene, not a letter
            continue
        if !right
            left := A_Index
        else if A_Index - right - 1 > size * 0.2
            left := A_Index, gaps++
        right := A_Index
    }
    if gaps < 3
        return 0
    y1 := 0, y2 := 0  ; the name's own top and bottom: "You" may hang lower
    Loop size {
        r := top + A_Index - 1
        for x in white[r]
            if x + 1 >= left && x < right {
                y1 := y1 || r, y2 := r
                break
            }
    }
    nw := right - left + 1, nh := y2 - y1 + 1
    hit := [], total := []
    Loop GRID_W * GRID_H
        hit.Push(0), total.Push(0)
    colsIn := [], rowsIn := []
    Loop GRID_W
        colsIn.Push(0)
    Loop nw
        colsIn[(A_Index - 1) * GRID_W // nw + 1]++
    Loop nh {
        gy := (A_Index - 1) * GRID_H // nh
        Loop GRID_W
            total[gy * GRID_W + A_Index] += colsIn[A_Index]
        for x in white[y1 + A_Index - 1]
            if x + 1 >= left && x < right
                hit[gy * GRID_W + (x + 1 - left) * GRID_W // nw + 1]++
    }
    cells := []
    Loop hit.Length
        cells.Push(total[A_Index] ? Floor(hit[A_Index] * 15 / total[A_Index] + 0.5) : 0)
    return {cells: cells, aspect: nw / nh}
}

; Correlation between the picked-up cells and a template's hex string: 1 = same picture, 0 = unrelated.
Similarity(cells, hex) {
    sa := sb := saa := sbb := sab := 0, n := cells.Length
    Loop Parse hex
        a := cells[A_Index], b := Integer("0x" A_LoopField), sa += a, sb += b, saa += a * a, sbb += b * b, sab += a * b
    d := Sqrt((n * saa - sa * sa) * (n * sbb - sb * sb))
    return d ? (n * sab - sa * sb) / d : 0
}
