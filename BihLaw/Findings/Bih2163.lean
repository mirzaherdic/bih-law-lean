import BihLaw.Defeasible

/-!
# BIH-2163 (rejected): questioning a juvenile deprived of liberty: the authorised officer ensures the presence of a parent, guardian or adoptive parent (FBiH Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku čl. 96 st. 4) vs the prosecutor may deny them presence (čl. 93 st. 4)

Službene novine Federacije BiH 7/14, 74/20. Formalized in MH-1607.

* Čl. 96 st. 4: "Ispitivanje maloljetnika vrši tužitelj ili uz odobrenje tužitelja ovlaštena službena osoba koja osigurava prisustvo roditelja, odnosno
  staratelja ili usvojitelja."
* Čl. 93 st. 4: "Tužitelj može uskratiti prisustvo roditeljima, odnosno staratelju ili usvojitelju maloljetnika ako je takva odluka u interesu
  maloljetnika i tada tužitelj radnje provodi u prisustvu predstavnika organa starateljstva ili predstavnika ustanove za smještaj maloljetnika."

**Why nothing collides.** Each paragraph says who acts.
* The duty to ensure the parent's presence is laid on the officer: 'koja osigurava' is feminine and refers to 'ovlaštena službena osoba', not to
  'tužitelj'. When the prosecutor questions, čl. 96 st. 4 asks for no parent.
* The denial of čl. 93 st. 4 comes with its own way of acting: 'i tada **tužitelj** radnje provodi' with the guardianship authority or the institution.
  It does not allow a questioning by the officer without the parents.
So whatever čl. 93 st. 4 allows, čl. 96 st. 4 permits (`not_genuine`). The rest of the act fits: čl. 96 st. 5 tells the juvenile of the right to be questioned in the
presence of counsel, a parent 'ili predstavnika organa starateljstva'; and čl. 88 st. 2 and 3, which apply čl. 96 st. 4 to the officer's questioning before
a police warning, replace the parents there by the guardianship authority when their presence is not in the juvenile's interest.

**Controls.** A conflict needs one of the two texts read against its words: that the prosecutor may leave the questioning without parents to the officer
(`conflict_if_delegated`), or that the duty of čl. 96 st. 4 binds the prosecutor too (`conflict_if_binds_prosecutor`).
-/

namespace BihLaw.Findings.Bih2163

open BihLaw

/-- The questioning of a juvenile. -/
structure Case where
  /-- preparatory proceedings are open ('radnjama u pripremnom postupku') -/
  preparatory : Bool
  /-- the juvenile is deprived of liberty (čl. 96) -/
  deprived : Bool
  deriving Repr

inductive Questioner where
  | prosecutor
  /-- 'ovlaštena službena osoba', with the prosecutor's leave -/
  | officer
  deriving DecidableEq, Repr

/-- Conduct: who questions, and who is present. -/
structure Questioning where
  by_ : Questioner
  /-- a parent, guardian or adoptive parent -/
  parentPresent : Bool
  /-- a representative of the guardianship authority or of the institution where the juvenile is placed -/
  representativePresent : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article }

/-- Čl. 93 st. 4: "ako je takva odluka u interesu maloljetnika". -/
def interest : OpenTerm Case :=
  { term := "u interesu maloljetnika", source := src "čl. 93 st. 4", decidedBy := "the prosecutor"
    why := "the law gives no criteria for when a parent's presence harms the juvenile" }

/-- Čl. 93 st. 4 (quoted above). Conditions encoded: preparatory proceedings; the denial is in the juvenile's interest. Allowed: the prosecutor acts
without the parents, with the representative. -/
def denial : Norm Case Questioning :=
  { source := src "čl. 93 st. 4"
    scope := fun c => c.preparatory = true ∧ interest.Holds c
    deontic := .permission fun _ q => q.by_ = .prosecutor ∧ q.parentPresent = false ∧ q.representativePresent = true }

/-- Čl. 96 st. 4 (quoted above). Condition encoded: deprivation of liberty. Compliant: an officer who questions has a parent present. -/
def ensured : Norm Case Questioning :=
  { source := src "čl. 96 st. 4"
    scope := fun c => c.deprived = true
    deontic := .duty fun _ q => q.by_ = .officer → q.parentPresent = true }

/-- The rejection: the questioning čl. 93 st. 4 allows is the prosecutor's, on which čl. 96 st. 4 puts no duty. -/
theorem not_genuine : ¬ GenuineConflict denial ensured := by
  intro ⟨_, ⟨_, _, q, hp, hn⟩, _⟩
  exact hn fun ho => Questioner.noConfusion (hp.1.symm.trans ho)

/-! ## Controls -/

/-- Deprived of liberty while preparatory proceedings are open. -/
def witness : Case := { preparatory := true, deprived := true }

/-- Čl. 93 st. 4 read as allowing also an officer's questioning without the parents. -/
def denialDelegated : Norm Case Questioning :=
  { denial with deontic := .permission fun _ q => q.parentPresent = false ∧ q.representativePresent = true }

/-- Čl. 96 st. 4 read as binding the prosecutor too. -/
def ensuredByAll : Norm Case Questioning :=
  { ensured with deontic := .duty fun _ q => q.parentPresent = true }

/-- Neither set of conditions contains the other, if the denial is ever in the interest of a juvenile at liberty. -/
theorem crossing {a b : Norm Case Questioning} (ha : a.scope = denial.scope) (hb : b.scope = ensured.scope)
    (h : interest.Holds { witness with deprived := false }) : ¬ MoreSpecific a b ∧ ¬ MoreSpecific b a := by
  constructor
  · refine not_moreSpecific_of (t := { witness with deprived := false }) ?_ ?_
    · rw [ha]; exact ⟨rfl, h⟩
    · rw [hb]; exact Bool.false_ne_true
  · refine not_moreSpecific_of (t := { witness with preparatory := false }) ?_ ?_
    · rw [hb]; exact rfl
    · rw [ha]; exact fun hs => Bool.false_ne_true hs.1

theorem conflict_if_delegated (h : interest.Holds witness) (h' : interest.Holds { witness with deprived := false }) :
    GenuineConflict denialDelegated ensured :=
  have hc := crossing (a := denialDelegated) (b := ensured) rfl rfl h'
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩, Norm.applies_of_no_exceptions rfl rfl, ⟨.officer, false, true⟩, ⟨rfl, rfl⟩,
      fun hn => Bool.false_ne_true (hn rfl)⟩,
    unsettled_within_act_of_incomparable rfl hc.1 hc.2 (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

theorem conflict_if_binds_prosecutor (h : interest.Holds witness) (h' : interest.Holds { witness with deprived := false }) :
    GenuineConflict denial ensuredByAll :=
  have hc := crossing (a := denial) (b := ensuredByAll) rfl rfl h'
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩, Norm.applies_of_no_exceptions rfl rfl, ⟨.prosecutor, false, true⟩, ⟨rfl, rfl, rfl⟩,
      fun hn => Bool.false_ne_true hn⟩,
    unsettled_within_act_of_incomparable rfl hc.1 hc.2 (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

end BihLaw.Findings.Bih2163
