bind join - "*" autorejoin:join
bind kick - "*" autorejoin:kick
proc autorejoin:kick {kicker host hand chan nick reason} {
 global auto
 if {[strlwr $chan]!="#suomi"} {return 0}
 if {[isop $nick $chan]||[isvoice $nick $chan]||[iso $nick $chan]||[matchattr [nick2hand $nick] fv|fv $chan]} {return 0}
 set auto($nick) [unixtime]
}
proc autorejoin:join {nick host hand chan} {
 global auto
 if {[info exists auto($nick)]} {
  set vali [expr [unixtime]-$auto($nick)]
  unset auto($nick)
  if {$vali<=3} {newchanban $chan [maskhost [getchanhost $nick]] $::botnick "autorejoined after getting kicked, not that smart indeed (60min ban)" 60}
 }
}
