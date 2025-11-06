#############################################
					    #
  ######################################    #
 #          -  efe.tcl v1.1 -           #   #
 #   - by: boubbin #tcl && #tcl.fi -    #   #
 #          -  @ QuakeNet -             #   #
  ######################################    #
					    #
  ###########################   ########    #
 #      Virheraportit:       # #        #   #
 # <! boubbin at daug.net  > # #        #   #
  ###########################   ########    #
					    #
#############################################



###########################################################
#							  #
# Paskaa:						  #
#							  #
# Ihan normisanakirja skripti hakee sanat sivulta:        #
# http://efe.scape.net/					  #
# 							  #
# Valittavana automaattinen sanojen tallenus databaseen   #
# ja tietenkin niiden hakeminen sielt‰ (hehe)		  #
#							  #
# Suhteellisen runsas conffi				  #
#							  #
###########################################################





#######################################
# Conffi
#######################################
#
##########
# Yleist‰
##########
#
#
# Komento jolla skripta aktivoituu
# (jos haluat useamman laita ne per‰kk‰in ja erottele v‰leill‰
#
set efe(komento) "!sana !word .sana -sana .word -word !translate !k‰‰nn‰ !kaanna"


# K‰‰nnˆkset sanalle ilmoitetaan .. ?
# 1 = kanavalle
# 2 = privaan
# 3 = /dcc :ll‰
# 4 = /ctcp :ll‰
# 5 = /me :ll‰
# 6 = Kaikilla em. tavoilla (sis‰lt‰‰ runsaasti v‰rej‰ ja muita control-koodeja, v‰reihin voit vaikuttaa 'sekalaiset' osiossa)
# 7 = Jokaiselle kanavalle kaikissa maailman IRC-verkoissa kaikilla edell‰mainituille tavoilla
# 8 = Botille itselleen (privaan) (kryptattu 1024-bittisesti)
#
set efe(viesti-tyyli) "1"


# Kuka k‰ytt‰‰ ?
# 1 = vain opit 	(@ tai +o flagi kanavalla)
# 2 = opit ja voicet 	(@/+ tai o/v flagi kanavalla kanavalla)
# 3 = yst‰v‰t 		(+f flagi kanavalla (flagi on oltava myˆs opeilla ja voiceilla)
# 4 = kuka vain         (kaikki voivat k‰ytt‰‰)
# 5 = ei kukaan 	(heh :P)
#
set efe(kuka-mita-hah) "0"


# Aseta t‰h‰n kanavat joista sanojen haku on mahdollista
# #do2 		      = toimii kanavalla #do2
# #do2 #mgs.fi	      = toimii kanavilla #do2 #mgs.fi
# ""	    	      = toimii kaikilla kanavilla
#
set efe(kanavat) "#kakkendaaliluu"


# Mik‰li ylempi asetus on tyhj‰, eli skripta toimii kaikilla kanavilla
# t‰h‰n voit asettaa kanavat joilla skripta ei toimi
# toimii vaikka ylempi asetus ei olisikaan tyhj‰ (ˆˆh, einstein :P) 
#
set efe(kanavatei) "#help #help.script #tcl #eggdrop.support #boubbin-is-god" 


###############
# FLOOD!!!!!11
###############
#
#
# Floodauksen esto/palvelun rajoitus, antaa k‰ytt‰j‰ll‰ tietyn m‰‰r‰n kyselyj‰ tietyss‰ ajassa
# Aseta alle kyselyjen m‰‰r‰ jonka j‰lkeen aika minuuteissa
# Mik‰li k‰ytt‰j‰ ylitt‰‰ asettamasi rajan h‰n joutuu odottamaan antamasi ajan minuuteissa
#
# esim: 1 2
# ylempi asetus antaa yhden (1) haun kahden (2) minuutin sis‰ll‰
# aseta arvot 0 0 mik‰li haluat ottaa floodeston pois k‰ytˆst‰

set efe(flood-arvot) "4 2"


# Annetaanko floodrajoituksen aktivoituessa henkilˆn kuitenkin hakea tietokannassa olevia sanoja ?
# 1 = kyll‰
# 0 = ei
#
set efe(flood-dbhaku) 1


# Koskeeko floodrajoitus kaikkia ?
# 1 = kyll‰ (myˆs boubbinia)
# 2 = kaikkia joilla ei ole op (@) oikeutta
# 3 = kaikkia joilla ei ole op/voice (@/+) oikeutta
# 4 = kaikkia joilla ei ole friend (+f) flagia
# 5 = kaikkia joilla ei ole mit‰‰n oikeuksia kanavalla (@/+ tai +o/+v/+f)
#
set efe(flood-taso) "5"


# Mik‰li henkilˆ k‰ytt‰‰ palvelua sen j‰lkeen kun floodesto on aktivoitunut
# asetetaanko h‰nelle viive-ajastin jonka j‰lkeen h‰n voi taas
# k‰ytt‰‰ palvelua normaalisti, vai riitt‰‰kˆ floodasetuksen ajan
# loppuunkuluminen viiveeksi ?
#
# Mik‰li haluat lis‰t‰ viel‰ viive-ajastimen aseta t‰m‰n asetuksen 
# arvoksi se aika minuuteissa jota haluat k‰ytt‰‰ viive-ajastimena
#
# Mik‰li haluat deaktivoida viive-ajastimen aseta arvoksia 0
#
set efe(flood-viiveajastin) "120"


# Viesti joka l‰hetet‰‰n henkilˆlle kun h‰n on k‰ytt‰nyt palvelua
# maksimim‰‰r‰n
# (viesti l‰hetet‰‰n noticena)
# (tee tyhj‰ksi jos et halua l‰hett‰‰ mit‰‰n viesti‰)
# (<min> korvataan asettamasi minuuttien arvolla)
#
set efe(flood-estoaktivoitu) "Sanakirjan floodesto, mik‰li k‰yt‰t palvelua viel‰ <min>min kuluessa sinua rangaistaan"


# Viesti joka l‰hetet‰‰n henkilˆlle jonka viiveajastin aktivoidaan floodauksen takia
# (viesti l‰hetet‰‰n noticena)
# (tee tyhj‰ksi jos et halua l‰hett‰‰ mit‰‰n viesti‰)
# (<min> korvataan ajalla jonka asetit viiveajastimeksi)
#
set efe(flood-viiveaktivoitu) "Sanakirjan viiveajastin, et voi k‰ytt‰‰ palvelua v‰h‰‰n aikaan"


#############
# Tietokanta
#############
#
#
# K‰tyt‰‰nkˆ tietokantaa?
# (haetut sanat tallennetaan, ja niit‰ haetaan aina ensimm‰isen‰ tietokannasta)
#
# Asetus nopeuttaa hakemista ja v‰hent‰‰ sivuston liikennett‰!
# On suositeltavaa k‰ytt‰‰ t‰t‰ asetusta!
#
# 1 = kyll‰
# 0 = ei
#
set efe(dbonkokaytossa) "1"


# Lue jos edellinen asetus on 1:
# P‰‰tit k‰ytt‰‰ tietokantaa, pelimies!
# Tietokanta on toteutettu kahdella erillisell‰ tiedostolla
# joista toinen on suomenkielisille sanoille ja toinen ...
# Aseta t‰h‰n niiden tiedostojen sijainnit
#
set efe(db-suomi) "db/efe.suomi.db"
set efe(db-enkku) "db/efe.englanti.db"

######################
# Sekalaiset asetukset
######################
#
# Ilmoitetaanko kun sana haetaan tietokannasta websivun sijaa?
# Botti liitt‰‰ viestin per‰‰n haluamasi sanan
# ""		= ei ilmoiteta
# "viesti"	= ilmoitetaan "viesti"
#
# Esimerkki ilman viesti‰ ja viestin kanssa:
# (@b0ttenAnna) :: (fin) loma : (3) holiday,holidays,vacation : 
# (@b0ttenAnna) :: (fin) loma : (3) holiday,holidays,vacation : (cached)
#
set efe(haettiin-db) "(cached)"


# Mik‰li sanojen haussa k‰ytett‰v‰ komento ei sis‰ll‰ argumentteja ..
# = komentoa on kutsuttu pelk‰st‰‰n liipaisimella
# = (11:59:23) (@boubbin) !sana
# .. niin kerrotaanko tietokannssa olevien sanojen m‰‰r‰?
# "" = ei kerrota
# <suomi> korvataan suomalaisten sanojen m‰‰r‰ll‰
# <enkku> korvataan englantilaisten sanojen m‰‰r‰ll‰
# <total> korvataan n‰iden summalla
#
set efe(db-info) "<total> joista suomea <suomi> ja loput <enkku> o enkkuu"


# Halutatko ett‰ botti huutaa satunnaisin v‰liajoin kaikille kanavillesi:
# "DO WHAT YOU WANT CAUSE A PIRATE IS FREE, YOU ARE A PIRATE!" ?
# 1   = kyll‰
# 0   = ei
# 5.2 = ulostaisin mielummin jonnekkin
# 7.3 = kylni
#
set efe(random-vitutus) "5.2"


# Viesti joka l‰hetet‰‰n k‰tt‰j‰lle joka yritt‰‰ etsi‰ sanaa jossa on vain numeroita
# (tee tyhj‰ksi jos et halua l‰hett‰‰ mit‰‰n viesti‰ tyhj‰ on siis -> "") 
# (<nick> korvataan henkilˆn nickill‰)
#
set efe(numerokirja) "Hei <nick> t‰‰ ei ole mik‰‰n numerokirja"


# Mik‰li yhteytt‰ sivustolle ei saada seuraava viesti l‰hetet‰‰n kohteeseen
# (tee tyhj‰ksi jos et halua l‰hett‰‰‰ viesti‰)
#
set efe(socket-timeout) "<nick> pyyntˆ aikakatkaistiin, yrit‰ myˆhemmin uudestaan"


# Mik‰li vastinetta sanalle ei lˆydet‰ sivustolta/databasesta seuraava viesti l‰hetet‰‰n
# (<nick> korvataan henkilˆn nickill‰)
# (<sana> korvataan haetulla sanalla)
# (tee tyhjk‰ksi jos et halua viesti‰ l‰hetett‰v‰n)
#
set efe(eiole) "<nick> vastinetta ei lˆytynyt sanalle <sana>"


# Mik‰li joku hakee sana jonka pituus on alle kaksi merkki‰
# seuraava viesti l‰hetet‰‰n kanavalle ja haku keskeytet‰‰n
# (tee tyhj‰ksi jos et halua l‰hett‰‰ viesti‰, haku keskeytyy anyway)
# (<nick> korvataan henkilˆn nickill‰)
#
set efe(liia-vaha) "<nick> v‰hint‰‰n 2 merkki‰/sana"


####################################################################################

# Conffin loppu ..
# Voit editoida vapaasti mut s‰ilyt‰ tieto tekij‰st‰

####################################################################################
####################################################################################
####################################################################################

# init (‰l‰ editoi! taino jos haluut omavastuu on 75e)

package require http
foreach i $::efe(komento) {bind pub - $i sana:pub}
set efe(kopiokissalt) "0"

####################################################################################
####################################################################################
####################################################################################


proc get:db:size {} {
 global efe
 set 1 0
 set 2 0
 if {[file exists $efe(db-enkku)]} {
  set file1 [open $efe(db-enkku) r]
  set 1 [llength [split [read -nonewline $file1] \n]]
  close $file1
 }
 if {[file exists $efe(db-suomi)]} {
  set file2 [open $efe(db-suomi) r]
  set 2 [llength [split [read -nonewline $file2] \n]]
  close $file2
 }
 return "$1 $2"
}

proc get:tyyli {chan nick} {
 global efe
 switch $efe(viesti-tyyli) {
	 1 {return $chan}
	 2 {return $nick}
	 3 {return $nick}
	 4 {return $nick}
	 5 {return $chan}
	 6 {return $chan}
	 7 {return $chan}
	 8 {return $::botnick}
 }
}


proc sana:pub {nick host hand chan text} {
 global efe
 set text [encoding convertto $text]
 if {$efe(kanavat)!=""} {
  if {[lsearch [strlwr $efe(kanavat)] [strlwr $chan]]=="-1"} {return 0}
 } elseif {[lsearch [strlwr $efe(kanavatei)] [strlwr $chan]]!="-1"} {
  return 0
 }
 if {$efe(kuka-mita-hah)==1&&!([isop $nick $chan]||[matchattr $hand o|o $chan])} {
  return 0
 } elseif {$efe(kuka-mita-hah)==2&&!([isop $nick $chan]||[isvoice $nick $chan]||[matchattr $hand vo|vo $chan])} {
  return 0
 } elseif {$efe(kuka-mita-hah)==3&&![matchattr $hand f|f $chan]} {
  return 0
 } elseif {$efe(kuka-mita-hah)==5} {
  return 0
 }
 if {($text=="")&&($efe(db-info)!="")&&($efe(dbonkokaytossa))} {
  set eng [lindex [split [get:db:size]] 0]
  set fin [lindex [split [get:db:size]] 1]
  set messu [string map "<enkku> $eng <suomi> $fin <total> [expr $fin+$eng]" $efe(db-info)]
  putmsg $chan "$messu"
  return 0
 }
 if {[string is digit $text]} {
  if {$efe(numerokirja)==""} {return 0}
  set messu [string map "<nick> $nick" $efe(numerokirja)]
  putmsg $chan "$messu"
  return 0
 }
 if {[string length $text]==1} {
  if {$efe(liia-vaha)!=""} {
   set messu [string map "<nick> $nick" $efe(liia-vaha)]
   putmsg $chan $messu
  }
  return 0
 } 
 set efe(kopiokissalt) 0; set sana $text
 if {$efe(dbonkokaytossa)} {set already [efe:kopiokissa $sana]} {set already 0}
 set n [lindex [split $already] 0]
 if {$n==0} {set already [getef $sana]; set n [lindex [split $already] 0]}
 if {$n==1} {
  set merkitykset [lindex [split $already :] end]
  set maara [llength [split $merkitykset ,]]
  putmsg [get:tyyli $chan $nick] ":: (eng) $sana : ($maara) $merkitykset :[expr {($efe(haettiin-db)!=""&&$efe(kopiokissalt)) ? " $efe(haettiin-db)" : ""}]"
  return 1 
 } elseif {$n==2} {
  set merkitykset [lindex [split $already :] end]
  set maara [llength [split $merkitykset ,]]
  putmsg [get:tyyli $chan $nick] ":: (fin) $sana : ($maara) $merkitykset :[expr {($efe(haettiin-db)!=""&&$efe(kopiokissalt)) ? " $efe(haettiin-db)" : ""}]"
  return 1
 } elseif {$n==3} {
  set merkityksetE [lindex [split [lindex $already 1] :] end]
  set merkityksetF [lindex [split [lindex $already 2] :] end]
  set maaraE [llength [split $merkityksetE ,]]
  set maaraF [llength [split $merkityksetE ,]]
  putmsg [get:tyyli $chan $nick] ":: (eng) $sana : ($maaraE) $merkityksetE :[expr {($efe(haettiin-db)!=""&&$efe(kopiokissalt)) ? " $efe(haettiin-db)" : ""}]"
  putmsg [get:tyyli $chan $nick] ":: (fin) $sana : ($maaraF) $merkityksetF :[expr {($efe(haettiin-db)!=""&&$efe(kopiokissalt)) ? " $efe(haettiin-db)" : ""}]"
  return 1
 } elseif {$n==4} {
  if {$efe(socket-timeout)!=""} {
   set messu [string map "<nick> $nick" $efe(socket-timeout)]
   putmsg $chan "$messu"
  }
  return 0
 } elseif {$n==0} {
  if {$efe(eiole)!=""} {
   set messu [string map "<nick> $nick <sana> $sana" $efe(eiole)]
   putmsg $chan "$messu"
  }
  return 0
 } else {
  putmsg $chan "efe:parse proseduuri palautti odottamattoman numeron muuttujaan \$n, numero on $n"
  putlog ":: efe.tcl :: Odottamaton numeron palautus efe:parse :st‰! Virhe 102!"
  putlog "$::errorInfo"
  return 0
 }
 return 1
}

proc efe:kopiokissa {sana} {
 global efe
 set efe(kopiokissalt) 1
 set enkku {}
 set suomi {}
 set sana [encoding convertto $sana]
 if {[file exists $efe(db-enkku)]} {
  set file [open $efe(db-enkku) r]; set dataE [read -nonewline $file]; close $file
  foreach i [split $dataE \n] {
   if {[lindex [split $i :] 0]==[strlwr $sana]} {set enkku $i; break}
  }
 }
 if {[file exists $efe(db-suomi)]} {
  set file [open $efe(db-suomi) r]; set dataF [read -nonewline $file]; close $file
  foreach i [split $dataF \n] {
   set word [strlwr [lindex [split $i :] 0]]
   if {$word==[strlwr $sana]} {set suomi $i; break}
  }
 }
 if {$enkku!=""&&$suomi!=""} {
  return "3 $enkku $suomi"
 } elseif {$enkku!=""&&$suomi==""} {
  return "1 $enkku"
 } elseif {$enkku==""&&$suomi!=""} {
  return "2 $suomi"
 } else {
  set efe(kopiokissalt) 0
  putlog "\002eioo databases t: kopiokissa\002"
  return 0
 }
}
  

proc getef {text} {
 set url http://efe.scape.net/index.php
 set query [http::formatQuery criteria $text\* page 1]
 set token [http::config -useragent Mozilla]
 set token [http::geturl $url -query "$query" -timeout 4000]
 if {[http::status $token]=="ok"} {
  set data [http::data $token]
  putlog "\002haettiin sana webistelt‰ t: getef\002"
  return [efeparse $text $data]
 } elseif {[http::status $token]=="timeout"} {
  return 4
 }
}

proc efeparse {sana html} {
 global efe sanatE sanatF items
 set m [encoding convertto [split $html \n]]
 set next 0
 set item(n) 0
 set sanatE($sana) {}
 set sanatF($sana) {}
 set sana [encoding convertto $sana]
 if {[string match "*No matches were found for*" $m]} {
  return 0
 } elseif {([string match "*Results for english word*" $m]&&[string match "*Results for finnish word*" $m])} {
  set kieli "both"
 } elseif {[string match "*Results for english word*" $m]} {
  set kieli "english"
 } else {
  set kieli "finnish"
 }
 if {$kieli=="both"} {
  set sanatE($sana) {}
  set sanatF($sana) {}
  foreach i $m {
   if {$next==2} {
    if {[string match "*<td colspan=3>&*/td><*" $i]} {break}
    set ekasana [lindex [split [lindex [split $i \;] 2] &] 0]
    set haulikko [lindex [split [lindex [split $i \;] end] <] 0]
    if {[strlwr $ekasana]==[strlwr $sana]} {append sanatF($sana) ",$haulikko"} {incr item(n); append items(f$item(n)) "$haulikko:$ekasana"}
    continue
   }
   if {$i=="<tr><td colspan=3>&nbsp\;</td></tr>"} {
    incr next; continue
   }
   if {$next==1} {
    set ls "[lindex [split [lindex [split $i \;] 2] &] 0]"
    set haulikko "[lindex [split [lindex [split $i \;] end] <] 0]"
    if {[strlwr $ls]==[strlwr $sana]} {append sanatE($sana) ",$haulikko"} {incr item(n); append items(e$item(n)) "$haulikko:$ls"}
    continue
   }
   if {[string match -nocase "*Results for english word*" $i]} {
    set next 1; set ekasana [lindex [split [lindex [split $i \;] 2] &] 0]
    set haulikko "[lindex [split [lindex [split $i \;] end] <] 0]"
    if {[strlwr $ekasana]==[strlwr $sana]} {append sanatE($sana) $haulikko} {incr item(n); append items(e$item(n)) "$haulikko:$ekasana"}
    continue
   }
  }
 } elseif {$kieli=="english"} {
  set sanatE($sana) {}
  foreach i $m {
   if {$i=="<tr><td colspan=3>&nbsp\;</td></tr>"} {
    break
   }
   if {$next==1} {
    set ls "[lindex [split [lindex [split $i \;] 2] &] 0]"
    set haulikko "[lindex [split [lindex [split $i \;] end] <] 0]"
    if {[strlwr $ls]==[strlwr $sana]} {append sanatE($sana) ",$haulikko"} {incr item(n); append items(e$item(n)) "$haulikko:$ls"}
    continue
   }
   if {[string match -nocase "*Results for english word*" $i]} {
    set next 1; set ekasana [lindex [split [lindex [split $i \;] 2] &] 0]
    set haulikko "[lindex [split [lindex [split $i \;] end] <] 0]"
    if {[strlwr $ekasana]==[strlwr $sana]} {append sanatE($sana) $haulikko} {incr item(n); append items(e$item(n)) "$haulikko:$ekasana"}
    continue
   }
  }
 } else {
  set sanatF($sana) {}
  foreach i $m {
   if {$i=="<tr><td colspan=3>&nbsp\;</td></tr>"} {
    break
   }
   if {$next==1} {
    set ls "[lindex [split [lindex [split $i \;] 2] &] 0]"
    set haulikko "[lindex [split [lindex [split $i \;] end] <] 0]"
    if {[strlwr $ls]==[strlwr $sana]} {append sanatF($sana) ",$haulikko"} {incr item(n); append items(f$item(n)) "$haulikko:$ls"}
    continue
   }
   if {[string match -nocase "*Results for finnish word*" $i]} {
    set next 1; set ekasana [lindex [split [lindex [split $i \;] 2] &] 0]
    set haulikko "[lindex [split [lindex [split $i \;] end] <] 0]"
    if {"[strlwr $ekasana]"=="[strlwr $sana]"} {append sanatF($sana) $haulikko} {incr item(n); append items(f$item(n)) "$haulikko:$ekasana"}
    continue
   }
  }
 }
 if {[save:efe:buffer $kieli $sana]!=1} {
  putlog ":: Efe.tcl : sanojen tallentaminen ei onnistunut! Virhe 101!"
  putlog "$::errorInfo"
 }
 if {$sanatE($sana)!=""&&$sanatF($sana)!=""} {
  set eng "$sana:$sanatE($sana)"
  set fin "$sana:$sanatF($sana)"
  array unset sanatE *
  array unset sanatF *
  return "3 [list $eng] [list $fin]"
 } elseif {$sanatE($sana)!=""&&$sanatF($sana)==""} {
  set eng "$sana:$sanatE($sana)"
  array unset sanatE *
  return "1 $eng"
 } elseif {$sanatE($sana)==""&&$sanatF($sana)!=""} {
  set fin "$sana:$sanatF($sana)"
  array unset sanatF *
  return "2 $fin"
 } else {
  return "0"
 }
}



proc save:efe:buffer {kieli sana} {
 global efe items sanatE sanatF
 if {![info exists sanatE($sana)]} {set sanatE($sana) ""; putlog "no info enkku"}
 if {![info exists sanatF($sana)]} {set sanatF($sana) ""; putlog "no info suomi"}
 if {$kieli=="both"} {
  set fileE [open $efe(db-enkku) a]
  set fileF [open $efe(db-suomi) a]
  foreach i [array names items] {
   if {[string index $i 0]=="e"} {
    set synonyymi [lindex [split $items($i) :] end]
    set tarkoitus [lindex [split $items($i) :] 0]
    if {[info exists enkku($synonyymi)]} {append enkku($synonyymi) ",$tarkoitus"} {set enkku($synonyymi) $synonyymi:$tarkoitus}
   } else {
    set synonyymi [lindex [split $items($i) :] end]
    set tarkoitus [lindex [split $items($i) :] 0]
    if {[info exists suomi($synonyymi)]} {append suomi($synonyymi) ",$tarkoitus"} {set suomi($synonyymi) $synonyymi:$tarkoitus}
   }
  }
  foreach i [lsort -dictionary [array names enkku]] {puts $fileE $enkku($i)}
  foreach i [lsort -dictionary [array names suomi]] {puts $fileF $suomi($i)}
  if {$sanatE($sana)!=""} {puts $fileE "$sana:$sanatE($sana)"}
  if {$sanatF($sana)!=""} {puts $fileF "$sana:$sanatF($sana)"}
  close $fileE
  close $fileF
  array unset enkku *
  array unset suomi *
 } elseif {$kieli=="english"} {
  set fileE [open $efe(db-enkku) a]
  foreach i [array names items] {
   set synonyymi [lindex [split $items($i) :] end]
   set tarkoitus [lindex [split $items($i) :] 0]
   if {[info exists enkku($synonyymi)]} {append enkku($synonyymi) ",$tarkoitus"} {set enkku($synonyymi) $synonyymi:$tarkoitus}
  }
  foreach i [lsort -dictionary [array names enkku]] {puts $fileE $enkku($i)}
  if {$sanatE($sana)!=""} {puts $fileE "$sana:$sanatE($sana)"}
  close $fileE
  array unset enkku *
 } else {
  set fileF [open $efe(db-suomi) a]
  foreach i [array names items] {
   set synonyymi [lindex [split $items($i) :] end]
   set tarkoitus [lindex [split $items($i) :] 0]
   if {[info exists suomi($synonyymi)]} {append suomi($synonyymi) ",$tarkoitus"} {set suomi($synonyymi) $synonyymi:$tarkoitus}
  }
  foreach i [lsort -dictionary [array names suomi]] {puts $fileF [join $suomi($i)]}
  putlog "$sanatF($sana)"
  if {$sanatF($sana)!=""} {puts $fileF "$sana:$sanatF($sana)"}
  close $fileF
  array unset suomi *
 }
 array unset items *
 return 1
}
