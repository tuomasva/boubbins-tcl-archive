bind join - "#suomi *" join:intti
proc join:intti {nick host hand chan} {
 return 0
 global inttijoin
 set inttijoin(inc) "1suomij"
 set inttijoin(cnt) [getuser $inttijoin(inc) XTRA suomijoin]
 incr inttijoin(cnt)
 setuser $inttijoin(inc) XTRA suomijoin "$inttijoin(cnt)"
 set inttijoin(current) "[getsuomijoin $nick]"
 if {[onchansplit $nick]} { return }
 if {[matchattr $hand b]} { return }
 if {[isbotnick $nick]} { return }
 set var "Hyv‰‰ [getvrkaika [lindex [split [time] :] 0]]"
 if {$inttijoin(current)} {
  putnotc $nick "$var $nick! Tervetuloa kanavalle! Olet $inttijoin(cnt). vierailija kanavalla, ja t‰m‰ on $inttijoin(current). vierailusi kanavalla! Viihdy! ( :: http://bot.daug.newt:1255/suomi :: )"
 } else {
  putnotc $nick "$var $nick! Tervetuloa kanavalle! Olet $inttijoin(cnt). vierailija kanavalla! Viihdy! ( http://bot.daug.net:1255/intti )"
 }
}
proc getsuomijoin {nick} {
 if {[nick2hand $nick] == "*"} {
  if {[adduser [string range $nick 0 8] [maskhost [getchanhost $nick]]]} {
   setuser [nick2hand $nick] XTRA suomijoin 1
  } elseif {[validuser [string range $nick 0 8]]} {
   if {[adduser [string range $nick 0 7][rand 9] [maskhost [getchanhost $nick]]]} {
    setuser [nick2hand $nick] XTRA suomijoin 1
   } else { putlog "inttijoin: Ei voitu lis‰t‰ joinaavaa k‰ytt‰j‰‰, hand($nick) k‰ytˆss‰?"; return 0 }
  } else { putlog "inttijoin: K‰ytt‰j‰‰ ei voitu lis‰t‰, koska hand($nick) exists (valhe)"; return 0 }
 } else {
  set tmp [getuser [nick2hand $nick] XTRA suomijoin]
  if {[string length $tmp]} {
   incr tmp
   setuser [nick2hand $nick] XTRA suomijoin $tmp
   return "$tmp"
  } else {
   set tmp 1
   setuser [nick2hand $nick] XTRA suomijoin $tmp
   return $tmp
  }
 }
}
proc getvrkaika {tunti} {
 if {$tunti < 6} { return "yˆt‰" }
 if {$tunti < 12} {return "huomenta" }
 if {$tunti < 18} { return "p‰iv‰‰" }
 if {$tunti <= 23} { return "iltaa" }
 return "vuorokauden aikaa"
}

