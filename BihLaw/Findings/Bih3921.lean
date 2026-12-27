import BihLaw.Defects

/-!
# BIH-3921: a Brčko general partnership of legal persons only must have a member's surname in its name (Zakon o preduzećima čl. 13 st. 2)

Zakon o preduzećima Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 49/11, 11/20. Formalized in MH-2603.

* čl. 13 st. 2: 'Naziv preduzeća sadrži oznaku djelatnosti, sjedište preduzeća i sljedeće: 1. Naziv društva sa neograničenom odgovornošću sadrži prezime najmanje jednog člana, sa oznakom da postoje i drugi članovi i sa oznakom «d.n.o.» …, 2. Naziv komanditnog društva sadrži prezime
  najmanje jednog komplementara sa oznakom «k.d.» (komanditno društvo), i ne smije sadržati imena niti jednog komanditora'.
* čl. 3 st. 2: 'Društvo može osnovati domaće i strano, fizičko i pravno lice, osim ako zakonom nije drugačije određeno.' Čl. 85 and 87 st. 1 have rules for a general partnership 'u kojem niko od članova nije fizičko lice', čl. 128 st. 6 for a limited one whose 'komplementari … isključivo
  [su] pravna lica'. So the law does not reserve these forms for natural persons.
* čl. 59 st. 1: a general partnership has 'dva ili više lica'; čl. 117 st. 1: a limited one has at least one general and one limited partner.
* čl. 61 st. 1: the application has 'ime, prezime i adresu prebivališta ili naziv i sjedište članova društva'; čl. 5 st. 4 item 2: a founder's 'imenu i prezimenu …, a kada je osnivač pravno lice - o nazivu, sjedištu i matičnom broju'. A natural person has a surname, a legal person a name and a seat
  (`Member.surname`).
* čl. 17 st. 2: the court refuses the entry of a name that does not agree with the law; čl. 4 st. 1: without the entry there is no legal person.

**The reading.** 'Prezime' is the surname of a natural person, as in čl. 5 and 61. A surname that happens to stand in the name of a member company ('Hadžić d.o.o.') is part of that company's name, not the member's surname. If 'prezime' took in the name of a member that is a legal person,
the duty could be met (`meetable_if_name_counts`).
-/

namespace BihLaw.Findings.Bih3921

open BihLaw

/-- A partner, as čl. 5 st. 4 and 61 st. 1 describe one. -/
inductive Member where
  | natural (firstName surname : String)
  | legal (name seat : String)
  deriving DecidableEq

/-- The surname the law knows of a partner: only a natural person has one. -/
def Member.surname : Member → Option String
  | .natural _ s => some s
  | .legal _ _ => none

/-- What stands for a partner in the reading not taken: the surname, or the name of a legal person. -/
def Member.surnameOrName : Member → Option String
  | .natural _ s => some s
  | .legal n _ => some n

/-- 'd.n.o.' and 'k.d.'. -/
inductive Form where
  | general
  | limited
  deriving DecidableEq

/-- A partnership that is founded and applies for entry. -/
structure Partnership where
  form : Form
  /-- the members of a general partnership, or the general partners ('komplementari') of a limited one -/
  liable : List Member
  /-- the limited partners ('komanditori') -/
  limitedPartners : List Member

/-- The name chosen, by its parts. -/
structure Name where
  /-- the designation of the activity -/
  activity : Bool
  /-- the seat of the partnership -/
  seat : Bool
  /-- the names of persons it contains -/
  persons : List String
  /-- the words that there are other members (item 1) -/
  others : Bool
  /-- the mark of the form -/
  mark : Option Form

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article }

/-- A partnership in the sense of čl. 59 st. 1 or čl. 117 st. 1. -/
def IsPartnership (p : Partnership) : Prop :=
  match p.form with
  | .general => 2 ≤ p.liable.length ∧ p.limitedPartners = []
  | .limited => 1 ≤ p.liable.length ∧ 1 ≤ p.limitedPartners.length

/-- What čl. 13 st. 2 asks of the name, `sur` being what counts as a partner's surname. -/
def Contains (sur : Member → Option String) (p : Partnership) (n : Name) : Prop :=
  n.activity = true ∧ n.seat = true ∧ n.mark = some p.form ∧
  (∃ m ∈ p.liable, ∃ x, sur m = some x ∧ x ∈ n.persons) ∧
  (p.form = .general → n.others = true) ∧
  (∀ m ∈ p.limitedPartners, ∀ x, sur m = some x → x ∉ n.persons)

/-- Čl. 13 st. 2 items 1 and 2 (quoted above). Condition: a general or a limited partnership. -/
def nameWith (sur : Member → Option String) : Norm Partnership Name :=
  { source := src "čl. 13 st. 2", scope := IsPartnership, deontic := .duty (Contains sur) }

/-- The article as written. -/
def surnameInName : Norm Partnership Name := nameWith Member.surname

/-- No name is lawful whenever none of the fully liable partners is a natural person. -/
theorem impossible_without_natural (p : Partnership) (hp : IsPartnership p) (h : ∀ m ∈ p.liable, m.surname = none) :
    ImpossibleDutyAt surnameInName p := by
  refine ⟨Norm.applies_of_no_exceptions rfl hp, ?_⟩
  intro n hn
  obtain ⟨_, _, _, ⟨m, hm, x, hx, _⟩, _⟩ := hn
  rw [h m hm] at hx
  cases hx

def alfa : Member := .legal "Alfa d.o.o." "Brčko"
def beta : Member := .legal "Beta d.o.o." "Brčko"
def gama : Member := .legal "Gama d.o.o." "Brčko"

/-- The witness in words: two limited liability companies, Alfa and Beta, found a general partnership, as čl. 3 st. 2 and 87 st. 1 allow. Its name must contain the surname of one of them; neither has one. -/
theorem defect : ImpossibleDuty surnameInName :=
  ⟨⟨.general, [alfa, beta], []⟩, impossible_without_natural _ ⟨Nat.le_refl 2, rfl⟩ (by
    intro m hm
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
    rcases hm with rfl | rfl <;> rfl)⟩

/-- Item 2 has the same defect: a limited partnership whose only general partner is a company (čl. 128 st. 6). -/
theorem defect_limited : ImpossibleDutyAt surnameInName ⟨.limited, [alfa], [gama]⟩ :=
  impossible_without_natural _ ⟨Nat.le_refl 1, Nat.le_refl 1⟩ (by
    intro m hm
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
    subst hm; rfl)

/-! ## Controls -/

/-- One natural person among the members is enough for a lawful name. -/
theorem meetable_with_natural : ∃ n, Contains Member.surname ⟨.general, [alfa, .natural "Ana" "Anić"], []⟩ n :=
  ⟨⟨true, true, ["Anić"], true, some .general⟩, rfl, rfl, rfl,
    ⟨.natural "Ana" "Anić", by simp, "Anić", rfl, by simp⟩, fun _ => rfl, fun _ h => by cases h⟩

/-- The reading not taken: the name of a member company counts as its surname. The witness of `defect` then has a lawful name. -/
theorem meetable_if_name_counts : ∃ n, Contains Member.surnameOrName ⟨.general, [alfa, beta], []⟩ n :=
  ⟨⟨true, true, ["Alfa d.o.o."], true, some .general⟩, rfl, rfl, rfl,
    ⟨alfa, by simp, "Alfa d.o.o.", rfl, by simp⟩, fun _ => rfl, fun _ h => by cases h⟩

end BihLaw.Findings.Bih3921
