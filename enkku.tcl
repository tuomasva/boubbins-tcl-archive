set enkku(kannu) #ENKLANNIN-ABEILLE-SANAPELEI

bind pub - !enkku pub:enkku
proc pub:enkku {nick host hand chan text} {
 if {$text>30} {putmsg $chan "liikaa kierroksii homo... vitu pelle abi, ettoo salee saamas lakkei"; return 0}
 global enkku oikein
 set enkku(kierrokset) $text
 set enkku(on) 1
 set enkku(kierros) 0
 array unset oikein *
 enkku:dbload
 qputmsg $chan "ok alotetaan homot, pelaata ($text) kierrost ja sit mä haluun nopeit arvauksii!!"
 qputmsg $enkku(kannu) "hahahhahhhahaaa ;PPPPPPPPPPPPPPPP vittu :PPPP"
 qputmsg $enkku(kannu) "vittu mä oon jurreis ÖPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP HAAH ;;D :P"
 utimer 6 enkku:kierros
}
proc enkku:dbload {} {
 global enkku enkkus
 set file [open db/finn.db r]
 set raw [read -nonewline $file]
 close $file
 foreach i [split $raw \n] {
  putlog $i
  set sana [lindex [split $i _] 0]
  set merk [lindex [split $i _] end]
  set sana [string map {" " +} $sana]
  regsub -all -- {\((.*?)\)} $merk "" g
  set g [split [string map {| ""} $g] :]
  putlog "enkkus($sana) = $g"
  set enkkus($sana) "$g"
 }
 return 1
}
proc qputmsg {target text} {putquick "PRIVMSG $target :$text"}
proc enkku:aika {} {
 global enkku
 qputmsg $enkku(kannu) "lol kukaaa abi ei vaastannu................................."
 if {$enkku(kierros)!=$enkku(kierrokset)} {utimer 5 enkku:kierros} {enkku:loppu}
}
proc enkku:kierros {} {
 global enkku enkkus
 incr enkku(kierros) 
 if {$enkku(kierros)==$enkku(kierrokset)} {qputmsg $enkku(kannu) "noni vittu vika vitun kierros"}
 set sanat [llength [array names enkkus]]
 set sanaindex [rand $sanat]
 set enkku(sana) [lindex [array names enkkus] $sanaindex]
 set enkku(merkitykset) $enkkus($enkku(sana))
 qputmsg $enkku(kannu) "!sana \002$enkku(sana)\002"
 bind pubm - "#ENKLANNIN-ABEILLE-SANAPELEI *" enkku:pubm
 set enkku(timer) [utimer 25 enkku:aika]
 return 0
}
proc enkku:pubm {nick host hand chan text} {
 global enkku enkkus oikein
 if {[strlwr $chan]==[strlwr $enkku(kannu) ]} {
  set text [strlwr $text]
  set text [encoding convertto $text]
  putlog "ARVAUS: $text <<>> $enkku(merkitykset)"
  if {[lsearch -exact $enkku(merkitykset) $text]>=0} {
   unbind pubm - "#ENKLANNIN-ABEILLE-SANAPELEI *" enkku:pubm
   qputmsg $enkku(kannu) "\0034YEAH LOL $nick saat salee [rand 4]L :ää ylppäreist!"
   killutimer $enkku(timer)
   if {[info exists oikein($nick)]} {incr oikein($nick)} {set oikein($nick) 1}
   if {$enkku(kierros)!=$enkku(kierrokset)} {utimer 5 enkku:kierros} {enkku:loppu}
  }
 }
}
proc enkku:loppu {} {
 global enkku oikein
 qputmsg $enkku(kannu) "Vtitu nyt loppu lontoo saatana, tässö pisteet:"
 qputmsg $enkku(kannu) "vituttaa kaikki neekerit ja somalit ku ne ei osaa ku aukee turpaansa!"
 set top {}
 putlog "[array names oikein]"
 foreach i [array names oikein] {
  lappend top "$i $oikein($i)"
 }
 putlog $top
 set top10 [lsort -real -decreasing -index 1 $top]
 qputmsg $enkku(kannu) "Top10: $top10"
 qputmsg $enkku(kannu) "pelasitte muuten iha vitun paskasti vitun kusipää homot vittu mä oon käsnnis :PPPPPPPPPPPPPPPPPPPp"
}
