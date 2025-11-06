bind join - "#*" drone:join
proc drone:join {nick host hand chan} {
 global evil
 if {[onchansplit $nick]} {return 0}
 if {[matchattr $hand vo|vo $chan]} {return 0}
 if {$chan=="#script.fi"} {return 0}
 set evil($nick) "$chan"
 putserv "WHO $nick \%rn"
 return 0
}
bind raw - 354 drone:raw
proc drone:raw {server numeric text} {
 return 0
 global evil
 set nick [lindex [split $text] 1]
 set realname [string map {: ""} "[lrange [split $text] 2 end]"]
 set ident [lindex [split [getchanhost $nick] @] 0]
 if {[isevil $nick $ident $realname]} {putmsg boubbin "Drone detected ($nick) [getchanhost $nick] ($realname) @ $evil($nick)"; unset evil($nick); return 0}
}

proc isevil {nick ident realname} {
   set x [string map [list "~" ""] $ident]
   if {![string is lower -strict $realname] || ![string is lower -strict $nick] || ![string is lower -strict $x] || [llength [split $realname]]!="1" ||[string equal -nocase $nick $x] || [string equal -nocase $nick $realname] || [string equal -nocase $x $realname]} {return "0"}
   if {[regexp -nocase -- {^[^aeioyu][^aygeicou][^aeyiou]} $nick]} {return "1"}
   if {[regexp -nocase -- {[^aeioyu][^aygeicou][^aeyiou][^aeioyu]} $nick]} {return "1"}
   if {[regexp -nocase -- {^[^aeioyu][^aygeicou][^aeyiou]} $realname]} {return "1"}
   if {[regexp -nocase -- {[^aeioyu][^aygeicou][^aeyiou][^aeioyu]} $realname]} {return "1"}
   if {[regexp -nocase -- {[^aeioyu][^aygeiocu][^aeyiou]$} $nick]} {return "1"}
   if {[regexp -nocase -- {^~?([^aeiou])([^ageicou]|\1)([^aeiou]|\1)} $ident]} {return "1"}
   if {[regexp -nocase -- {[^aeioyu][^aygeicou][^aeyiou][^aeioyu]} $ident]} {return "1"}
   if {[regexp -nocase -- {[^aeioyu][^aygeiocu][^aeyiou]$} $ident]} {return "1"}
   return "0"
}
