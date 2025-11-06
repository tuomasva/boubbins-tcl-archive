set do2(user) "2do2"
set do2(chan) {#do2}
set do2(url) {> http://www.mul.on.qma.biaz.at.vaahtokylpy.net/ <> http://users.tkk.fi/~jku/ <}

bind pub - !do2 do2files
bind pub - !outofalcohol do2help
bind pub - !do3 do2do3
bind time - "*" do2ilmoitus

proc do2ilmoitus {min tunti paiva kuukausi vuosi} {
 if {$tunti=="21"&&$min=="20"} {
  global do2
  set pvm [getuser $do2(user) xtra pvm]
  set for "$paiva\.$kuukausi\.$vuosi"
  if {$for=="$pvm"} {
   set place [getuser $do2(user) xtra plc]
   setuser $do2(user) xtra ""
   putmsg $do2(chan) "do2 @ $place\!! Eli joutuu vetää sitä viinaa!"
   return 1
  }
  return 1
 }
 return 1
}

proc do2files {nick host hand chan text} {
 global do2
 if {$chan!="#do2"} {return 0}
 if {$text==""} {
  putmsg $chan "$do2(url) 2217 kuvaa, 24 eri reissulta. Yhteiskoko: 396.7mt"
  return 1
 }  
 return 0
}

proc do2help {nick host hand chan text} {
 global do2
 if {$chan!="#do2"} {return 0}
 putnotc $nick {[ !do2 :: Sivuston url ]}
 putnotc $nick {[ !do3 :: Seuraavaksi suunnitteilla oleva reissu ]}
 putnotc $nick {[ !do3 <paikka> <aika> <info> :: Asettaa uuden reissun ]}
 putnotc $nick {[ -poissa <syy> :: Asettaa sinut awaytilaan (resetoituu kun kirjoitat jotain) ]}
 putnotc $nick {[ -missä <nick> :: Kertoo <nick> :n asettaman <syy> :n sekä poissaoloajan ]}
}

proc do2do3 {nick host hand chan text} {
 global do2
 if {$chan!="#do2"} {return 0}
 if {$text==""} {
  if {![validuser $do2(user)]} {adduser $do2(user)}
  set pvm [getuser $do2(user) xtra pvm]
  set plc [getuser $do2(user) xtra plc]
  set add [getuser $do2(user) xtra add]
  set xtr [getuser $do2(user) xtra xtr]
  if {$pvm==""} { putmsg $chan "eioo :((" }
  putmsg $chan "do2@$plc, $pvm :: Info: $xtr (c) $add"
  return 0
 } elseif {$text!=""&&([isop $nick $chan]||[matchattr $hand o|o $chan])} {
  set pvm [lindex [split $text] 0]
  set plc [lindex [split $text] 1]
  set add $nick
  set xtr [lrange [split $text] 2 end]
  if {![validuser $do2(user)]} {adduser $do2(user)}
  setuser $do2(user) xtra pvm $pvm
  setuser $do2(user) xtra plc $plc
  setuser $do2(user) xtra xtr $xtr
  setuser $do2(user) xtra add $add
  putnotc $nick "asetettu."
 }
}
