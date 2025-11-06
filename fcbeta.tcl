bind pub - !beta fc:beta
proc fc:beta {nick host hand chan text} {
 set file [open /home/boubbin/fcparempi.txt r]
 set fil2 [open /home/boubbin/fcbetampi.txt w]
 set k 0; set human 0; set space 0; set i 0
 while {![eof $file]} {
  set tmp [gets $file]
  if {$tmp == ""} {
   if {!$space} { set space 1; puts $fil2 ""}
   set human 0; continue
  }
  if {[string is upper [string map {" " "" ' ""} $tmp]] || [string match -nocase "*(?.?.)*" $tmp] || [string match *#* $tmp] || "MARLA'S VOICE (CONTINUOUS)" == $tmp} {
   puts $fil2 $tmp
   incr i
   set space 0
   set human 1
   continue
  } elseif {$human != 1} { 
   incr k
   set space 0
   continue
  } else {puts $fil2 $tmp; set space 0; continue} 
 }
 close $file; close $fil2
 putlog "$i"
}  
