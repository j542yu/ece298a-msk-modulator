# Helps to cut out the holes to avoid Klayout DRC
# for large metal planes
proc slot_array {repetitions direction distance} {

    for {set a 0} {$a < $repetitions} {incr a} {

        erase m3
        erase m4

        box move $direction $distance
    }
}
