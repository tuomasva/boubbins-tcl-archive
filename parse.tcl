set parse(file) "logs/do2.log"
set parse(kanava) "#do2"
set parse(hexjump) "2"
set parse(hexbegu) "110"
set parse(ignore) {
 "<kaijakoo>"
 "<sunmutsis>"
 "<mieshuara>"
 "<tilasto>"
 "<m0uho>"
 "<do2>"
}


bind pub - !parse parse:pub
proc parse:pub {nick host hand chan text} {
 global parse lines lista
 if {[info exist lines]} {array unset lines}
 if {[strlwr $chan]!="$parse(kanava)"} {return 0}
 if {![isop $nick $chan]} {return 0}
 if {$text==""} {return 0}
 if {[info exists parse(numero)]} {incr parse(numero)} {set parse(numero) 1}
 if {[lindex [split $text] 0]=="-lauseet"} {
  parse:lauseet $nick $host $hand $chan $text
  return 1
 } else {
  set file [open $parse(file) r]
  set total 0; set pars 0; set unix [unixtime]
  while {![eof $file]} {
   incr pars
   set full [gets $file]
   set line [lrange [split $full] 1 end]
   set line1 [lrange [split $line] 1 end]
   if {[string match -nocase $text $line1]&&[string match -nocase "<*?*> *" $line]} {
    if {[isparseignore [lindex $line 0]]} {continue}
    incr total
    set nickki [string map {< "" > ""} [lindex $line 0]]
    set full [string map {< &lt; > &gt;} $full]
    if {[info exists lines($nickki)]} {lappend lines($nickki) "$full"} {set lines($nickki) "[list $full]"}
    if {[info exists times($nickki)]} {incr times($nickki)} {set times($nickki) 1}
   }
  }
  close $file
 }
 if {$total>=1} {
  set url "/home/tilasto/public_html/parselogit/[clock format [unixtime] -format %d.%m.%Y].$parse(kanava).$parse(numero).html"
  set file [open $url w]
  puts $file ""; puts $file ""
  puts $file {
   <html>
   <font face="Verdana" size=3>
   <BODY BGCOLOR=#000000 TEXT=white LINK=#00D993 VLINK=#71C2FF ALINK=#2FFFBB>
  }
  puts $file "<title>Parsittu logitiedosto haulla \"$text\"</title>"
  puts $file "Parsittu $pars riviä haulla \"$text\""
  puts $file "<br>"
  puts $file "Natsasi $total kertaa @ [expr [unixtime]-$unix]s"
  puts $file "<br>"
  puts $file "<br>"
  puts $file "Tulokset (laskeva järjestys):"
  puts $file "<br>"
  puts $file "<br>"
  if {$total==1} {
   foreach i [array names times] {
    puts $file "   <b>1. $i ($times($i))</b><br>"
   }
  } else {
   set lista {}
   foreach i [array names times] {
    lappend lista "$times($i) [split $i]"
   }
   set k 0
   set top10 "[lsort -integer -decreasing -index 0 $lista]"
   puts $file "<table style=\"font-size:12px\">"
   puts $file "<tr bgcolor=#8B0000><td>#</td><td>Nick:</td><td>kpl:</td><td>Random quote:</td></tr>"
   foreach i $top10 {
    incr k
    set nimi [join [lindex [split $i] end]]
    set hex [gethex]
    set kpl [lindex [split $i] 0]
    set pit [llength $lines($nimi)]
    set quo [lindex $lines($nimi) [rand $pit]]
    puts $file "<tr bgcolor=$hex><td>$k.</td><td>$nimi</td><td>($kpl)</td><td>$quo</td></tr>"
   }
  }
 } else {putmsg $chan "no ei natsannut kertaakaa"; return 0}
 puts $file "<tr bgcolor=#8B0000><td></td><td></td><td></td><td></td></tr>"
 puts $file "</table>"
 puts $file "<br>"
 puts $file "<br>"
 puts $file "------------------------------------<br>"
 puts $file "  Produced by $::botnick @ [date]   <br>"
 puts $file "Parselog v1.1, by boubbin @ QuakeNet<br>"
 puts $file "------------------------------------<br>"
 close $file
 global uusi
 if {[info exists uusi]} {unset uusi}
 putmsg $chan "http://tilasto.kahvi.eu.org/parselogit/[clock format [unixtime] -format %d.%m.%Y].do2.$parse(numero).html"
 return 1
}

proc parse:lauseet {nick host hand chan text} {
 global parse lines lista uusi
 # putmsg $chan "Lauseiden hakeminen toistaiseksi pois käytöstä."; return 0
 if {[info exists uusi]} {unset uusi}
 if {[info exist lines]} {array unset lines}
 set linetext [lindex [split $text] 1]
 set toptext [lindex [split $text] end]
 if {$linetext==""} {putnotc $nick "Käyttö: !parse -lauseet <minimi sanojen määrä> <topX> (esim. !parse -lauseet 2 100)"; return 0}
 if {![string is digit $linetext$toptext]} {putnotc $nick "Virheelliset arvot oltava kokonaislukuja"; return 0}
 if {$toptext>500&&$toptext>10} {putnotc $nick "Top-arvo oltava pienempi kuin 500, ja isompi kuin 10"; return 0} 
 set temp $parse(hexjump)
 set parse(hexjump) 1
 set unix [unixtime]
 set total 0
 set pars 0
 set ord 0
 set topx {}
 set kautta 0
 set file [open $parse(file) r]
 set data [read -nonewline $file]
 close $file
 putquick "PRIVMSG $chan :Aloitan parsimaan, kestää useita sekuntteja.."
 foreach i [split $data \n] {
  incr pars
  set linewithtimeandtnick [strlwr $i]
  set linewithnick [join [lrange [split $linewithtimeandtnick] 1 end]]
  set lineplain [join [lrange [split $linewithnick] 1 end]]
  set nik [join [lindex [split $linewithnick] 0]]
  if {[isparseignore $nik]} {continue}
  if {[iscommand $lineplain]} {continue}
  if {[lsearch [split $lineplain] {}]>=0} {continue}
  if {[llength [split $lineplain]]<$linetext||![string match -nocase "<*?*>*" $linewithnick]} {continue}
  incr total
  if {[info exists line($lineplain)]} {incr line($lineplain)} {set line($lineplain) 1}
 }
 if {$total==0} {putmsg $chan "Ei löydetty lauseita joissa väh $toptext sanaa"; return 0}
 foreach i [array names line] {
  lappend topx "[list $i] [list $line($i)]"
 }
 set topx [lsort -integer -decreasing -index 1 $topx]
 set file [open /home/tilasto/public_html/parselogit/lauseet.html w]
 puts $file "[subst {
  <html>
  <font face="Verdana" size=3>
  <BODY BGCOLOR=#000000 TEXT=white LINK=#00D993 VLINK=#71C2FF ALINK=#2FFFBB>
  <br>
  <br>
  <title>Kanavan $chan parsittu logitiedosto ehtona lauseet vähintään $linetext sanaa, listattu top$toptext</title>
  Parsittu $pars riviä, ehtona lauseet vähintään $linetext sanaa, listattu top$toptext
  <br>
  Toimenpide vaati [expr [unixtime]-$unix]sekunttia
  <br>
  <br>
  Top$toptext (laskeva järjestys):
  <br>
  <br>
  <table>
  <table style="font-size:12px">
  <tr bgcolor=#8B0000><td>#</td><td>Lause:</td><td>kpl:</td></tr>
 }]"
 foreach i [lrange $topx 0 [expr $toptext - 1]] { 
  incr ord
  set hex [gethex]
  set kpl [lindex $i 1]
  set lause [lindex $i 0]
  set kautta [expr $kautta + $kpl]
  puts $file "<tr bgcolor=$hex><td>$ord.</td><td>$lause</td><td>($kpl)</td></tr>"
 }
 puts $file "[subst {
  </table>
  <br>
  Natsasi yhteensä $total kertaa, joista top$toptext :ssä yhteensä $kautta natsausta
  <br>
  ------------------------------------<br>
    Produced by $::botnick @ [date]   <br>
  Parselog v1.1, by boubbin @ QuakeNet<br>
  ------------------------------------<br>
 }]"
 close $file
 set parse(hexjump) $temp 
 putmsg $chan "> http://tilasto.kahvi.eu.org/parselogit/lauseet.html <"
 return 1
}

proc isparseignore {nick} {
 global parse
 set nick [strlwr $nick]
 if {[lsearch $parse(ignore) $nick]>=0} {return 1}
 return 0
}
proc iscommand {command} {
 set command [lindex [split $command] 0]
 set chr1 [lindex [split $command {}] 0]
 set chr2 [lindex [split $command {}] 1]
 if {$chr1=="!"&&$chr2!="!"} {return 1}
 return 0
}



proc gethex {} {
 global uusi parse
 if {[info exists uusi]} {incr uusi $parse(hexjump)} {set uusi $parse(hexbegu)}
 set hexit {
#000000
#000100
#000200
#000300
#000400
#000500
#000600
#000700
#000800
#000900
#000A00
#000B00
#000C00
#000D00
#000E00
#000F00
#001000
#001100
#001200
#001300
#001400
#001500
#001600
#001700
#001800
#001900
#001A00
#001B00
#001C00
#001D00
#001E00
#001F00
#002000
#002100
#002200
#002300
#002400
#002500
#002600
#002700
#002800
#002900
#002A00
#002B00
#002C00
#002D00
#002E00
#002F00
#003000
#003100
#003200
#003300
#003400
#003500
#003600
#003700
#003800
#003900
#003A00
#003B00
#003C00
#003D00
#003E00
#003F00
#004000
#004100
#004200
#004300
#004400
#004500
#004600
#004700
#004800
#004900
#004A00
#004B00
#004C00
#004D00
#004E00
#004F00
#005000
#005100
#005200
#005300
#005400
#005500
#005600
#005700
#005800
#005900
#005A00
#005B00
#005C00
#005D00
#005E00
#005F00
#006000
#006100
#006200
#006300
#006400
#006500
#006600
#006700
#006800
#006900
#006A00
#006B00
#006C00
#006D00
#006E00
#006F00
#007000
#007100
#007200
#007300
#007400
#007500
#007600
#007700
#007800
#007900
#007A00
#007B00
#007C00
#007D00
#007E00
#007F00
#008000
#008100
#008200
#008300
#008400
#008500
#008600
#008700
#008800
#008900
#008A00
#008B00
#008C00
#008D00
#008E00
#008F00
#009000
#009100
#009200
#009300
#009400
#009500
#009600
#009700
#009800
#009900
#009A00
#009B00
#009C00
#009D00
#009E00
#009F00
#00A000
#00A100
#00A200
#00A300
#00A400
#00A500
#00A600
#00A700
#00A800
#00A900
#00AA00
#00AB00
#00AC00
#00AD00
#00AE00
#00AF00
#00B000
#00B100
#00B200
#00B300
#00B400
#00B500
#00B600
#00B700
#00B800
#00B900
#00BA00
#00BB00
#00BC00
#00BD00
#00BE00
#00BF00
#00C000
#00C100
#00C200
#00C300
#00C400
#00C500
#00C600
#00C700
#00C800
#00C900
#00CA00
#00CB00
#00CC00
#00CD00
#00CE00
#00CF00
#00D000
#00D100
#00D200
#00D300
#00D400
#00D500
#00D600
#00D700
#00D800
#00D900
#00DA00
#00DB00
#00DC00
#00DD00
#00DE00
#00DF00
#00E000
#00E100
#00E200
#00E300
#00E400
#00E500
#00E600
#00E700
#00E800
#00E900
#00EA00
#00EB00
#00EC00
#00ED00
#00EE00
#00EF00
#00F000
#00F100
#00F200
#00F300
#00F400
#00F500
#00F600
#00F700
#00F800
#00F900
#00FA00
#00FB00
#00FC00
#00FD00
#00FE00
#00FF00
 }
 set num [expr [llength $hexit]-$uusi]
 return "[lindex [split $hexit] $num]"
}
