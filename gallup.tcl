 ############################
#       Gallup.tcl v1.4      #
# BouBBIN #tcl.fi @ QuakeNet # 
 ############################

#########################################################################
#									#
# Gallup 1.4								#
# 									#
# M‰‰ritellyll‰ k‰skyll‰ asettaa uuden gallupin kanavalle.		#
# kaikki kanavalla olijat voivat vastata galluppiin komennoilla:	#
# jotka voidaan asettaa alla olevaan configgiin tai ne voidaan vaihtaa	#
# kanavalla "lennossa", t‰m‰ mahdollistaa monipuolisemmat kysymykset    #
# esimerkiksi vain vaihtoehdot !kyll‰ !ei ja !dunno eiv‰t yhteensovi    #
# vaihtoehtokysymysten kanssa (oletko nainen vai mies?)			#
# oletusarvoina !kyll‰, !ei ja !dunno					#                     	
#									#
# Kaikki ‰‰net ker‰t‰‰n, ja niist‰ luodaan tilasto joka kerrotaan	#
# kanavalle !tilanne komennolla.					#
#									#
# Lis‰ksi ominaisuus jolla voidaan tallentaa vanhat gallupit teksti-    #
# tiedostoon, ja niit‰ voi katsella esimerkiksi inertent selaimella	#
#									#
#########################################################################



###################################################################################################
#
# :: Conf ::
#
###################################################################################################


###################################################################################################
#
# Yleiset:
#
#
# Aseta t‰h‰n kanava jossa galluppia ker‰t‰‰n:
set gallup(kannu) "#suomi"


# Scripta k‰ytt‰‰ botin userfile‰, tietynlaisen tiedon tallentamiseen.
# t‰h‰n voit asettaa k‰ytt‰j‰n nimen jonka xtra infon alle tiedot tallentuvat
# HUOM! ei tarvitse muuttaa
set gallup(user) "!gal985"


# Aseta t‰h‰n tiedoston nimi ja sijainti johon jo vastanneiden k‰ytt‰jien hostit tallentuvat
# (syyst‰, ettei samalla hostilla voi vastata montaa kertaa)
set gallup(file) "gallup.hosts"


# Tallennetaanko vanhat gallupit tiedostoon?
# (tallennus tapahtuu kun uusi gallup asetetaan)
# (voit esimerkiksi tallentaa ne public_html (tai vastaavaan) kansioon, joilloin niit‰ voi selata internet selaimella)
# 1 = kyll‰
# 0 = ei
set gallup(savegallup) "1"


# Aseta t‰h‰n polku jossa vanhojen galluppien tiedosto sijaitsee
# (ei tarvitse asettaa jos asetit ylemm‰n kohdan arvoksi 0)
# (muista luoda kaikki hakemistot joiden takana tiedosto on)
set gallup(savegallupfile) "/home/boubbin/public_html/gallupit/gallupit.txt"


# Mik‰li k‰yt‰t tallennusta seuraava komento antaa vanhojen galluppien urlin kanavalle
set gallup(vanhaturl) "!gurl"


# Ja t‰m‰n‰kˆinen viesti l‰htee kanavalle
set gallup(vanhatmsg) "> Vanhat gallupit @ http://bot.daug.net/~boubbin/gallupit/gallupit.txt <"


###################################################################################################


#####################################################################################################
#
# Komennot:
#
# Muuttamalla seuraavia asetuksia voit vaikuttaa siihen mill‰ komennoilla scripta toimii:
# (vain yksi sana)


# Uuden gallupin asettaminen
set gallup(coretrigger) "!gallup"


# Tilanne
set gallup(sttstrgr) "!tilanne"


# Vastausvaihtoehtojen vaihto
set gallup(triggerc) "!vastaa"


# Vastausvaihtoehdot (vakiona 3, voi muuttaa ylemm‰ll‰ komennolla)
set gallup(trigger1) "!kyll‰"
set gallup(trigger2) "!ei"
set gallup(trigger3) "!dunno"


#######################################################################################################


###################################################################################################
#
# Viestit:
#
# Mik‰li galluppia ei ole asetettu kanavalle sanotaan seuraava tieto
set gallup(eioo) "Galluppia ei ole. $::gallup(coretrigger) <gallup> asettaaksesi uuden gallupin"


# Kun uusi gallup asetetaan, l‰hetet‰‰n seuraava viesti kanavalle
# (0 = viesti‰ ei l‰hetet‰)
set gallup(uusi) {Uusi gallup! Vastaa [subst [getgalluptriggers]]}


######################################################### 
# TOPIC
#
# Kun uusi gallup asetetaan, ilmoitetaanko vaihdoksesta kanavan topikissa?
# 0 = ei
# 1 = kyll‰
set gallup(topicjoo) "1"


# Mik‰li asetit ylemm‰n asetuksen arvoksi 1, haluat ehk‰ muuttaa viesti‰ joka laitetaan topikiksi?
set gallup(topicuus) {Gallup: [getgallup] \[Vastaa: [subst [getgalluptriggers]] <> $::gallup(sttstrgr)]}


# Jos kanavalla on jo topic asetettuna, voidaan jo asetettuna oleva topic:
# HUOM! Topicin pituus on aina rajoitettu irc-verkosta riippumatta x m‰‰r‰‰n merkkej‰, n‰in ollen asetus 2 k‰ytett‰ess‰
# on syyt‰ huomioida se ett‰ aikaisempi topic saattaa olla jo kyllin pitk‰ itsess‰‰n, ja jos siihen lis‰t‰‰n viel‰ gallup, niin
# vanha topik tai osa siit‰ sattaa pyyhkiyty‰ pois.
# 0 = korvata kokonaan gallupilla
# 1 = s‰ilytt‰‰ ja liitt‰‰ gallup sen per‰‰n
# 2 = s‰ilytt‰‰ ja liitt‰‰ se gallupin per‰‰n
set gallup(topichandling) "0"


# Mik‰li ylempi asetus on arvoltaan 1 tai 2 aseta t‰h‰n merkki jota k‰ytet‰‰n erottamaan
# jo asetettuna oleva topic gallupist‰ (yksi merkki, mik‰ tahansa merkki)
# v‰lilyˆnnit lis‰t‰‰n automaattisesti merkin molemmin puolin.
set gallup(topichandlingchr) {|}

##########################################################
#
# Aseta t‰h‰n viesti joka l‰hetet‰‰n k‰ytt‰j‰lle joka on jo vastannut galluppiin
# (viesti l‰hetet‰‰n noticena)
set gallup(onjovast) "Olet jo vastannut t‰h‰n galluppiin."


# Mik‰li vastauskomennot vaihdetan lennossa, seuraavaa viesti l‰hetet‰‰n kanavalle
set gallup(lennosniinq) {Gallup update! Vastaa [subst [getgalluptriggers]]}


# Aseta t‰h‰n viesti joka l‰hetet‰‰n uuserille joka yritt‰‰ vaihtaa vastaus komentoja lennossa
# mutta antaa virheelliset tiedot (esim. liikaa/liian v‰h‰n triggereit‰)
# (viesti l‰hetet‰‰n noticena)
set gallup(needmooore) "Tarvitaan v‰hint‰‰n kaksi... idiootti."
set gallup(needleeees) "Maksimissaan kolme."

#####################################################################################################


#######################################################################################################
#
# Muuta:
#
# Valitse kuka voi vaihtaa gallupin.

# (0 = kuka tahansa voi vaihtaa gallupin)
# (1 = henkilˆn tulee olla opattuna (@) kanavalla, TAI omistaa +o flag)
# (2 = henkilˆn tulee olla voicettu/opattu (+,@) kanavalla, TAI omistaa +v tai +o flag)
# (3 = henkilˆn kanava modea ei tarkisteta, vaan h‰nell‰ t‰ytyy olla tietyt flagit vaihtaakseen galluppia)
set gallup(kukavaihtaa) "1"


# Mik‰li asetit edellisen asetuksen arvoksi 3, on syyt‰ muuttaa t‰m‰ asetus
# Flagit jotka tulee olla k‰ytt‰j‰ll‰ vaihdettaessa galluppia (vaihtoehto 3)
set gallup(needflagit) "o|o"


#######################################################################################################


#######################################################################################################
#
# Loppu - END OF CONF
# Kiitos.
#
#######################################################################################################


proc gallup:core {nick host hand chan text} {
 global gallup
 if {[string tolower $chan] != "$gallup(kannu)"} {return 0} 
 if {![validuser $::gallup(user)]} {adduser $::gallup(user) gallup!gallup@bestgallups.com}
 if {![llength $text]} {
  gallup:tilanne "$nick" "$host" "$chan" "$chan" "$text"
 } else {
  if {$gallup(kukavaihtaa)==1&&([isop $nick $chan]||[matchattr $hand o|o $chan])} { 
   gallup:aseta "$nick" "$host" "$hand" "$chan" "$text"
  } elseif {$gallup(kukavaihtaa)==2&&([isop $nick $chan]||[isvoice $nick $chan]||[matchattr $hand vo|vo $chan])} {
   gallup:aseta "$nick" "$host" "$hand" "$chan" "$text"
  } elseif {$gallup(kukavaihtaa)==3&&[matchattr $hand $gallup(needflagit) $chan]} {
   gallup:aseta "$nick" "$host" "$hand" "$chan" "$text"
  }
 }
}
proc gallup:tilanne {nick host hand chan text} {
 global gallup
 if {[strlwr $chan] != $gallup(kannu)} { return 0 }
 if {[expr [unixtime] - [getchanjoin $nick $chan]]<=15} {return 0}
 if {[getgallup]!=""} {set kallup [getgallup]} else {putmsg $chan "$gallup(eioo)"; return 0 } 
 set tmp 0
 set gg [getgalluptriggers -num]
 if {$gg==3} {
  set votes1 [lindex [split [getgallupvote] ,] 0]
  set votes2 [lindex [split [getgallupvote] ,] 1]
  set votes3 [lindex [split [getgallupvote] ,] 2]
  set total [expr $votes1+$votes2+$votes3]
  if {$total=="1"} {
   if {$votes1==1} {set vote1prosent 100}
   if {$votes2==1} {set vote2prosent 100}
   if {$votes3==1} {set vote3prosent 100}
  } else {
   set vote1prosent [expr round(100*($votes1/$total\.00))]
   set vote2prosent [expr round(100*($votes2/$total\.00))]
   set vote3prosent [expr round(100*($votes3/$total\.00))]
  }
 } else {
  set votes1 [lindex [split [getgallupvote] ,] 0]
  set votes2 [lindex [split [getgallupvote] ,] 1]
  set total [expr $votes1+$votes2]
  if {$total=="1"} {
   if {$votes1==1} {set vote1prosent 100}
   if {$votes2==1} {set vote2prosent 100}
  } else {
   set vote1prosent [expr round(100*($votes1/$total\.00))]
   set vote2prosent [expr round(100*($votes2/$total\.00))]
  }
 }
 set aika [getgallupaika]
 set anyt "[clock format [unixtime] -format "%d.%m.%y"]"
 gallup:trgsetup
 putmsg $gallup(kannu) "Gallup ($anyt) : [getgallup]"
 if {$gg==3} {
  putmsg $gallup(kannu) "ƒ‰net $total : [ekaisol [cmdpois $gallup(trigger1)]] $votes1 ($vote1prosent\%) <> [ekaisol [cmdpois $gallup(trigger2)]] $votes2 ($vote2prosent\%) <> [ekaisol [cmdpois $gallup(trigger3)]] $votes3 ($vote3prosent\%) :: Asetettu @ $aika ::"
 } else {
  putmsg $gallup(kannu) "ƒ‰net $total : [ekaisol [cmdpois $gallup(trigger1)]] $votes1 ($vote1prosent\%) <> [ekaisol [cmdpois $gallup(trigger2)]] $votes2 ($vote2prosent\%) :: Asetettu @ $aika ::"
 }
 if {$gallup(topicjoo)} {
  set nih [subst $gallup(topicuus)]
  putserv "TOPIC $gallup(kannu) :[gallup:gallup2topic $nih $nih]"
 }
}
proc gallup:aseta {nick host hand chan text} {
 global gallup
 set text [encoding convertto $text]
 if {![validuser $::gallup(user)]} {adduser $::gallup(user)}
 set glp $text
 if {[getgallup]!=""&&$gallup(savegallup)} {
  putlog "Tallennetaan vanha gallup.."
  putlog "Luodaan varmuuskopio vanhoista gallupeista (korvataan vanha backup, jos on).."
  if {[file exists $gallup(savegallupfile)]} {file copy -force $gallup(savegallupfile) $gallup(savegallupfile)-BACKUP-[date].txt; putlog "Varmuuskopio luotu"}
  set file1 [open $gallup(savegallupfile) r]
  set file [open $gallup(savegallupfile).tmp w]
  puts $file " "
  puts $file " "
  puts $file "> [getgallup] <"
  puts $file "[string repeat "-" [expr 4+[string length [getgallup]]]]"
  puts $file "Asetettu          : [lindex [split [getgallupaika]] 0], by [lindex [split [getuser $::gallup(user) xtra gallupnick] ::] 0]"
  puts $file "P‰‰ttyi           : [clock format [unixtime] -format "%d.%m.%y"]"
  puts $file "Vaihtoehdot       : [getgalluptriggers]"
  puts $file " "
  puts $file "$gallup(trigger1)[string repeat " " [expr 18 - [string length $gallup(trigger1)]]]: [lindex [split [getgallupvote] ,] 0]"
  puts $file "$gallup(trigger2)[string repeat " " [expr 18 - [string length $gallup(trigger2)]]]: [lindex [split [getgallupvote] ,] 1]"
  if {[getgalluptriggers -num]==3} {
  puts $file "$gallup(trigger3)[string repeat " " [expr 18 - [string length $gallup(trigger3)]]]: [lindex [split [getgallupvote] ,] 2]"
  set rawdata [read $file1]
  puts $file $rawdata
  close $file1
  close $file 
  file delete $gallup(savegallupfile)
  file rename $gallup(savegallupfile).tmp $gallup(savegallupfile)  
  putlog "ok, gallup tallessa."
  }
 }
 set vanh "[subst $gallup(topicuus)]"
 setuser $gallup(user) xtra gallup "$glp"
 setuser $gallup(user) xtra gallupnick "$nick\::$hand"
 setuser $gallup(user) xtra gallupaika "[unixtime]::[clock format [unixtime] -format "%d.%m.%y"]"
 setuser $gallup(user) xtra gallupvote "0,0,0"
 if {[file exists $gallup(file)]} {file delete $gallup(file)}
 set uusi "[subst $gallup(topicuus)]"
 if {$gallup(topicjoo)} {putserv "TOPIC $chan :[gallup:gallup2topic $vanh $uusi]"}
 if {$gallup(uusi)!=0} {putmsg $chan "[subst $gallup(uusi)]"}
 return 1
}
proc gallup:vastaus:1 {nick host hand chan text} {
 global gallup
 if {[strlwr $chan] != $gallup(kannu)} { return 0 }
 set tmp 0
 set mask [getchanhost $nick]
 if {[isvoted $mask]} { putnotc $nick "$::gallup(onjovast)"; return 0 }
 addtogf $mask
 set gg [getgalluptriggers -num]
 set votes1 [expr [lindex [split [getgallupvote] ,] 0]+1]
 set votes2 [lindex [split [getgallupvote] ,] 1]
 if {$gg=="3"} {
  set votes3 [lindex [split [getgallupvote] ,] 2]
  setuser $gallup(user) xtra gallupvote "$votes1,$votes2,$votes3"
  set total [expr $votes1+$votes2+$votes3]
  if {$total=="1"} {
   set vote1prosent "100"
   set vote2prosent "0"
   set vote3prosent "0"
  } else {
   set vote1prosent [expr round(100*($votes1/$total\.00))] 
   set vote2prosent [expr round(100*($votes2/$total\.00))]
   set vote3prosent [expr round(100*($votes3/$total\.00))]
  }
 } else {
  setuser $gallup(user) xtra gallupvote "$votes1,$votes2"
  set total [expr $votes1+$votes2]
  if {$total=="1"} {
   set vote1prosent "100"
   set vote2prosent "0"
  } else {
   set vote1prosent [expr round(100*($votes1/$total\.00))]
   set vote2prosent [expr round(100*($votes2/$total\.00))]
  }
 }
 set aika [getgallupaika]
 set anyt "[clock format [unixtime] -format "%d.%m.%y"]"
 putnotc $nick "Kiitos vastauksestasi!"
 if {$gg==3} {
  putnotc $nick "ƒ‰net $total : [ekaisol [cmdpois $gallup(trigger1)]] $votes1 ($vote1prosent\%) <> [ekaisol [cmdpois $gallup(trigger2)]] $votes2 ($vote2prosent\%) <> [ekaisol [cmdpois $gallup(trigger3)]] $votes3 ($vote3prosent\%) :: Asetettu @ $aika ::"
 } else {
  putnotc $nick "ƒ‰net $total : [ekaisol [cmdpois $gallup(trigger1)]] $votes1 ($vote1prosent\%) <> [ekaisol [cmdpois $gallup(trigger2)]] $votes2 ($vote2prosent\%) :: Asetettu @ $aika ::"
 }
}
proc gallup:vastaus:2 {nick host hand chan text} {
 global gallup
 if {[strlwr $chan] != $gallup(kannu)} { return 0 }
 set tmp 0
 set mask [getchanhost $nick]
 if {[isvoted $mask]} { putnotc $nick "$::gallup(onjovast)"; return 0 }
 addtogf $mask
 set gg [getgalluptriggers -num]
 set votes1 [lindex [split [getgallupvote] ,] 0]
 set votes2 [expr [lindex [split [getgallupvote] ,] 1]+1]
 if {$gg=="3"} {
  set votes3 [lindex [split [getgallupvote] ,] 2]
  setuser $gallup(user) xtra gallupvote "$votes1,$votes2,$votes3"
  set total [expr $votes1+$votes2+$votes3]
  if {$total=="1"} {
   set vote1prosent "0"
   set vote2prosent "100"
   set vote3prosent "0"
  } else {
   set vote1prosent [expr round(100*($votes1/$total\.00))]
   set vote2prosent [expr round(100*($votes2/$total\.00))]
   set vote3prosent [expr round(100*($votes3/$total\.00))]
  }
 } else {
  setuser $gallup(user) xtra gallupvote "$votes1,$votes2"
  set total [expr $votes1+$votes2]
  if {$total=="1"} {
   set vote1prosent ""
   set vote2prosent "100"
  } else {
   set vote1prosent [expr round(100*($votes1/$total\.00))]
   set vote2prosent [expr round(100*($votes2/$total\.00))]
  }
 }
 set aika [getgallupaika]
 set anyt "[clock format [unixtime] -format "%d.%m.%y"]"
 putnotc $nick "Kiitos vastauksestasi!"
 if {$gg==3} {
  putnotc $nick "ƒ‰net $total : [ekaisol [cmdpois $gallup(trigger1)]] $votes1 ($vote1prosent\%) <> [ekaisol [cmdpois $gallup(trigger2)]] $votes2 ($vote2prosent\%) <> [ekaisol [cmdpois $gallup(trigger3)]] $votes3 ($vote3prosent\%) :: Asetettu @ $aika ::"
 } else {
  putnotc $nick "ƒ‰net $total : [ekaisol [cmdpois $gallup(trigger1)]] $votes1 ($vote1prosent\%) <> [ekaisol [cmdpois $gallup(trigger2)]] $votes2 ($vote2prosent\%) :: Asetettu @ $aika ::" 
 }
}
proc gallup:vastaus:3 {nick host hand chan text} {
 global gallup
 if {[strlwr $chan] != $gallup(kannu)} { return 0 }
 set tmp 0
 set mask [getchanhost $nick]
 if {[isvoted $mask]} { putnotc $nick "$::gallup(onjovast)"; return 0 }
 addtogf $mask
 set gg [getgalluptriggers -num]
 set votes1 [lindex [split [getgallupvote] ,] 0]
 set votes2 [lindex [split [getgallupvote] ,] 1]
 set votes3 [expr [lindex [split [getgallupvote] ,] 2]+1]
 setuser $gallup(user) xtra gallupvote "$votes1,$votes2,$votes3"
 set total [expr $votes1+$votes2+$votes3]
 if {$total=="1"} {
  set vote1prosent "0"
  set vote2prosent "0"
  set vote3prosent "100"
 } else {
  set vote1prosent [expr round(100*($votes1/$total\.00))]
  set vote2prosent [expr round(100*($votes2/$total\.00))]
  set vote3prosent [expr round(100*($votes3/$total\.00))]
 }
 set aika [getgallupaika]
 set anyt "[clock format [unixtime] -format "%d.%m.%y"]"
 putnotc $nick "Kiitos vastauksestasi!"
 putnotc $nick "ƒ‰net $total : [ekaisol [cmdpois $gallup(trigger1)]] $votes1 ($vote1prosent\%) <> [ekaisol [cmdpois $gallup(trigger2)]] $votes2 ($vote2prosent\%) <> [ekaisol [cmdpois $gallup(trigger3)]] $votes3 ($vote3prosent\%) :: Asetettu @ $aika ::"
}
proc getgallup {} {
 global gallup
 set tmp [getuser $::gallup(user) xtra gallup]
 return "$tmp"
}
proc getgallupvote {} {
 global gallup
 if {![validuser $gallup(user)]} {return 0}
 if {![validuser $gallup(user)]} {adduser $::gallup(user) gallup!gallup@bestgallups.com}
 set tmp [getuser $::gallup(user) xtra gallupvote]
 return "$tmp"
}
proc getgallupaika {} {
 global gallup
 set tmp [getuser $::gallup(user) xtra gallupaika]
 set unix [lindex [split $tmp ::] 0]
 set date [lindex [split $tmp ::] 2]
 set ago [duration [expr [unixtime] - $unix]]
 set ago [string map {seconds s second s minutes m minute m hours h hour h days d day d weeks w week w " " ""} $ago]
 return "$date ($ago sitten)"
}
proc getgallupnick {} {
 global gallup
 set tmp [getuser $::gallup(user) xtra gallupnick]
 return "$tmp"
}
proc isvoted {host} {
 global gallup; set gg ""
 if {![file exists $gallup(file)]} { return 0 }
 set file [open $gallup(file) r]
 while {![eof $file]} { lappend gg "[gets $file]" }
 close $file
 if {[lsearch $gg $host] >= 0} {return 1} else {return 0}
}
proc addtogf {host} {
 global gallup
 set file [open $gallup(file) a]
 puts $file $host
 close $file
 return 1
}
proc getgallup {} {
 global gallup
 set tmp [getuser $::gallup(user) xtra gallup]
 return "$tmp"
}
proc gallup:triggerinvaihto {nick host hand chan text} {
 global gallup; set h 0
 if {![isop $nick $chan]&&![iso $hand $chan]} {putnotc $nick "ei oikkii."; return 0}
 if {[string tolower $chan]!="$gallup(kannu)"} {return 0}
 if {[llength $text]>3} { putnotc $nick "$gallup(needleeees)"; return 0 }
 if {[llength $text]<2} { putnotc $nick "$gallup(needmooore)"; return 0 }
 if {[llength $text]==3} {
  set 1 [lindex [split $text] 0]
  set 2 [lindex [split $text] 1]
  set 3 [lindex [split $text] 2]
  if {$1==$2||$2==$3||$1==$3} {putnotc $nick "joo, laitan ihan vitun varmaa."; return 0}
  set gallup(newtrigger1) $1
  set gallup(newtrigger2) $2
  set gallup(newtrigger3) $3
  set gg [getgalluptriggers -num]
  if {$gg==2} {setuser $gallup(user) xtra gallupvote [getgallupvote],0}
 } elseif {[llength $text]==2} {
  set 1 [lindex [split $text] 0]
  set 2 [lindex [split $text] 1]
  if {$1==$2} {putnotc $nick "joo, laitan ihan vitun varmaa."; return 0}
  set gallup(newtrigger1) $1
  set gallup(newtrigger2) $2
  set gg [getgalluptriggers -num]
  if {$gg==3} {
   setuser $gallup(user) xtra gallupvote "[string range [getgallupvote] 0 end-2]"; set h 1
  }
 } else {return 0}
 if {$h} {gallup:trgsetup no3} else {gallup:trgsetup}
 set vanh "*[getgallup]*"
 set uusi [subst $gallup(topicuus)]
 if {$gallup(topicjoo)} {
  putserv "TOPIC $chan :[gallup:gallup2topic $vanh $uusi]"
 }
 putmsg $gallup(kannu) "[subst $gallup(lennosniinq)]"
 return 1
}
proc gallup:trgsetup {{no3 ""}} {
 global gallup
 set gg [getgalluptriggers -num]
 if {[info exists gallup(newtrigger1)]} {
  if {$no3!=""} {
   catch {unbind pub - $::gallup(trigger1) gallup:vastaus:1}
   catch {unbind pub - $::gallup(trigger2) gallup:vastaus:2}
   catch {unbind pub - $::gallup(trigger3) gallup:vastaus:3}
   set gallup(trigger1) "$gallup(newtrigger1)"
   set gallup(trigger2) "$gallup(newtrigger2)"
   bind pub - $::gallup(trigger1) gallup:vastaus:1
   bind pub - $::gallup(trigger2) gallup:vastaus:2
   return 1
  } elseif {$gg==3} {
   catch {unbind pub - $::gallup(trigger1) gallup:vastaus:1}
   catch {unbind pub - $::gallup(trigger2) gallup:vastaus:2}
   catch {unbind pub - $::gallup(trigger3) gallup:vastaus:3}
   set gallup(trigger1) "$gallup(newtrigger1)"
   set gallup(trigger2) "$gallup(newtrigger2)"
   set gallup(trigger3) "$gallup(newtrigger3)"
   bind pub - $::gallup(trigger1) gallup:vastaus:1
   bind pub - $::gallup(trigger2) gallup:vastaus:2
   bind pub - $::gallup(trigger3) gallup:vastaus:3
  } elseif {$gg==2} {
   catch {unbind pub - $::gallup(trigger1) gallup:vastaus:1}
   catch {unbind pub - $::gallup(trigger2) gallup:vastaus:2}
   set gallup(trigger1) "$gallup(newtrigger1)"
   set gallup(trigger2) "$gallup(newtrigger2)"
   bind pub - $::gallup(trigger1) gallup:vastaus:1
   bind pub - $::gallup(trigger2) gallup:vastaus:2
  } else {return 0}
 }
 return 1
}
proc cmdpois {text} {
 set eka [string index $text 0]
 if {[string is alpha $eka]} {return "$text"} else {
  return "[string range $text 1 end]"
 }
}
proc getgalluptriggers {{text ""}} {
 global gallup
 set kk [llength [string map {, " "} [getgallupvote]]]
 if {$text!=""} {
  return "$kk"
 } elseif {$kk==2} {
  return "$gallup(trigger1) tai $gallup(trigger2)"
 } else {
  return "$gallup(trigger1), $gallup(trigger2) tai $gallup(trigger3)"
 }
}
proc gallup:url {nick host hand chan text} {
 global gallup
 if {[string tolower $chan]!="$gallup(kannu)"} {return 0}
 if {$gallup(savegallup)==1} {
  putmsg $chan "$gallup(vanhatmsg)"
  return 1
 } 
 return 0
}
proc gallup:gallup2topic {vanha uusi} {
 global gallup
 if {!$gallup(topicjoo)} {return 0}
 set topic [topic $gallup(kannu)]
 set topic [encoding convertto $topic]
 set topicmod [string map {" " "" [ "" ] ""} $topic]
 set vanhamod [string map {" " "" [ "" ] ""} $vanha]
 if {$gallup(topichandling)!=0} {
  if {$gallup(topichandling)==1} {
   if {[string match -nocase "*$gallup(topichandlingchr)*" $topic]} {
    set mahdtopic [string map {" " "" [ "" ] ""} [join [lindex [split $topic $gallup(topichandlingchr)] end]]]
    if {[string match -nocase $vanhamod $mahdtopic]} {
     set topic [string trimright [join [lreplace [split $topic |] end end ""] |] " "]
     set topic "$topic $uusi"
     return "$topic"
    } else {
     return "$topic $gallup(topichandlingchr) $uusi"
    }
   } elseif {[string match -nocase $vanhamod $topicmod]} {
    return "$uusi"
   } else {
    return "$topic $gallup(topichandlingchr) $uusi"
   }
  } elseif {$gallup(topichandling)==2} {
   if {[string match -nocase "*$gallup(topichandlingchr)*" $topic]} {
    set mahdtopic [string map {" " "" [ "" ] ""} [join [lindex [split $topic $gallup(topichandlingchr)] 0]]]
    if {[string match -nocase $vanhamod $mahdtopic]} {
     set topic [string trimleft [join [lreplace [split $topic |] 0 0 ""] |] " "]
     set topic "$uusi $topic"
     return "$topic"
    } else {
     return "$uusi $gallup(topichandlingchr) $topic"
    }
   } elseif {[string match -nocase $vanhamod $topicmod]} {
    return "$uusi"
   } else {
    return "$uusi $gallup(topichandlingchr) $topic"
   }
  } else {return 0}
 } elseif {$gallup(topichandling)==0} {
  return "$uusi"
 }
}

gallup:trgsetup
if {$::gallup(kukavaihtaa)=="3"} {bind pub $::gallup(needflagit) $::gallup(coretrigger) gallup:core} else {bind pub - $::gallup(coretrigger) gallup:core}
bind pub - $::gallup(sttstrgr) gallup:tilanne
bind pub - $::gallup(triggerc) gallup:triggerinvaihto
bind pub - $::gallup(vanhaturl) gallup:url

putlog "Gallup v1.4 Ladattu :: BouBBIN #tcl.fi @ QuakeNet"
putlog "`-- $::gallup(coretrigger) <uusigallup> @ $gallup(kannu)"
