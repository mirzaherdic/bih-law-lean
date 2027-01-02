import BihLaw.Defects

/-!
# BIH-4070 (rejected): the heir of a weapon in Republika Srpska and the four acts joined by 'i' (Zakon o oružju i municiji čl. 52 st. 1)

Recorded as an `impossible_duty` (MH-2904), rejected in MH-3549. Zakon o oružju i municiji, Službeni glasnik Republike Srpske 26/16, 18/17, 31/18, 58/19, 86/24, 62/25, 67/26; čl. 52 stands as in 26/16. Transliterated:
* čl. 52 st. 1: 'Lice koje je proglašeno za nasljednika oružja dužno je da u roku od šest mjeseci od dana pravosnažnosti rješenja o nasljeđivanju: 1) podnese zahtjev za izdavanje oružnog lista uz dokaze o ispunjenosti uslova
  propisanih ovim zakonom, 2) sam nađe kupca ili oružje proda posredstvom ovlašćenog preduzeća …, 3) oružje pretvori u trofej i 4) oružje preda u vlasništvo Republike Srpske.'
* čl. 46 st. 1: an owner may at any time hand a weapon over for the benefit of the Republic.

**Why the candidate is rejected** (`Reading.alternatives`). The 'i' before the last point closes the list; it does not ask for all four. The act writes its lists of alternatives so: čl. 54 st. 1 ('… 7) … i 8) …') lists grounds of
seizure, and čl. 70 st. 1 ('25) … i 26) …'), 71, 72 and 74 misdemeanours, each enough alone. The four acts are four ways to end the same state, a weapon held by someone without a paper for it: keep it on a licence, sell it, keep it as
a trophy, give it up. Each makes the others pointless, and tač. 1 asks for proof of conditions not every heir meets. Read so, every heir can comply, at least by tač. 4 (`not_impossible`). This is an inference: no 'ili' or 'jedno od' is
printed.

**Control.** Read by its letter as four duties at once, čl. 52 st. 1 could be met by no heir: what is sold is no longer the heir's to hand over (`impossible_if_all_four`).
-/

namespace BihLaw.Findings.Bih4070

/-- A person and a weapon left by someone who died. -/
structure Heir where
  /-- declared heir of the weapon -/
  declared : Bool
  /-- the inheritance decision is final -/
  decisionFinal : Bool
  deriving DecidableEq, Repr

/-- What the heir does with the weapon within six months from finality. -/
structure Acts where
  /-- tač. 1: applies for a licence with the proofs -/
  licence : Bool
  /-- tač. 2: finds a buyer or sells through a dealer -/
  sold : Bool
  /-- tač. 3: turns it into a trophy -/
  trophy : Bool
  /-- tač. 4: hands it into the ownership of Republika Srpska -/
  handedOver : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- all four acts are owed -/
  | allFour
  /-- one of them is enough -/
  | alternatives
  deriving DecidableEq, Repr

def Asked : Reading → Acts → Prop
  | .allFour, c => c.licence = true ∧ c.sold = true ∧ c.trophy = true ∧ c.handedOver = true
  | .alternatives, c => c.licence = true ∨ c.sold = true ∨ c.trophy = true ∨ c.handedOver = true

/-- One weapon passes from the heir once: to a buyer or to the Republic. -/
def Possible (c : Acts) : Prop := ¬ (c.sold = true ∧ c.handedOver = true)

/-- čl. 52 st. 1 (quoted above). Conditions: declared heir of a weapon; the decision is final. Compliant: what the reading asks, as far as it can be done. -/
def duty (r : Reading) : Norm Heir Acts :=
  { source := { jurisdiction := .rs, rank := .law, act := "Закон о оружју и муницији",
                gazette := "Službeni glasnik Republike Srpske 26/16, 18/17, 31/18, 58/19, 86/24 (odluka Ustavnog suda), 62/25, 67/26", article := "čl. 52 st. 1" }
    enacted := 20160412
    scope := fun s => s.declared = true ∧ s.decisionFinal = true
    deontic := .duty fun _ c => Asked r c ∧ Possible c }

/-- **The rejection.** With one act enough, every heir can comply: the weapon can always be handed over. -/
theorem not_impossible : ¬ ImpossibleDuty (duty .alternatives) :=
  not_impossibleDuty_of_meetable (n := duty .alternatives) rfl fun _ _ =>
    ⟨⟨false, false, false, true⟩, Or.inr (Or.inr (Or.inr rfl)), fun h => Bool.noConfusion h.1⟩

/-- Control: all four at once can be met by no heir. -/
theorem impossible_if_all_four : ImpossibleDuty (duty .allFour) :=
  ⟨⟨true, true⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, fun _ hc => hc.2 ⟨hc.1.2.1, hc.1.2.2.2⟩⟩

end BihLaw.Findings.Bih4070
