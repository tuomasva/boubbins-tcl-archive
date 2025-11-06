#bind pubm - "#suomi *" stats:friend
proc stats:friend {nick host hand chan text} {
 if {[matchattr $hand f|f $chan]} {return 0}
 set shand [nick2suser $nick $chan]
 set words [getstats $shand $chan words]
 if {$words>=10000} {
  if {[string length [nick2hand $nick]]>1} {
   chattr $hand |f $chan
   putmsg $nick "Olet saavuttanut ystävätason $chan kanavalla (automaattinen viesti)"
   putmsg boubbin "$nick ($hand) @ #suomi, 10k sanaa ajassa: [getstats [nick2suser $nick $chan] $chan minutes] min -> +fo"
   return 1
  } elseif {[nick2hand $nick]=="*"} {
   if {![validuser $nick]} {adduser $nick [maskhost [getchanhost $nick]]; set usedhandle [nick2hand $nick]} {set usedhandle $nick}
   addhost $usedhandle [maskhost [getchanhost $nick]]
   chattr $usedhandle |f $chan
   putmsg $nick "Olet saavuttanut ystävätason $chan kanavalla (automaattinen viesti)"
   putmsg boubbin "$nick ($hand) @ #suomi, 10k sanaa ajassa: [getstats [nick2suser $nick $chan] $chan minutes] min -> +fo"
   return 1
  } else {return 0}
 } else {return 0}
}

