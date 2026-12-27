import BihLaw.Defeasible

/-!
# BIH-3723 (rejected): fine for trying to keep the labour inspector from an inspection (Zakon o radu Zeničko-dobojskog kantona čl. 13 st. 1 tač. b) vs an attempted misdemeanour is not punishable (FBiH Zakon o prekršajima čl. 2 st. 7)

Formalized in MH-2460, with BIH-3724 on one reading.

* ZDK čl. 13 st. 1: 'Novčanom kaznom od 1.000,00 KM do 3.000,00 KM, … kaznit će se poslodavac-pravno lice ako: … b) onemogući ili pokuša onemogućiti kantonalnog inspektora
  rada u provođenju nadzora (član 11.).' St. 2 and 3 fine the responsible person and an employer who is a natural person for the same act.
* FBiH Zakon o prekršajima ("ZP") čl. 2 st. 7: 'Pokušaj izvršenja prekršaja nije kažnjiv.' St. 2: liability presupposes an act 'koja je propisom nadležnog organa određena
  kao prekršaj'. Čl. 12 st. 1 lets cantons lay misdemeanours down; st. 2 holds them to the 'kazne i zaštitne mjere' of the law, and says nothing on which acts they
  may choose. Čl. 113 st. 2 has the ZP applied where other laws are contrary to it.
* FBiH Krivični zakon čl. 360 st. 1 describes one offence as 'spriječi ili pokuša spriječiti službenu osobu u vršenju službene radnje'; čl. 196 ('ponovo glasa ili pokuša
  ponovo glasati') and čl. 272 ('prikrije ili pokuša prikriti') do the same. Punishing the attempt of an offence is worded otherwise: 'pokušaj će se kazniti' (čl. 291 st. 2).

**The reading taken.** The cantonal item names two acts, to prevent the inspection and to try to. Trying is then itself the act 'određena kao prekršaj' (ZP čl. 2 st. 2):
whoever tries has done all that the item describes. Čl. 2 st. 7 speaks of one who began an act so described and did not finish it. The Federation's criminal law uses the same
wording for offences complete with the attempt, against obstruction of an official too. So the two never govern one act (`not_genuine`). Čl. 2 st. 7 keeps its use:
it covers every item that does not name the attempt, the other items of the same article among them.

**An inference, not a clause.** If the attempt named in the item were only the attempt of its first limb, the fine would be allowed by the canton and forbidden by the
Federation (`conflict_if_mere_attempt`), and čl. 113 st. 2 would name the federal law without settling the pair across legal orders.

The higher fine for a repeated misdemeanour (5.000 to 10.000 KM) is left out: it changes nothing.
-/

namespace BihLaw.Findings.Bih3723

open BihLaw

/-- What an employer that is a legal person did towards the labour inspector. -/
structure Act where
  /-- Began to keep the inspector from the inspection. -/
  tried : Bool
  /-- The inspection was prevented. -/
  prevented : Bool

def cantonal : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o radu Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 1/17, 7/24, 24/25", article := "čl. 13 st. 1 tač. b" }

def federal : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 2 st. 7" }

/-- The act the cantonal item describes: 'onemogući ili pokuša onemogućiti'. -/
def Described (a : Act) : Prop := a.prevented = true ∨ a.tried = true

/-- The fine in KM; 0 = none. ZDK čl. 13 st. 1 (quoted above): from 1000 to 3000 KM. -/
def fineForObstruction : Norm Act Nat :=
  { source := cantonal
    enacted := 20170209
    scope := Described
    deontic := .permission fun _ f => 1000 ≤ f ∧ f ≤ 3000 }

/-- ZP čl. 2 st. 7. Condition: an act was begun and what the item describes was not completed. Compliant: no fine. -/
def attemptNotPunished : Norm Act Nat :=
  { source := federal
    enacted := 20140814
    scope := fun a => a.tried = true ∧ ¬ Described a
    deontic := .duty fun _ f => f = 0 }

/-- Whoever tries has done what the item describes; no act falls under both. -/
theorem no_collision (a : Act) : ¬ Collide fineForObstruction attemptNotPunished a :=
  fun h => h.2.1.1.2 h.1.1

theorem not_genuine : ¬ GenuineConflict fineForObstruction attemptNotPunished :=
  fun ⟨a, h, _⟩ => no_collision a h

/-- Reading not taken: the act is complete only when the inspection was prevented. -/
def attemptOfFirstLimb : Norm Act Nat :=
  { attemptNotPunished with scope := fun a => a.tried = true ∧ a.prevented = false }

/-- A company tries to turn the inspector away at the gate; the inspector gets in and completes the inspection. -/
theorem conflict_if_mere_attempt : GenuineConflict fineForObstruction attemptOfFirstLimb :=
  ⟨{ tried := true, prevented := false },
    ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      1000, ⟨by decide, by decide⟩, fun h => absurd (show (1000 : Nat) = 0 from h) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

end BihLaw.Findings.Bih3723
