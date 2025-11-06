 ############################
#   Smailit versio 1.1113b   #
# BouBBIN #tcl.fi @ Quakenet #
 ############################

######
#
# Alku flood.
#
# Scripta kerää asetetulla kanavalla asetetut smailit (hymiöt, naamat tjsp. :P), ja luo niistä top10 :n
# Beta vaihe mahdollistaa ainoastaan YHDEN kananavan smaili keräys paikaksi per botti.
#
# Botti ei tiedä kaikkia maailman hymiöitä ulkoa, mutta olen laittanut oletus arvoiksi ne
# yleisimmät, smaileja voi tosin muuttaa/lisätä mutta erinäisistä syistä johtuen (syistä voi keskustella
# #tcl.fi kanavalla @ Quakenet) smailien lisääminen voi aiheuttaa scriptan totaalisen toimimattomuuden.
# Joten pyydän ettet koskisi smaileihin.
#
######

#####
#
# Conf
# (suppea, johtuen väsymyydestäni.)
#
# Aseta tähän YKSI kanava jolla scripta toimii
set smailit_khan "#carrols"

# Aseta tähän komento jolla scripta toimii
set smailit_kmd "!smailit"

# Aseta tähän KAIKKI smailit joista haluat että tietoja kerätään
# HUOM! EN OTA VASTUUTA JOS BOTTISI KAATUU ITSE LISÄTYN SMAILIN TAKIA!
# joten ole hyvä ja käytä oletusarvoja.
set smailit_ "{:P ;P :D ;D ;) :) \;O :O =Q) (\; (: ^^ :/ :( \;/ \;( \;\\ :\\ :| \;| :9 \;9}"

# HENKILÖLLE JOKA HALUAA LISÄTÄ SMAILEJA:
# mikäli smaili sisältää merkkejä: $ " { } [ ] : kaksoispilkku tai kauttaviiva
# se tulisi lisätä "kautta-viivan-kanssa" eli kautta-viiva merkin eteen.
# esim. ":]" smaili pitäisi lisätä muodossa :\], scripta lukee sen silti :] smailiksi.
#
######


# jos editoit näitä alapuolella, en ota vastuuta.

bind time - * smaili_save
bind pubm - * smaili
proc smaili {nick host hand chan text} {
 global smailit smailit_ smailit_khan smailit_kmd
 if {$chan != "[string tolower $smailit_khan]"} { return }
 if {[array names smailit] == ""} {
  if {[file exists smailit.txt]} {
   set file "[open smailit.txt r]"
   array set smailit [gets $file]
   close $file
  }
 }
 set 1 "[string tolower [lindex [split $text] 0]]"
 if {$1 == "[string tolower $smailit_kmd]"} {
  set arrayt "[array get smailit]"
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
    lappend tnp "$l. \"\002$f\002\"\[[lrange [split $tmp] [expr $i - 1] [expr $i - 1]]\]" 
   }
  }
  putserv "PRIVMSG $chan :Top10 smailit @ $chan"
  set temp "[lrange [split [join $tnp]] 0 19]"
  regsub -all -nocase -- {\{} "$temp" "" temp
  regsub -all -nocase -- {\}} "$temp" "" temp
  putserv "PRIVMSG $chan :$temp"
 }
 foreach i [join $smailit_] {
  if {[string match -nocase "*$i*" "$text"]} {
   if {[info exists smailit($i)]} {
    incr smailit($i)
   } else {
    set smailit($i) "1"
   }
  }
 } 
}
proc smaili_save {minute hour day month year} {
 global smailit
 if {$minute == "30"} {
  if {[array get smailit] == ""} { return }
  if {[file exists smailit.txt]} {
   exec rm smailit.txt
   set file "[open smailit.txt w]"
   puts $file "[array get smailit]"
   close $file
   return
  } else {
   set file "[open smailit.txt w]"
   puts $file "[array get smailit]"
   close $file
   return
  }
 }
}
putlog "Smailit versio 1.1113b Ladattu!"
putlog "`BouBBIN #tcl.fi @ Quakenet"
putlog "`Käyttö -> $smailit_kmd"
