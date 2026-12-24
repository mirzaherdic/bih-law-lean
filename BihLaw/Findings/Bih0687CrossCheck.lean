import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0687, cross-check (MH-1106)

Second formalization, written without reading `BihLaw.Findings.Bih0687` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-tuzlanski/zakon-o-policijskim-sluzbenicima-tuzlanskog-kantona/` (consolidated text 7/22 with 17/23 and
10/26 applied; 17/23 replaced čl. 27 st. 2 and one word of čl. 28 st. 1, not čl. 28 st. 2 or čl. 31).

**The law.** Zakon o policijskim službenicima Tuzlanskog kantona:

* čl. 31 st. 2: "U tijeku izvršavanja policijskih zadataka na morskim ili kopnenim plovnim putevima, policijski
  službenik ima pravo uporabiti vatreno oružje ako se plovidbeno sredstvo za kojim se obavlja potjera ne zaustavi nakon
  što mu je upućen vidljiv ili čujan signal da se zaustavi i to sa razdaljine sa koje je nesumnjivo moguće primiti i
  razumjeti takav signal."
* čl. 28 st. 2: "Vatreno i specijalno oružje ne može se koristiti samo iz razloga da bi se spriječio bijeg osobe, osim
  ukoliko je to jedini način obrane od neposrednog napada ili opasnosti."
* General conditions of every use of force or of a firearm: čl. 8 st. 1 ("mora biti prikladna i proporcionalna potrebi
  zbog koje se poduzima"), čl. 27 st. 1 ("samo kada je to neophodno i isključivo u mjeri potrebnoj radi ostvarenja
  zakonitog cilja"), čl. 27 st. 3 (a warning first), čl. 29 st. 1 (other means were ineffective or do not guarantee
  success), čl. 30 st. 1 and 2 (not if it would endanger the lives of others, not against a minor, unless the only
  defence).

**The collision.** Officers pursue a vessel on a waterway; it was signalled to stop from a distance from which the
signal is undoubtedly received, and goes on. An adult aboard is escaping; nobody is attacked or in danger, so the only
reason to shoot is to prevent the escape. Čl. 31 st. 2 gives the right to use the firearm, čl. 28 st. 2 forbids it.

**Readings.**

* The general conditions bind the right of čl. 31 st. 2 too, so they are encoded in it, not dropped: čl. 29 st. 1 in
  `scope`, čl. 30 as exceptions, and the warning, necessity and proportionality in what is allowed (they describe the
  use, not the pursuit). Necessity and proportionality are open terms, so the theorem is conditional on them. A body
  that never holds shooting at a merely fleeing person proportionate would leave no collision.
* Preventing an escape is a lawful aim of force in general (čl. 27 st. 2: "te sprečavanje bijega"); čl. 28 st. 2 then
  takes firearms out for that reason alone. So "zakoniti cilj" does not remove the case before čl. 28 is reached.
* Čl. 29 st. 2 (firearm if there is no other way to protect from death or serious injury, or to prevent a grave
  offence) is a further ground beside čl. 31 st. 2, not a condition of it: čl. 31 st. 2 states its own complete
  condition ("ako se … ne zaustavi"). Read as cumulative, it would empty čl. 31 st. 2 of any content of its own.
* Čl. 31 st. 1 (no firearm against a moving 'vozilo') does not reach vessels: the article's heading and st. 2 name
  'plovidbena sredstva' apart from 'vozila'.
* `samoBijeg` is a fact of the situation: what the use would serve there. Neither article is then the narrower one:
  čl. 31 st. 2 covers every vessel that does not stop, whatever the reason to shoot (`armed`), čl. 28 st. 2 every
  escape, on land too (`onLand`). No clause says which prevails (čl. 27 st. 2 has "Ukoliko nije drugačije određeno
  ovim zakonom", čl. 28 st. 2 has not). A reader who takes čl. 31 st. 2 as the special rule for vessels would settle
  the pair; the text does not say so.
-/

namespace BihLaw.Findings.Bih0687CrossCheck

open BihLaw

/-- A moment in which a police officer of the canton may consider using a firearm. -/
structure Situation where
  /-- the officer is carrying out police tasks on a sea or inland waterway -/
  naPlovnomPutu : Bool
  /-- a vessel is being pursued -/
  potjeraPlovila : Bool
  /-- it was given a visible or audible signal to stop -/
  signal : Bool
  /-- from a distance from which the signal can undoubtedly be received and understood -/
  razdaljinaZaSignal : Bool
  /-- the vessel stopped after it -/
  zaustavilo : Bool
  /-- means of force already used were ineffective, or others do not guarantee success (čl. 29 st. 1) -/
  drugaSredstvaNedovoljna : Bool
  /-- the only reason to use the firearm would be to prevent a person's escape (čl. 28 st. 2) -/
  samoBijeg : Bool
  /-- the firearm is the only way of defence against a direct attack or danger (čl. 28 st. 2, čl. 30) -/
  jediniNacinObrane : Bool
  /-- the use would endanger the lives of other people (čl. 30 st. 1) -/
  ugrozavaDruge : Bool
  /-- it would be used against a minor (čl. 30 st. 2) -/
  premaMaloljetniku : Bool
  /-- a warning could endanger someone, or would be plainly inappropriate or pointless (čl. 27 st. 3) -/
  upozorenjeOtpada : Bool
  deriving Repr, DecidableEq

/-- What the officer does. -/
structure Conduct where
  /-- uses the firearm -/
  vatrenoOruzje : Bool
  /-- gives a warning before it -/
  upozorenje : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o policijskim službenicima Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26", article }

/-- čl. 8 st. 1: "Primjena policijskih ovlaštenja mora biti prikladna i proporcionalna potrebi zbog koje se
poduzima." Said of a use, so of a situation and a conduct. -/
def proporcionalna : OpenTerm (Situation × Conduct) :=
  { term := "prikladna i proporcionalna potrebi zbog koje se poduzima"
    source := src "čl. 8 st. 1"
    decidedBy := "the police officer, then the body reviewing the use of force and the court"
    why := "whether a use of the firearm is suitable and proportionate depends on weighing the whole situation" }

/-- čl. 27 st. 1: "samo kada je to neophodno i isključivo u mjeri potrebnoj radi ostvarenja zakonitog cilja". -/
def neophodna : OpenTerm (Situation × Conduct) :=
  { term := "neophodno i isključivo u mjeri potrebnoj radi ostvarenja zakonitog cilja"
    source := src "čl. 27 st. 1"
    decidedBy := "the police officer, then the body reviewing the use of force and the court"
    why := "whether force is necessary, and in what measure, is assessed case by case" }

/-- čl. 30 st. 1: not allowed "ako bi ugrozila živote drugih ljudi, osim ako je to jedini način obrane od neposrednog
napada ili opasnosti". -/
def tudjiZivoti : Exception Situation :=
  { source := src "čl. 30 st. 1", holds := fun s => s.ugrozavaDruge = true ∧ s.jediniNacinObrane = false }

/-- čl. 30 st. 2: not allowed "prema maloljetniku, osim ako je to jedini način obrane od neposrednog napada ili
opasnosti". -/
def maloljetnik : Exception Situation :=
  { source := src "čl. 30 st. 2", holds := fun s => s.premaMaloljetniku = true ∧ s.jediniNacinObrane = false }

/-- čl. 31 st. 2 with čl. 29 st. 1 (`scope`), čl. 30 (exceptions), čl. 8 st. 1 and čl. 27 st. 1, 3 (`allows`): during
police tasks on a waterway, when a pursued vessel does not stop after a visible or audible signal given from a distance
from which it can undoubtedly be received, the officer "ima pravo uporabiti vatreno oružje". -/
def right : Norm Situation Conduct :=
  { source := src "čl. 31 st. 2",
    scope := fun s => s.naPlovnomPutu = true ∧ s.potjeraPlovila = true ∧ s.signal = true ∧
      s.razdaljinaZaSignal = true ∧ s.zaustavilo = false ∧ s.drugaSredstvaNedovoljna = true,
    exceptions := [tudjiZivoti, maloljetnik],
    deontic := .permission fun s c => c.vatrenoOruzje = true ∧
      (c.upozorenje = true ∨ s.upozorenjeOtpada = true) ∧
      proporcionalna.Holds (s, c) ∧ neophodna.Holds (s, c) }

/-- čl. 28 st. 2, second half: "osim ukoliko je to jedini način obrane od neposrednog napada ili opasnosti". -/
def obrana : Exception Situation :=
  { source := src "čl. 28 st. 2", holds := fun s => s.jediniNacinObrane = true }

/-- čl. 28 st. 2: "Vatreno i specijalno oružje ne može se koristiti samo iz razloga da bi se spriječio bijeg osobe". -/
def ban : Norm Situation Conduct :=
  { source := src "čl. 28 st. 2",
    scope := fun s => s.samoBijeg = true,
    exceptions := [obrana],
    deontic := .duty fun _ c => c.vatrenoOruzje = false }

/-- The witness: a pursued vessel on a waterway does not stop after a clear signal, an adult aboard is escaping,
other means do not guarantee success, and nobody is attacked or endangered. -/
def witness : Situation :=
  { naPlovnomPutu := true, potjeraPlovila := true, signal := true, razdaljinaZaSignal := true, zaustavilo := false,
    drugaSredstvaNedovoljna := true, samoBijeg := true, jediniNacinObrane := false, ugrozavaDruge := false,
    premaMaloljetniku := false, upozorenjeOtpada := false }

/-- The officer warns, then uses the firearm. -/
def shot : Conduct := { vatrenoOruzje := true, upozorenje := true }

/-- The same pursuit where people aboard shoot at the officers: under čl. 31 st. 2, not under čl. 28 st. 2. -/
def armed : Situation := { witness with samoBijeg := false, jediniNacinObrane := true }

/-- A person escapes on land: under čl. 28 st. 2, not under čl. 31 st. 2. -/
def onLand : Situation := { witness with naPlovnomPutu := false, potjeraPlovila := false }

theorem collide (h : Determined [proporcionalna, neophodna] (witness, shot)) : Collide right ban witness := by
  refine ⟨⟨by simp [right, witness], ?_⟩, ⟨by simp [ban, witness], ?_⟩, shot, ?_, by simp [shot]⟩
  · intro e he
    simp [right] at he
    rcases he with he | he <;> subst he <;> simp [tudjiZivoti, maloljetnik, witness]
  · intro e he
    simp [ban] at he
    subst he
    simp [obrana, witness]
  · exact ⟨rfl, Or.inl rfl, h _ (by simp), h _ (by simp)⟩

/-- Neither article is narrower than the other, and neither says it prevails or gives way. -/
theorem unsettled : ¬ Settled right ban ∧ ¬ Settled ban right :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := armed) (by simp [right, armed, witness]) (by simp [ban, armed]))
    (not_moreSpecific_of (t := onLand) (by simp [ban, onLand, witness]) (by simp [right, onLand]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A vessel pursued on a waterway does not stop after a clear signal, and the only reason to shoot is to prevent the
escape of an adult aboard: čl. 31 st. 2 allows the firearm (after a warning, if the use is found necessary and
proportionate), čl. 28 st. 2 forbids it. -/
theorem conflict (h : Determined [proporcionalna, neophodna] (witness, shot)) : GenuineConflict right ban :=
  ⟨witness, collide h, unsettled⟩

end BihLaw.Findings.Bih0687CrossCheck
