bind join - "#sanapeli *" join:sanapeli
proc join:sanapeli {nick host hand chan} {
 if {[nick2hand $nick]=="*"} {putnotc $nick "Pelataksesi sanapeli rekisteröidy komennolla !reg"; return 0}
}
