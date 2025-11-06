bind pub - !laske rpn:laske

proc rpn:laske {nick host hand chan lauseke} {
	set rpn [infix2rpn $lauseke]
	if {$rpn=="-2"} { putmsg $chan "Sulut meni vituix"; return 0 }
	set lasku [solverpn $rpn]
	putmsg $chan "$lasku"
}


