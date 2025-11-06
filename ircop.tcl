######################################################
### IRCopScan.tcl by _]NiX[_ <nix@valium.org>      ###
### scan for irc operator who joined your channels ###
### http://valium.org                              ###
######################################################

# Couples changes by BouBBIN :)

# set here the chan whenere the IRCop scans should be done
set opchan "#mychannel"

######################################################

bind join - "$::opchan *" IRCopScanOnJoin
proc IRCopScanOnJoin {nick uh hand chan} {
	global operscan scanoperchan botnick opchan
	if {$nick != "$botnick"} {
		set scanoperchan($nick) "$chan"
		putserv "USERHOST $nick"
	}
}

bind raw - "302" IRCopScan302
proc IRCopScan302 {from key text} {
	global operscan scanoperchan
	set text "[lindex [split $text] 1]"
	set nick [lindex [split "$text" *=+] 1]
	if {([info exists scanoperchan($nick)]) && ([string match *\\* [lindex [split "$text" =] 0]])} {
		set chan $scanoperchan($nick)
	        putserv "MODE $chan +o $nick"
		unset scanoperchan($nick)
	}
}

