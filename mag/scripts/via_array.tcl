proc via_array {repetitions vias direction distance} {

    for {set a 0} {$a < $repetitions} {incr a} {

        foreach v $vias {
            gf180mcu::via${v}_draw
        }

        box move $direction $distance
    }
}
