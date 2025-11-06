bind time - "*3 * * * *" top10:todaywrite
bind pubm - "#suomi.testi *" top10:log
bind pub - !statsit top10:statout
bind pub - !huippu10 top10:topten


proc top10:todaywrite {min hour day mon year} {
 if {[top10:writestats]} {
  putlog "Statsit tallenettu onnistuneesti"
 } else { 
  putlog "VIRHE tallennettaessa statseja!"
  return 0
 }
 if {$hour == "05" && $min == "03"} {
  top10:erasetoday
 }
}

proc top10:erasetoday {} {
 foreach i [userlist |S #suomi.testi] {
  if {[top10:hastodayentrys $i]} {
   setuser $i xtra tlines ""
   setuser $i xtra twords ""
   setuser $i xtra tchrs ""
  }
 }
}

proc top10:writestats {} {
 if {[file exists top.ten]} {
  exec rm -rf top.ten
 } else { putserv "PRIVMSG #suomi.testi :statsit loggantuvat @ top.ten" }
 foreach i [userlist |S #suomi.testi] {
  if {[top10:hastodayentrys $i]} {
   if {[info exists top10]} {
    set top10 "$top10 [list "[lindex [split [top10:getstats $i]] 1] $i"]"
   } else { set top10 "[list "[lindex [split [top10:getstats $i]] 1] $i"]" }
  }
 }
 set top10 [lrange $top10 0 9]
 set top10 "[lsort -decreasing -integer -index 0 "$top10"]"
 set file "[open top.ten w]"
 foreach i $top10 {
  set nick "[lindex [split $i] 1]"
  set stat "[lindex [split $i] 0]"
  puts $file "$stat\::$nick"
 }
 close $file
 return 1
}

proc top10:hastodayentrys {hand} {
 if {[getuser $hand xtra twords] != ""} { return 1 } else { return 0 }
}

proc top10:topten {nick host hand chan text} {
 if {$text != ""} {
  set type "[lindex [split $text] 0]"
  if {$type == "rivit"} {
   set type 1; set stype "rivej‰"
  } elseif {$type == "sanat"} {
   set type 2; set stype "sanoja"
  } elseif {$type == "kirjaimet"} {
   set type 3; set stype "kirjaimia"
  } else { set type 0 }
  if {$type == 0} { putserv "PRIVMSG $chan :$nick Stats typpi‰ [join $text] ei ole. Stats tyypit ovat rivit, sanat tai kirjaimet."; return 0 }
  set type "[expr $type - 1]"
 } else { set stype rivej‰; set type 0 }
 foreach i [userlist |S $chan] {
  if {[top10:hasentrys $i]} {
   if {[info exists top10]} {
    set top10 "$top10 [list "[lindex [split [top10:getstats $i]] $type] $i"]"
   } else { set top10 "[list "[lindex [split [top10:getstats $i]] $type] $i"]" }
  }
 }
 set top10 [lrange $top10 0 9]
 set top10 "[lsort -decreasing -integer -index 0 "$top10"]"
 set x 0
 foreach i $top10 {
  incr x
  if {[info exists topten]} {
   set topten "$topten :: \002$x.\002 [lindex [split $i] 1]([lindex [split $i] 0])"
  } else { set topten ":: \002$x.\002 [lindex [split $i] 1]([lindex [split $i] 0])" }
 }
 putmsg $chan "Eniten $stype [join $topten] ::"
 return 1
}


proc top10:statout {nick host hand chan text} {
 if {$chan == "#suomi.testi"} {
  if {[top10:hasentrys $hand]} {
   set pos [top10:getpos "[string tolower $hand]" $chan]
   set stats [top10:getstats $hand]
   set lines [lindex [split $stats] 0]
   set words [lindex [split $stats] 1]
   set chrs [lindex [split $stats] 2]
   set poslines "[lindex [split $pos] 0]"
   set poswords "[lindex [split $pos] 1]"
   set poschrs "[lindex [split $pos] 2]"
   putserv "PRIVMSG $chan ::: $nick\($hand) :: Rivit $lines :: Sanat $words :: Kirjaimet $chrs :: Sijoutus rivit $poslines :: Sijoitus sanat $poswords :: Sijoitus kirjaimet $poschrs ::"
   return 1
  } else { putserv "PRIVMSG $chan :$nick sinulla ei ole statseja."; return 0 }
 } else { return 0 }
}

proc top10:getpos {hand chan} {
 foreach i [userlist |S $chan] {
  if {[top10:hasentrys $i]} {
   if {[info exists poslines]} {
    set poslines "$poslines [list "[lindex [split [top10:getstats $i]] 0] $i"]"
   } else { 
    set poslines "[list "[lindex [split [top10:getstats $i]] 0] $i"]"
   }
   if {[info exists poswords]} {
    set poswords "$poswords [list "[lindex [split [top10:getstats $i]] 1] $i"]"
   } else {
    set poswords "[list "[lindex [split [top10:getstats $i]] 1] $i"]"
   }
   if {[info exists poschrs]} {
    set poschrs "$poschrs [list "[lindex [split [top10:getstats $i]] 2] $i"]"
   } else {
    set poschrs "[list "[lindex [split [top10:getstats $i]] 2] $i"]"
   }
  }
 }
 set poslines "[lsort -decreasing -integer -index 0 "$poslines"]"
 set poswords "[lsort -decreasing -integer -index 0 "$poswords"]"
 set poschrs "[lsort -decreasing -integer -index 0 "$poschrs"]"
 set x 0
 foreach i $poslines {
  incr x
  set nick [lindex [split $i] 1]
  set stat [lindex [split $i] 0]
  if {[string tolower $nick] == $hand} {
   set posl "[join $x]"
   break
  }
 }
 set x 0
 foreach i $poswords {
  incr x
  set nick [lindex [split $i] 1]
  set stat [lindex [split $i] 0]
  if {[string tolower $nick] == $hand} {
   set posw "$x"
   break
  }
 }
 set x 0
 foreach i $poschrs {
  incr x
  set nick [lindex [split $i] 1]
  set stat [lindex [split $i] 0]
  if {[string tolower $nick] == $hand} {
   set posc "$x"
   break
  }
 }
 return "$posl $posw $posc"
}

proc top10:log {nick host hand chan text} {
 if {[nick2hand $nick] == "*"} {
  top10:adduser $nick $host
  set hand "[nick2hand $nick]"
 }
 set words "[llength $text]"
 set lines "1"
 set chrs "[string length "$text"]"
 if {[top10:hasentrys $hand]} {
  set userwords [getuser $hand xtra words]
  set userlines [getuser $hand xtra lines]
  set userchrs [getuser $hand xtra chrs]
  if {[top10:append $hand $userwords $userlines $userchrs $words $lines $chrs]} { 
   return 1
  }
 }
}
proc top10:getstats {hand} {
 if {[validuser $hand]} {
   set userwords [getuser $hand xtra words]
   set userlines [getuser $hand xtra lines]
   set userchrs [getuser $hand xtra chrs]
   return "$userlines $userwords $userchrs"
 } else { return 0 }
}
proc top10:append {hand userwords userlines userchrs words lines chrs} {
 setuser $hand xtra words "[expr $userwords + $words]"
 setuser $hand xtra lines "[expr $userlines + $lines]"
 setuser $hand xtra chrs "[expr $userchrs + $chrs]"
 setuser $hand xtra twords "[expr $userwords + $words]"
 setuser $hand xtra tlines "[expr $userlines + $lines]"
 setuser $hand xtra tchrs "[expr $userchrs + $chrs]"
 return 1 
}
proc top10:hasentrys {hand} {
 if {[getuser $hand xtra words] != "*"} { return 1 }
 return 0
}
proc top10:adduser {nick host} {
 set usednick "[string range $nick 0 8]"
 if {[validuser $usednick]} {
  if {[addhost $usednick [maskhost [getchanhost $nick]]]} {
   return 1
  } else {
   putserv "PRIVMSG #suomi.testi :ei voinu lis‰‰ maskii jo lis‰tylle uuserille, error :("
   return 0
  }
 } elseif {[adduser $usednick [maskhost [getchanhost $nick]]]} {
  chattr $usednick |S #suomi.testi
  return 1 
 } else {
  putserv "PRIVMSG #suomi.testi :ei voinu lis‰t‰ uutta k‰ytt‰j‰‰, virhe :("; return 0 
 }
}

