# gain entrance via Q
# works only with cmouse's q.tcl =)
# also needs eggdrop v1.6.x

bind need -|- "*" handle:need

proc handle:qkey {nick idx handle args dest} {
    global qauth
    if {($qauth(mask)=="$nick!$idx")&&([string first "key" $args]>-1)} {
        if {[regexp -nocase -- {\: [^ ]*} $args thekey]>0} {
	    set thekey [string trim $thekey \:\ ]
            regexp -nocase -- {\#[^\ ]+\ } $args channel
            putserv "JOIN $channel $thekey"
        }
	return 1
    }
    return 0
}

proc handle:need {channel need} {
    if {![matchattr Q "|o" $channel]} { return 0 }
    switch $need {
	op {
	    q:pushq "op $channel"
	    return 1
	}
	unban {
	    q:pushq "unbanall $channel"
	}
	invite {
	    q:pushq "invite $channel"
	}
	key {
	    q:pushq "key $channel"
	    return 1
	}
	default {
	    q:pushq "clearchan $channel"
	}
    }
    utimer 5 [subst "putserv \"JOIN $channel\""]
    return 1
}
