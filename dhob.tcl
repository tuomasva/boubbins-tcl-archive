set dhob(dbladattu) 0

bind pub - !dec dhob:d
bind pub - !hex dhob:h
bind pub - !oct dhob:o
bind pub - !bin dhob:b

proc dhob:d {nick host hand chan text} {
 if {![string is digit $text]} {putmsg $chan "plz, desimaalina.. (homo)"; return 0}
 if {$text>255||$text<0} {putmsg $chan "plz, rangel 0-255.. (fuckface)"; return 0}
 set result [dhob:vastineet dec $text]
 if {$result==0} {putmsg $chan "Error, arvooo ei löytynyt.."; return 0}
 foreach {hex oct bin} [split $result |] {}
 putmsg $chan ": Desimaali ($text) : Hexa $hex :: Octaavi $oct :: Binääri $bin :"
 return 1
}
proc dhob:h {nick host hand chan text} {
 if {$text==""||[string length $text]>2} {putmsg $chan "plz, hexana.. (homo)"; return 0}
 set result [dhob:vastineet hex $text]
 if {$result==0} {putmsg $chan "Error, arvooo ei löytynyt.."; return 0}
 foreach {dec oct bin} [split $result |] {}
 putmsg $chan ": Hexa ($text) : Desimaali $dec :: Octaavi $oct :: Binääri $bin :"
 return 1
}
proc dhob:o {nick host hand chan text} {
 if {![string is digit $text]} {putmsg $chan "plz, octaavina.. (homo)"; return 0}
 if {$text>377||$text<0} {putmsg $chan "plz, rangel 0-377.. (fuckface)"; return 0}
 set result [dhob:vastineet oct $text]
 if {$result==0} {putmsg $chan "Error, arvooo ei löytynyt.."; return 0}
 foreach {dec hex bin} [split $result |] {}
 putmsg $chan ": Octaavi ($text) : Desimaali $dec :: Hexa $hex :: Binääri $bin :"
 return 1
}
proc dhob:b {nick host hand chan text} {
 if {![string is digit $text]} {putmsg $chan "plz, binäärinä.. (homo)"; return 0}
 if {$text>11111111||$text<0} {putmsg $chan "plz, rangel 00000000-11111111.. (fuckface)"; return 0}
 set result [dhob:vastineet bin $text]
 if {$result==0} {putmsg $chan "Error, arvooo ei löytynyt.."; return 0}
 foreach {dec hex oct} [split $result |] {}
 putmsg $chan ": Binääri ($text) : Desimaali $dec :: Hexa $hex :: Oct $oct :"
 return 1
}
proc dhob:vastineet {tyyppi arvo} {
 global dhob
 if {!$dhob(dbladattu)} {dhob:dblataa}
 putlog "$tyyppi <> $arvo"
 if {[info exists dhob($tyyppi\_$arvo)]} {return $dhob($tyyppi\_$arvo)}
 return 0
}
proc dhob:dblataa {} {
 global dhob
 set file [open db/hex_.db r]
 set raw [read -nonewline $file]
 close $file
 foreach i [split $raw \n] {
  foreach {1 2 3 4} [split $i |] {
   set dhob(dec_$1) "$2|$3|$4"
   set dhob(hex_$2) "$1|$3|$4"
   set dhob(oct_$3) "$1|$2|$4"
   set dhob(bin_$4) "$1|$2|$3"
  }
 }
 set dhob(dbladattu) 1
 return 1
}
