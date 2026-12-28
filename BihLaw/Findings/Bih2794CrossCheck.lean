import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2794, cross-check (MH-2721)

Second formalization, written without reading `BihLaw.Findings.Bih2794` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**TK Zakon o javnom redu i miru** (9/01, 11/01, 11/07, 14/11, 5/21).

* čl. 9 st. 1: a legal person, among others, is "dužni … preduzimati mjere za održavanje javnog reda i mira u njihovim poslovnim prostorijama,
  kada je to moguće bez opasnosti za sebe ili drugog i slučajeve narušavanja javnog reda i mira odmah prijaviti policijskoj upravi ili
  službeniku policije". St. 2: "Pravno lice koje ne postupi po odredbama prethodnog stava, kaznit će se za prekršaj novčanom kaznom od 200 do
  2.000 KM."
* čl. 10: "Za prekršaj iz člana 3. stav 1. tačke 7., 8., 10., 11., 14., 20., 21., 24., 26., 27. i 28. ovog Zakona, pravno lice kaznit će se
  novčanom kaznom od 200 do 2.000 KM, …"

**FBiH Zakon o prekršajima** (ZP; 63/14, in force 14. 8. 2014, čl. 114; 19/25 left these articles alone).

* čl. 22 st. 4: "Novčana kazna … ne može se propisati u iznosu nižem od … za pravno lice u iznosu nižem od 500,00 KM, …"
* čl. 19: a mitigated fine goes below the least fine "propisane za taj prekršaj, ali ne ispod najmanje zakonske mjere te vrste kazne".
* čl. 12 st. 2: "Organi ovlašteni za donošenje propisa o prekršajima mogu propisivati samo kazne i zaštitne mjere predviđene ovim
  zakonom i u granicama koje određuje ovaj zakon"; st. 1 names the laws of the cantons.
* čl. 113 st. 2: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon."

**Readings.**

* *The items of čl. 10.* One of them (tač. 14, using drugs) can hardly be a legal person's own act; others, as tač. 26 (fireworks without notice
  or against a ban), plainly can. The proof covers each item an act of the legal person meets and needs only one.
* *Other persons.* The shop owner of čl. 9 st. 4 is a natural person with another floor (100 KM in the ZP) and is outside. Čl. 8 and 8a (from
  500 KM) keep the limit.
* *Who is bound by čl. 22 st. 4.* 'Ne može se propisati' speaks to the lawmaker; čl. 113 st. 2 tells whoever applies the cantonal law to
  apply this one, and čl. 19 keeps even a mitigated fine at the least lawful amount of its kind. So the limit is read as reaching the fine
  imposed. This is an inference: `no_conflict_if_lawmaker_only` proves that nothing collides if neither article binds whoever imposes the
  fine. (Added after the comparison: čl. 19 speaks to the court itself, so it alone still collides in a mitigated case, as the first module
  proves in `conflict_with_mitigation_floor`.)
* *The fine* is the one imposed for one misdemeanour. A reprimand or a conditional sentence (čl. 25, 27) imposes none; the half remitted for
  prompt payment (čl. 23 st. 2) is no lower fine imposed. A misdemeanour order may impose only the 'minimalnu novčanu kaznu' (čl. 54 st. 2),
  so there the low minimum is itself the fine.
* *Priority.* Čl. 113 st. 2 names the norm to apply across two legal orders; it does not settle the pair (`docs/method/conflicts.md`). The
  cantonal law has no clause giving way. The six months of čl. 113 st. 4 to align the fines are long over and cure nothing.
-/

namespace BihLaw.Findings.Bih2794CrossCheck

open BihLaw BihLaw.Patterns

def zp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Whether the fine is being laid down in a law or imposed on an offender. -/
inductive Stage where
  | prescribing
  | imposing
  deriving DecidableEq, Repr

/-- The facts of čl. 9 st. 1: what the duty to keep order and to report asks, and what was done. -/
structure Premises where
  /-- 'u njihovim poslovnim prostorijama' -/
  ownPremises : Bool
  /-- 'kada je to moguće bez opasnosti za sebe ili drugog' -/
  safelyPossible : Bool
  /-- measures to keep order were taken -/
  measuresTaken : Bool
  /-- order was disturbed there -/
  disturbance : Bool
  /-- it was reported at once ('odmah prijaviti') to the police -/
  reported : Bool
  deriving DecidableEq, Repr

/-- 'Ne postupi po odredbama prethodnog stava': either duty of st. 1 broken. The words on danger are attached to the measures; the witness
meets them for both duties, so that choice does not matter. -/
def Premises.breach (p : Premises) : Prop :=
  p.ownPremises = true ∧
    ((p.safelyPossible = true ∧ p.measuresTaken = false) ∨ (p.disturbance = true ∧ p.reported = false))

/-- The two provisions. -/
inductive Offence where
  /-- čl. 9 st. 2 -/
  | premises
  /-- čl. 10: the misdemeanour of čl. 3 st. 1 with this item number -/
  | listed (item : Nat)
  deriving DecidableEq, Repr

/-- The items of čl. 3 st. 1 that čl. 10 lists. -/
def art10Items : List Nat := [7, 8, 10, 11, 14, 20, 21, 24, 26, 27, 28]

/-- The prescribed range for the legal person, in KM: the same in both articles. -/
def Offence.range : Offence → Nat × Nat
  | .premises => (200, 2000)
  | .listed _ => (200, 2000)

/-- One fine for one misdemeanour. `day`: `YYYYMMDD`. -/
structure Case where
  stage : Stage
  /-- 'pravno lice' -/
  legalPerson : Bool
  offence : Offence
  premises : Premises
  /-- the items of čl. 3 st. 1 whose description the legal person's act meets -/
  itemsMet : List Nat
  day : Nat
  deriving DecidableEq, Repr

/-- The conditions of the misdemeanour. -/
def Case.committed (k : Case) : Prop :=
  match k.offence with
  | .premises => k.premises.breach
  | .listed i => i ∈ art10Items ∧ i ∈ k.itemsMet

/-- Čl. 9 st. 2 and čl. 10: any fine within the range may be imposed on the legal person for its misdemeanour. (`enacted`: 9/01 of
6. 8. 2001, in force on the eighth day, čl. 16; across legal orders no rule uses it.) -/
def cantonalFine : Norm Case (Qty .fening) :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom redu i miru"
        gazette := "Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21"
        article := "čl. 9 st. 2; čl. 10" }
    enacted := 20010814
    scope := fun k => k.legalPerson = true ∧ k.stage = .imposing ∧ k.committed ∧ 20010814 ≤ k.day
    deontic := .permission fun k c => km k.offence.range.1 ≤ c ∧ c ≤ km k.offence.range.2 }


/-- ZP čl. 22 st. 4 with čl. 19, 12 st. 2 and 113 st. 2: no fine under 500 KM for a legal person, prescribed or imposed, since 14. 8. 2014. -/
def atLeast500 : Norm Case (Qty .fening) :=
  { source := zp "čl. 22 st. 4; čl. 19; čl. 12 st. 2; čl. 113 st. 2"
    enacted := 20140814
    scope := fun k => k.legalPerson = true ∧ 20140814 ≤ k.day
    deontic := atLeast fun _ => km 500 }

theorem unsettled : ¬ Settled cantonalFine atLeast500 ∧ ¬ Settled atLeast500 cantonalFine :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The two norms collide in every case both govern: the cantonal minimum is allowed and too low. -/
theorem collide_of_both {k : Case} (hc : cantonalFine.scope k) (hf : atLeast500.scope k) :
    Collide cantonalFine atLeast500 k := by
  refine ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf, km k.offence.range.1, ?_, ?_⟩
  · refine ⟨Nat.le_refl _, ?_⟩
    show (km k.offence.range.1).val ≤ (km k.offence.range.2).val
    cases k.offence <;> exact (by decide : (km 200).val ≤ (km 2000).val)
  · intro h
    have h' : (km 500).val ≤ (km k.offence.range.1).val := h
    revert h'
    cases k.offence <;> exact (by decide : ¬ (km 500).val ≤ (km 200).val)

/-- Order kept: no breach of čl. 9. -/
def quiet : Premises :=
  { ownPremises := true, safelyPossible := true, measuresTaken := true, disturbance := false, reported := false }

/-- A company that runs a bar let a brawl go on in it, though its staff could have acted without danger, and did not call the police. -/
def premisesCase : Case :=
  { stage := .imposing, legalPerson := true, offence := .premises, day := 20260901, itemsMet := []
    premises := { ownPremises := true, safelyPossible := true, measuresTaken := false, disturbance := true, reported := false } }

/-- A company whose act meets a listed item, for example tač. 26: fireworks without the notice of čl. 5. -/
def listedCase (i : Nat) : Case :=
  { stage := .imposing, legalPerson := true, offence := .listed i, day := 20260901, itemsMet := [i], premises := quiet }

/-- Čl. 9 st. 2 allows a fine of 200 KM on the company; the ZP allows none under 500 KM. -/
theorem conflict_premises : GenuineConflictAt cantonalFine atLeast500 premisesCase :=
  ⟨collide_of_both ⟨rfl, rfl, ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩, by decide⟩ ⟨rfl, by decide⟩, unsettled⟩

/-- So does čl. 10, for each item it lists. -/
theorem conflict_listed (i : Nat) (h : i ∈ art10Items) : GenuineConflictAt cantonalFine atLeast500 (listedCase i) :=
  ⟨collide_of_both ⟨rfl, rfl, ⟨h, List.mem_singleton.2 rfl⟩, by show 20010814 ≤ 20260901; decide⟩
    ⟨rfl, by show 20140814 ≤ 20260901; decide⟩, unsettled⟩


/-- The conflict: the first of the two witnesses. -/
theorem conflict : GenuineConflict cantonalFine atLeast500 :=
  ⟨premisesCase, conflict_premises⟩

/-- The reading not taken: čl. 22 st. 4 binds only whoever prescribes a fine. -/
def lawmakerOnly : Norm Case (Qty .fening) :=
  { atLeast500 with scope := fun k => atLeast500.scope k ∧ k.stage = .prescribing }

/-- On that reading no case of a fine imposed falls under it, so nothing collides. -/
theorem no_conflict_if_lawmaker_only : ¬ GenuineConflict cantonalFine lawmakerOnly := by
  intro ⟨k, ⟨ha, hb, _⟩, _⟩
  have h1 : k.stage = .imposing := ha.1.2.1
  have h2 : k.stage = .prescribing := hb.1.2
  rw [h1] at h2
  exact Stage.noConfusion h2

end BihLaw.Findings.Bih2794CrossCheck
