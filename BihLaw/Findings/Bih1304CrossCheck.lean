import BihLaw.Patterns.Numeric

/-!
# BIH-1304, cross-check (MH-1279)

Second formalization, written without reading `BihLaw.Findings.Bih1304` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1279 and the text in
`corpus/canton-zapadnohercegovacki/zakon-o-placama-i-naknadama-korisnika-proracuna-zupanije-zapadnohercegovacke/`.

**The text.**

* Čl. 3: "Pri određivanju iznosa plaća i naknada za korisnike proračuna primjenjivat će se sljedeća načela: a) Jednaka plaća za isto
  radno mjesto: sukladno ovom načelu zaposleni u tijelima državne službe i osnovnim i srednjim školama Županije, koji obavljaju
  poslove istog radnog mjesta, odnosno iste ili slične poslove imaju pravu na istu osnovnu plaću po vrsti i stupnju stručne spreme".
* Čl. 47 st. 1, employees of primary schools, row IV: "Pedagog, psiholog, defektolog, edukacijski rehabilitator, logoped, socijalni
  radnik, knjižničar, tajnik | VSS-VII/1 drugi ciklus visokog obrazovanja- magistar struke | 4,30".
* Čl. 48 st. 1, employees of secondary schools, row IV: "Pedagog, psiholog, defektolog, socijalni radnik, edukacijski rehabilitator,
  koordinator praktične nastave, tajnik, knjižničar | Visoka stručna sprema – VII/1., Drugi ciklus visokog obrazovanja – Magistar | 4,40".
* Čl. 47 st. 2, 48 st. 2: the basic salary 'utvrđuje se prema članku 6.'. Čl. 6 st. 1: "Osnovna plaća utvrđuje se množenjem osnovice
  za plaću iz članka 5. ovoga Zakona i boda za obračun plaće s utvrđenim koeficijentom platnog razreda i tako utvrđeni iznos uvećava
  se za 0,5% za svaku započetu godinu radnog staža …, a najviše do 20%."
* Čl. 6 st. 2 and 3: where the product is less than 70 % of the average net salary in the Federation, that 70 % is paid instead.

**Reading.**

* The principle is a duty, not only a guide: 'primjenjivat će se' and 'imaju pravu na istu osnovnu plaću'. It names the primary and
  the secondary schools together, so it reaches across the two kinds of school. It is not a general rule the tables were meant to
  displace: nothing in čl. 46 to 48 departs from it, čl. 46 repeats 'po vrsti i stupnju stručne spreme', and each has cases the
  other lacks (the state bodies; a pair at different posts), so *lex specialis* does not order them.
* 'Isto radno mjesto' is the post the tables name. Čl. 2 e) defines the post as a position in the 'Pravilnik o unutarnjem ustrojstvu',
  and each school has its own; but 'odnosno iste ili slične poslove' and the naming of several employers rule out reading the
  principle as confined to one employer's rulebook.
* The seniority supplement is part of the basic salary (čl. 6 st. 1) and personal. The principle speaks of the post and the
  qualification, so it is read, in the act's favour, as asking for equal amounts only at equal seniority.
* Amounts are for full working time, as čl. 6 st. 4 expresses the basic salary; the proportional part of st. 5 comes after them.
* The base and the point cannot even out the coefficients: the Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026.
  godinu, čl. 29 st. (2), sets one base, 680,00 KM, and one point, 1,00, for 'zaposlenike osnovnih i srednjih škola Županije' (1,10 is
  only for 'namještenike').
-/

namespace BihLaw.Findings.Bih1304CrossCheck

open BihLaw BihLaw.Patterns

inductive Employer where
  | stateServiceBody | primarySchool | secondarySchool
  /-- any other user of the budget (čl. 1 st. 1), whom čl. 3 tač. a does not name -/
  | other
  deriving DecidableEq, Repr

/-- The posts of čl. 47 st. 1 and 48 st. 1. -/
inductive Post where
  | ravnatelj | pomocnikRavnatelja | voditeljSmjene | ucitelj | nastavnik
  | pedagog | psiholog | defektolog | edukacijskiRehabilitator | logoped | socijalniRadnik | knjiznicar | tajnik
  | koordinatorPrakticneNastave | racunovoda | knjigovoda | koordinatorEMatice | pomocnikUNastavi
  | strukovniUcitelj | suradnikUNastavi | riznicar | operaterNaRacunalu
  | domar | lozac | portir | nocniCuvar | kucniMajstor | spremacica
  /-- a post outside the two tables -/
  | drugo
  deriving DecidableEq, Repr

/-- 'Stupanj stručne spreme'. `vss` is VII/1 or the second cycle (magistar struke). -/
inductive Degree where
  | vss | vsVI | vkv | sss | kv | pk | nss
  deriving DecidableEq, Repr

structure Employee where
  employer : Employer
  post : Post
  degree : Degree
  /-- 'vrsta stručne spreme': the field of the qualification, by a number -/
  field : Nat
  /-- 'započeta godina radnog staža' -/
  yearsBegun : Nat
  deriving DecidableEq, Repr

structure Situation where
  first : Employee
  second : Employee
  /-- the two do 'iste ili slične poslove' though their posts differ; a judgment the witness does not use (it is `false` there) -/
  similarWork : Bool
  /-- the base of čl. 5 st. 1, in fening -/
  base : Nat
  /-- the point of čl. 5 st. 2, in hundredths -/
  point : Nat
  /-- the gross salary, in fening, that gives 70 % of the Federation's average net salary (čl. 6 st. 2) -/
  floor : Nat
  deriving DecidableEq, Repr

/-- The basic salaries fixed for the two, each in fening × 100 (point) × 100 (coefficient) × 1000 (supplement), so exact. -/
structure Salaries where
  first : Nat
  second : Nat
  deriving DecidableEq, Repr

/-- The coefficients of čl. 47 st. 1, in hundredths; `none` where the table has no such post and degree. -/
def primaryCoefficient : Post → Degree → Option Nat
  | .ravnatelj, .vss | .ravnatelj, .vsVI => some 520
  | .pomocnikRavnatelja, .vss => some 440
  | .ucitelj, .vss | .ucitelj, .vsVI => some 430
  | .pedagog, .vss | .psiholog, .vss | .defektolog, .vss | .edukacijskiRehabilitator, .vss | .logoped, .vss
  | .socijalniRadnik, .vss | .knjiznicar, .vss | .tajnik, .vss => some 430
  | .racunovoda, .vss | .koordinatorEMatice, .vss | .pomocnikUNastavi, .vss => some 420
  | .pomocnikRavnatelja, .vsVI => some 390
  | .knjiznicar, .vsVI | .tajnik, .vsVI => some 380
  | .pomocnikUNastavi, .vsVI | .racunovoda, .vsVI | .koordinatorEMatice, .vsVI => some 370
  | .racunovoda, .sss | .tajnik, .sss | .koordinatorEMatice, .sss => some 320
  | .domar, d | .lozac, d | .portir, d | .nocniCuvar, d => if d = .vss ∨ d = .vsVI then none else some 260
  | .spremacica, .nss => some 230
  | _, _ => none

/-- The coefficients of čl. 48 st. 1, in hundredths. -/
def secondaryCoefficient : Post → Degree → Option Nat
  | .ravnatelj, .vss => some 520
  | .pomocnikRavnatelja, .vss | .voditeljSmjene, .vss => some 460
  | .nastavnik, .vss => some 450
  | .pedagog, .vss | .psiholog, .vss | .defektolog, .vss | .socijalniRadnik, .vss | .edukacijskiRehabilitator, .vss
  | .koordinatorPrakticneNastave, .vss | .tajnik, .vss | .knjiznicar, .vss => some 440
  | .knjigovoda, .vss | .pomocnikUNastavi, .vss | .koordinatorEMatice, .vss => some 420
  | .tajnik, .vsVI | .knjiznicar, .vsVI => some 380
  | .knjigovoda, .vsVI | .strukovniUcitelj, .vsVI | .koordinatorEMatice, .vsVI => some 370
  | .strukovniUcitelj, .vkv | .suradnikUNastavi, .vkv => some 340
  | .knjigovoda, .sss | .tajnik, .sss | .riznicar, .sss | .operaterNaRacunalu, .sss | .koordinatorEMatice, .sss => some 320
  | .kucniMajstor, d | .domar, d | .lozac, d | .portir, d | .nocniCuvar, d => if d = .vss ∨ d = .vsVI then none else some 260
  | .spremacica, .nss => some 230
  | _, _ => none

/-- Čl. 6 st. 1: base × point × coefficient, plus 0,5 % for each year begun, at most 20 %. -/
def basicSalary (base point coefficient years : Nat) : Nat :=
  base * point * coefficient * (1000 + 5 * min years 40)

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26"
    article }

/-- Employers čl. 3 tač. a names. -/
def Named (e : Employer) : Prop := e ≠ .other

/-- Čl. 3 tač. a. Conditions: both 'zaposleni u tijelima državne službe i osnovnim i srednjim školama Županije'; 'poslove istog radnog
mjesta, odnosno iste ili slične poslove'; the same 'vrsta i stupanj stručne spreme'. Content: 'istu osnovnu plaću' (at equal
seniority). -/
def equalPay : Norm Situation Salaries where
  source := src "čl. 3 tač. a"
  enacted := 20260618
  scope s := Named s.first.employer ∧ Named s.second.employer ∧
    (s.first.post = s.second.post ∨ s.similarWork = true) ∧
    s.first.degree = s.second.degree ∧ s.first.field = s.second.field
  deontic := .duty fun s c => s.first.yearsBegun = s.second.yearsBegun → c.first = c.second

/-- Čl. 6 st. 2 and 3: a product of base, point and coefficient below the floor is not paid; the floor is. -/
def floorException : Exception Situation where
  source := src "čl. 6 st. 2, 3"
  holds s := (∃ k, primaryCoefficient s.first.post s.first.degree = some k ∧ s.base * s.point * k < s.floor * 10000) ∨
    (∃ k, secondaryCoefficient s.second.post s.second.degree = some k ∧ s.base * s.point * k < s.floor * 10000)

/-- Čl. 47 st. 1 and 48 st. 1 with čl. 6 st. 1, for a pair of employees. Conditions: the first employed in a primary school at a post and
degree of the table of čl. 47, the second in a secondary school at one of the table of čl. 48. Content: each gets the salary of the
own table's coefficient. -/
def tables : Norm Situation Salaries where
  source := src "čl. 47 st. 1, čl. 48 st. 1, čl. 6 st. 1"
  enacted := 20260618
  scope s := s.first.employer = .primarySchool ∧ s.second.employer = .secondarySchool ∧
    (primaryCoefficient s.first.post s.first.degree).isSome = true ∧
    (secondaryCoefficient s.second.post s.second.degree).isSome = true
  exceptions := [floorException]
  deontic := .duty fun s c =>
    (∀ k, primaryCoefficient s.first.post s.first.degree = some k →
      c.first = basicSalary s.base s.point k s.first.yearsBegun) ∧
    (∀ k, secondaryCoefficient s.second.post s.second.degree = some k →
      c.second = basicSalary s.base s.point k s.second.yearsBegun)

/-- The posts the claim names. -/
def Claimed (p : Post) : Prop := p = .pedagog ∨ p = .psiholog ∨ p = .knjiznicar ∨ p = .tajnik

/-- Two employees at post `p` with the same university degree and seniority, one in a primary, one in a secondary school. -/
def pair (p : Post) (field years base point floor : Nat) : Situation :=
  ⟨⟨.primarySchool, p, .vss, field, years⟩, ⟨.secondarySchool, p, .vss, field, years⟩, false, base, point, floor⟩

/-- For each post the claim names, whatever the field, the seniority, the (positive) base and the point, the two norms collide as soon
as the lower salary is not under the floor of čl. 6 st. 2. -/
theorem collide_pair {p : Post} (hp : Claimed p) (field years base point floor : Nat)
    (hpos : 0 < base * point) (hfl : floor * 10000 ≤ base * point * 430) :
    Collide equalPay tables (pair p field years base point floor) := by
  have h₁ : primaryCoefficient p .vss = some 430 := by rcases hp with h | h | h | h <;> subst h <;> rfl
  have h₂ : secondaryCoefficient p .vss = some 440 := by rcases hp with h | h | h | h <;> subst h <;> rfl
  refine ⟨⟨⟨by simp [Named, pair], by simp [Named, pair], Or.inl rfl, rfl, rfl⟩, fun _ he => by cases he⟩,
    ⟨⟨rfl, rfl, ?_, ?_⟩, ?_⟩, ?_⟩
  · simp [pair, h₁]
  · simp [pair, h₂]
  · intro e he
    have : e = floorException := by simpa [tables] using he
    subst this
    rintro (⟨k, hk, hlt⟩ | ⟨k, hk, hlt⟩)
    · simp only [pair, h₁, Option.some.injEq] at hk hlt
      subst hk; omega
    · simp only [pair, h₂, Option.some.injEq] at hk hlt
      subst hk; omega
  · rintro c ⟨heq, hc₁, hc₂⟩
    have e₁ : c.first = basicSalary base point 430 years := hc₁ 430 h₁
    have e₂ : c.second = basicSalary base point 440 years := hc₂ 440 h₂
    have e : c.first = c.second := heq rfl
    rw [e₁, e₂] at e
    have hlt : base * point * 430 < base * point * 440 := by omega
    have hsup : 0 < 1000 + 5 * min years 40 := by omega
    unfold basicSalary at e
    exact Nat.ne_of_lt (Nat.mul_lt_mul_of_pos_right hlt hsup) e

/-- Neither norm is the narrower one: two pedagogues of state service bodies are only under čl. 3, a primary school's pedagogue and a
secondary school's cleaner only under the tables. Both are of one act and no clause orders them. -/
theorem unsettled : ¬ Settled equalPay tables ∧ ¬ Settled tables equalPay :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of
      (t := ⟨⟨.stateServiceBody, .pedagog, .vss, 0, 0⟩, ⟨.stateServiceBody, .pedagog, .vss, 0, 0⟩, false, 68000, 100, 0⟩)
      ⟨nofun, nofun, Or.inl rfl, rfl, rfl⟩ (fun h => nomatch h.1))
    (not_moreSpecific_of
      (t := ⟨⟨.primarySchool, .pedagog, .vss, 0, 0⟩, ⟨.secondarySchool, .spremacica, .nss, 0, 0⟩, false, 68000, 100, 0⟩)
      ⟨rfl, rfl, rfl, rfl⟩ (fun h => h.2.2.1.elim (fun e => nomatch e) (fun e => nomatch e)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Two pedagogues with the same master's degree and ten years begun, one in a primary and one in a secondary school of the canton, at the
base of 680,00 KM and the point of 1,00 set for 2026. The tables give 2.924,00 KM and 2.992,00 KM before the supplement, and čl. 3 tač. a the
same basic salary. (The floor of 2.000,00 KM gross is only an example; any up to 2.924,00 KM gives the same, `collide_pair`.) -/
theorem conflict : GenuineConflict equalPay tables :=
  ⟨pair .pedagog 1 10 68000 100 200000,
    collide_pair (Or.inl rfl) 1 10 68000 100 200000 (by decide) (by decide), unsettled⟩

end BihLaw.Findings.Bih1304CrossCheck
