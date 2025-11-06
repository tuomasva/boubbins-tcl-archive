bind pub - !lause lause:pub
proc lause:pub {nick host hand chan text} {
 set txt [txt2lang $text]
 putmsg $chan ": [join $txt]"
}
proc txt2lang {text} {
 global sanakirja
 set fraasi {}
 foreach i $text {
  set merkitykset [lindex [split [split [sanakirja:onkolisatty "$i" "-asked"] ,] :] end]
  putlog "-> $merkitykset"
  if {$merkitykset!="0"&&$merkitykset!=""} { 
   set num [llength $merkitykset]
   putlog "$num"
   set sana [split [string map {+ " "} [lindex [split $merkitykset] [rand $num]]]]
  } else { set sana $i }
  lappend fraasi [split $sana]
 }
 return $fraasi
} 
