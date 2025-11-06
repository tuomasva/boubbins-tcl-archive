set trivia(file) "db/trivia.txt"
set trivia2(file) "db/trivia2.txt"

bind pub - !gethack trivia:gh

bind pubm - "#idlaa *" trivia:pubm
bind pub -  "!r" trivia:pub

bind pubm - "#tietovisa *" trivia2:pubm
bind pub -  "!t" trivia2:pub

proc trivia:gh {nick host hand chan text} {
 if {$chan!="#sme05l"} {return 0}
 set send [dccsend scripts/trivia.mrc $nick] 
 if {$send==0} {
  putmsg $chan "yeah socket luotiin onnistuneesti, jos filu ei silti valu niin -> /dccignore OFF -> !gethack"
  putmsg $chan "$nick: kun tiedosto on valmis, sijoita se mIRC kansioosi ja lataa se komennolla /load -rs trivia.mrc"
  return 0}
 if {$send==3} {putmsg $chan "$nick: sulle pitäis lähettää trivia.mrc, mut en jostain syystä löydä sitä"; return 0}
 if {$send==2} {putmsg $chan "$nick: socket ei aukee, kato ettei sun palomuurit vedä itä-blockkii dcc:tä ja mun sorry äässiä"; return 0}
}

proc trivia:pub {nick host hand chan text} {
 global trivia triviahack
 set chan [strlwr $chan]
 if {$chan!="#sme05l"} {return 0}
 if {[trivia:secure]} {putmsg $chan "Suojaus ei toiminut. Korjaa tilanne käsin!"; return 0}
 if {$text=="hackme"} {
  if {[info exists triviahack($hand)]} {
   putmsg $chan "sä oot jo hackmode huara, 'hackoff' poistaa moden"
   return 0
  }
  if {[info exists trivia(hackers)]} {incr trivia(hackers)} {set trivia(hackers) 1}
  set triviahack($hand) 1
  putmsg $chan ": $nick @ hackmode, ole kuitenkin luollonnillen!"
  return 0
 } elseif {$text=="hackoff"} {
  if {[info exists triviahack($hand)]} {
   unset triviahack($hand)
   incr trivia(hackers) -1
   putmsg $chan ": $nick hackmode off :"
   return 0
  } else {putmsg $chan "lol, et ees oo hackmodes huara"; return 0 }
 }
 set tiedot [trivia:haevastaus $text]
 if {$tiedot==""} {return 0}
 if {$tiedot=="-1"} {putmsg #sme05l "Tuohon kysymykseen ei ole vielä vastausta"; return 0}
 set kysymysabc [lindex [split $tiedot :] 1]
 set vastaus [lindex [split $tiedot :] end]
 set kysymys [lindex [split $tiedot :] 0]
 putmsg #sme05l ": Trivia kysymys ($kysymys) :: $vastaus  :: ($kysymysabc)"
}
proc trivia:secure {} {
 set chan #sme05l
 if {![botisop $chan]} {return 1}
 foreach i [chanlist #sme05l] {
  if {[isop $i $chan]||[iso $i $chan]||[isvoice $i $chan]} {continue}
  newchanban $chan [maskhost [getchanhost $i]] $::botnick "taking out the trash.." 10 sticky
 }
 return 0
}
proc trivia:haevastaus {numero} {
 global trivia
 if {![file exists $trivia(file)]} {return 0}
 set file [open $trivia(file) r]
 set raw [read -nonewline $file]
 close $file
 if {$numero==""} {
  set onjo [llength [split $raw \n]]
  set total 22213
  set prosent [round [expr $onjo/$total\.0*100] 1]
  set aika [clock scan "2006-11-23 14:17"]
  set wpm [expr $onjo.0/(([unixtime]-$aika.0)/60.0)]
  set wpm [lindex [split $wpm .] 0].[string range [lindex [split $wpm .] end] 0 1]
  set wps [expr $onjo.0/(([unixtime]-$aika.0))]
  set wps [lindex [split $wps .] 0].[string range [lindex [split $wps .] end] 0 3]
  set kesto [_duration [expr [unixtime]-$aika]]
  set unique [_duration [expr (($total-$onjo)/$wpm)*60.0]]
  if {[info exists trivia(onjo)]} {set onjos $trivia(onjo)} {set onjos 0}
  putmsg #sme05l ": Trivia (#idlaa) vastauksia: $onjo/$total ($prosent\%) : Samoja tullut ($onjos) kpl : Hackattu ($trivia(hackattu)) : Minuutissa ($wpm) : Kerätty ($kesto) : Jäljellä (unique $unique)"
  return ""
 }
 foreach i [split $raw \n] {
  set kysymys [lindex [split $i :] 0]
  if {$kysymys==$numero} {
   return $i
  } else {continue}
 }
 return "-1"
}
proc trivia:dohack {numero} {
 global trivia triviahack
 if {[info exists trivia(hackers)]} {set kpl1 $trivia(hackers)}
 set kpl2 [llength [array names triviahack]]
 if {$kpl1!=$kpl2} {putmsg #sme05l "TRIVIA: \$trivia(hackers) $kpl2, triviahack() $kpl1"
  set trivia(hackers) 0; array unset triviahack; return 0
 }
 set vastaus [lindex [split [trivia:haevastaus $numero] :] end]
 foreach i [array names triviahack] {
  if {[onchan [hand2nick $i] #sme05l]} {
   putlog "Sending trivia hack answer ($vastaus) to hand $i ([hand2nick $i])"
   putquick "PRIVMSG [hand2nick $i] :-RrrR132232323 $vastaus"
   if {[info exists trivia(hackattu)]} {incr trivia(hackattu)} {set trivia(hackattu) 1}
  } else {unset triviahack($i); putlog "Hacking empty ($i) .. unsetted"; continue}
 }
 return 1
}
proc trivia:pubm {nick host hand chan text} {
 global trivia
 if {$nick=="|trivia|"||$nick=="||trivia||"} {
  set text [encoding convertto $text]  
  set text [strlwr [stripcodes bcruag $text]]
  if {[info exists trivia(lol)]} {
   unset trivia(lol)
   append trivia(waiting) ":$text"
   return 0
  } 
  if {[string match -nocase "*=== Kysymys */*  ==*" $text]} {
   if {[info exists trivia(waiting)]} {return 0}
   set kysymys [trivia:poimikysymys $text]
   if {[trivia:onjo $kysymys]==0} {
    set trivia(waiting) "$kysymys"
    set trivia(lol) 1
    return 1
   } else {
    trivia:dohack $kysymys
    return 0
   }
  } elseif {[string match -nocase "*oikea vastaus oli ?*" $text]} {
   set vastaus [trivia:poimioikea $text]
   if {[info exists trivia(waiting)]} {
    #set tmp [lindex [split $trivia(waiting) :] 0]
    #set trivia($tmp) "[lindex [split $trivia(waiting) :] 1]:$vastaus"
    append trivia(waiting) ":$vastaus"
    trivia:tallenna
    unset trivia(waiting)
    return 1
   } {return 0}
  } else {return 0}
 } else {return 0}
}
proc trivia:tallenna {} {
 global trivia
 if {[info exists trivia(waiting)]} {
  set file [open $trivia(file) a]
  puts $file $trivia(waiting)
  close $file
  return 1
 } else {return 0}
}
proc trivia:poimikysymys {text} {
 set text [string map {= ""} $text]
 set text [split $text /]
 set kysymys [lindex $text 0]
 set kysymys [lindex $kysymys end]
 set kysymys [string map {" " ""} $kysymys]
 return $kysymys
}
proc trivia:poimioikea {text} {
 set saatu 0
 set text [strlwr $text]
 foreach i "[split $text !]" {
  if {[string match " oikea vastaus oli ?*" $i]} {
   set saatu 1
   set vastaus [lindex [split $i .] 0]
   set vastaus [lrange $vastaus 3 end]
   break
  } else {continue}
 }
 if {$saatu==1} {
  return "$vastaus"
 } else {
  foreach i [split $text .] {
   if {[string match " oikea vastaus oli ?*" $i]} {
    set saatu 1
    set vastaus [lrange $i 3 end]
    break
   } else { continue }
  } 
  if {$saatu==1} {
   return "$vastaus"
  } else {
   foreach i [split $text ?] {
    if {[string match " oikea vastaus oli ?*" $i]} {
     set saatu 1
     set vastaus [lindex [split $i .] 0]
     set vastaus [lrange $vastaus 3 end]
     break
    } else {continue}
   }
   if {$saatu==1} {
    return "$vastaus"
   } else {
    foreach i "[split $text ,]" {
     if {[string match " oikea vastaus oli ?*" $i]} {
      set saatu 1
      set vastaus [lindex [split $i .] 0]
      set vastaus [lrange $vastaus 3 end]
      break
     } else {continue}
    }
    if {$saatu==1} {
     return "$vastaus"
    } else {return ""}
   }
  }
 }
}
proc trivia:onjo {numero} {
 global trivia
 if {[file exists $trivia(file)]} {
  set file [open $trivia(file) r]
  set raw [read -nonewline $file]
  close $file
  foreach i [split $raw \n] {
   set gets [lindex [split $i :] 0]
   if {$gets==$numero} {
    if {[info exists trivia(onjo)]} {
     incr trivia(onjo)
    } else {set trivia(onjo) 1}
    return 1
   }
  } 
  return 0
 } else {return 0}
}
proc round {luku desimaalit} {
 if {[string is digit $luku]||[string length [lindex [split $luku .] 1]]==$desimaalit} {return $luku}
 if {[string is digit [string map -nocase {, "" . ""} $luku]]} {
  set luku [string map {, .} $luku]
  set vasen [lindex [split $luku .] 0]
  set oikea [string range [lindex [split $luku .] 1] 0 [expr $desimaalit -1]]
  set tmp [string range [lindex [split $luku .] 1] $desimaalit $desimaalit]
  if {$tmp>=5} {incr oikea}
  set luku $vasen.$oikea
  return $luku
 }
}
proc _duration {seconds} {
 set tmp [string map {. ""} $seconds]
 if {![string is digit $tmp]} {return "error: ($tmp) should be _duration seconds"; return 0}
 set duration [duration $seconds]
 set duration [string map {" years" "y " " year" "y " " weeks" "w " " week" "w " " days" "d " " day" "d " hour" "h " " hours" "h " " minutes" "m " " minute" "m " " seconds" "s " second" "s "} $duration]
 set duration [string trimright $duration]
 return $duration
 # 68 years 5 weeks 3 hours 14 minutes 7 seconds
}
proc trivia2:pub {nick host hand chan text} {
 global trivia2 triviahack2
 set chan [strlwr $chan]
 if {$chan!="#sme05l"} {return 0}
 if {[trivia:secure]} {putmsg $chan "Suojaus ei toiminut. Korjaa tilanne käsin!"; return 0}
 if {$text=="hackme"} {
  if {[info exists triviahack2($hand)]} {
   putmsg $chan "sä oot jo hackmode huara, 'hackoff' poistaa moden"
   return 0
  }
  if {[info exists trivia2(hackers)]} {incr trivia2(hackers)} {set trivia2(hackers) 1}
  set triviahack2($hand) 1
  putmsg $chan ": $nick @ hackmode, ole kuitenkin luollonnillen!"
  return 0
 } elseif {$text=="hackoff"} {
  if {[info exists triviahack2($hand)]} {
   unset triviahack2($hand)
   incr trivia2(hackers) -1
   putmsg $chan ": $nick hackmode off :"
   return 0
  } else {putmsg $chan "lol, et ees oo hackmodes huara"; return 0 }
 }
 set tiedot [trivia2:haevastaus $text]
 if {$tiedot==""} {return 0}
 if {$tiedot=="-1"} {putmsg #sme05l "Tuohon kysymykseen ei ole vielä vastausta"; return 0}
 set kysymysabc [lindex [split $tiedot :] 1]
 set vastaus [lindex [split $tiedot :] end]
 set kysymys [lindex [split $tiedot :] 0]
 putmsg #sme05l ": Trivia kysymys ($kysymys) :: $vastaus  :: ($kysymysabc)"
}
proc trivia2:onjo {numero} {
 global trivia2
 if {[file exists $trivia2(file)]} {
  set file [open $trivia2(file) r]
  set raw [read -nonewline $file]
  close $file
  foreach i [split $raw \n] {
   set gets [lindex [split $i :] 0]
   if {$gets==$numero} {
    if {[info exists trivia2(onjo)]} {
     incr trivia2(onjo)
    } else {set trivia2(onjo) 1}
    return 1
   }
  }
  return 0
 } else {return 0}
}
proc trivia2:pubm {nick host hand chan text} {
 global trivia2
 if {[strlwr $nick]=="tietovisa"} {
  set text [encoding convertto $text]
  set text [strlwr [stripcodes bcruag $text]]
  if {[info exists trivia2(lol)]} {
   unset trivia2(lol)
   append trivia2(waiting) ":$text"
   return 0
  }
  if {[string match -nocase "*=== Kysymys */*  ==*" $text]} {
   if {[info exists trivia2(waiting)]} {return 0}
   set kysymys [trivia:poimikysymys $text]
   if {[trivia2:onjo $kysymys]==0} {
    set trivia2(waiting) "$kysymys"
    set trivia2(lol) 1
    return 1
   } else {
    trivia2:dohack $kysymys
    return 0
   }
  } elseif {[string match -nocase "*oikea vastaus oli ?*" $text]} {
   set vastaus [trivia:poimioikea $text]
   if {[info exists trivia2(waiting)]} {
    #set tmp [lindex [split $trivia2(waiting) :] 0]
    #set trivia($tmp) "[lindex [split $trivia2(waiting) :] 1]:$vastaus"
    append trivia2(waiting) ":$vastaus"
    trivia2:tallenna
    unset trivia2(waiting)
    return 1
   } {return 0}
  } else {return 0}
 } else {return 0}
}
proc trivia2:tallenna {} {
 global trivia2
 if {[info exists trivia2(waiting)]} {
  set file [open $trivia2(file) a]
  puts $file $trivia2(waiting)
  close $file
  return 1
 } else {return 0}
}
proc trivia2:dohack {numero} {
 global trivia2 triviahack2
 set kpl1 $trivia2(hackers)
 set kpl2 [llength [array names triviahack2]]
 if {$kpl1!=$kpl2} {putmsg #sme05l "TRIVIA: hackaajat2(array) $kpl2, hackaajat2(incr var) $kpl1"
  set trivia2(hackers) 0; array unset triviahack2; return 0
 }
 set vastaus [lindex [split [trivia2:haevastaus $numero] :] end]
 foreach i [array names triviahack2] {
  if {[onchan [hand2nick $i] #sme05l]} {
   putlog "Sending trivia hack answer ($vastaus) to hand $i ([hand2nick $i])"
   putquick "PRIVMSG [hand2nick $i] :-RrrR132232324 $vastaus"
   if {[info exists trivia2(hackattu)]} {incr trivia2(hackattu)} {set trivia2(hackattu) 1}
  } else {unset triviahack2($i); putlog "Hacking empty ($i) .. unsetted"; continue}
 }
 return 1
}
proc trivia2:haevastaus {numero} {
 global trivia2
 if {![file exists $trivia2(file)]} {return 0}
 set file [open $trivia2(file) r]
 set raw [read -nonewline $file]
 close $file
 if {$numero==""} {
  set onjo [llength [split $raw \n]]
  set total 9775
  set prosent [round [expr $onjo/$total\.0*100] 1]
  set aika [clock scan "2006-12-23 14:28"]
  set wpm [expr $onjo.0/(([unixtime]-$aika.0)/60.0)]
  set wpm [lindex [split $wpm .] 0].[string range [lindex [split $wpm .] end] 0 1]
  set wps [expr $onjo.0/(([unixtime]-$aika.0))]
  set wps [lindex [split $wps .] 0].[string range [lindex [split $wps .] end] 0 3]
  set kesto [_duration [expr [unixtime]-$aika]]
  set unique [_duration [expr (($total-$onjo)/$wpm)*60.0]]
  if {[info exists trivia2(onjo)]} {set onjos $trivia2(onjo)} {set onjos 0}
  if {[info exists trivia2(hackattu)]} {incr trivia2(hackattu)} {set trivia2(hackattu) 0}
  putmsg #sme05l ": Trivia (#tietovisa) vastauksia: $onjo/$total ($prosent\%) : Samoja tullut ($onjos) kpl : Hackattu ($trivia2(hackattu)) : Minuutissa ($wpm) : Kerätty ($kesto) : Jäljellä (unique $unique)"
  return ""
 }
 foreach i [split $raw \n] {
  set kysymys [lindex [split $i :] 0]
  if {$kysymys==$numero} {
   return $i
  } else {continue}
 }
 return "-1"
}
