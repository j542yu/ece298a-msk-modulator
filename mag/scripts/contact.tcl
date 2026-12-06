# Helps to layout the contacts for the MOSFET fingers easily
# by passing in one of the appropriate subcell magic files
# (e.g., 1_4_conn_4u.mag)
proc contact {repetitions subcell_name direction distance} {

    for {set a 0} {$a < $repetitions} {incr a} {
        box move $direction $distance
        getcell $subcell_name
    }
}
