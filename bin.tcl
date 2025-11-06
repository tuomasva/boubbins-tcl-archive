bind pub - !n2b n2b:pub
proc n2b:pub {nick hots hand chan text} {
 if {![botisop $chan]} {return 0}
 set result [teebinary $text]
 putmsg $chan ": Argumentin ($text) bin‰‰ri on : $result"
}
proc teebinary {numero} {
 if {![string is digit $numero]} {return -1}
 set jaljella $numero
 set binary ""
 set lasku ""
 while {1} {
  set tulos [expr $jaljella/2.0]
  set desimaalit [lindex [split $tulos .] end]
  set jaljella [lindex [split $tulos .] 0]
  if {$desimaalit==0} {set binary [linsert $binary 0 0]} {set binary [linsert $binary 0 1]}
  if {$tulos<1} {break}
 }
 return [join $binary ""]
}
