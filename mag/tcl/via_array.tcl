proc via_array {repetitions vias direction distance} {

    for {set a 0} {$a < $repetitions} {incr a} {

        foreach v $vias {
            paint via$v
        }

        box move $direction $distance
    }
}
