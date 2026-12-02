proc contact {repetitions subcell_name direction distance} {

    for {set a 0} {$a < $repetitions} {incr a} {
        box move $direction $distance
        getcell $subcell_name
    }
}
