import BihLaw.Definitions

/-!
# BIH-3839: 'nerezident' defined twice (RS Zakon o porezu na dobit čl. 2 t. 2 against čl. 3a st. 2)

Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25. Formalized in MH-2580; `definition_defect`, failure `unsatisfiable`.

* čl. 2: "Pojmovi u smislu ovog zakona imaju sljedeće značenje: 1) pravno lice je lice koje je registrovano za samostalno obavljanje djelatnosti radi
  sticanja dobiti u skladu sa zakonima Republike Srpske, 2) nerezident je pravno lice koje ima sjedište u inostranstvu,"
* čl. 3a st. 2, inserted by 1/17: "Nerezident je lice čije se sjedište, odnosno mjesto stvarne uprave i nadzora poslovanja nalazi izvan teritorije Bosne i
  Hercegovine."
* čl. 3a st. 1: a resident is a legal person that meets one of two conditions, its seat in the RS register "ili" its effective management in the RS.

1/17 left čl. 2 t. 2 as it was; its čl. 12 even wrote the word 'nerezident' into it. No other article defines the term.

**The readings.** Two choices are open, and the definitions fail on every combination (`defect`):
* 'odnosno' (`Odnosno`): either abroad is enough (`either`), both must be abroad (`both`), or it corrects the first word, so that only the management counts
  (`management`).
* 'pravno lice' in čl. 2 t. 2 (`LegalPerson`): the ordinary word, or the term of t. 1, a person registered under RS laws.
A third choice is whether both definitions stand. If čl. 3a st. 2, the later one, replaced čl. 2 t. 2, the term is determined (`replaced_determined`). No words
of 1/17 say so, and two provisions of one act are not ordered by their dates.
-/

namespace BihLaw.Findings.Bih3839

open BihLaw BihLaw.Definitions

def zpd (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

inductive Term where
  | pravnoLice
  | nerezident
  deriving DecidableEq, Repr

inductive Place where
  | rs
  | fbihOrBrcko
  | abroad
  deriving DecidableEq, Repr

/-- A company (a legal person in the ordinary sense; the act taxes 'dobit pravnih lica', čl. 1). -/
structure Company where
  /-- 'registrovano … u skladu sa zakonima Republike Srpske' (čl. 2 t. 1) -/
  registeredInRS : Bool
  /-- 'sjedište' -/
  seat : Place
  /-- 'mjesto stvarne uprave i nadzora poslovanja' -/
  management : Place
  deriving DecidableEq, Repr

inductive Odnosno where
  | either
  | both
  | management
  deriving DecidableEq, Repr

inductive LegalPerson where
  | ordinary
  | asDefined
  deriving DecidableEq, Repr

/-- čl. 2 t. 1 (quoted above). -/
def defLegalPerson : Definition Term Company :=
  { term := .pravnoLice, source := zpd "čl. 2 tač. 1", scope := "u smislu ovog zakona",
    quote := "pravno lice je lice koje je registrovano za samostalno obavljanje djelatnosti radi sticanja dobiti u skladu sa zakonima Republike Srpske",
    meaning := fun _ x => x.registeredInRS }

/-- čl. 2 t. 2 (quoted above). 'U inostranstvu' is outside Bosnia and Herzegovina, as čl. 3 st. 1 t. 1 lists it beside the RS, the Federation and Brčko. -/
def def2 (p : LegalPerson) : Definition Term Company :=
  { term := .nerezident, source := zpd "čl. 2 tač. 2", scope := "u smislu ovog zakona",
    quote := "nerezident je pravno lice koje ima sjedište u inostranstvu",
    meaning := fun m x => (match p with
      | .ordinary => true
      | .asDefined => m .pravnoLice x) && decide (x.seat = .abroad) }

/-- čl. 3a st. 2 (quoted above). -/
def def3a (o : Odnosno) : Definition Term Company :=
  { term := .nerezident, source := zpd "čl. 3a st. 2", scope := "",
    quote := "Nerezident je lice čije se sjedište, odnosno mjesto stvarne uprave i nadzora poslovanja nalazi izvan teritorije Bosne i Hercegovine.",
    meaning := fun _ x => match o with
      | .either => decide (x.seat = .abroad) || decide (x.management = .abroad)
      | .both => decide (x.seat = .abroad) && decide (x.management = .abroad)
      | .management => decide (x.management = .abroad) }

def readings (o : Odnosno) (p : LegalPerson) : List Reading := [
  { words := "sjedište, odnosno mjesto stvarne uprave i nadzora poslovanja",
    source := zpd "čl. 3a st. 2",
    taken := match o with
      | .either => "one of the two abroad is enough"
      | .both => "both must be abroad"
      | .management => "'odnosno' corrects 'sjedište': only the place of effective management counts",
    why := "'odnosno' joins alternatives, adds or corrects in the language of statutes, and the act does not say which. The definitions fail on each." },
  { words := "nerezident je pravno lice",
    source := zpd "čl. 2 tač. 2",
    taken := match p with
      | .ordinary => "a legal person in the ordinary sense, wherever registered"
      | .asDefined => "the term of t. 1, a person registered under the laws of the RS",
    why := "t. 1 defines the word for the whole act, but hardly any foreign company is registered under RS laws, so t. 2 evidently has the ordinary word. The definitions fail on each." }]

def nerezident (o : Odnosno) (p : LegalPerson) : DefinitionSet Term Company :=
  { defs := [defLegalPerson, def2 p, def3a o],
    defined := by
      intro t
      cases t
      · exact ⟨defLegalPerson, by simp, rfl⟩
      · exact ⟨def2 p, by simp, rfl⟩,
    readings := readings o p }

/-- Registered in Banja Luka, managed from Vienna. -/
def managedFromVienna : Company := { registeredInRS := true, seat := .rs, management := .abroad }

/-- Seat in Vienna, managed from Banja Luka. -/
def managedFromBanjaLuka : Company := { registeredInRS := false, seat := .abroad, management := .rs }

/-- Seat and management in Vienna. -/
def viennese : Company := { registeredInRS := false, seat := .abroad, management := .abroad }

/-- Two definitions of the term that give a company opposite answers leave no meaning. -/
theorem fails_on {o : Odnosno} {p : LegalPerson} (x : Company)
    (h : ∀ m : Term → Company → Bool, m .pravnoLice x = x.registeredInRS → (def2 p).meaning m x ≠ (def3a o).meaning m x) :
    DefinitionUnsatisfiable (nerezident o p) := by
  apply unsatisfiable_of
  intro m hm
  have h0 : m .pravnoLice x = x.registeredInRS := congrFun (hm defLegalPerson (by simp [nerezident])) x
  have h1 : m .nerezident x = (def2 p).meaning m x := congrFun (hm (def2 p) (by simp [nerezident])) x
  have h2 : m .nerezident x = (def3a o).meaning m x := congrFun (hm (def3a o) (by simp [nerezident])) x
  exact h m h0 (h1.symm.trans h2)

/-- **The defect**, on every reading of 'odnosno' and of 'pravno lice'. The witnesses:
* one place abroad is enough, or only the management counts: the company of Banja Luka managed from Vienna is a non-resident by čl. 3a st. 2 and not by čl. 2
  t. 2, since its seat is in the RS;
* both must be abroad: the company of Vienna managed from Banja Luka is a non-resident by čl. 2 t. 2 and not by čl. 3a st. 2 (if t. 2 means the term of t. 1:
  a wholly Viennese company is one by čl. 3a st. 2 and not by čl. 2 t. 2). -/
theorem defect (o : Odnosno) (p : LegalPerson) : DefinitionUnsatisfiable (nerezident o p) := by
  cases o with
  | either => exact fails_on managedFromVienna (by intro m _; cases p <;> simp [def2, def3a, managedFromVienna])
  | management => exact fails_on managedFromVienna (by intro m _; cases p <;> simp [def2, def3a, managedFromVienna])
  | both =>
    cases p with
    | ordinary => exact fails_on managedFromBanjaLuka (by intro m _; simp [def2, def3a, managedFromBanjaLuka])
    | asDefined => exact fails_on viennese (by intro m h; simp [def2, def3a, viennese] at h ⊢; exact h)

/-! ## What follows, and the reading not taken -/

/-- Čl. 3a st. 1: 'jedan od sljedećih uslova', the seat in the RS register or the management in the RS. -/
def resident (x : Company) : Bool := decide (x.seat = .rs) || decide (x.management = .rs)

/-- Where one place abroad is enough, čl. 3a makes the company of Banja Luka managed from Vienna a resident and a non-resident at once: taxed on its world
profit (čl. 3 st. 1 t. 1) and on income from the RS only (t. 5). -/
theorem resident_and_nonresident (m : Term → Company → Bool) :
    resident managedFromVienna = true ∧ (def3a .either).meaning m managedFromVienna = true := by
  constructor <;> rfl

/-- Where both must be abroad, čl. 3a is consistent in itself. -/
theorem both_disjoint (m : Term → Company → Bool) (x : Company) (h : (def3a .both).meaning m x = true) : resident x = false := by
  simp only [def3a, Bool.and_eq_true, decide_eq_true_eq] at h
  simp [resident, h.1, h.2]

/-- The set if čl. 3a st. 2 had replaced čl. 2 t. 2. -/
def replaced (o : Odnosno) : DefinitionSet Term Company :=
  { defs := [defLegalPerson, def3a o],
    defined := by
      intro t
      cases t
      · exact ⟨defLegalPerson, by simp, rfl⟩
      · exact ⟨def3a o, by simp, rfl⟩ }

/-- Then a meaning satisfies the definitions … -/
theorem replaced_satisfiable (o : Odnosno) : ¬ DefinitionUnsatisfiable (replaced o) :=
  not_unsatisfiable_of_satisfied
    (m := fun t => match t with
      | .pravnoLice => fun x => x.registeredInRS
      | .nerezident => (def3a o).meaning (fun _ _ => false)) (by
    intro d hd
    simp only [replaced, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

/-- … and it is the only one. -/
theorem replaced_determined (o : Odnosno) : (replaced o).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  · exact (h₁ defLegalPerson (by simp [replaced])).trans (h₂ defLegalPerson (by simp [replaced])).symm
  · exact (h₁ (def3a o) (by simp [replaced])).trans (h₂ (def3a o) (by simp [replaced])).symm

end BihLaw.Findings.Bih3839
