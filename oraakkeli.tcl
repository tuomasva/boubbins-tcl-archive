 ################################
#	Oraakkeli tcl v2.0       #
#      By: boubbin @ #Tcl.fi     #
 ################################

################################
#
# Conf
#
# Kanavat joissa kyselyt ovat sallittu (j‰t‰ tyhj‰ksi jos kaikissa)
set oraakkeli(kanavat) ""
#
# Kanavat joissa kysely ei ole sallittu
set oraakkeli(kanavatei) ""
#
# Komennot/Komento jolla skripti aktiovituu (EI TOIMI)
set oraakkeli(binds) "!oraakkeli .oraakkeli -oraakkeli"
#
# Kuka k‰ytt‰‰?
# 1 = vain opit (@ tai +o)
# 2 = voicet ja opit (@,+o,+ tai +v)
# 3 = VAIN +f flagilliset
# 4 = kuka vain
set oraakkeli(kuka) "4"
#
# Kuinka kauan vastausta sivustolta odotetaan (sekunneissa) ?
set oraakkeli(timeout) "5"
#
# Vastaus l‰htee
# 1 = kanavalle
# 2 = privaan
set oraakkeli(vastaus) "1"
#
###############################


package require http
bind pub - !oraakkeli pub:oraakkeli
proc pub:oraakkeli {nick host hand chan text} {
 global oraakkeli
 #set 1 [strlwr [string trimright [lindex [split $text] 0] ";:.,"]]
 #if {![isbotnick $1]} {return 0}
 if {$text==""} {return 0}
 if {$oraakkeli(kanavat)!=""&&[lsearch [strlwr $oraakkeli(kanavat)] [strlwr $chan]]=="-1"} {putlog "Kanava ei ollut listassa: $chan <> $oraakkeli(kanavat)"; return 0}
 if {($oraakkeli(kanavatei)!="")&&([lsearch [strlwr $oraakkeli(kanavatei)] [strlwr $chan]]!="-1")} {putlog "Kanava oli laiton: $chan <> $oraakkeli(kanavatei)"; return 0}
 if {$oraakkeli(kuka)==1&&!([isop $nick $chan]||[matchattr $hand o|o $chan])} {
  return 0
 } elseif {$oraakkeli(kuka)==2&&!([isop $nick $chan]||[isvoice $nick $chan]||[matchattr $hand vo|vo $chan])} {
  return 0
 } elseif {$oraakkeli(kuka)==3&&![matchattr $hand f|f $chan]} {
  return 0
 }
 set url "http://www.lintukoto.net/viihde/oraakkeli/index.php?"
 if {[llength $text]<1} {putnotc $nick "K‰yttˆ: !oraakkeli <kysymys>"; return 0}
 set kysymys [http::formatQuery "kysymys" $text]
 append kysymys "&html"; append url $kysymys
 set token [http::config -useragent Mozilla]
 set token [http::geturl $url -timeout [expr $oraakkeli(timeout)*1000]]
 upvar #0 $token state
 if {$state(status)=="timeout"} {
  putmsg $chan "Oraakkeli ei vastaa.. (socket timeout)"
  return 0
 }
 set vastaus [string trim $state(body)]
 if {$oraakkeli(vastaus)==1} {utimer 1 "putmsg $chan \"[subst $nick]: [subst $vastaus]\""} {putmsg $nick $vastaus}
}
