import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2793, cross-check (MH-2721)

Second formalization, written without reading `BihLaw.Findings.Bih2793` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**ZDK Zakon o javnom redu i miru** (12/16 – prečišćeni tekst, 6/17, 10/21).

* čl. 8 st. 1: a company or other legal person, among others, is "dužni … preduzimati mjere za održavanje javnog reda i mira u njihovim
  poslovnim prostorijama kada je to moguće bez opasnosti za sebe ili drugog i slučajeve narušavanja javnog reda i mira odmah prijaviti
  policijskoj upravi ili službeniku policije". St. 2: "Privredno društvo ili drugo pravno lice koje ne postupi po odredbama prethodnog stava
  kaznit će se za prekršaj novčanom kaznom od 100 do 4.000 KM."
* čl. 9: "Za prekršaj iz člana 3. tačka 23. ovog zakona pravno lice kaznit će se novčanom kaznom od 100 do 3.000 KM, …". Tač. 23: "ko priredi
  vatromet ili sličnu priredbu bez propisane najave ili mimo zabrane nadležnog organa ili ko ne preduzme mjere obezbjeđenja koje je dužan
  preduzeti po odredbi člana 5. stav 3. ovog Zakona".

**FBiH Zakon o prekršajima** (ZP; 63/14, in force 14. 8. 2014, čl. 114; 19/25 left these articles alone).

* čl. 22 st. 4: "Novčana kazna … ne može se propisati u iznosu nižem od … za pravno lice u iznosu nižem od 500,00 KM, …"
* čl. 19: a mitigated fine goes below the least fine "propisane za taj prekršaj, ali ne ispod najmanje zakonske mjere te vrste kazne".
* čl. 12 st. 2: "Organi ovlašteni za donošenje propisa o prekršajima mogu propisivati samo kazne i zaštitne mjere predviđene ovim
  zakonom i u granicama koje određuje ovaj zakon"; st. 1 names the laws of the cantons.
* čl. 113 st. 2: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon."

**Readings.**

* *'Privredno društvo ili drugo pravno lice'*: 'drugo' makes the company a legal person too. The shop owner of čl. 8 st. 4 is a natural person
  with a floor of their own (100 KM in both laws) and is outside.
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

namespace BihLaw.Findings.Bih2793CrossCheck

open BihLaw BihLaw.Patterns

def zp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Whether the fine is being laid down in a law or imposed on an offender. -/
inductive Stage where
  | prescribing
  | imposing
  deriving DecidableEq, Repr

/-- The facts of čl. 8 st. 1: what the duty to keep order and to report asks, and what was done. -/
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
  /-- čl. 8 st. 2 -/
  | premises
  /-- čl. 9, with čl. 3 st. 1 tač. 23 -/
  | fireworks
  deriving DecidableEq, Repr

/-- The prescribed range for the legal person, in KM. -/
def Offence.range : Offence → Nat × Nat
  | .premises => (100, 4000)
  | .fireworks => (100, 3000)

/-- Čl. 3 st. 1 tač. 23: who stages fireworks or a similar show in one of the three unlawful ways. -/
structure Show where
  staged : Bool
  /-- 'bez propisane najave' (čl. 5 st. 1: 15 days before) -/
  announced : Bool
  /-- 'mimo zabrane nadležnog organa' (čl. 5 st. 4) -/
  banned : Bool
  /-- 'mjere obezbjeđenja koje je dužan preduzeti po odredbi člana 5. stav 3.' were ordered and not taken -/
  orderedMeasuresMissing : Bool
  deriving DecidableEq, Repr

def Show.breach (s : Show) : Prop :=
  s.staged = true ∧ (s.announced = false ∨ s.banned = true ∨ s.orderedMeasuresMissing = true)

/-- One fine for one misdemeanour. `day`: `YYYYMMDD`. -/
structure Case where
  stage : Stage
  /-- 'pravno lice' -/
  legalPerson : Bool
  offence : Offence
  premises : Premises
  «show» : Show
  day : Nat
  deriving DecidableEq, Repr

/-- The conditions of the misdemeanour. -/
def Case.committed (k : Case) : Prop :=
  match k.offence with
  | .premises => k.premises.breach
  | .fireworks => k.«show».breach

/-- Čl. 8 st. 2 and čl. 9: any fine within the range may be imposed on the legal person for its misdemeanour. (`enacted` is the
publication of the consolidated text; across legal orders no rule uses it.) -/
def cantonalFine : Norm Case (Qty .fening) :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o javnom redu i miru"
        gazette := "Službene novine Zeničko-dobojskog kantona 12/16 – prečišćeni tekst, 6/17, 10/21"
        article := "čl. 8 st. 2; čl. 9" }
    enacted := 20161205
    scope := fun k => k.legalPerson = true ∧ k.stage = .imposing ∧ k.committed ∧ 20161205 ≤ k.day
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
    cases k.offence <;> decide
  · intro h
    have h' : (km 500).val ≤ (km k.offence.range.1).val := h
    revert h'
    cases k.offence <;> decide

def noShow : Show := { staged := false, announced := false, banned := false, orderedMeasuresMissing := false }

/-- Order kept: no breach of čl. 8. -/
def quiet : Premises :=
  { ownPremises := true, safelyPossible := true, measuresTaken := true, disturbance := false, reported := false }

/-- A company that runs a bar let a brawl go on in it, though its staff could have acted without danger, and did not call the police. -/
def premisesCase : Case :=
  { stage := .imposing, legalPerson := true, offence := .premises, day := 20260901, «show» := noShow
    premises := { ownPremises := true, safelyPossible := true, measuresTaken := false, disturbance := true, reported := false } }

/-- A company that staged fireworks without announcing them. -/
def fireworksCase : Case :=
  { stage := .imposing, legalPerson := true, offence := .fireworks, day := 20260901, premises := quiet
    «show» := { staged := true, announced := false, banned := false, orderedMeasuresMissing := false } }

/-- Čl. 8 st. 2 allows a fine of 100 KM on the company; the ZP allows none under 500 KM. -/
theorem conflict_premises : GenuineConflictAt cantonalFine atLeast500 premisesCase :=
  ⟨collide_of_both ⟨rfl, rfl, ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩, by decide⟩ ⟨rfl, by decide⟩, unsettled⟩

/-- So does čl. 9 for the fireworks. -/
theorem conflict_fireworks : GenuineConflictAt cantonalFine atLeast500 fireworksCase :=
  ⟨collide_of_both ⟨rfl, rfl, ⟨rfl, Or.inl rfl⟩, by decide⟩ ⟨rfl, by decide⟩, unsettled⟩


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

end BihLaw.Findings.Bih2793CrossCheck
