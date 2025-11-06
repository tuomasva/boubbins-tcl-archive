###

set greet(kanavat) ""
set greet(kanavat-ei) "#help #help.script #matsi #tcl #eggdrop.support"
set greet(aika) "360"
set greet(binds) {!greet .greet -greet}
set greet(flagit) "f|f"

###

foreach i $::greet(binds) {bind pub $::greet(flagit) $i greet:aseta}
bind join - "#*" greet:join

###

proc greet:aikaeioo {hand chan} {
 global greet
 set unixwanha [getuser $hand xtra greet-$chan-aika]
 if {$unixwanha==""} {return 0}
 set vahintaa [expr ([unixtime]-$unixwanha)/60]
 if {$vahintaa >= 360} {
  return 0
 } else {
  return 1
 }
}

proc greet:join {nick host hand chan} {
 global greet
 if {$hand=="*"||$hand==""} {return 0}
 if {[onchansplit $nick]||[greet:aikaeioo $hand $chan]} {return 0}
 if {[getuser $hand xtra greet-$chan]==""} {return 0};
 if {(([lsearch $greet(kanavat) [strlwr $chan]]>0)||($greet(kanavat)==""))&&([lsearch $greet(kanavat-ei) [strlwr $chan]]=="-1")} {
  set info [getuser $hand xtra "greet-$chan"]
  if {[string length $info]>0} {
   putmsg $chan "\$$hand\$ $info"
   setuser $hand xtra "greet-$chan-aika" "[unixtime]"
   return 2
  }
 } else {return 0}
}

proc greet:aseta {nick host hand chan text} {
 global greet
 if {$text==""} { putnotc $nick "Käyttö: !greet <viesti> | Poistaaksesi greet-viestisi käytä -p valitsinta"; return 0}
 if {$hand=="*"||$hand==""} {return 0}
 if {(([lsearch $greet(kanavat) [strlwr $chan]]>0)||($greet(kanavat)==""))&&([lsearch $greet(kanavat-ei) [strlwr $chan]]=="-1")} {
  if {$text=="-p"} {
   setuser $hand XTRA greet-$chan ""
   putmsg $chan "Viesti poistettu"
   return 0
  }
  set greet1 $text
  setuser $hand XTRA greet-$chan "$greet1"
  setuser $hand xtra greet-$chan-aika "1"
  putmsg $chan "nickin $nick ($hand) greet -> '$greet1'"
  return 2
 } else {
  return 0
 }
 return 1
} 


