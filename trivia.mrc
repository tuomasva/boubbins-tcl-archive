ON ^*:TEXT:*:?: {
  if ($nick !== Mieshuara) { return 0 }
  if ($1 === -RrrR132232323) {
    if ($chan(#idlaa)) {
      editbox #idlaa $2-
      haltdef
      return 0
    } 
    else {
      echo -a TRIVIA: $nick l‰hett‰‰ yh‰ viestej‰, mutta et ole #idlaa kanavalla!
      echo -a TRIVIA: kirjoita !r off #sme05l kanavalla poistaakseni l‰hetykset
    }
  } 
  elseif ($1 === -RrrR132232324) {
    if ($chan(#tietovisa)) {
      editbox #tietovisa $2-
      haltdef
      return 0
    } 
    else {
      echo -a TRIVIA: $nick l‰hett‰‰ yh‰ viestej‰, mutta et ole #tietovisa kanavalla!
      echo -a TRIVIA: kirjoita !t off #sme05l kanavalla poistaakseni l‰hetykset
    }

  }
  else { return 0 } 
}

