proc 1p {} {
 set file [open db/hex.db r]
 set raw [read -nonewline $file]
 close $file
 set file [open db/hex_.db w]
 set dec ""
 set hex ""
 set oct ""
 set bin ""
 set x 0
 foreach i [split $raw \n] {
  if {$i==""} {continue}
  incr x
  if {$x<=2} {append dec $i; continue}
  if {$x<=4} {append hex $i; continue}
  if {$x<=6} {append oct $i; continue}
  if {$x<=10} {append bin $i}
  if {$x==10} {set x 0; continue}
 }
 foreach 1 $dec 2 $hex 3 $oct 4 $bin {
  puts $file "$1|$2|$3|$4"
 }
 close $file
}

