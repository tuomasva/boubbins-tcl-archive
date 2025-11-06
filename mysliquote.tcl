set mq(pubm) "!quote"
bind pub - "$::mq(pubm)" mq:pubm

proc mq:pubm {nick host hand chan text} {
 global mq
 mq:checkmysli
 set text [encoding convertfrom utf-8 $text]
 set param [lindex [split $text] 0]
 if {$param==""} {mq:stats $chan; return 0}
 if {[string is digit $param]} {set param "-etsi"; set text "-etsi $text"}
 set sult {}
 switch -- $param {
  -haku {set sult [mq:etsi $nick $host $hand $chan $text]}
  -hae {set sult [mq:etsi $nick $host $hand $chan $text]}
  -search {set sult [mq:etsi $nick $host $hand $chan $text]}
  -find {set sult [mq:etsi $nick $host $hand $chan $text]}
  -etsi {set sult [mq:etsi $nick $host $hand $chan $text]}
  -lisaa {set sult [mq:lisaa $nick $host $hand $chan $text]}
  -add {set sult [mq:lisaa $nick $host $hand $chan $text]}
  -lisää {set sult [mq:lisaa $nick $host $hand $chan $text]}
  -rate {set sult [mq:rate $nick $host $hand $chan $text]}
  -pisteytä {set sult [mq:rate $nick $host $hand $chan $text]}
  -pisteet {set sult [mq:rate $nick $host $hand $chan $text]}
  -arvostele {set sult [mq:rate $nick $host $hand $chan $text]}
  -poista {set sult [mq:poista $nick $host $hand $chan $text]}
  -del {set sult [mq:poista $nick $host $chan $hand $text]}
  -remove {set sult [mq:poista $nick $host $hand $chan $text]}
  -unohda {set sult [mq:poista $nick $host $hand $chan $text]}
  -help {set sult [mq:apua $nick $host $hand $chan $text]}
  -apua {set sult [mq:apua $nick $host $hand $chan $text]}
  -ohjeet {set sult [mq:apua $nick $host $hand $chan $text]}
  -ohje {set sult [mq:apua $nick $host $hand $chan $text]}
  -apua-yleinen {set sult [mq:apua:general $nick $host $hand $chan $text]}
 }
 if {$sult=="-1"} {qputmsg $chan "Quotea ei löytynyt, tai se on lukittu"; return 0}
 if {$sult==""} {qputmsg $chan "Virheellinen vipu -> !quote -apua"; return 0}
}
proc mq:apua:general {nick host hand chan text} {
 putmsg $nick "Ideana on saada ikuistettua kanavan hauskoja keskustela ns. 'parhaiksi paloiksi', jotta niille voidaan myöhemmin naureskella"
 putmsg $nick "\002!quote -apua\002 komento kertoo sinulle miten tämä kaikki tapahtuu. Ensin kuitenkin kerro sinulle hieman lisää"
 putmsg $nick "Lisääminen tapahtuu ns. 'yhtenä rivinä', el iet voi lisätä erikseen rivejä quoteen. Totta, luulet että tämä myöskin tarkotitaa sitä että on mahdollista lisätä vain yhden rivin pituisia quoteja. Väärin. Skriptissä on toiminto jonka avulla voit liittää lisä rivejä jo lisättyyn quoteen"
 putmsg $nick "Lisätettäsesi quoteja kannattaa kiinniitää huomioita ainakin seuraaviin seikkoihin: 1) tarvitseeko kaikkea lisätä quotee 2) voisiko mahdollisia kirjoitusvirheitä korjata (mikäli nei eivät juuri ole koko quoten ideana :P) 3) Onko syytä ottaa kellonajat mukaan? 4) Montako riviä on tarpeellisatä lisätä jotta asianyhteys tulee ilmi"
 putmsg $nick "Vinkkinä: quoteihin saa lisäpotkua lisäämällä itse kirjoitettua sisältöä johonkin kohtaan quotessa, selvittääkseen asianyhteyttä tai viitatakseen esimerkiksi jo lisättyyn quoteen."
 putmsg $nick "Jokainen quote saa uniikin id numeron, vaikka quote poistettaisiin id säilyy aina. Skripti on käytössä usealla kanavalla joten id numerot voivat tulla suuriksi, älä siis ihmettele jos kanavallesi on lisätty 1 quote mutta sen id on suurempi kuin 1, esim 634"
 putmsg $nick "Quoteja on myös mahdollista arvostella arvosanalla 1-10 jolloin jyvät erottuvat akanoista. Ohjeet tähän kaikkeen löydät aikaisemmin kerrotulla tavalla"
 putmsg $nick "Quoteja ei varsinaisesti voi poistaa ollenkaan, koska käyttäessäsi -poista komentoa se ainoastaan lukitsee quoten siten että sitä ei voida enää lukea. Täten poistettujakin quoteja on mahdollista lukea"
 putmsg $nick "Tässä kaikki, pidä hauskaa ja tarkasta \002!quote -apua\002 komento kanavalla, jos et ole kyseistä ohjetta jo lukaissut läpi!"
 return 1
}

proc mq:apua {nick host hand chan text} {
 putmsg $nick "Mikäli et ymmärrä mikä tämän ominaisuuden tarkoitus on, kirjoita kanavalla \002!quote -apua-yleinen\002"
 putmsg $nick "\002!quote\002 - Kertoo tietokannan tilastot"
 putmsg $nick "\002!quote <id>\002 - Hakee Quoten id :llä <id> (id oltava kokonaisluku)"
 putmsg $nick "\002!quote -etsi <teksti>\002 - Hakee <teksti> merkkijonoon sopivan quoten (* = mitä vain tekstiä)"
 putmsg $nick "-----------------"
 putmsg $nick "\002!quote -lisää \[-liitä] \[id] <teksti>\002 - Lisää <teksti> merkkijonon quoteksi. Mikäli \[-liitä] parametriä on käytetty tulee myös samalla määrittää id merkkijono sellaiseksi kokonaisluvuksi jota vastaava quote jo löytyy tietokannasta. Jolloin <teksti> liitetään quoteen \[id]"
 putmsg $nick "esim: !quote -lisää -liitä 180 (@boubbin) joo mutta quotet on quoteja, sano alik verti mitä tahansa"
 putmsg $nick "Ylempi rivi liittää quoteen jonka id on 180 tekstin '(@boubbin) joo mutta quotet on quoteja, sano alik verti mitä tahansa'"
 return 1
}
proc mq:checkmysli {} {
 mysql_connect eggdrop localhost eggdrop b0tti /var/run/mysqld/mysqld.sock
 return 1
}
proc mq:onkoid {id chan} {
 set raw [mysql_query "SELECT * FROM `quote` WHERE `kanava` LIKE CONVERT(_utf8 '$chan' USING latin1) COLLATE latin1_swedish_ci AND `id` =$id"]
 if {$raw==""} {return 0} {return $raw}
}
proc mq:rate {nick host hand chan text} {
 return 1
}

proc mq:poista {nick host hand chan text} {
 global mq
 if {([isop $nick $chan]||[iso $nick $chan])} {
  set id [lindex [split $text] 1]
  if {$id==""} {qputmsg $chan $nick "id ($id) on epäkelpo, oltava luku tai numero"; return 0} {
   set oid [mq:onkoid $id $chan]
   if {$oid==""} {qputmsg $chan "id ($id) ei osoita yhteenkään quoteen"; return 0} {
    set query {UPDATE `quote` SET `kanava` = 'REMOVED_BY_$hand' WHERE `quote`.`id` = '$id'}
    set raw [mysql_query [join [subst $query]]]
    if {[rand 2]} {qputmsg $chan "yeahlol, poistin"} {qputmsg $chan "oklol, poistin"}
    return 1
   }
  }  
 }
 return 0
}
proc mq:lisaa {nick host hand chan text} {
 global mq
 if {([isop $nick $chan]||[iso $nick $chan]||[matchattr $hand f|f $chan])} {
  set appendto {}
  set param [lindex [split $text] 1]
  if {[lsearch -exact "-append -liitä -liita -yhdistä -yhdista" $param]>=0} {set appendto [lindex [split $text] 2]; set quote [lrange [split $text] 3 end]} {set quote [lrange [split $text] 1 end]}
  if {$appendto!=""} {
   if {![string is digit $appendto]} {qputmsg $chan "id ($appendto) epäkelpo, oltava luku"; return 0} {
    set haeid [mq:onkoid $appendto $chan]
    if {$haeid==""} {qputmsg $chan "id ($appendto) ei osoite yhteenkään quoteen"; return 0} {
     set oquote [lindex [lindex $haeid 0] 0]
     lappend oquote $quote
     set query {UPDATE `quote` SET `unixtime` = '[unixtime]', `omistaja` = '$hand', `quote` = '[join $oquote]' WHERE `quote`.`id` ='$appendto'}
     set raw [mysql_query [join [subst $query]]]
     qputmsg $chan "Ok, id ($appendto) päivitettiin"
     return 1
    }
   }
  } else {
   set query {INSERT INTO `quote` (`quote`, `unixtime`, `omistaja`, `kanava`, `id`) VALUES ('$quote', '[unixtime]', '$hand', '$chan', NULL)}
   set raw [mysql_query [join [subst $query]]]
   if {[rand 2]} {qputmsg $chan "yeahlol"} {qputmsg $chan "oklol"}
   return 1
  }
 }
 return -2
}

proc mq:etsi {nick host hand chan text} {
 global mq
 set 1 [lindex [split $text] end]
 if {![string is digit $1]} {
  set regexp 0
  set regmml {}
  set txet {}
  foreach i [lrange $text 1 end] {
   if {$regexp==1} {set regmml $i; set regexp 2; continue}
   if {[strlwr $i]=="-regexp"} {set regexp 1; continue}
   lappend txet $i
  }
  set queryend {}
  set query1 {SELECT id FROM `quote` WHERE `kanava` = '$chan'}
  if {$txet!=""} {lappend queryend {AND `quote` like '[string map {* %} $txet]'} }
  if {$regexp} {lappend queryend {AND `[lindex $regmml 0]` REGEXP '[lrange $regmml 1 end]'} }
  append query1 " $queryend"
  set raw [mysql_query [join [subst $query1]]]
  if {$raw==""} {qputmsg $chan "Adbul, ei ole"; return 0}
  if {[llength $raw]>1} {
   if {[llength $raw]>15} {qputmsg $chan "Liika tuloksia ([llength $raw]), tarkenna hakua"; return 0}
   putlog $raw
   qputmsg $chan "Haku löysi seuraavat quotet: [mq:teeosumat [join $raw]]"
   return 1
  } else {
   set query2 {SELECT * FROM `quote` WHERE `kanava` = '$chan'}
   append query2 " $queryend"
   set raw [mysql_query [join [subst $query2]]]
   #set yht [mq:haequotejenmaara]
   foreach {quote unixtime omistaja kanava kei id} [join $raw] {
    putlog "$quote $unixtime $omistaja $kanava $kei $id"
    set pvm [strftime "%d/%m/%Y %H:%M:%S" $unixtime]
    set lines [longtextout $quote]
    if {[llength $lines]==1} {
     putmsg $chan "\[id: $id] [join $lines] (c) $omistaja @ $pvm"
     return 1
    } else {
     set g 0
     foreach i [longtextout [join $lines]] {
      incr g
      if {$g==[llength $lines]} {
       putmsg $chan "\[id: $id] [join $i] (c) $omistaja @ $pvm"
       return 1
      } else {putmsg $chan "\[id: $id] [join $i] .. (jatkuu)"; continue}
     }
    }
   }
  }
 } else {
  set query {SELECT * FROM `quote` WHERE `id` = '$1' AND `kanava` = '$chan'}
  set raw [mysql_query [join [subst $query]]]
  #set yht [mq:haequotejenmaara]
  foreach {quote unixtime omistaja kanava kei id} [join $raw] {
   putlog "$quote $unixtime $omistaja $kanava $kei $id"
   set pvm [strftime "%d/%m/%Y %H:%M:%S" $unixtime]
   set lines [longtextout $quote]
   if {[llength $lines]==1} {
    putmsg $chan "\[id: $id] [join $lines] (c) $omistaja @ $pvm"
    return 1
   } else {
    set g 0
    foreach i [longtextout [join $lines]] {
     incr g
     if {$g==[llength $lines]} {
      putmsg $chan "\[id: $id] [join $i] (c) $omistaja @ $pvm"
      return 1
     } else {putmsg $chan "\[id: $id] [join $i] .. (jatkuu)"; continue}
    }
   }
  }
 }
 return "-1"
}
proc mq:haelisaykset {} {
 return "[mysql_query "SELECT id FROM `quote` ORDER BY `id` DESC LIMIT 1"]" 
}
proc mq:haequotejenmaara {} {
 return "[mysql_query "SELECT COUNT(id) FROM `quote`"]"
}
proc mq:haequotetkanava {chan} {
 return "[mysql_query "SELECT COUNT(kanava) FROM `quote` WHERE `kanava` = '$chan'"]"
}
proc mq:stats {chan} {
 global mq
 set lisaykset [join [mq:haelisaykset]]
 set quotejenmaara [join [mq:haequotejenmaara]]
 set quotetkanava [join [mq:haequotetkanava $chan]]
 qputmsg $chan "\[!] Quote stats: Tämän kanavan quoteja ($quotetkanava) kpl. Lisätty yhteensä ($lisaykset) kpl quoteja, joista tallessa ($quotejenmaara) kpl"
 return 0
}
proc qputmsg {chan text} {
 putquick "PRIVMSG $chan :$text"
}
proc mq:teeosumat {osumat} {
 set osumat [lsort -uniq $osumat]
 set custom "[join [lrange $osumat 0 end-1] ", "] ja [lindex $osumat end]"
 return $custom
}
