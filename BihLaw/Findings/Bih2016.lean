import BihLaw.Defeasible

/-!
# BIH-2016: authorised organisation that did not report a change at once: the licence is withdrawn (FBiH rulebook 23/21 čl. 21 st. 1 tač. e with čl. 19 st. 3) vs the grounds of withdrawal the law lists, which leave it out (Zakon o zaštiti na radu čl. 64 st. 2, 4)

Formalized in MH-1443. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020 (čl. 93). "Rulebook": Pravilnik o uvjetima
koje moraju ispunjavati ovlaštene organizacije …, 23/21, issued under ZZNR čl. 65 st. 4 and 66 st. 3, published 24. 3. 2021, in force the next day (čl. 26).

* ZZNR čl. 64 st. 2: 'Dozvola … se izdaje na određeno vrijeme u trajanju od četiri godine.'
* ZZNR čl. 64 st. 3: the yearly documentation on the conditions and the report on the tasks done, by 15 January.
* ZZNR čl. 64 st. 4: 'Dozvolu … federalni ministar će oduzeti: a) ako se utvrdi da ovlaštena organizacija više ne ispunjava uvjete …, b) ako je dozvola izdata na
  osnovu neistinitih podataka, c) ako se u postupku nadzora iz člana 68. ovog zakona utvrdi da se poslovi ne obavljaju u skladu sa zakonom i drugim propisima …,
  d) na prijedlog inspekcije rada, ako utvrdi da se poslovi ne obavljaju u skladu …, e) ako ne postupi u skladu sa obavezama propisanim u stavu (3) ovog člana.'
* Rulebook čl. 19 st. 3: the organisation 'dužna je Ministarstvu odmah prijaviti svaku promjenu u pogledu … uvjeta'. St. 4 repeats the yearly duty of the law.
* Rulebook čl. 21 st. 1: 'Dozvolu … federalni ministar će oduzeti: …' a to d as in the law, 'e) ako ne postupi u skladu sa obavezama propisanim u članu 19. st. (3)
  i (4) ovog pravilnika.'

**The readings.**
* *The law's list is closed.* It has no 'u drugim slučajevima' or 'naročito', the licence has a fixed term of four years, and čl. 66 st. 3 lets the minister regulate
  the conditions and how they are established, not the loss of the licence; a ministry's bylaw stays 'u granicama ovlaštenja' (Zakon o organizaciji organa uprave
  u Federaciji BiH, 35/05, čl. 67 st. 1). So a licence in its term with no ground of the list stays in force.
* *Tač. c and d do not take the case in.* They ask that the *tasks* ('poslovi', those of čl. 64 st. 1) are not done lawfully, and that this is found in supervision or
  by the labour inspection. A notice to the Ministry is no such task. The situation type keeps both as facts of their own, false in the witness.
* *'St. (3) i (4)'.* Two duties, and breach of either is a failure to act in accordance with them. If both had to be breached, the rulebook would withdraw no licence
  of an organisation that sent no yearly documentation but had no change to report, which the law's tač. e withdraws.
* *'Odmah'* is left out of the encoding by taking only the change never reported, though months have passed: late on every meaning of the word.
-/

namespace BihLaw.Findings.Bih2016

open BihLaw

/-- An organisation that holds a licence. -/
structure Organisation where
  /-- the licence was issued and its four years have not run out -/
  licenceInTerm : Bool
  /-- tač. a: found no longer to meet the conditions -/
  conditionsLost : Bool
  /-- tač. b: the licence rests on untrue data -/
  untrueData : Bool
  /-- tač. c: supervision under čl. 68 found the tasks not done lawfully -/
  supervisionFoundBreach : Bool
  /-- tač. d: the labour inspection found the same and proposes the withdrawal -/
  inspectionProposes : Bool
  /-- law tač. e, čl. 64 st. 3; rulebook čl. 19 st. 4: a yearly documentation or report was not sent in time -/
  yearlyDutyBreached : Bool
  /-- rulebook čl. 19 st. 3: a change in staff, equipment or organisation happened months ago and has not been reported -/
  changeUnreported : Bool
  deriving DecidableEq, Repr

inductive Act where
  | withdraw
  | leaveInForce
  deriving DecidableEq, Repr

/-- The grounds a to d, the same in both acts. -/
def commonGround (o : Organisation) : Prop :=
  o.conditionsLost = true ∨ o.untrueData = true ∨ o.supervisionFoundBreach = true ∨ o.inspectionProposes = true

/-- ZZNR čl. 64 st. 4 with st. 2 (quoted above). Condition: a licence in its term. Compliant: the minister withdraws it exactly when a ground of the list is there. -/
def lawList : Norm Organisation Act :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu", gazette := "Službene novine Federacije BiH 79/20", article := "čl. 64 st. 4" }
    enacted := 20201107
    scope := fun o => o.licenceInTerm = true
    deontic := .duty fun o c => c = .withdraw ↔ (commonGround o ∨ o.yearlyDutyBreached = true) }

/-- Rulebook čl. 21 st. 1 tač. e (quoted above). Conditions: a licence in its term; a duty of čl. 19 st. 3 or st. 4 not met. Compliant: the minister withdraws it. -/
def rulebookGround : Norm Organisation Act :=
  { source := { jurisdiction := .fbih, rank := .bylaw,
                act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
                gazette := "Službene novine Federacije BiH 23/21", article := "čl. 21 st. 1 tač. e" }
    enacted := 20210325
    scope := fun o => o.licenceInTerm = true ∧ (o.changeUnreported = true ∨ o.yearlyDutyBreached = true)
    deontic := .duty fun _ c => c = .withdraw }

def witness : Organisation :=
  { licenceInTerm := true, conditionsLost := false, untrueData := false, supervisionFoundBreach := false, inspectionProposes := false,
    yearlyDutyBreached := false, changeUnreported := true }

/-- The witness in words: in February an authorised organisation replaces one engineer by another equally qualified. By September it has not told the Ministry. It meets
every condition, its last yearly documentation came in time and the next is not due, and nobody has found fault with its work. The rulebook orders the withdrawal of
the licence; under the law the licence stays. -/
theorem conflict : GenuineConflict lawList rulebookGround := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨hl, hr⟩
  have h := hl.1 hr
  simp [commonGround, witness] at h

/-- Control: where a ground of the law's list is there, the two acts ask for the same. -/
theorem apart_with_law_ground (o : Organisation) (h : commonGround o ∨ o.yearlyDutyBreached = true) : ¬ Collide lawList rulebookGround o :=
  fun ⟨_, _, hc⟩ => hc .withdraw ⟨⟨fun _ => h, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih2016
