# eggdrop tcl socket server, osa php-webhallintaa eggdropille
# boubbin 27/3/2008
# v 0.9

bind pub - !tarviinpassui socketpass
# Serverin muuttujat (tekee servun aina localhostii..)
set ss(port) 9900
set ss(host) 127.0.0.1
if {![info exists ss(socket)]} {set ss(socket) [socket -server socketserver $ss(port)]}


# Socket server proceduuri
# triggeraaa aina kun joku menee osoitteeseen
proc socketserver {channel clientaddr clientport} {
	if {$clientaddr!="127.0.0.1"} {
		putmsg #dev-tcl "JOKU HOMO YHISTI PASSUNHAKUUN!! -> $clientaddr"
		puts $channel "<html>ihqdaa ja nii vitu väärä mesta..<br>$clientaddr</html>"
		close $channel
		return 0
	}
	set data [split [gets $channel]]
	putlog "->$data<-"
	if {[string match -nocase "GET / HTTP/*" $data]==0} {		
		# Kun vastaus tulee toimitaan näiden kohtien mukaan
		set query [string trimleft [lrange $data 1 end-1] /]
                putlog "Query: $query"
		set hand [lindex [split $query =&] 1]
		set pass [lindex [split [join $query] =&] 3]
		set othr [lindex [split $query =&] end]
		#putlog "[split $query =&]"
		#putlog "hand: $hand<"
		#putlog "pass: $pass<"
		#putlog "othr: $othr<"
		if {$hand=="/userlist"&&$pass=="+.+.+"} {set userlist [socketuserlist]; puts $channel $userlist; close $channel; return 0}
		if {$hand=="/muutos"&&$pass=="+.+.+"} {set state [teemuutos $othr]; puts $channel $state; close $channel; return 0}
		if {$hand=="/dump"&&$pass=="+.+.+"&&$othr!=""} {dumpmysli $othr; puts $channel 1; close $channel; return 0}
		set status [passwdok $hand -]
		if {$status==1} {puts $channel 2; close $channel; return 0}
		if {![validuser $hand]} {puts $channel 3; close $channel; return 0}
		set status [passwdok $hand $pass]
		set hosti "[maskhost [getchanhost [hand2nick $hand]]]"
		set oikat [lindex [split [chattr $hand #suomi] |] end]
		puts $channel "$status $hosti $oikat"; close $channel; return 0
	} else {
		# Tässä kohtaa on todettu että käyttäjä on vasta tullut sivulle
		# joten alustetaan formi siihen kuntoon että sitä voi käyttää
        	putlog "Connection from $clientaddr registered"
        	puts $channel {
        	        <html>
        	        <form method="POST">
        	        <input type="hidden" name="pass">
        	        <input type="hidden" name="hand">
        	        </form>
			zinf!
        	}
	}
	close $channel
}
proc socketuserlist {} {
	set chan #suomi
	set op {}; set vo {}; set rg {}
	foreach i [lsort -dictionary [chanlist #suomi]] {
		set plus 0
		set minus 0
		set idle [expr [getchanidle $i $chan]*60]
		set join [getchanjoin $i $chan]
		if {[expr [unixtime]-[getchanjoin m0uho $chan]-$idle]<=60} {set minus 1}
		if {$join==0} {set join [expr [unixtime]-[getchanjoin m0uho $chan]]; set plus 1} {set join [expr [unixtime]-$join]}
		putlog "$i -> [lindex [split [chattr $i $chan] |] end]"
		if {[nick2hand $i]=="*"} {set flag *} else {set flag [lindex [split [chattr [nick2hand $i] $chan] |] end]}
		if {[isop $i $chan]} {
			lappend op "@$i:[nick2hand $i]:$flag:$idle:$join:$plus:$minus"; continue
		} elseif {[isvoice $i $chan]} {
			lappend vo "+$i:[nick2hand $i]:$flag:$idle:$join:$plus:$minus"; continue
		} else {
			lappend rg "$i:[nick2hand $i]:$flag:$idle:$join:$plus:$minus"; continue
		}
	}
	if {1} {
		set op [join $op ,]
		set vo [join $vo ,]
		set rg [join $rg ,]
        	set rivi "[llength [chanlist $chan]]:0:0:0:0:0:0"
        	set rivi [join "$rivi $op $vo $rg" ", "]
        } else {
		set rivi [join "$vo" ", "]

	}
	return $rivi

}
proc teemuutos {muutos} {
	set type [lindex [split $muutos] 0]
	set hand [lindex [split $muutos] 1]
	set argu [lrange [split $muutos] 2 end]
	if {$type=="delhost"} {
		set st 1
		foreach i $argu {
			if {![delhost $hand $i]} {set st 0}
		}
		if {!$st} {return 0}
	} elseif {$type=="addhost"} {
		set maskhost [lindex [split $argu] 0]
		set host [lindex [split $argu] end]
		if {$host=="*!*@*"||[string match -nocase "*@\\*.\\*.\\*.\\**" $host]} {return 1}
		if {!$maskhost} {
			if {![addhost $hand [maskhost $host]]} {return 0}
		} else {
			if {[addhost $hand $host]} {return 0}
		}
	} elseif {$type=="chhandle"} {
		set newhand [lindex [split $argu] end]
		if {[validuser $newhand]} {return 0}
		if {![chhandle $hand $newhand]} {return -1}
	}
	return 1
}
proc socketpass {nick host hand chan text} {
	if {[strlwr $chan]!="#suomi"} {return 0}
	if {![onchan $nick #suomi]} {return 0}
	if {[nick2hand $nick $chan]!="*"&&[nick2hand $nick $chan]!=""} {
		if {[passwdok $hand]==1} {
			putmsg $nick "Tunnen sinut nimellä $hand, ja sinä olet asettanut salasanan, voit kirjautua sivulle: http://noubbin.hopto.org/~botit/suomi/"
			putmsg $nick "Mikäli olet unohtanut salasanasi -> /msg boubbin tarvitsen uuden salasanan m0uho bottiin, olen unohtanut vanhan"
			return 0
		} else {
			putmsg $nick "Tunnen sinut, mutta sinulla ei ole salasanaa, tarvitset sen kirjautuaksesi hallintasivustolle!"
			putmsg $nick "Asettaaksesi salasanan -> /msg $::botnick pass SALASANASITÄHÄN"
			return 0
		}
	}
	if {[adduser [handstrip $nick]]} {
		putmsg $nick "Sinut on lisätty onnistuneesti!"
		putmsg $nick "Handle: [string length $nick 0 9]"
		putmsg $nick "Sinulla ei ole vielä salasanaa! \002Aseta se komennolla /msg $::botnick pass salasanasitähän\002"
		putmsg $nick "Kun salasana on asetettu voit kirjautua palveluun osoitteessa: http://noubbin.hopto.org/~botit/phpdrop/seko.php"
		return 0
	} else {
		putmsg $nick "En voinut lisätä sinua sillä joku on jo rekisteröitynyt tuolla nimimerkillä, valitse toinen nimimerkki /nick komennolla ja yritän uudestaan"
		putlog "EI NATSANNU REKKAUS: $nick, $host, $hand, $chan, $text"
		return 0
	}
	return "tätä arvoa ei pitäs koskaan tulla :PP"
}
