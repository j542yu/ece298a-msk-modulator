set project [file rootname [file tail [lindex $argv end]]]
load $project.mag
flatten tt_um_flat
load tt_um_flat
select top cell
cellname delete $project
cellname rename tt_um_flat ${project}_parax

extract all
ext2sim labels on
ext2sim
extresist tolerance 0
extresist
ext2spice lvs
ext2spice cthresh 0
ext2spice extresist off

ext2spice -o ./spice/${project}_parax_c_only.spice
