import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1974, cross-check (MH-1755)

Second formalization, written without reading `BihLaw.Findings.Bih1974` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1755 and the texts in `corpus/`. Corrected after the comparison: the blind version (commit "Blind second formalization")
dated the federal rule from 2014, where čl. 35 st. 2 names the Government only since 7/25 (8. 2. 2025); the day of the decision,
`federalniPrije2025` and what the Mostar articles show follow from that. Conflict, conditions and readings are as first written.

**The texts.**

* ZDK Zakon o lokalnoj samoupravi čl. 43 st. 4: "Ako se iz opravdanih razloga godišnji budžet za narednu godinu ne može donijeti prije
  početka godine za koju se donosi, vrši se privremeno finansiranje i to najduže za period od tri mjeseca." St. 5: "Odluku o
  privremenom finansiranju donosi općinsko vijeće u skladu sa zakonom."
* FBiH Zakon o budžetima čl. 35 st. 1: "Ukoliko Parlament ne donese budžet prije početka fiskalne godine privremeno se, na osnovu odluke o
  privremenom finansiranju, nastavlja finansiranje …". St. 2: "Odluku o privremenom finansiranju donosi Vlada." St. 3: "… najduže za
  prva tri mjeseca fiskalne godine." Čl. 38: "Odredbe člana 32. i čl. od 34. do 37. ovog zakona shodno primjenjuju kantoni, gradovi,
  općine i vanbudžetski fondovi."

**What the federal rule says for a municipality** turns on 'shodno' (`Citanje`).

* `poUlozi`: each body of čl. 35 is replaced by the municipality's body with its role, 'Parlament' by the council, 'Vlada' by the mayor
  ("izvršno-upravni organ općine", ZDK čl. 12 st. 2; "Izvršni organ", FBiH 49/06 čl. 14). For it: čl. 35 itself sets the two bodies
  apart, and gives the decision to the one that did not pass the budget; the FBiH debt law čl. 12 st. 4 lists "Vlada Federacije, vlada
  kantona, gradonačelnik i načelnik" as counterparts in temporary financing.
* `poNadleznosti`: only the rule that a decision is needed, its length and its limits carry over, and the body is the one the rules on
  local self-government name. Čl. 35a and 35b seem to speak for it: they let the mayor of Mostar take the decision
  "Izuzetno i isključivo" in 2014 and 2015, words that would be needless if a mayor took it anyway. But they were written when čl. 35
  st. 2 still said "Parlament": the exception was then one from the council's competence, which supports reading st. 2 by role.

7/25 čl. 1 put 'Vlada' in place of 'Parlament' in čl. 35 st. 2 and left čl. 38 alone; before it both laws named the council
(`no_collision_prije2025`). The claim rests on the first reading. `no_conflict_poNadleznosti` shows that nothing collides on the second.

**'U skladu sa zakonom'** (ZDK čl. 43 st. 5) tells the council how to decide; it does not say 'ako zakonom nije drugačije određeno', so
no `yields` is set. `settled_if_yields` shows what the pair would be if it were read so.

**Priority.** FBiH budgets law čl. 105: "U slučaju da su odredbe drugih zakona i propisa u suprotnosti sa ovim zakonom, primjenjivat će se
ovaj zakon." Across legal orders such a clause names the norm to apply and leaves the finding (`conflicts.md`, on čl. 113 of the
misdemeanour law). FBiH 49/06 čl. 58 st. 4 ended the cantonal provisions contrary to that law; its čl. 13, 15 and 18 (st. 2 limits the
spending before the budget) name no body for this decision, so it did not end čl. 43 st. 5.
-/

namespace BihLaw.Findings.Bih1974CrossCheck

open BihLaw

/-- Whose budget it is. -/
inductive Jedinica where
  | federacija
  | kanton
  | grad
  | opcina
  deriving Repr, DecidableEq

/-- Who takes the decision on temporary financing. -/
inductive Organ where
  /-- the legislature or council that passes the budget -/
  | predstavnicki
  /-- the Government, or the mayor of a city or municipality -/
  | izvrsni
  deriving Repr, DecidableEq

structure Situation where
  jedinica : Jedinica
  /-- on the territory of Zeničko-dobojski kanton (ZDK law čl. 1) -/
  uZDK : Bool
  /-- the day the decision is taken, `YYYYMMDD` -/
  danOdluke : Nat
  /-- the budget was passed before the year began -/
  budzetDonesenPrijePocetka : Bool
  /-- the month of the fiscal year in which financing without a budget is to run (1 = January) -/
  mjesec : Nat
  deriving Repr, DecidableEq

def zdkSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o lokalnoj samoupravi"
    gazette := "Službene novine Zeničko-dobojskog kantona 13/98, 8/00, 2/05", article := "čl. 43 st. 5" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26"
    article := "čl. 35 st. 2, čl. 38" }

/-- Čl. 43 st. 4: the reasons for which the budget could not be passed in time. -/
def opravdaniRazlozi : OpenTerm Situation where
  term := "opravdanih razloga"
  source := { zdkSource with article := "čl. 43 st. 4" }
  decidedBy := "općinsko vijeće"
  why := "The law does not say which reasons justify passing the budget late."

/-- ZDK čl. 43 st. 5 with st. 4: for a municipality of the canton whose budget, for justified reasons, was not passed before the year
began, the council takes the decision, for at most three months. In force from the eighth day after 28. 8. 1998 (čl. 59). -/
def kantonalni : Norm Situation Organ where
  source := zdkSource
  enacted := 19980905
  scope s := s.jedinica = .opcina ∧ s.uZDK = true ∧ s.budzetDonesenPrijePocetka = false ∧ 1 ≤ s.mjesec ∧ s.mjesec ≤ 3 ∧
    opravdaniRazlozi.Holds s
  deontic := .duty fun _ c => c = .predstavnicki

/-- How čl. 38 carries 'Vlada' of čl. 35 st. 2 over to a municipality ('shodno'). -/
inductive Citanje where
  /-- the body with the Government's role: the mayor -/
  | poUlozi
  /-- the body the rules on local self-government name -/
  | poNadleznosti
  deriving Repr, DecidableEq

/-- FBiH čl. 35 st. 1 to 3 with čl. 38: no budget before the fiscal year begins, the first three months, any unit of the Federation;
'Vlada' stands in st. 2 since 7/25 čl. 1 (31. 1. 2025, in force on the eighth day). It asks for no justified reasons. The Mostar rules of čl. 35a and 35b concern no unit of
the canton. On `poNadleznosti` the federal law leaves the body of a city or municipality open. -/
def federalni (r : Citanje) : Norm Situation Organ where
  source := fbihSource
  enacted := 20250208
  scope s := 20250208 ≤ s.danOdluke ∧ s.budzetDonesenPrijePocetka = false ∧ 1 ≤ s.mjesec ∧ s.mjesec ≤ 3
  deontic := .duty fun s c =>
    (r = .poNadleznosti ∧ (s.jedinica = .grad ∨ s.jedinica = .opcina)) ∨ c = .izvrsni

/-- A municipality of the canton that has no budget for 2026 on 1 January and decides that day. -/
def witness : Situation := ⟨.opcina, true, 20260101, false, 1⟩

/-- If the reasons for the delay are justified, the cantonal law has the council of the witness municipality take the decision and the
federal law, on the reading by role, the mayor. The two laws belong to different legal orders and neither yields. -/
theorem conflict (h : Determined [opravdaniRazlozi] witness) : GenuineConflict kantonalni (federalni .poUlozi) := by
  have ho : opravdaniRazlozi.Holds witness := h _ (List.mem_singleton.mpr rfl)
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, by decide, ho⟩,
    Norm.applies_of_no_exceptions rfl (by simp [federalni, witness]), ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  have hc : c = .predstavnicki := h1
  subst hc
  rcases h2 with ⟨h, _⟩ | h <;> cases h

/-- Čl. 35 st. 2 until 7/25, "Odluku o privremenom finansiranju donosi Parlament", read by role: the council. -/
def federalniPrije2025 : Norm Situation Organ :=
  { federalni .poUlozi with
    enacted := 20140101
    scope := fun s => 20140101 ≤ s.danOdluke ∧ s.danOdluke < 20250208 ∧ s.budzetDonesenPrijePocetka = false ∧
      1 ≤ s.mjesec ∧ s.mjesec ≤ 3
    deontic := .duty fun _ c => c = .predstavnicki }

/-- Control: before 7/25 the council's decision kept both laws. -/
theorem no_collision_prije2025 (s : Situation) : ¬ Collide kantonalni federalniPrije2025 s :=
  fun hc => hc.2.2 .predstavnicki ⟨rfl, rfl⟩

/-- Control: if 'shodno' leaves the body to the rules on local self-government, the council's decision keeps both laws. -/
theorem no_conflict_poNadleznosti : ¬ GenuineConflict kantonalni (federalni .poNadleznosti) := by
  intro ⟨_, ⟨hk, _, hn⟩, _⟩
  exact hn .predstavnicki ⟨rfl, Or.inl ⟨rfl, Or.inr hk.1.1⟩⟩

/-- Control: 'u skladu sa zakonom' read as a clause that gives way to the federal law would settle the pair. -/
theorem settled_if_yields :
    Settled (federalni .poUlozi) { kantonalni with yields := fun src => src.act = fbihSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, kantonalni, federalni, zdkSource, fbihSource])
  | posterior => exact absurd hp.1 (by simp [SameOrder, kantonalni, federalni, zdkSource, fbihSource])
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1974CrossCheck
