# operands	0-9
# operators	^- * / % + - ( )

proc solverpn {expression} {
	set stack {}
	foreach i $expression {
                if {$i==" "} {continue}
		#putlog "\002Token: $i"
		if {[isoperator $i]} {
			set st [lindex $stack end-1]
			set nd [lindex $stack end]
			#putlog "Lasketaan luivilla $st ja $nd"
			if {$i!="^"} {
				if {![string match "*.*" $st]} {set st "$st.0"}
				if {![string match "*.*" $nd]} {set nd "$nd.0"}
				set pop "[expr $st$i$nd]"
			} else { set pop [expr {pow($st,$nd)}] }
			set stack [lreplace $stack end-1 end $pop]
		} else {
			lappend stack $i
		}
		#putlog ":Stack => $stack"
	}
	return $stack
}

proc infix2rpn {expression} {
	set input $expression
	set output {}
	set numstack {}
	set operatorstack {}
	set nextappend 0
	set checkappend 0
	foreach i [split $input {}] {
		if {$i==" "} {continue}
		#putlog "Token:  \002$i\002 <> Operatorstack: '\002$operatorstack\002'"
		if {[isoperator $i]} {
			if {$numstack!=""} {
				# empty numstack
				lappend output $numstack
				set numstack {}	
			}
			if {[string match {(} $i]} {
				lappend operatorstack $i
			} elseif {[string match {)} $i]} {
				set x [expr [llength $operatorstack] - 1]
				while {[lindex $operatorstack $x]!="("} {
                                        set tmp [lindex $operatorstack $x]
                                        lappend output $tmp
                                        set operatorstack [lreplace $operatorstack $x $x]
                                        incr x -1
					#putlog "Kiinnittävä sulku on voimassa, siirrettiin stackkiin $tmp"
				}
				set operatorstack [lreplace $operatorstack $x $x]
				# if {$operatorstack==""} {return "-1"}
			} else {
				if {$operatorstack!=""} {
					set x [expr [llength $operatorstack] - 1]
					while {[getprecedence $i]<=[getprecedence [lindex $operatorstack $x]]} {
						set tmp [lindex $operatorstack $x]
						lappend output $tmp
						set operatorstack [lreplace $operatorstack $x $x]
						incr x -1
					}
					lappend operatorstack $i; #putlog "operaattoristackkiin meni $i => $operatorstack"
				} else {lappend operatorstack $i; #putlog "operaattoristackkiin meni $i => $operatorstack"}
			}
		} else {
			append numstack $i
		}
	}
	if {$numstack!=""} {lappend output $numstack}
	set x [expr [llength $operatorstack] - 1]
	while {[lindex $operatorstack $x]!="("&&$x>=0} {
		#putlog "Operator stackia vielä jälellä, ollaan jo lopus"
		if {[string match {(} $i]} {return "-1"}
		set tmp [lindex $operatorstack $x]
                lappend output $tmp
                incr x -1
	}
	return $output
}
proc getprecedence {operator} {
	switch -- $operator {
		^ {return 4}
		* {return 3}
		/ {return 3}
		% {return 3}
		+ {return 2}
		- {return 2}
		( {return 1}
	}
}		
proc isoperator {operator} {
	if {[lsearch {^ * / % + - ( )} $operator]>=0} {return 1} {return 0}
}
