bind pub n !slangi slangi
proc slangi {nick host hand chan text} {
 set file [open ~/stadinslangi.txt r]
 set raw [read -nonewline $file]
 close $file
 set wait 0
 set file [open pillu.txt w]
 foreach i [split $raw \n] {
  if {[string match "<TR VALIGN=\"bottom\">" $i]} {set wait 1; continue}
  if {$wait} {continue}
  
 }

}
