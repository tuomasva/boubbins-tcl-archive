
set ai(kanavat) "#suomi #espoo #do2 #carrols #sme05l"

bind pubm - "#* $::botnick *" ai:pubm

proc ai:pubm {nick host hand chan text} {
 global ai
 if {[regexp -nocase {(kuka|who|whois).+[a-zA-Z0-9]{2,}} "[lrange [split $text] 1 end]"]} {
  ai:kuka "$nick" "$chan" "[lrange [split $text] 1 end]"
 } elseif {[regexp -nocase {(anna|heit‰|ojenna|vippaa|laita|aseta|iske|viskaa|op|@|\+o|Âp|voice|\+v|‰‰ni|ban|\+b).+[a-zA-Z0-9]} $text]} {
  ai:give "$nick" "$hand" "$chan" "[lrange [split $text] 1 end]"
 }
}
proc ai:kuka {nick chan text} {
 global ai
 set ai(tmp) 0
 set ai(user) 0
 foreach i $text {
  if {[nick2hand $i] != "" && [nick2hand $i] != "*"}  { set ai(user) $i } 
  if {[onchan $i $chan]} { set ai(tmp) "$i"; break }
 }
 if {$ai(tmp) != 0} {
  if {[nick2hand $ai(tmp)] != "" && [nick2hand $i] != "*"} {
   set hand [nick2hand $ai(tmp)]
   set ai(oikat) [lindex [split [chattr $hand $chan] |] 1]
   putmsg $chan ":: $ai(tmp)($hand) :: $ai(oikat) @ $chan ::"
   return 1
  } else {
   putmsg $chan "($ai(tmp)) En tunne h‰nt‰."
   return 0
  }
 } elseif {$ai(user) != 0} {
  set hand [nick2hand $ai(user)]
  set ai(oikat [lindex [split [chattr $hand $chan] |] 1]
  putmsg $chan ":: $ai(user) :: $ai(oikat) @ $chan ::"
  return 1
 } else {
  if {[nick2hand $nick] != "" && [nick2hand $i] != "*"} {
   set ai(oikat) [lindex [split [chattr [nick2hand $nick] $chan] |] 1]
   putmsg $chan ":: $nick\([nick2hand $nick]) :: $ai(oikat) @ $chan ::" 
   return 1
  } else { putmsg $chan "En tunne sinua $nick."; return 0 }
 }
}
proc ai:give {nick hand chan text} {
 global ai; set tmp 0
 if {[regexp -nocase {(op|@|\+o|Âp)} "$text"] && ([matchattr $hand o|o $chan] || [isop $nick $chan])} {
  foreach i $text {
   if {[onchan $i $chan] && ![isop $i $chan]} { pushmode $chan +o $i; set tmp 1 }
  }
  if {!$tmp && ![isop $nick $chan]} {
   pushmode $chan +o $nick
   return 1
  }
 } elseif {[regexp -nocase {(voice|\+v|‰‰ni)} "$text"] && ([matchattr $hand vo|vo $chan] || [isop $nick $chan])} {
  foreach i $text {
   if {[onchan $i $chan] && ![isvoice $i $chan]} { pushmode $chan +v $i; set tmp 1 }
  }
  if {!$tmp && ![isvoice $nick $chan]} {
   pushmode $chan +v $nick
   return 1
  }
 } elseif {[regexp -nocase {(ban|\+b)} "$text"] && ([matchattr $hand o|o $chan] || [isop $nick $chan])} {
  set banmask 0
  foreach i $text {
   if {[onchan $i $chan]} { pushmode $chan +b [maskhost [getchanhost $i]]; return 1 }
   if {[string match -nocase "*?*!*?*@*?*" $i]} { set banmask $i }
  }
  putmsg $chan $banmask
  if {$banmask != 0} { pushmode $chan "+b [join $banmask]" }
  return 1
 }
}

