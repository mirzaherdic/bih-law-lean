import BihLaw.Defects

/-!
# BIH-4268: handing over a free service already used (Posavina law on officials' property čl. 14 st. 5 with st. 2)

`impossible_duty`. Formalized in MH-3692. Text: Narodne novine Županije Posavske 10/26 as published, applied from 1. 1. 2027 (čl. 27); no amendment found.

* čl. 14 st. 2: 'Poklonom u smislu ovog Zakona smatra se osobna korist u vezi s vršenjem javne dužnosti, a podrazumijeva: stvari, prava, usluge bez naknade, te neku drugu osobnu korist danu ili obećanu nositelju javne funkcije.'
* čl. 4 tač. i: '"poklon" predstavlja svaku isplatu, djelovanje, uslugu ili predmet od vrijednosti učinjene izravno primatelju, bez naknade ili očekivanja naknade. Pokloni primljeni od bliskog srodnika, kao i pokloni čija vrijednost ne
  prelazi 200,00 KM nisu obuhvaćeni ovim Zakonom'
* čl. 14 st. 3: 'Poklon u vrijednosti do 200,00 KM nositelji javne funkcije mogu zadržati i ne trebaju ga prijaviti.'
* čl. 14 st. 5: 'Poklone iznad vrijednosti iz stavka (3) ovog članka nositelji javne funkcije ne smiju zadržati, već su ih obvezni prijaviti i predati tijelu vlasti u čije ime vrše povjerenu javnu dužnost.'

The witness is a gift by both definitions, so the question of BIH-4263 does not touch it. Čl. 14 st. 1 bans gifts for performing duties or able to influence them; the witness is neither, and st. 5 would speak of such a gift too. St. 6 bans
money and securities outright, not services. Protocol gifts have čl. 15.

**The reading** (`Reading.giftItself`): what is handed over is the gift ('ih … predati'), whatever its kind. A service that has been used is over; nothing of it can pass to the authority.

**Controls.** Nothing is impossible if handing over is asked only of what can be handed over, so that a used service is only declared (`possible_if_only_what_can_be_handed`), or if paying its value to the authority counts (`possible_if_value_counts`).
No words of the law say either. A thing, a right or a service not yet used can be handed over (`possible_when_not_used`).
-/

namespace BihLaw.Findings.Bih4268

open BihLaw

/-- The kinds of gift of čl. 14 st. 2. -/
inductive Vrsta where
  | stvar | pravo | usluga | drugaKorist
  deriving DecidableEq, Repr

/-- A benefit received by a holder of public office. -/
structure Poklon where
  /-- received by a 'nositelj javne funkcije' -/
  nositelj : Bool
  vrsta : Vrsta
  /-- 'u vezi s vršenjem javne dužnosti' (čl. 14 st. 2) -/
  uVeziSDuznoscu : Bool
  /-- 'bez naknade ili očekivanja naknade' (čl. 4 tač. i) -/
  bezNaknade : Bool
  /-- from a 'bliski srodnik' (čl. 4 tač. d) -/
  odSrodnika : Bool
  /-- a 'protokolarni poklon' (čl. 15) -/
  protokolarni : Bool
  /-- market value in KM (čl. 14 st. 8) -/
  vrijednostKM : Nat
  /-- a service that has been rendered and used -/
  iskoristena : Bool
  /-- day of receipt (YYYYMMDD) -/
  datum : Nat
  deriving DecidableEq, Repr

structure Conduct where
  /-- declares the gift to the Office -/
  prijavi : Bool
  /-- hands the gift itself over to the authority -/
  preda : Bool
  /-- pays its market value to the authority -/
  platiVrijednost : Bool
  deriving DecidableEq, Repr

/-- The gift still exists and can pass to another: all but a service already used. -/
def MozeSePredati (s : Poklon) : Prop := ¬ (s.vrsta = .usluga ∧ s.iskoristena = true)

inductive Reading where
  /-- the gift itself, whatever its kind (the finding's reading) -/
  | giftItself
  /-- handing over is asked only of what can be handed over -/
  | onlyWhatCanBeHanded
  /-- paying the value counts as handing over -/
  | valueCounts
  deriving DecidableEq, Repr

/-- What st. 5 asks beside declaring. -/
def Predaja : Reading → Poklon → Conduct → Prop
  | .giftItself, _, c => c.preda = true
  | .onlyWhatCanBeHanded, s, c => MozeSePredati s → c.preda = true
  | .valueCounts, _, c => c.preda = true ∨ c.platiVrijednost = true

/-- čl. 14 st. 5 (quoted above). Conditions: a holder of public office received a gift by čl. 14 st. 2 and čl. 4 tač. i, not from a close relative and no protocol gift, worth more than the 200 KM of st. 3; the law applies (čl. 27). Compliant: it
is declared and handed over, and only what still exists is handed over. -/
def predati (r : Reading) : Norm Poklon Conduct :=
  { source := { jurisdiction := .canton "Posavski", rank := .law,
                act := "Zakon o prijavi i postupku provjere podataka o imovini nositelja javnih funkcija u Županiji Posavskoj",
                gazette := "Narodne novine Županije Posavske 10/26", article := "čl. 14 st. 5" }
    enacted := 20260912
    scope := fun s => s.nositelj = true ∧ s.uVeziSDuznoscu = true ∧ s.bezNaknade = true ∧ s.odSrodnika = false ∧
      s.protokolarni = false ∧ 200 < s.vrijednostKM ∧ 20270101 ≤ s.datum
    deontic := .duty fun s c => c.prijavi = true ∧ Predaja r s c ∧ (c.preda = true → MozeSePredati s) }

/-- In May 2027 a hotel gives a mayor, in connection with the office but neither for performing a duty nor able to influence one, a free weekend worth 400 KM; the stay is over. -/
def vikend : Poklon :=
  { nositelj := true, vrsta := .usluga, uVeziSDuznoscu := true, bezNaknade := true, odSrodnika := false,
    protokolarni := false, vrijednostKM := 400, iskoristena := true, datum := 20270515 }

/-- **The defect.** The free weekend must be handed over, and no conduct of the mayor can do it. -/
theorem defect : ImpossibleDuty (predati .giftItself) :=
  ⟨vikend, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide, by decide⟩,
    fun _ hc => hc.2.2 hc.2.1 ⟨rfl, rfl⟩⟩

/-! ## Controls -/

/-- What still exists can be handed over: the duty is impossible only for a used service. -/
theorem possible_when_not_used (s : Poklon) (h : MozeSePredati s) : ¬ ImpossibleDutyAt (predati .giftItself) s :=
  fun hi => hi.2 ⟨true, true, false⟩ ⟨rfl, rfl, fun _ => h⟩

theorem possible_if_only_what_can_be_handed : ¬ ImpossibleDuty (predati .onlyWhatCanBeHanded) :=
  not_impossibleDuty_of_meetable (n := predati .onlyWhatCanBeHanded) rfl fun s _ =>
    (Classical.em (MozeSePredati s)).elim
      (fun h => ⟨⟨true, true, false⟩, rfl, fun _ => rfl, fun _ => h⟩)
      (fun h => ⟨⟨true, false, false⟩, rfl, fun h' => absurd h' h, fun h' => Bool.noConfusion h'⟩)

theorem possible_if_value_counts : ¬ ImpossibleDuty (predati .valueCounts) :=
  not_impossibleDuty_of_meetable (n := predati .valueCounts) rfl fun _ _ =>
    ⟨⟨true, false, true⟩, rfl, Or.inr rfl, fun h => Bool.noConfusion h⟩

end BihLaw.Findings.Bih4268
