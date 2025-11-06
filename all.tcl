proc longtextout {text} {
        set curout {}
        set text [split [string map {\n " "} $text]]
        set curpos 0
        for {set x 1} {$x <= [llength $text]} {incr x} {
                if {[string length [join [lrange $text $curpos $x]]] > 400} {
                        lappend curout [join [lrange $text $curpos [expr $x-1]]]
                        set curpos $x
                }
        }
        if {$curpos != [expr [llength $text] - 1]} {lappend curout [join [lrange $text $curpos end]]}
        return $curout
}
package require http
proc getsource {url} {
 if {[catch { set token [http::geturl $url -timeout 3000]} error] == 1} {
        puts stdout "$error"
        return
 } elseif {[http::status $token] == "ok"} {
        set data [http::data $token]
        return "$data"
 } elseif {[http::status $token] == "timeout"} {
        puts stdout "0"
 } elseif {[http::status $token] == "error"} {
        puts stdout [http::error $token]
 }
 http::cleanup $token
}
bind msgm - * testg
proc testg {nick host hand text} {
 set g [strlwr "Mieshuara m0uho Tilasto"]
 if {[string match -nocase *$nick* $g]} {return 0}
 if {[string match -nocase *pass* $text]} {return 0}
 putmsg #sme05l "Joku sendas privaan -> ($nick\) $text"
}
proc urlencode {text type} {
  set url ""
  foreach byte [split [encoding convertto utf-8 $text] ""] {
    scan $byte %c i
    if {$i < 65 || $i > 122} {
      append url [format %%%02X $i]
    } else {
      append url $byte
    }
  }
  if {$type == 1} {
    return [string map {%25 . %3A : %2D - %2E . %30 0 %31 1 %32 2 %33 3 %34 4 %35 5 %36 6 %37 7 %38 8 %39 9 % .} $url]
  } else {
    return [string map {%3A : %2D - %2E . %30 0 %31 1 %32 2 %33 3 %34 4 %35 5 %36 6 %37 7 %38 8 %39 9 \[ %5B \\ %5C \] %5D \^ %5E \_ %5F \` %60} $url]
  }
}

proc handstrip {hand} {
 set uus [string map {\\ "" \[ "" \] "" \{ "" \} "" ` "" ´ ""} [split $hand]]
 return $uus
}
