import BihLaw.Defects

/-!
# BIH-4291: the grounds for training for life and work are established by 'komisija iz člana 9.' (čl. 25 st. 1), and čl. 9 has no commission any more

`impossible_duty`. Unsko-sanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (9/26 consolidated, 13/26 applied by the project). Formalized in MH-3738.

* Čl. 24: 'Pravo na osposobljavanje za život i rad ostvaruju djeca ometena u psihičkom razvoju i odrasle osobe sa umanjenim psihofizičkim sposobnostima na način i pod uvjetima utvrđenim ovim i federalnim zakonom.'
* Čl. 25 st. 1: 'Utvrđivanje postojanja osnove za osposobljavanje za život i rad vrši komisija iz člana 9. ovog Zakona.'
* Čl. 9 (since 1 September 2026): 'Nalaz i mišljenje o nesposobnosti za rad lica iz člana 23. tačka 1. federalnog zakona u prvom i drugom stepenu daje Institut za medicinsko vještačenje zdravstvenog stanja.'
* Čl. 9 st. 2 in 9/26, deleted by 13/26 čl. 2: 'Stručnu Komisiju za procjenu i određivanje podrške djeci sa poteškoćama u razvoju … obrazuje u prvom stepenu ministar …'

**The reading** (`Reading.letter`): the grounds are established by a commission that čl. 9 sets up or names, and by nobody else. Since 1 September 2026 there is none.

**Controls.** The duty can be met
* if 'komisija iz člana 9.' now means the Institute (`meetable_by_institute`), the reading taken in BIH-4290 for čl. 115. It is weaker here: čl. 115 asks for the very opinion čl. 9 gives, on unfitness for work, and čl. 25 for another finding, whether a
  person can be trained. In Tuzlanski kanton the law itself gives the Institute that finding (čl. 8), but for children an expert commission (čl. 9);
* if an expert commission under another regulation counts (`meetable_by_other_commission`): čl. 25 st. 2 leaves 'način rada stručne i ljekarske komisije' to a rulebook, and FBiH 36/99 čl. 24 st. 2 has expert commissions by cantonal regulation;
* before 1 September 2026 (`meetable_before`).
No words of the law choose one of them.

Modelling choices. Conduct: the body that establishes the grounds, or none.
-/

namespace BihLaw.Findings.Bih4291

open BihLaw

inductive Body where
  /-- Institut za medicinsko vještačenje zdravstvenog stanja -/
  | institute
  /-- the expert commission for children of čl. 9 st. 2 of 9/26 -/
  | childrenCommission
  /-- an expert commission under another regulation -/
  | otherCommission
  /-- the centre for social work -/
  | centre
  deriving DecidableEq, Repr

inductive Group where
  /-- 'djeca ometena u psihičkom razvoju' -/
  | child
  /-- 'odrasle osobe sa umanjenim psihofizičkim sposobnostima' -/
  | adult
  | other
  deriving DecidableEq, Repr

/-- A person for whom training for life and work is asked. -/
structure Claim where
  group : Group
  /-- a request for the right was made (čl. 109) -/
  requested : Bool
  /-- day on which the grounds are to be established (YYYYMMDD) -/
  date : Nat
  deriving DecidableEq, Repr

/-- The commissions čl. 9 sets up on a day (13/26 čl. 2, 8). -/
def commissions (date : Nat) : List Body := if date < 20260901 then [.childrenCommission] else []

inductive Reading where
  /-- a commission that čl. 9 sets up -/
  | letter
  /-- or the Institute, which čl. 9 names -/
  | institute
  /-- or an expert commission under another regulation -/
  | otherCommission
  deriving DecidableEq, Repr

def Competent : Reading → Nat → Body → Prop
  | .letter, d, b => b ∈ commissions d
  | .institute, d, b => b ∈ commissions d ∨ b = .institute
  | .otherCommission, d, b => b ∈ commissions d ∨ b = .otherCommission

/-- Čl. 25 st. 1. Conditions: a person of one of the two groups of čl. 24 asks for the right. Compliant: the grounds are established, by the competent body. -/
def establish (r : Reading) : Norm Claim (Option Body) :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law
                act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
                gazette := "Službeni glasnik Unsko-sanskog kantona 9/26 – prečišćeni tekst, 13/26", article := "čl. 25 st. 1" }
    scope := fun s => s.requested = true ∧ (s.group = .child ∨ s.group = .adult)
    deontic := .duty fun s c => ∃ b, c = some b ∧ Competent r s.date b }

/-- In December 2026 the parents of a child with an intellectual disability ask for the training. -/
def witness : Claim := { group := .child, requested := true, date := 20261210 }

/-- **The defect.** The grounds are to be established by a commission of čl. 9, and čl. 9 sets up none. -/
theorem defect : ImpossibleDuty (establish .letter) :=
  ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    fun _ ⟨_, _, h⟩ => nomatch (show _ ∈ ([] : List Body) from h)⟩

/-- So for every claim since 1 September 2026, children and adults. -/
theorem impossible_since_september (s : Claim) (h : (establish .letter).applies s) (hd : 20260901 ≤ s.date) :
    ImpossibleDutyAt (establish .letter) s := by
  refine ⟨h, fun _ ⟨b, _, hb⟩ => ?_⟩
  have hb : b ∈ commissions s.date := hb
  simp [commissions, Nat.not_lt.mpr hd] at hb

/-! ## Controls -/

theorem meetable_before (s : Claim) (hd : s.date < 20260901) : ¬ ImpossibleDutyAt (establish .letter) s := fun hi =>
  hi.2 (some .childrenCommission) ⟨_, rfl, by
    show _ ∈ commissions s.date
    simp [commissions, hd]⟩

theorem meetable_by_institute : ¬ ImpossibleDuty (establish .institute) :=
  not_impossibleDuty_of_meetable (n := establish .institute) rfl fun _ _ => ⟨some .institute, _, rfl, Or.inr rfl⟩

theorem meetable_by_other_commission : ¬ ImpossibleDuty (establish .otherCommission) :=
  not_impossibleDuty_of_meetable (n := establish .otherCommission) rfl fun _ _ => ⟨some .otherCommission, _, rfl, Or.inr rfl⟩

end BihLaw.Findings.Bih4291
