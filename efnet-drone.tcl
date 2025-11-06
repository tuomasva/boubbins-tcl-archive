 ##################################
#  ban.every1.but.finnish.tcl v1.1 #
#  By: BouBBIN, #tcl.fi @ Quakenet # 
 ##################################

#####################################################
#
# 30.11.2005
#
# ban.every1.but.finnish.tcl v1.1
# Sinulle joka haluat pit‰‰ kanavasi suomalaisena!
# 
# Toimintaperjaate:
#
# P‰‰st‰ kaikki suomalaiset kanavallasei ja bankickkaa
# ulkomaalaiset.
#
# Toimintaperjaate (k‰yt‰nnˆss‰):
#
# Jokainen ip-osoite on mahdollista muuttaa kokonaisluvuksi
# minulla itsell‰ni ei ole sen kummempaa tietoa asiasta, muutakuin
# ett‰ n‰m‰ kokonaisluvut ovat jaettu eri maiden kesken tyyliin:
#
# 1-100   = suomi
# 101-200 = ruotsi
# 201-300 = norja
# jne..
#
# Aivan n‰in se ei kuitenkaan mene, mutta ymm‰rr‰t tuosta suurinpiirtein
# miten tieto maista saadaan ip :n perusteella.
# Scriptan mukana siis tulee eritt‰in laaja tietokanta jossa on suurinosa
# n‰ist‰ luvista sek‰ niit‰ vastaava maa.
# T‰m‰n j‰lkeen onkin ilmeisesti aika selv‰‰ kuinka maa saadaan selville?
# otetaan ip, skannataan tiedosto l‰pi. ja voila. 
#
# ----
#
# Sis‰lt‰‰ mielest‰ni suht laajan conffin. 
# Lue se huolella.
#
#                   boubbin
#                   @
#                   daug.net
#
#####################################################






#####################################################
#
# Kanavat
#
# Kanavat joissa tarkistellaan
set drone(kanavat) "#mgs #mgs.fi #carrols #do2 #intti #dev-tcl #tcl.fi"

#
#
#####################################################

#####################################################
#
# Flood/lukitus
#
# T‰h‰n voit asettaa toimenpiteet jotka suoritetaan tarpeeksi monen rikkomuksen
# sattuessa asetetun rajan sis‰ll‰
#
# Kanavan lukituksessa tavallisesti kanava-operaattori asettaa modet +im kanavalle
# jotta uusia rikkomuksia ei teht‰isi. T‰m‰ mode pysyy yleens‰ noin minuutin p‰‰ll‰


# Onko kanavan lukitus ominaisuus p‰‰ll‰?
# 1 = p‰‰ll‰
# 0 = pois
set drone(2much) "1"

# Mitk‰ modet haluat asettaa kanavalla lukituksen alkaessa? (huom ei + eik‰ - merkkej‰)
set drone(2muchmodet) "im"

# Kuinka kauan lukitus kest‰‰ defaulttina (anna arvo sekunneissa)?
set drone(2muchkesto) "60"

# Lukitus ominaisuus p‰‰ll‰, mutta n‰iss‰ kanavissa pois p‰‰lt‰
set drone(2muchException) "#mgs.fi #suomi"

# Montako joinausta sallitaan?
set drone(2muchK) "4"

# Kuinka monen sekunnin sis‰ll‰?
set drone(2muchS) "60"

#
#
#####################################################

#####################################################
#
# Muut turhat ominaisuudet
#
# Syy jolla dronet lent‰v‰t ulos
# (komento rivin lopussa palauttaa maan josta ip on, joten ‰l‰ koske siihen  jos haluat sen n‰kyv‰n)
set drone(kicksyy) {we don't like outsiders [subst [strlwr ($drone(country))]] (permbanned)} 

#
#
#####################################################

#####################################################
#
# Allowed lista
#
# Allowed lista on tietokanta joka sis‰lt‰‰ ne host/ip-osoitteet joita ei tarkasteta ollenkaan.
# esimerkiksi sinulla on kaveri joka sattuu asustelemaan ulkomailla mutta haluaa idlailla kanavallasi,
# botti kickaa kaverisi ulos koska huomaa t‰m‰n olevan ulkomailta. Voit lis‰t‰ h‰nen host/ip :n allowed
# listaan, jonka j‰lkeen botti ei tarkasta host/ip :n sijaintia ollenkaan. Vaan sallii p‰‰syn suoraan.

# Scriptiss‰ on sis‰‰nrakennettuna automaattinen tarkastuksen hylk‰‰minen *.fi p‰‰tteisille hosteille.
# Allowed lista tukee myˆs host/ip :t‰ joihin on sis‰llytetty jokereita (wildcard) esimerkkej‰:
#
# *.*.elisa.net
# ster.*.cornflakes.com
# *.fr
#
# Eli voit lis‰t‰ host/ip :t‰ tuollaisessa muodossa jos on tarve.
#
# Listalta ei voi poistaa hosteja, jos sinulla on tarve saada listalta host/ip pois, tapa botti, ja
# editoi filua k‰sin. Tai bannaa host/ip.
#
# On suositeltavaa lis‰t‰ sellaiset kotimaiset host/ip osoitteet listaan jotka EIVƒT p‰‰ty *.fi p‰‰tteell‰.
# Sill‰ botti tarkastaan isosta tiedostosta (65k rivi‰) host/ip :n sijainnin, ja siihen saataa kulua aikaa turhaan
# jos host/ip sattuukin olemaan suomesta ja mit‰‰n jatkotoimenpiteit‰ ei suoriteta.
# T‰ll‰isi‰ hosteja ovat esimerkiksi: *.kymp.net *.finnetcom.net *.suomi.net
#
#
# Lista joka pit‰‰ sis‰ll‰‰n ulkomailta olevat ip :t joista saa kuitenkin joinata kanavalle
set drone(allowed) {db/allowed-ips.db}

# Komento jolla listaan lis‰t‰‰n ip
set drone(salli) "!salli"

# Kenell‰ on mahdollisuus lis‰t‰ kyseiseen listaan hosteja/ip :t‰?
# 1 = Kanava op, ja v‰hint‰‰n +o flag botissa
# 2 = Kanava op, ja v‰hint‰‰n +m flag botissa
# 3 = Kanava op, ja v‰hint‰‰n +n flag botissa
# 4 = Kanava op, ei vaadita flageja
set drone(allow) "4"

#
#
#####################################################

set drone(allowedload) 0
set drone(botit) 0

proc drone:salli {nick host hand chan text} {
 global drone allowed
 if {[lsearch $drone(kanavat) [strlwr $chan]]<0} {return 0}
 if {$drone(allow)==1&&!([isop $nick $chan]&&[matchattr $hand o|o $chan])} {return 0}
 if {$drone(allow)==2&&!([isop $nick $chan]&&[matchattr $hand m|m $chan])} {return 0}
 if {$drone(allow)==3&&!([isop $nick $chan]&&[matchattr $hand n|n $chan])} {return 0}
 if {$drone(allow)==4&&![isop $nick $chan]} {return 0}
 if {$drone(allowedload)==0} {drone:load:allowed}
 if {[info exists allowed($text)]} {putnotc $nick "T‰m‰ host/ip on jo sallittujen listassa."; return 0}
 if {[string match -nocase *@* $text]} {putnotc $nick "pelkk‰ host/ip, ei identtej‰ eik‰ nickej‰.."; return 0}
 set file [open $drone(allowed) a]
 puts $file $text; close $file
 set allowed($text) 1
 putnotc $nick "Lis‰sin host/ip :n ($text) sallittujen listalle (poistaminen ei mahdollista, bannaa jos tarve)"
 return 1
}

proc drone:load:allowed {} {
 global drone allowed
 if {[file exists $drone(allowed)]} {
  set file [open $drone(allowed) r]
  while {![eof $file]} {
   set allowed([gets $file]) 1
  }
  close $file
  set drone(allowedload) 1
 } else {return 0}
}

proc dnslookup:finnish {ip hostname status nick} {
 global drone
 if {$status==1} {
  if {[info exists drone(USER$hostname)]} {
   set chan $drone(USER$hostname); unset drone(USER$hostname)
   set maa [ip2maa $ip]
   if {$maa!=""} {
    set tld [lindex [split $maa ,] 0]
    if {[strlwr $tld]!="fi"} {
     if {$drone(2much)==1} {drone:lock "$nick" "$chan"}
     set drone(country) "[lindex [split $maa ,] end]"
     newchanban $chan [maskhost [getchanhost $nick]] $::botnick [subst $drone(kicksyy)] 0 
     return 1
    } else {return 0}
   } else {
    if {$drone(2much)==1} {drone:lock "$nick" "$chan"}
    set drone(country) "outer space"
    #newchanban $chan [maskhost [getchanhost $nick]] $::botnick [subst $drone(kicksyy)] 0
    return 0
   }
  } else {putmsg $chan "ip lookupping not set, triggered @ $hostname"; return 0}
 } else {putmsg $chan "ip lookup error @ $hostname, stupid address.."; return 0}
}

proc drone:lock {nick chan} {
 global drone dronet lock lukossa
 if {![lsearch $drone(2muchException) [strlwr $chan]]<0} {return 0}
 if {![info exists dronet($chan)]} {set dronet($chan) 0}
 if {![info exists lock($chan)]} {set lock($chan) ""}
 set oikeetjoinit 0; set oikeetbotit {}; incr dronet($chan); set temp {}
 lappend lock($chan) "$nick [getchanjoin $nick $chan]"; set aika [unixtime]
 if {$dronet($chan)>=$drone(2muchK)} {
  foreach i $lock($chan) {
   set tempaika "[lindex [split $i] 1]"
   if {[expr $aika - $tempaika]<=$drone(2muchS)} {
    incr oikeetjoinit
    lappend oikeetbotit $i
    lappend temp $i
   } else {
    continue
   }
  }
  if {$oikeetjoinit>=$drone(2muchK)} {
   putquick "MODE $chan +$drone(2muchmodet)"
   putmsg $chan "Lukitaan kanava $drone(2muchkesto)s ajaksi \[Poista lukitus: !poista <> Pidenn‰ <n>min: !pidenn‰ <minuutit>]"
   bind pub - !poista drone:poista
   bind pub - !pidenn‰ drone:pidenna
   set drone(timer$chan) [utimer $drone(2muchkesto) {putserv "MODE $chan -$drone(2muchmodet)"; drone:lukituksenpoisto $chan}]
   set dronet($chan) 0; unset lock($chan)
   set lukossa($chan) 1
  } else {
   unset lock($chan)
   set lock($chan) "$temp"
  }
 }
}
proc drone:poista {nick host hand chan text} {
 global drone lukossa
 if {[info exists lukossa($chan)]&&[isop $nick $chan]} {
  putserv "MODE $chan -$drone(2muchmodet)"
  killutimer $drone(timer$chan)
  unset lukossa($chan)
  catch {[unbind pub - !poista drone:poista]}
  catch {[unbind pub - !pidenn‰ drone:pidenna]}
  return 1
 } else {return 0}
}
proc drone:pidenna {nick host hand chan text} {
 global drone lukossa
 if {$text==""} {set text 2}
 if {[info exists lukossa($chan)]&&[isop $nick $chan]} {
  if {![string is digit $text]} {putnotc $nick "numeroita, p‰ssi"; return 0}
  killutimer $drone(timer$chan)
  set sekuntit [expr $text * 60]
  set drone(timer$chan) [utimer $sekuntit {putserv "MODE $chan -$drone(2muchmodet)"; drone:lukituksenpoisto $chan}]
  putmsg $chan "Pidennetty $text\min."
 } else {return 0}
}
proc drone:lukituksenpoisto {chan} {
 global drone lukossa
 if {[info exists lukossa($chan)]} {
  unset lukossa($chan)
  catch {[unbind pub - !poista drone:poista]}
  catch {[unbind pub - !pidenn‰ drone:pidenna]}
  return 1
 }
}
proc drone:finnish:core {nick host hand chan} {
 global drone
 set tld [lindex [split $host .] end]
 set hoste [lindex [split $host @] end]
 set hosti [string map {. ""} $hoste]
 if {[matchattr $hand fo|fo $chan]} {return 0}
 if {[lsearch $drone(kanavat) [strlwr $chan]]<0} {return 0}
 if {[onchansplit $nick]} {return 0}
 if {[strlwr $tld]=="fi"} {return 0}
 if {$drone(allowedload)==0} {drone:load:allowed}
 if {[isallowed $hoste]} {return 0}
 set drone(USER$hoste) "$chan"
 if {![string is digit $hosti]} {
  dnslookup $hoste dnslookup:finnish "$nick"
 } else {
  dnslookup:finnish "$hoste" "$hoste" "1" "$nick"
 }
 return 1
}

proc isallowed {host} {
 global drone allowed
 set k 0
 if {[info exists allowed($host)]} {return 1}
 foreach i [array names allowed] {
  if {[string match -nocase $i $host]} {set k 1; break}
 }
 if {$k} {return 1} {return 0}
}

proc drone:info {nick host hand chan text} {
 global drone
 if {[lsearch $drone(kanavat) [strlwr $chan]]<0} {
  if {[isop $nick $chan]|| [matchattr $hand |o $chan]} {
   putmsg $nick "Kaikki k‰ytt‰j‰t jotka ovat suomen ulkopuolelta bannataan. Host/Ip tarkistetaan k‰ytt‰j‰n joinatessa kanavalle."
   putmsg $nick "K‰ytˆss‰ on ns. \"Allowed lista\" johon tallennetaan ulkomailta sallitut host/ip :t. Listaan voi lis‰t‰ host/ip :n komennolla:"
   putmsg $nick "'$drone(salli) <host/ip>' lis‰yksen yhteydess‰ voidaan k‰ytt‰‰ jokereita (wildcard) esim. '*.host.lol.gg'"
   putmsg $nick "Listasta host/ip :n poistaminen ei ole turvallisuus-syist‰ mahdollista. Bannaa host/ip. Ota yhteys botin owneriin."
   return 1
  }
 }
}

proc ip2maa {ipaddr} {
  if {[string match "127.0.0.*" "$ipaddr"] || [string match "0.0.0.0" "$ipaddr"] || [string match "192.168.*" "$ipaddr"] || [string match "10.*" "$ipaddr"]== 1} {putlog "Error ip-to-country does not lookup Localhost/LAN ip."}
  if {[string match "127.0.0.*" "$ipaddr"] && ![string match "192.168.*" "$ipaddr"] && ![string match "10.*" "$ipaddr"]} {return "Localhost"}
  if {[string match "192.168.*" "$ipaddr"] && ![string match "10.*" "$ipaddr"] && ![string match "127.0.0.*" "$ipaddr"]} {return "LAN class A"}
  if {[string match "192.168.*" "$ipaddr"] && ![string match "10.*" "$ipaddr"] && ![string match "127.0.0.*" "$ipaddr"]} {return "LAN class C"}
  if {![regexp ^\[0-9\]+\.\[0-9\]+\.\[0-9\]+\.\[0-9\]+$ $ipaddr]} {return 0}
  if {[regexp ^\[0-9\]+\.\[0-9\]+\.\[0-9\]+\.\[0-9\]+$ $ipaddr] && ![string match "0.0.0.0" "$ipaddr"] && ![string match "192.168.*" "$ipaddr"] && ![string match "10.*" "$ipaddr"] && ![string match "127.0.0.*" "$ipaddr"]} {
    if {[lindex [split $ipaddr .] 0] != "" && [lindex [split $ipaddr .] 0] < 256 && [lindex [split $ipaddr .] 1] != "" && [lindex [split $ipaddr .] 1] < 256 && [lindex [split $ipaddr .] 2] != "" && [lindex [split $ipaddr .] 2] < 256 && [lindex [split $ipaddr .] 3] != "" && [lindex [split $ipaddr .] 3] < 256} {
      set code0 [lindex [split $ipaddr .] 0]
      set code1 [lindex [split $ipaddr .] 1]
      set code2 [lindex [split $ipaddr .] 2]
      set code3 [lindex [split $ipaddr .] 3]
      if {$code0 >= 1} {
        set code0 [format %u [expr $code0*16777216]]
      }
      if {$code1 >= 1} {
        set code1 [format %u [expr $code1*65536]]
      }
      if {$code2 >= 1} {
        set code2 [format %u [expr $code2*256]]
      }
      if {$code3 >= 1} {
        set code3 [format %u [expr $code3*1]]
      }
      set ccode [format %u [expr ($code0+$code1+$code2+$code3)]]
      set rfile [open "db/ip-to-country.csv" "r"]
      while {[eof $rfile]==0} {
        gets $rfile line
        set sline "[join [lrange [split [split $line ,] \"] 0 end]]"
        set ip0 [lindex $sline 0]
        set ip1 [lindex $sline 1]
        if {$ccode >= $ip0 } {
          if {$ccode <= $ip1} {
            close $rfile
            putlog $line
            return "[join "[lindex $sline 2][lindex $sline 3][lindex $sline 4]" ,]"
          }
        }
      }
      close $rfile
      return ""
    }
  }
}









#bind join - "*!*@*" drone:finnish:core
#bind pub - $::drone(salli) drone:salli
#bind pub - !dinfo drone:info

putlog ".: ban.every1.but.finnish.tcl :."
putlog ".: By BouBBIN, #tcl.fi @ Qnet :."
putlog "monitoroidaan seuraavia kanavia: $::drone(kanavat)"
