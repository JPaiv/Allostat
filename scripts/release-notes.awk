# Accept the first, handwritten heading and the links from Release Please.
# Match the version in the title, never the older tag in the compare URL.
/^## / {
    first = ($2 == version)
    linked = (index($2, "[" substr(version, 2) "]") == 1)
    selected = first || linked
    if (selected) {
        count++
        if (first) {
            dated = (NF == 4 && $3 == "-" && $4 ~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/)
        } else {
            dated = (NF == 3 && $2 ~ /^\[[0-9.]+\]\([^)]+\)$/ && $3 ~ /^\([0-9]{4}-[0-9]{2}-[0-9]{2}\)$/)
        }
    }
    next
}
selected {
    print
    if (NF) notes = 1
}
END {
    if (count != 1 || !dated || !notes) {
        print "Expected one dated changelog entry with notes for " version > "/dev/stderr"
        exit 1
    }
}
