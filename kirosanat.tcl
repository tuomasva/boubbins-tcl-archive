 ############################
#  Kirosanat versio 7.3beta  #
# BouBBIN #tcl.fi @ Quakenet #
 ############################

# Kiitokset beta-testauksesta @ DSnet
# Sekä koko #carrols kannun väelle.

######
#
# Alku spämmi.
#
# Botti kerää asettamasi kanavalla asettamasi kirosanat muistiin, ja muodostaa niistä top10 :n
# Scripta on vielä kehittely vaiheessa joten se mahdollistaa keräyksen VAIN YHDELLÄ KANAVALLA.
#
# Tiedot tallennetaan aluksi botin tmp muistiin, mutta ne tallennetuvat kirosanat.txt tiedostoon asettamasi
# ajan välein (katso conf).
#
# Tällä hetkellä scriptan _pitäisi_ olla bugiton, mutta mikäli huomaat ISOJA virheitä scriptassa
# olisi mukavaa jos ottaisit yhteyttä boubbin@daug.net, tai 
# IRC :ssä (Quakenet - IRCnet - Notanet) /msg BouBBIN
#
# Pieni esimerkki scriptasta:
# 
# (@m0uho) 1. vittu(206) 2. homo(106) 3. fu(105) 4. ass(42) 5. wtf(23) 6. prkl(22) 7. paska(21) 8. pillu(18)
#          9. perse(17) 10. perkele(14)
#######

#######
#
# Komennot
#
# !kirosanat 	  		Antaa top10 kanavalla sanotut kirosanat
# !kirosanat <kirosana>   	Antaa tiedot montako kertaa <kirosana> on sanottu
# /msg BouBBIN <bug>		Kertoo authorille <bug> :n
# /join #tcl.fi			Liittää clienttisi kanavallemme IRC :ssä
#
#######

#######
#
# Conf
#
# Ainoa conf asetus jota suosittelen vaihtamaan on "kirosana_chan", muut conf asetukset ovat testattu ja
# toimivat hyvin.
#
# Oletan että luit yläpuolella olevan spämmin ja sen ansiosta tiedät että scripta toimii VAIN
# yhdellä kanavalla per botti.
# Aseta tähän YKSI kanava jolla scripta toimii
set kirosanat_chan "#carrols" 

# Aseta tähän komento jolla scripta toimii (oletuksena !kirosanat)
set kirosanat_kmd "!kirosanat"

# Aseta tähän kirosanat joista kerätään tietoja, mikäli sinulla on tarve lisätä kirosanoja tee se kohtuudella
# määrin, sillä se lisää botin CPU-usagea. Oletusarvot ovat melko hyvät.
# Scripta ei myöskään tue (ainakaan) kirosanoja joissa on joku seuraavista merkeistä:
# $ " [ ] { }
set kirosanat_ "prkl perkele saatana vittu helvetti jumalauta homo kyrpä mulkku paska perse pillu äässi arse ass fuck ffs wtf pillu pimppi penis shit fu"

# Aseta tähän aika jolloin kirosanat tallennetaan kirosanat.txt tiedostoon
# Oletusarvo on testattu, ja se on osoittautunut hyväksi 
# Aika on minuuteissa, ja se tarkistetaan botin kellonaikaa vasten, eli esim "30" tallentaa tiedot .txt tiedostoon
# aina kun kello on "XX:30" esim. 15:30, 22:30, 11:30 jne.
set kirosanat_save_aika "30"

#
#
######


# Jos haluat editoida alapuolella olevaa, en ota vastuuta jos bottisi kaatuu tjsp.

bind time - * kirosana_save
bind pubm - * kirosana
proc kirosana {nick host hand chan text} {
 global kirosanat kirosanat_ kirosanat_chan kirosanat_kmd
 if {$chan != "[string tolower $kirosanat_chan]"} { return }
 if {[array names kirosanat] == ""} {
  if {[file exists kirosanat.txt]} {
   set file "[open kirosanat.txt r]"
   array set kirosanat [gets $file]
   close $file
  }
 }
 set 1 "[string tolower [lindex [split $text] 0]]"
 set 2 "[string tolower [lindex [split $text] 1]]"
 if {$1 == "[string tolower $kirosanat_kmd]"} {
  if {$2 != ""} {
   if {[info exists kirosanat($2)]} {
    putserv "PRIVMSG $chan :Kirosana $2 on sanottu: $kirosanat($2) kertaa @ $chan" 
    return
   } else { 
    putserv "PRIVMSG $chan :'$2' ei löydy, kirosanat: [join $kirosanat_]"
    return
   }
  }
  set arrayt "[array get kirosanat]"
  set i "-1"; set tmp ""
  while {$i < [llength "$arrayt"]} {
   incr i 2
   lappend tmp "[lrange [split $arrayt] $i $i] [lrange [split $arrayt] [expr $i -1] [expr $i -1]]"
  }
  set tmp "[lrange $tmp 0 [expr [llength $tmp] - 2]]"
  set tmp "[join [lsort -decreasing -integer -index 0 $tmp]]"
  set i "-1"; set l "0"; set tnp ""
  while {$i < [llength "$tmp"]} {
   incr i 2; incr l
   set f "[lrange [split $tmp] $i $i]"
   if {$f != ""} {
    lappend tnp "$l. \002$f\002([lrange [split $tmp] [expr $i - 1] [expr $i - 1]])" 
   }
  }
  putserv "PRIVMSG $chan :Top10 kirosanat @ $chan"
  putserv "PRIVMSG $chan :[lrange [split [join $tnp]] 0 19]"
  return
 }
 foreach i $kirosanat_ {
  if {[string match -nocase "*$i*" "$text"]} {
   if {[info exists kirosanat($i)]} {
    incr kirosanat($i)
   } else {
    set kirosanat($i) "1"
   }
  }
 } 
}
proc kirosana_save {minute hour day month year} {
 global kirosanat kirosanat_save_aika
 if {$minute == "$kirosanat_save_aika"} {
  if {[array get kirosanat] == ""} { return }
  if {[file exists kirosanat.txt]} {
   exec rm kirosanat.txt
   set file "[open kirosanat.txt w]"
   puts $file "[array get kirosanat]"
   close $file
   return
  } else {
   set file "[open kirosanat.txt w]"
   puts $file "[array get kirosanat]"
   close $file
   return
  }
 }
}
putlog "Kirosanat versio 7.3beta loadattu!"
putlog "`BouBBIN #tcl.fi @ Quakenet"
putlog "`Käyttö -> $kirosanat_kmd"
