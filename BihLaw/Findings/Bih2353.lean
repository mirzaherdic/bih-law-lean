import BihLaw.Defeasible

/-!
# BIH-2353: person of special benefit who has no stay in Bosnia and Herzegovina: proof of a registered stay must be enclosed (state rulebook 67/09 čl. 4 st. 2 tač. d) vs citizenship without the condition of residence (Zakon o državljanstvu BiH čl. 15)

Formalized in MH-1771. Zakon o državljanstvu Bosne i Hercegovine (official consolidated text 22/16); Pravilnik o postupku prijema u državljanstvo …
lica koja se smatraju od naročite koristi … (67/09, a ministry's copy).

* Law čl. 15: 'Ako se u pojedinačnim slučajevima naturalizacija lica smatra od naročite koristi za Bosnu i Hercegovinu, lice može steći državljanstvo BiH
  bez ispunjavanja uslova iz člana 9. stav (1) tač. a), b) i f).' Čl. 9 st. 1 tač. b: 'da ima odobren stalni boravak na teritoriji Bosne i Hercegovine
  najmanje tri godine prije podnošenja zahtjeva'.
* Rulebook čl. 4 st. 2: 'Uz zahtjev se prilaže: … d) dokaz o prijavljenom boravku u Bosni i Hercegovini'. Čl. 5 st. 2: a person proposed by the Presidency
  encloses the proofs of tač. a, b and c only.

**The law asks these persons for no stay at all.** Tač. b is the only condition of čl. 9 on residence, and čl. 15 puts nothing in its place. Where the law
replaces tač. b by a lesser stay it says so: čl. 12 st. 1 ('samo ako … ima neprekidan boravak … pet godina'), čl. 14 ('osim uslova iz stava (1) tač. a) i
b), samo ako ima odobren privremeni boravak … najmanje jednu godinu … ili odobren stalni boravak'); čl. 10 tač. c and čl. 11 also name the stay they want.
The narrower reading, that čl. 15 frees only from the three years of permanent stay, removes the collision (`no_collision_if_only_long_stay_waived`).

**The rulebook's list is a demand.** It is what is enclosed with every request but the Presidency's, and the Ministry completes the file with it before the
Council decides (čl. 3 st. 2). ZUP čl. 128 st. 3 forbids rejecting a request as not filed for want of proof, and has the matter decided on the substantive
law. That may save the footballer, but by the law's force against the list, not by the list's own words.

**Priority.** A bylaw against a law; neither gives way in its text. Čl. 49 of the law, on proofs of the conditions, names čl. 9, 10, 12 and 14, not čl. 15.

Modelling choices.
* Conduct: which missing stay the body passes over. The conditions of čl. 9 that remain are the same under both norms and are left out of both.
* 'Od naročite koristi' is an `OpenTerm`; the theorem takes as given that the Council finds it met.
* A stay registered on a short visit would satisfy the rulebook; the witness has none.
-/

namespace BihLaw.Findings.Bih2353

open BihLaw

structure Request where
  /-- on the initiative of the Presidency (rulebook čl. 5) -/
  proposedByPresidency : Bool
  /-- an approved permanent stay for three years (law čl. 9 st. 1 tač. b) -/
  longPermanentStay : Bool
  /-- any registered stay in BiH -/
  registeredStay : Bool
  deriving DecidableEq, Repr

/-- What the body passes over. -/
structure Handling where
  noLongPermanentStay : Bool
  noRegisteredStay : Bool
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o postupku prijema u državljanstvo Bosne i Hercegovine lica koja se smatraju od naročite koristi za Bosnu i Hercegovinu",
    gazette := "Službeni glasnik BiH 67/09", article }

/-- Law čl. 15. -/
def specialBenefit : OpenTerm Request :=
  { term := "od naročite koristi za Bosnu i Hercegovinu"
    source := law "čl. 15"
    decidedBy := "the Council of Ministers, by consensus (law čl. 31 st. 3)"
    why := "decided in the single case; the rulebook's criteria (čl. 2) are themselves open and the decision discretionary" }

/-- Law čl. 15 (quoted above). Condition encoded: the naturalisation is of special benefit. Allowed: naturalisation though there is neither a long permanent
stay nor any other. -/
def withoutStay : Norm Request Handling :=
  { source := law "čl. 15"
    scope := specialBenefit.Holds
    deontic := .permission fun _ h => h.noLongPermanentStay = true ∧ h.noRegisteredStay = true }

/-- Rulebook čl. 4 st. 2 tač. d with čl. 5 st. 2 (quoted above). Conditions encoded: a request not proposed by the Presidency; no registered stay.
Compliant: the lack of it is not passed over. -/
def proofOfStay : Norm Request Handling :=
  { source := rulebook "čl. 4 st. 2 tač. d"
    enacted := 20090826
    scope := fun r => r.registeredStay = false
    exceptions := [{ source := rulebook "čl. 5 st. 2", holds := fun r => r.proposedByPresidency = true }]
    deontic := .duty fun _ h => h.noRegisteredStay = false }

/-- A footballer living in Germany, wanted for the national team, who has never registered a stay in BiH and applies personally. -/
def witness : Request := ⟨false, false, false⟩

theorem proof_applies : proofOfStay.applies witness := by
  refine ⟨rfl, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h => cases h

/-- `witness`: the law lets them become a citizen without any stay; the rulebook wants proof of one. -/
theorem conflict (h : specialBenefit.Holds witness) : GenuineConflict withoutStay proofOfStay :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl h, proof_applies, ⟨true, true⟩, ⟨rfl, rfl⟩, fun hd => Bool.noConfusion hd⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not taken: čl. 15 frees only from three years of permanent stay and is silent on a shorter one. -/
def longStayWaived : Norm Request Handling :=
  { withoutStay with deontic := .permission fun _ h => h.noLongPermanentStay = true ∧ h.noRegisteredStay = false }

theorem no_collision_if_only_long_stay_waived (r : Request) : ¬ Collide longStayWaived proofOfStay r :=
  fun ⟨_, _, _, ha, hn⟩ => hn ha.2

/-- Control: who is proposed by the Presidency need not enclose the proof. -/
theorem no_collision_if_proposed (r : Request) (h : r.proposedByPresidency = true) : ¬ Collide withoutStay proofOfStay r :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- Control: who has registered a stay can prove it. -/
theorem no_collision_if_registered (r : Request) (h : r.registeredStay = true) : ¬ Collide withoutStay proofOfStay r :=
  fun ⟨_, hd, _⟩ => Bool.noConfusion (h.symm.trans hd.1)

end BihLaw.Findings.Bih2353
