 ############################
#        Juorut v. 20.0      #
# BouBBIN #tcl.fi @ Quakenet #
 ###########################

##
# Scripta hakee "päättömiä" juoruja www-sivulta
# ja kertoo ne kanavalle.
#
# Scriptalla on ERITTÄIN helppo floodata botti ulos IRC:stä
# joten sitä voi käyttää ainoastaan +o flagilliset henkilöt.
# voit tietysti muuttaa flagiä. Mutta oletuksena +o (+o|+o)
##

##
# conf.
#
# Aseta tähän !komento merkki jolla scripta toimii.
set juorut_cmd "!juorut"
#
##


bind pub o|o $juorut_cmd juorut
proc juorut {nick host hand chan text} {
 set proxyport 80
 set proxyhost "lintukoto.net"
 set status [catch {set sock [socket $proxyhost $proxyport]}]
 set url "http://www.lintukoto.net/looppi/index.php"
 puts $sock "GET $url HTTP/1.0\n"
 flush $sock
 set sivu [split [read $sock] \n]
 foreach i $sivu {
  if {[string match "*<p class=\"aika\">*" $i]} {
   set aika "[lindex [split $i >] 1]"
   regsub -all -- {</p} $aika "" aika
  } elseif {[string match "*<p class=\"isolooppi\">*" $i]} {
   set iso "[lindex [split $i >] 1]"
   regsub -all -- {</p} $iso "" iso
  } elseif {[string match "*<p class=\"keskilooppi\">*" $i]} {
   set kes "[lindex [split $i >] 1]"
   regsub -all -- {</p} $kes "" kes
  } elseif {[string match "*<p class=\"alalooppi\">*" $i]} {
   set ala "[lindex [split $i >] 1]"
   regsub -all -- {</p} $ala "" ala
  }
 }
 set looppi ""
 putserv "PRIVMSG $chan :Kuumimmat juorut \037$aika\037 @ $chan"
 putserv "PRIVMSG $chan :$iso <> $kes <> $ala"
 return
}

putlog "Juorut 20.0 ladattu!"
putlog "`käyttö: $juorut_cmd"
putlog "`BouBBIN #tcl.fi @ Quakenet"
