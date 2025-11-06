 ############################
#       Uptime v. 0.½        #
# BouBBIN #tcl.fi @ Quakenet #
 ############################

##
# Vain pieni scripta kertomaan botin uptimen
# (huom. _EI_ siis IRC :ssä / server :llä olo ajan)
##

##
# Eli komento toimii vain botin omistajilla (+n)
# ja komento on -> !up
# jos haluut muuttaa sitä tee se alapuolelle olevaan "bindiin"
##


bind pub n "!up" uptaimi_
proc uptaimi_ {nick host hand chan text} {
 global uptime version
 set p "[expr [expr [expr [unixtime] - $uptime] / 60] / 1440]"
 set t1 "[expr [expr [expr [unixtime] - $uptime] / 60] / 60]"
 set m1 "[expr [expr [unixtime] - $uptime] / 60]"
 set s1 "[expr [unixtime] - $uptime]"
 set t "[expr [expr $p * 24] - $t1]"
 set m "[expr [expr $t1 * 60] - $m1]"
 set s "[expr [expr $m1 * 60] - $s1]"
 set v "[lindex [split $version] 0]"
 set p [string trimleft $p "-"]
 set t [string trimleft $t "-"]
 set m [string trimleft $m "-"]
 set s [string trimleft $s "-"]
 set msg "\002$p\002d \002$t\002h \002$m\002m \002$s\002s"
 putserv "PRIVMSG $chan :\002e\002gg\002d\002rop\($v\) uptime :: $msg"
}
