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
 global uptime version server-online
 set p "[expr [expr [expr [unixtime] - $uptime] / 60] / 1440]"
 set t1 "[expr [expr [expr [unixtime] - $uptime] / 60] / 60]"
 set m1 "[expr [expr [unixtime] - $uptime] / 60]"
 set s1 "[expr [unixtime] - $uptime]"
 set t "[expr [expr $p * 24] - $t1]"
 set m "[expr [expr $t1 * 60] - $m1]"
 set s "[expr [expr $m1 * 60] - $s1]"
 set v "[lindex [split $version] 0]"
 set p [string trimleft $p "-"]d
 set t [string trimleft $t "-"]h

 set s "[expr [expr [expr [unixtime] - ${server-online}] / 60] / 1440]"
 set s1 "[expr [expr [expr [unixtime] - ${server-online}] / 60] / 60]"
 set s2 "[expr [expr [unixtime] - ${server-online}] / 60]"
 set s3 "[expr [unixtime] - ${server-online}]"
 set st "[expr [expr $s * 24] - $s1]"
 set sm "[expr [expr $t1 * 60] - $s2]"
 set ss "[expr [expr $m1 * 60] - $s3]"
 set sp [string trimleft $s "-"]d
 set st [string trimleft $st "-"]h
 putserv "PRIVMSG $chan :eggdrop($v) uptime :: $p $t :: server $sp $st :: "
}

