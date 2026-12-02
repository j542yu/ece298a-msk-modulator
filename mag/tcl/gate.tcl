proc gate {repetitions direction distance layer} {

    for {set a 0} {$a < $repetitions} {incr a} {
        paint ${layer}
        box move $direction $distance
    }
}
