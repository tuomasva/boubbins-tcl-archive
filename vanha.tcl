 ############################
#   Vanha versio 4.2 beta    #
# BouBBIN #tcl.fi @ Quakenet #
 ###########################

##
# Botti tallentaa kaikki kanavalla sanotut "www." ja "http://"
# alkuiset urlit, ja mikäli joku sanoo "vanhan" urlin  
# botti mainitsee siitä
##

# SCRIPTA ON KEHITYS VAIHEESSA MUTTA TOIMII.

# Jos haluat scriptan toimivan jollakin kanavistasi
# aseta kanavalla +vanha kanava asetus
# (.chanset #kanava +vanha)

# Aseta tähän teksti joka sanotaan kun henkilö mainitsee "vanhan" urlin.
set vanha "WANHA! Antiikkia"

# Lopeta conffiminen

setudef flag vanha
bind pubm - * wanha
proc wanha {nick host hand chan text} {
global vanha
 if {[lsearch [channel info $chan] "+vanha"] == "-1"} { return }
 set text "[string tolower $text]"
 if {[string match "*http://*" $text] || [string match *www.* $text]} {
  if {[string match "*http://*" $text]} {
   set url "[lindex [split $text] [lsearch $text "http://*"]]"
   if {[file exists $chan.wanhat.txt]} {
    set fd "[open $chan.wanhat.txt r+]"
    while {![eof $fd]} {
     set wanha "[gets $fd]"
     if {$wanha == $url} { 
      putserv "PRIVMSG $chan :$nick $vanha"
      return 
     }
    }
    puts $fd $url
    close $fd
   } else { 
    set fd "[open $chan.wanhat.txt w]"
    set url "[lindex [split $text] [lsearch $text "http://*"]]"
    puts $fd $url
    return
   }
  } elseif {[string match "*www.*" $text]} {
   set url "[lindex [split $text] [lsearch $text "www.*"]]"
   if {[file exists $chan.wanhat.txt]} {
    set fd "[open $chan.wanhat.txt r+]"
    while {![eof $fd]} {
     set wanha "[gets $fd]"
     if {$wanha == $url} {
      putserv "PRIVMSG $chan :$nick $vanha"
      return
     }
    }
    puts $fd $url
    close $fd
   } else {
    set fd "[open $chan.wanhat.txt w]"
    set url "[lindex [split $text] [lsearch $text "www.*"]]"
    puts $fd $url
    return
   }
  }
 } else { return }
}
putlog "Vanha versio 4.2 beta Ladattu! BouBBIN #tcl.fi @ Quakenet"
putlog "Muista lisätä kanavalla +vanha asetus käyttääksesi scriptaa siellä"
