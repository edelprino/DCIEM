# Expected columns: time, depth, controlling compartment and the four
# safe-ascent depths. Printer formatting is intentionally ignored.
FNR == NR {
    if ($0 ~ /^#/ || NF == 0) next
    expected_rows++
    for (i = 1; i <= 7; i++) expected[expected_rows, i] = $i
    next
}
NF == 7 && $1 ~ /^-?[0-9]+\.[0-9]+$/ {
    actual_rows++
    for (i = 1; i <= 7; i++) actual[actual_rows, i] = $i
}
END {
    for (row = 1; row <= expected_rows; row++) {
        if (row > actual_rows) break
        for (column = 1; column <= 7; column++) {
            want = expected[row, column]
            got = actual[row, column]
            delta = got - want
            if (delta < 0) delta = -delta
            tolerance = column == 3 ? 0 : 0.01001
            if (delta > tolerance) {
                printf "Row %d, column %d: expected %s, got %s\n", row, column, want, got
                failed = 1
            }
        }
    }
    if (actual_rows < expected_rows || (!allow_extra && actual_rows != expected_rows)) {
        printf "Expected %d data rows, got %d\n", expected_rows, actual_rows
        failed = 1
    }
    exit failed
}
