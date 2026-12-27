import BihLaw.Defects

/-!
# BIH-3921, cross-check (MH-2613)

Second formalization, written from the articles alone: Zakon o preduzećima Brčko distrikta Bosne i Hercegovine
(49/11, 11/20), čl. 13 st. 2 tač. 1 and 2, in a partnership whose (general) partners are all legal persons.
-/

namespace BihLaw.Findings.Bih3921CrossCheck

/-- A member as the law identifies it: a natural person by 'ime, prezime i adresu prebivališta', a legal person by
'naziv i sjedište' (čl. 61 st. 1; so also čl. 5 st. 4 tač. 2: 'imenu i prezimenu osnivača, … a kada je osnivač
pravno lice - o nazivu, sjedištu i matičnom broju tog pravnog lica'). -/
inductive Member where
  | natural (firstName surname : String)
  | legal (name seat : String)

/-- `x` is the member's surname. A legal person has none: the law gives it a name and a seat only. -/
def Member.HasSurname : Member → String → Prop
  | .natural _ surname, x => x = surname
  | .legal _ _, _ => False

/-- The four forms of čl. 3 st. 1. -/
inductive Form where
  | dno
  | kd
  | dd
  | doo
  deriving DecidableEq

/-- A company applying for entry in the Register. `unlimited` are the members liable with all their property (all
members of a d.n.o., the general partners of a k.d.), `limited` the limited partners of a k.d. -/
structure Company where
  form : Form
  unlimited : List Member
  limited : List Member

/-- A company name, by the parts čl. 13 st. 2 names. -/
structure Name where
  activity : Bool
  seat : Bool
  surnames : List String
  /-- 'sa oznakom da postoje i drugi članovi' -/
  othersMark : Bool
  /-- «d.n.o.», «k.d.», «d.d.», «d.o.o.» -/
  formMark : Form
  /-- names of limited partners it contains -/
  limitedPartnerNames : List String

/-- The company as the law lets it be founded. By anyone: 'Društvo može osnovati domaće i strano, fizičko i pravno
lice' (čl. 3 st. 2). A d.n.o. is a company 'dva ili više lica' (čl. 59 st. 1), which may have no natural person:
'društvo u kojem niko od članova nije fizičko lice' (čl. 87 st. 1). A k.d. has 'jedan ili više' general and 'jedan
ili više' limited partners (čl. 117 st. 1). No condition on the kind of member. -/
def WellFormed (s : Company) : Prop :=
  match s.form with
  | .dno => 2 ≤ s.unlimited.length ∧ s.limited = []
  | .kd => 1 ≤ s.unlimited.length ∧ 1 ≤ s.limited.length
  | _ => True

def src : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article := "čl. 13 st. 2" }

/-- The name contains the surname of at least one of `ms`. -/
def SurnameOf (ms : List Member) (c : Name) : Prop :=
  ∃ m ∈ ms, ∃ x ∈ c.surnames, m.HasSurname x

/-- Čl. 13 st. 2: 'Naziv preduzeća sadrži oznaku djelatnosti, sjedište preduzeća i sljedeće: 1. Naziv društva sa
neograničenom odgovornošću sadrži prezime najmanje jednog člana, sa oznakom da postoje i drugi članovi i sa oznakom
«d.n.o.» …, 2. Naziv komanditnog društva sadrži prezime najmanje jednog komplementara sa oznakom «k.d.» …, i ne
smije sadržati imena niti jednog komanditora, 3. … «d.d.» …, i 4. … «d.o.o.» …'. A name that does not comply is
refused entry (čl. 17 st. 2). Čl. 14 st. 3 lets a name hold the name of a person who is no founder, with their
approval, but that is not a member's surname. -/
def nameContents : Norm Company Name :=
  { source := src, scope := WellFormed,
    deontic := .duty fun s c =>
      c.activity = true ∧ c.seat = true ∧ c.formMark = s.form ∧
        match s.form with
        | .dno => SurnameOf s.unlimited c ∧ c.othersMark = true
        | .kd => SurnameOf s.unlimited c ∧ c.limitedPartnerNames = []
        | _ => True }

/-- Two companies found a d.n.o. -/
def twoCompanies : Company :=
  { form := .dno, unlimited := [.legal "A" "Brčko", .legal "B" "Brčko"], limited := [] }

/-- Two companies found a general partnership and apply for its entry. The law lets them (čl. 3 st. 2, čl. 87 st. 1),
its name must hold a member's surname, and neither member has one. -/
theorem defect : ImpossibleDuty nameContents := by
  refine ⟨twoCompanies, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, ?_⟩
  rintro c ⟨_, _, _, ⟨m, hm, x, _, hx⟩, _⟩
  simp only [twoCompanies, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl <;> exact hx

/-- The same for a limited partnership whose only general partner is a company. -/
theorem defect_kd (g l : Member) (hg : ∀ x, ¬ g.HasSurname x) :
    ImpossibleDutyAt nameContents { form := .kd, unlimited := [g], limited := [l] } := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨Nat.le_refl _, Nat.le_refl _⟩, ?_⟩
  rintro c ⟨_, _, _, ⟨m, hm, x, _, hx⟩, _⟩
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
  subst hm
  exact hg x hx

/-- Control: with one natural person among the members the duty can be met, so the defect lies in the all-legal
membership and not in the way compliance is written. -/
theorem natural_member_can_comply (f p : String) (m : Member) :
    ∃ c, ∀ d, nameContents.deontic = .duty d →
      d { form := .dno, unlimited := [.natural f p, m], limited := [] } c := by
  refine ⟨⟨true, true, [p], true, .dno, []⟩, fun d hd => ?_⟩
  cases hd
  exact ⟨rfl, rfl, rfl, ⟨_, List.mem_cons_self .., p, List.mem_cons_self .., rfl⟩, rfl⟩

end BihLaw.Findings.Bih3921CrossCheck
