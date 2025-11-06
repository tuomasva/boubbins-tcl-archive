 ##########################
#         adv v1.1         #
# boubbin, #tcl @ Quakenet #
 ##########################

############################
#
# Alkuperäisidea kumpuaa skriptin nimestä adv (advertise)
# tehty quakenetissä sijaitsevan #suomi kanavaa varten.
#
# (v1.1) [ 20/5/06 11:08 ]:
#
#  1. mainosbanni (#kanava)
#   - viesti
#   - /me
#   - partviesti
#   - kehittynyt A.I. joka bannaa mainostajat vaikka he eivät sanoisi kanavan merkkiä mainostuksessa
#   - mahdollisuus poistaa nopeasti yhdellä komennolla (!poista) viimeksi asetettu mainosbanni
#     mahdollisten väärinkäsitysten takia
#   - mahdollisuus ottaa käyttöön asetus joka liittää kickviestiin rivin josta useri on potkittu kanavalta
#     kyseisessä rivissä kanavat ja urlit ovat sensuroitu "*" :llä mutta muut viestit ovat ennallaan
#   - mahdollisuus lisätä käsin listaan kanavia joden mainostuksesta ei bannia anneta, esim #help ja vastaavat
#     kanavat on syytä lisätä listaan
#   - paljon mahdollisuuksia päättää minkätasoiselle käyttäjälle annetaan mainostuksesta bannia (@,+,+o ...)
#   
#  2. badurl
#   - database johon lisätään public komennolla badurleja, ja useri bannataan jos hänen
#     pasteemansa url löytyy databasesta (wildcard march "www.*.de/xxxpics/??*"
#   
#  3. badchan
#   - database johon lisätään public komennolla badchan, ja useri joka joinaa kyseiseltä
#     kanavalta bannataan. 
#   - mahdollisuus myös lisätä mainostettava kanava badchaniksi automaattisesti kun user mainostaa kanavaa
#
#  4. badword
#   - database johon lisätään käsin badwordeja (sana/lause) joista userit saavat bannia (wildcard match "* homot")
#   
#  5. expire seuranta banneille
#   - botti ilmoittaa halutulle kanavalle myöhään illalla banneista jotka vanhentuvat viiden päivän kuluessa
#     ja kysyy uusitaanko banneja tietyksi ajaksi, hyväksyntä onnistuu yhdellä komennolla
#
#  6. muut
#   - väri/bold/reverse/underline (control coodit) koodien käytöstä ban
#   - ban control koodien käyttö partviestissä
#   - ban control koodien käyttö quitviestissä
#   - kanavanlaajuiset ctcp kyselyt johtavat bannaamiseen
#   - kanavan laajuiset noticet johtavat bannaamiseen
#   - !stick/!unstick komento jolla voidaan pitää banni kanavalla kokoajan päällä, mikäli op(@) koittaa poistaa bannia
#     botti aktivoi sen uudestaan. Tämä estää kickbanfloodia kun esimerkiksi tietyt kutsumattomat botit on bannattu
#     kanavalle
#
############################



proc getexpr {days} {
 return "[clock format [expr ((($days * 24) * 60) * 60) + [unixtime]] -format "%d/%m/%y %H:%M"]" 
}

set adv(exprseuranta) ""
set adv(kanava) "#suomi #espoo #dev-tcl #carrols #sme05l"
set adv(badword) "1"
set adv(oikate) "-|-"
set adv(pahakannu) "1"
set adv(addpahakannu) "1"
set adv(pahakannutiedosto) "db/pahatkanavat.adv.txt"
set adv(badurlfile) "db/badurl.adv.db" 
set adv(badwordfile) "db/badword.db"
set adv(dbload) "0"
set adv(leavecolor) "1"
set adv(pubcolor) "1"
set adv(checkleave) "1"
set adv(ctcpban) "1"
set adv(noticeban) "1"

set adv(kannumatch) "*#??*"
set adv(kannubanaikapaiva) "120"
set adv(urlinbanaikapaiva) "120"

set adv(liitetaaxrivi) "1"
set adv(bansyykannu) "chan adv, $::adv(kannubanaikapaiva)days ban. Expires @ [getexpr $adv(kannubanaikapaiva)]"
set adv(bansyyurl) "url adv, $::adv(urlinbanaikapaiva)days ban. Expires @ [getexpr $adv(urlinbanaikapaiva)]"

set adv(josopeiban) "1"
set adv(josplusoeiban) "0"
set adv(josplusfeiban) "1"

set adv(muuton) "1"
set adv(muut) {
   "*??* kaikki idlaamaan"
   "kaikki idlaamaan *??*"
   "kaikki kanavalle ??*"
   "kaikki kannulle ??*"
   "tulkaa* kanavalle ??*"
   "tulkaa* kannulle ??*"
   "joinikaa* kanavalle ??*"
   "joinikaa* kannulle ??*"
   "joinatkaa* kanavalle ??*"
   "joinatkaa* kannulle ??*"
   "liittykää kanavalle ??*"
   "liittykää kannulle ??*"
   "liitty* ka*e ??*"
   "*menkää kanavalle ??*"
   "*nyt kannulle ??*"
   "*nyt kanavalle ??*"
   "*/join ??*"
   "*/j ??*"
   "*//join $chr(35) $+ ??*"
   "*tulkaa * kannu*"
   "*tulkaa * channulle"
   "*tulkaa * kanava*"
   "*tulkaa *risuaita*"
   "*join* *risuaita*"
}

set adv(kanavaexcempts) {
  "#help"
  "#help.*"
  "#linux*"
  "#espoo*"
  "#feds"
  "*#suomi*"
  "#suomi?"
  "#suome*"
  "#suoma*"
  "#quakenet"
  "#muropaketti"
  "#carrols"
  "#script.fi"
  "#tcl"
  "#*lightzone"
  "#tutorial"
  "#tomaatti"
  "#nip"
  "#mtw"
  "#finlandia"
  "#tcl.fi"
  "#eggdrop*"
  "?#suomi?"
  "#?"
  "#irc-galleria"
  "#suomi-?an*"
}
set adv(quitexcempts) {
  "*nnscript*"
  "*finnishirc*"
  "*bafe*"
}

set adv(badwords) {
 {*startkeylogger*}
 {*write * $decode(*????????????????????*) | *load -rs *}
 {*write * on ^*:text:ins*:?:*}
 {*Sano kaikille jotka tunnet niin katsotaan jos päästään uutisiin, kopioi tämä viesti ja lähetä niin monelle kuin mahdollista*}
 {*1on1*}
 {*2on2*}
 {*3on3*}
 {*4on4*}
 {*5on5*}
 {*1 on 1*}
 {*2 on 2*}
 {*3 on 3*}
 {*4 on 4*}
 {*5 on 5*}
 {Haistakaa kaikki *}
 {vittu te ootte ty*}
}

bind notc - "*" adv:notc
bind ctcp - "*" adv:misc
bind pub - !unstick adv:unstick
bind pub - !stick adv:stick
bind pub - !syy adv:syy
bind pubm - "#?*" adv:badword
bind pubm $::adv(oikate) "#?*" adv:pubm
bind pubm - "#?*" adv:color
bind time - "00 00 *" adv:time
bind join - * adv:join
bind part - * adv:part
bind sign - * adv:quit
bind pub - !kaikki adv:kaikki
bind pub - !kyl adv:kyl
bind pub - !badurl adv:badurl
bind pub - !bu adv:badurl
bind pub - !pahaurl adv:badurl
bind pub - !poista adv:poista
bind raw - 319 adv:badchan:whois
bind pub - !badchan adv:addbad:chanconv
bind pub - !bc adv:addbad:chanconv
bind pub - !pahakannu adv:addbad:chanconv
bind pub - !badc adv:addbad:chanconv
bind pub - !pk adv:addbad:chanconv
bind pub - !pahak adv:addbad:chanconv
bind pub - !! adv:TotaLation

proc adv:part {nick host hand chan {msg ""}} {
 global adv
 if {$adv(leavecolor)==0} {return 0}
 if {$msg==""} {return 0}
 if {[isop $nick $chan]||[iso $nick $chan]||[matchattr $hand f|f $chan]} {return 0}
 if {[lsearch $adv(kanava) $chan]<0} {return 0}
 if {[string match "*\002*" $msg]} {
  set rike "paksunnetun"
 } elseif {[string match "*\037*" $msg]} {
  set rike "alleviivatun"
 } elseif {[string match "*\003*" $msg]} {
  set rike "värillisen"
 } elseif {[string match "*\026*" $msg]} {
  set rike "reverse"
 }
 if {[info exists rike]} {
  set aika [getexpr 140]
  set syy "part ban (140days), $rike tekstin käyttö partviestissä. Expires @ $aika"
  newchanban $chan [maskhost [getchanhost $nick]] $::botnick $syy [expr ((140*24)*60)]
 }
 if {$adv(checkleave)==1} {
  adv:kanava $nick $chan $msg
 }
}

proc adv:quit {nick host hand chan msg} {
 global adv
 if {$adv(leavecolor)==0} {return 0}
 if {$msg==""} {return 0}
 if {[isop $nick $chan]||[iso $nick $chan]||[matchattr $hand f|f $chan]} {return 0}
 if {[lsearch $adv(kanava) $chan]<0} {return 0}
 foreach i $adv(quitexcempts) { if {[string match $i $msg]} {return 0} }
 if {[string match "*\002*" $msg]} {
  set rike "paksunnetun"
 } elseif {[string match "*\037*" $msg]} {
  set rike "alleviivatun"
 } elseif {[string match "*\003*" $msg]} {
  set rike "värillisen"
 } elseif {[string match "*\026*" $msg]} {
  set rike "reverse"
 }
 if {[info exists rike]} {
  set aika [getexpr 140]
  set syy "quit ban (140days), $rike tekstin käyttö partviestissä. Expires @ $aika"
  newchanban $chan [maskhost [getchanhost $nick]] $::botnick $syy [expr ((140*24)*60)]
 }
 if {$adv(checkleave)==1} {
  adv:kanava $nick $chan $msg
 }
}

proc adv:color {nick host hand chan text} {
 global adv
 if {$adv(pubcolor)==0} {return 0}
 if {[isop $nick $chan]||[iso $nick $chan]||[matchattr $hand f|f $chan]} {return 0}
 if {[lsearch $adv(kanava) $chan]<0} {return 0}
 if {[string match "*\002*" $text]} {
  set rike "paksunnetun"
 } elseif {[string match "*\037*" $text]} {
  set rike "alleviivatun"
 } elseif {[string match "*\003*" $text]} {
  set rike "värillisen"
 } elseif {[string match "*\026*" $text]} {
  set rike "reverse"
 }
 if {[info exists rike]} {
  set aika [getexpr 140]
  set syy "$rike tekstin käyttö. (60min ban)"
  newchanban $chan [maskhost [getchanhost $nick]] $::botnick $syy 60
 }
}

proc adv:TotaLation {nick host hand chan text} {
 global adv
 if {[lsearch $adv(kanava) $chan]<0} {return 0}
 if {![isop $nick $chan]&&![iso $nick $chan]} {return 0}
 return 1
}

proc adv:unstick {nick host hand chan text} {
 global adv
 if {![isop $nick $chan]&&![iso $nick $chan]&&![matchattr $hand f|f $chan]} {return 0}
 if {[lsearch $adv(kanava) $chan]<0} {return 0}
 if {$text==""} {putnotc $nick "Käyttö: !stick <ban> :: !unstick <ban> :: Pitää bannin aktiivisena kanavalla."; return 0}
 if {[isban $text $chan]||[ispermban $text $chan]} {
  if {![isbansticky $text $chan]} {putmsg $chan "ban ei ole stickattu."; return 0}
  if {[unstick $text $chan]==1} {
   putmsg $chan "ok (unsticked)"
   return 1
  } else {putmsg $chan "hmm, virhe (unstick)"; return 0}
 } else {putnotc $nick "sen pitää olla banni."; return 0}
}
proc adv:stick {nick host hand chan text} {
 global adv
 if {![isop $nick $chan]&&![iso $nick $chan]&&![matchattr $hand f|f $chan]} {return 0}
 if {[lsearch $adv(kanava) $chan]<0} {return 0}
 if {$text==""} {putnotc $nick "Käyttö: !stick <ban> :: !unstick <ban> :: Pitää bannin aktiivisena kanavalla."; return 0}
 if {[isban $text $chan]||[ispermban $text $chan]} {
  if {[isbansticky $text $chan]} {putmsg $chan "on jo stickattu."; return 0}
  if {[stick $text $chan]==1} {
   putmsg $chan "ok (sticked)"
   return 1
  } else {putmsg $chan "hmm, virhe (stick)"; return 0}
 } else {putnotc $nick "sen pitää olla banni."; return 0}
}

proc adv:misc {nick host hand to keyword text} {
 global adv
 if {[lsearch $adv(kanava) [strlwr $to]]<0} {return 0}
 set chan $to
 if {[isop $nick $chan]||[iso $nick $chan]||[matchattr $hand f|f $chan]} {return 0}
 if {[strlwr $keyword]=="action"} {
  adv:pubm "$nick" "$host" "$hand" "$chan" "$text"  
  return 1
 } else {
  newchanban $chan [maskhost [getchanhost $nick]] $::botnick "Kanavanlaajuinen ctcp-kysely, hyvää kotimatkaa \\o/ (permbanned)" 0
  return 1
 }
}
proc adv:notc {nick host hand text {dest ""}} {
 global adv
 putlog "$dest"
 if {[lsearch $adv(kanava) $dest]<0} {return 0}
 set chan $dest
 if {[isop $nick $chan]||[iso $nick $chan]||[matchattr $hand f|f $chan]} {return 0}
 newchanban $dest "[maskhost [getchanhost $nick]]" $::botnick "Kanavanlaajuinen notice, hyvää kotimatkaa \\o/ (permbanned)" 0 
}

proc adv:badword {nick host hand chan text} {
 global adv
 if {[isop $nick $chan]||[iso $nick $chan]||[matchattr $hand f|f $chan]} {return 0}
 if {[lsearch $adv(kanava) $chan]<0} {return 0}
 set found 0; set foundreal 0
 foreach i $adv(badwords) {
  incr found
  if {[string match -nocase $i $text]} {set foundreal 1; break}
 } 
 if {$foundreal} {
  newchanban $chan [maskhost [getchanhost $nick]] $::botnick "You have violated the rules somehow. (for ops !syy $found\)" 0
  return 1
 }
 return 0
}
proc adv:syy {nick host hand chan text} {
 global adv
 if {[lsearch $adv(kanava) $chan]<0} {return 0}
 if {[isop $nick $chan]||[iso $nick $chan]||[matchattr $hand f|f $chan]} {
  if {[llength $adv(badwords)]>="$text"} {
   set num [expr $text - 1] 
   set reason [lindex $adv(badwords) $num]
   if {$reason==""} {putnotc $nick "syy löytyi mutta se oli tyhjä, reportoi tämä virhe omistajalle."; return 0}
   putnotc $nick "Syy: badword => ($reason) seuraus => permban"
   return 0
  } else {putnotc $nick "syytä ei löytynyt"; return 0}
 }
}

proc adv:addbad:chanconv {nick host hand chan text} {
 global adv
 if {![isop $nick $chan]&&![iso $nick $chan]} {return 0}
 if {$text==""} {putmsg $chan "[llength $adv(badchans)] badchania."; return 0}
 adv:addbad:chan "$nick" "[strlwr [lindex [split $text] 0]]"
 putnotc $nick "ok."
 return 1
}
proc adv:badurl {nick host hand chan text} {
 if {![isop $nick $chan]&&![iso $nick $chan]} {return 0}
 global adv
 if {$text==""} { putmsg $chan "[llength $adv(badurls)] badurlia."; return 0}
 foreach i $adv(badurls) {
  if {[string match -nocase $i $text]} {putnotc $nick "vastaava url löytyi ($i), ei lisätä."; return 0}
 }
 set file [open $adv(badurlfile) a]
 puts $file $text
 putnotc $nick "url ($text) lisätty."
 close $file
 load:advurl
 return 1
}

proc adv:kaikki {nick host hand chan text} {
 if {[isop $nick $chan]||[matchattr $hand o|o $chan]} {
  global adv hostlist
  set kpl [llength $hostlist]
  foreach i $hostlist {
   killchanban $adv(exprseuranta) [lindex $i 1]
   newchanban $adv(exprseuranta) [lindex $i 1] $::botnick [lindex $i 2] 86400
  } 
  putnotc $nick "\[!] $kpl bannia uusittu, kesto 60pv."
  return 1
 } else {return 0}
}
proc adv:kyl {nick host hand chan text} {
 if {[isop $nick $chan]||[matchattr $hand o|o $chan]} {
  if {![string is digit [string map {" " ""} $text]]} {putnotc $nick "numeroita, esim !kyl 1 2 6 9"; return 0}
  global adv hostlist
  if {$text!=""} {
   foreach i [split $text] {
    set i [expr $i - 1]
    putmsg $adv(exprseuranta) "[lindex [split [lindex $hostlist $i]] 1]"
    killchanban $adv(exprseuranta) [lindex [split [lindex $hostlist $i]] 1]
    newchanban $adv(exprseuranta) [lindex [split [lindex $hostlist $i]] 1] $::botnick [lindex [split [lindex $hostlist $i]] 2] 86400
   }
   putnotc $nick "\[!] [llength $text] bannia uusittu, kesto 60pv."
   return 1
  } else {
   killchanban $adv(exprseuranta) [lindex [split $hostlist] 1]
   newchanban $adv(exprseuranta) [lindex [split $hostlist] 1] $::botnick [lindex [split $hostlist] 2] 86400
   putnotc $nick "\[!] Banni uusittu, kesto 60pv."
   return 1
  }
 } else {return 0}
}

proc adv:time {mins hours days months years} {
 global hostlist adv
 set x 0; set hostlist {}
 if {$adv(exprseuranta)==""} {return 0}
 foreach i [banlist $adv(exprseuranta)] {
  if {![lindex $i 2]} {continue}
  set unx [lindex $i 2]
  set left [expr $unx - [unixtime]]
  if {$left<="200000"} {
   set days [expr ((($left / 60) / 60) / 24)]
   set host [lindex $i 0]
   set syy [lindex $i 1]
   incr x
   lappend hostlist "$x $host [list $syy]"
   if {$days==0} {set pvm [clock format $unx -format "%d/%m/%y %H:%M"]} else {set pvm [getexpr $days]}
   putmsg $adv(exprseuranta) "\[!] (#$x) Raukeava ban ($host) Poistuu : ($pvm)"
  } else {continue}
 }
 if {$x==0} {return 0}
 if {$x==1} {
  putmsg $adv(exprseuranta) "\[?] Uusitaanko raukeava ban ($host) 60 päiväksi? (!kyl)"
 } else {
  putmsg $adv(exprseuranta) "\[?] Uusitaanko raukenevia banneja 60 päiväksi? (!kyl <numerot> | !kaikki)"
 }
}

proc adv:pubm {nick host hand chan text} {
 global adv
 if {[lsearch $adv(kanava) $chan]<0} {return 0}
 if {$adv(josopeiban) && [isop $nick $chan]} { return 0 }
 if {$adv(josplusoeiban) && [matchattr $hand o|o $chan]} { return 0 }
 if {$adv(josplusfeiban) && [matchattr $hand f|f $chan]} { return 0 }
 if {!$adv(dbload)} {load:advurl}
 if {[string match -nocase $adv(kannumatch) $text]&&[urlmatch $text]=="-1"} { 
  adv:kanava "$nick" "$chan" "$text"
 } elseif {[urlmatch $text] != "-1"} {
  adv:url "$nick" "$chan" "$text" "[urlmatch $text]"
 } elseif {$adv(muuton) == 1} { 
  foreach i $adv(muut) {
   if {[string match -nocase $i $text]} {
    newchanban $chan [maskhost [getchanhost $nick]] $::botnick "$adv(bansyykannu)" "[expr ($adv(kannubanaikapaiva) * 24)*60]"
    set adv(lasthost) "[maskhost [getchanhost $nick]]"
   } else {continue }
  }
 } else { return 0 } 
}
proc adv:kanava {nick chan text} {
 global adv
 set x 0; set c 0; set cont 0
 set text [string tolower $text]
 set chan [string tolower $chan]
 set word [string map {# ""} $text]
 set cont 0
 if {![isurli $text]} {
  if {[llength [split $text]]==1&&$text!="$chan"&&![string is digit $word]&&[isurli $text]==0} {
   foreach k $adv(kanavaexcempts) {
    if {[string match -nocase $k $text]} { set cont 1; break }
    continue
   }
   if {$cont} {
    newchanban $chan [maskhost [getchanhost $nick]] $::botnick "$adv(bansyykannu)" "[expr ($adv(kannubanaikapaiva) * 24)*60]"
    set adv(lasthost) "[maskhost [getchanhost $nick]]"
    return 0
   }
  }
 }
 foreach i [split $text] {
  if {[isurli $i]} {putlog "urlmatch @ kanava"; continue}
  if {[string match -nocase "*$adv(kannumatch)*" $i]} { 
   if {$i == "$chan"} {continue}
   set word [string map {# ""} $i]
   if {[string is digit $word]} { continue }
   foreach k $adv(kanavaexcempts) {
    if {[string match -nocase $k $i]} { set cont 1; break }
    continue
   }
   if {$cont} {continue} else { set c 1; set foundc "$i"}
  } else { continue }
 } 
 if {$c} {
  if {$adv(liitetaaxrivi)==1} {
   set rsn $adv(bansyykannu)
   regsub -all -- {#+[^\s]{0,}} $text "*" text; lappend rsn "<$nick> $text" 
   newchanban $chan [maskhost [getchanhost $nick]] $::botnick "[join $rsn]" "[expr ($adv(kannubanaikapaiva) * 24)*60]"
   adv:addbad:chan "$nick" "$foundc"
   set adv(lasthost) "[maskhost [getchanhost $nick]]"
   return 1
  } else {
   newchanban $chan [maskhost [getchanhost $nick]] $::botnick "[join $adv(bansyykannu)]" "[expr ($adv(kannubanaikapaiva) * 24)*60]"
   adv:addbad:chan "$nick" "$foundc"
   set adv(lasthost) "[maskhost [getchanhost $nick]]"
   return 1
  }
 }
}
proc adv:url {nick chan text index} {
 global adv
 newchanban $chan [maskhost [getchanhost $nick]] $::botnick "$adv(bansyyurl)" "[expr ($adv(urlinbanaikapaiva) * 24)*60]"
 set adv(lasthost) "[maskhost [getchanhost $nick]]"
 return 1
}

proc urlmatch {teksti} {
 global adv
 foreach i $adv(badurls) {
  if {[string match -nocase $i $teksti]} {return 1}
  continue
 }
 return "-1"
}

proc adv:addbad:chan {nick chan} {
 global adv
 if {!$adv(pahakannu)} {return 0}
 if {![info exists adv(badchans)]} {
  set file [open $adv(pahakannutiedosto) r]
  set adv(badchans) "[read -nonewline $file]"
  close $file
 }
 if {[lsearch $adv(badchans) [strlwr $chan]]>=0} {return 0}
 set file [open $adv(pahakannutiedosto) a]
 puts $file "$chan"
 close $file
 lappend adv(badchans) "[strlwr $chan]"
 return 1
}

proc adv:join {nick host hand chan} {
 global adv
 if {[lsearch $adv(kanava) $chan]<0} {return 0}
 if {!$adv(pahakannu) || [onchansplit $nick $chan]} {return 0}
 if {[matchattr $hand vo|ov $chan] || [matchattr $hand f|f $chan]} {return 0}
 if {[string length $nick] == "1"} {return 0}
 if {![info exists adv(badchans)]} {
  set file [open $adv(pahakannutiedosto) r]
  set adv(badchans) "[read -nonewline $file]"
  close $file
 } else {return 0}
 set adv(waiting) "[strlwr $nick]"
 set adv(waitingchan) "$chan"
 putserv "WHOIS $nick"
}

proc adv:unb {nick host hand channel reason} {
 global adv
 return 0
}

proc adv:badchan:whois {server numeric channels} {
 global adv banadv
 set nick [lindex [split $channels] 1]
 if {[info exists adv(waiting)]&&[info exists adv(waitingchan)]} {
  if {$adv(waiting)=="[strlwr $nick]"} {
   set channelsstrip [string map {: "" @ "" + "" < "" > ""} [lrange [split $channels] 2 end]]
   set eikaksoispistetta [strlwr [string range $channels 1 end]]
   foreach i [strlwr $channelsstrip] {
    set indexn [lsearch $adv(badchans) $i]
    if {([lsearch [strlwr $adv(badchans)] $i]>=0)&&("@$i"=="[lindex $eikaksoispistetta $indexn]")} {
     if {[getchanhost $adv(waiting)]==""} {unset adv(waiting); adv(waitingchan); return 0}
     putmsg boubbin "$adv(waiting), ei oikeuksia puhua @ $adv(waitingchan), syy => $i"
     putserv "MODE $adv(waitingchan) +b [maskhost [getchanhost $adv(waiting)]]" 
     putmsg $adv(waiting) "Sinulla ei ole oikeutta puhua kanavalla $adv(waitingchan). Mikäli koet itsesi syyttömäksi ota yhteyttä kanavaoperaattoriin."
     set banadv($nick) "$adv(waitingchan) -b [maskhost [getchanhost $adv(waiting)]]"
     break
    } else {continue}
   }
   unset adv(waiting)
   unset adv(waitingchan)
   return 1
  } else {return 0}
 } else {return 0}
}


proc load:advurl {} {
 putlog "Loading bad url matching database.."
 global adv
 set file [open $adv(badurlfile) r]
 set adv(badurls) "[join [read $file] \n]"
 close $file
 set adv(dbload) 1
 return 1
}

proc adv:poista {nick host hand chan text} {
 global adv
 if {[lsearch $adv(kanava) $chan]<0} {return 0}
 if {[isop $nick $chan]||[matchattr $hand o|o $chan]} {
  if {[info exists adv(lasthost)]} {
   killchanban $chan $adv(lasthost)
   set adv(lasthost) ""
   return 1
  } else {return 0}
 } else {return 0}
 return 0
}

proc isurli {url} {
 if {[string match -nocase "http://???*" $url]||[string match -nocase "www.???*" $url]} {return 1} {return 0}
}

putlog ":: adv.tcl v1.1 loaded ::"
putlog ":: asetukset saat esiin komennolla .adv :::"
