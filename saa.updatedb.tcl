#
# P‰ivitt‰‰ tiehallinnon sivuilta uudet mittauskohteet
# 

# ---

package require http

set saa(tiedosto) {db/mittauskohteet.db}
set saaupdate(mtc) {<TD WIDTH=260><FONT FACE="Helvetica, Arial" SIZE=2>???*</FONT></TD>}
set saaupdate(url) {http://alk.tiehallinto.fi/alk/tiesaa/tiesaa_maak_}
set saaupdate(ext) {.html}
set saaupdate(maakunnat) {22}

proc saaupdate:core {} {
	global saaupdate
	saaupdate:updateinit 0
	return 0
}
proc saaupdate:updateinit {ohjaus} {
	global saaupdate
	set result 0
	set saaupdate(token) [http::config -useragent Mozilla]
	if {$ohjaus} {
		# p‰ivit‰ kaikki makunnat
		set i 0
		while {$i<$saaupdate(maakunnat)} {
			incr i
			set saaupdate(currentmaakunta) $i
			set sivu $saaupdate(url)
			append sivu $i
			append sivu $saaupdate(ext)
			saaupdate:haesivu $sivu
			set result [saaupdate:pasa]
		}
	}
	if {!$result} {
		putlog "Kohteet lis‰tty, loadataan database uudestaan"
		saa:load:db
		return 0
	} else {
		putlog "updatedb palautti jotain muuta kuin 0 -> $result"
		return 1
	}
}
proc saaupdate:haesivu {sivu} {
	global saaupdate
	putlog "saaupdate: going to fetch $sivu"
        set saaupdate(token) [http::geturl $sivu -timeout 7000]
        upvar #0 $saaupdate(token) saaupdatestate
	set saaupdate(raw) $saaupdatestate(body) 
        if {$saaupdatestate(status)=="timeout"} {
                putlog "saa.updatedb.tcl : sivusto ($saaupdate(url)) ei vastaa.. (7000ms)"
                return 1
        }
	return 0
}
proc saaupdate:pasa {} {
	global saaupdate saa
	set kohteet {}
        foreach i [split $saaupdate(raw) \n] {
		if {[string match $saaupdate(mtc) $i]} {
			regsub -all -- {\<(.*?)>} $i "" kohde
			set rivi "[split [join [lrange [split $kohde ;] 2 end] {}] ,]"
			#putlog "Lis‰t‰‰n kohteita: ($saaupdate(currentmaakunta)) > '$rivi'"
			lappend kohteet $rivi
		}
        }
	# putlog "-- Kohteet ([llength [split $kohteet]]) : [join $kohteet]"
	if {$saaupdate(currentmaakunta)==1} {set file [open $saa(tiedosto) w]} {set file [open $saa(tiedosto) a]}
	set k 0
	puts $file "$saaupdate(currentmaakunta):[join $kohteet]"
	putlog "--- Maakunta $saaupdate(currentmaakunta) lis‰tty"
	close $file
	return 0
}
