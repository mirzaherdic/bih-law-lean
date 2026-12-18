import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0474, cross-check (MH-576)

Second formalization, written without reading `BihLaw.Findings.Bih0474` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-576 and the texts in
`corpus/fbih/zakon-o-porezu-na-dobit/` (the Tax Administration's unofficial consolidation of 15/16 and 15/20),
`corpus/fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dobit/` (its unofficial consolidation to 39/26) and
`corpus/fbih/zakon-o-porezu-na-dohodak/`.

**The texts.**

* Zakon o porezu na dobit čl. 11 st. 4: "Porezno priznatim rashodom smatraju se i date stipendije učenicima i
  studentima, koji nisu povezana lica sa poreznim obveznikom a na redovnom su školovanju, do iznosa koji ne
  podliježe oporezivanju prema propisima o porezu na dohodak." No place of schooling is named. "Povezano lice"
  (čl. 2 st. 2 tač. d) is defined in čl. 44 st. 3.
* Zakon o porezu na dohodak čl. 6 tač. 7: no income tax on "mjesečne prihode na osnovu stipendija učenika i
  studenata na redovnom školovanju, a najviše do iznosa od 75% prosječne neto plaće po zaposlenom u Federaciji"
  — the amount the law refers to, again without a place condition.
* Pravilnik o primjeni Zakona o porezu na dobit čl. 30 st. 1: "Troškovi stipendije predstavljaju porezno priznate
  rashode ukoliko su kumulativno ispunjeni sljedeći uslovi: a) stipendije se daju učenicima i studentima koji su
  na redovnom školovanju u Bosni i Hercegovini b) … koja nisu povezane osobe u smislu člana 44. stav (3) Zakona
  c) pojedinačni iznos stipendije ne prelazi iznos koji ne podliježe oporezivanju prema propisima o porezu na
  dohodak. …"

**Reading.** The law's st. 4 is a permission: the taxpayer may treat the scholarship, up to the amount free of
income tax, as a recognised expense. The Pravilnik lists its conditions as cumulative ("ukoliko su kumulativno
ispunjeni"); read *a contrario*, a scholarship that fails one of them is not a recognised expense, so the taxpayer
must add it back (a duty). Conditions b and c are the law's own; condition a adds "u Bosni i Hercegovini". The
general conditions of every recognised expense (čl. 7 st. 5: documented, borne to earn profit, properly shown)
bind both alike and are a field of the situation.

**The witness.** An FBiH company pays a monthly scholarship, below 75 % of the average net salary, to a student
not related to it who studies full time at a university in Zagreb. The law recognises the expense; the Pravilnik
does not.
-/

namespace BihLaw.Findings.Bih0474CrossCheck

open BihLaw

/-- A scholarship a profit taxpayer paid in a tax period. -/
structure Situation where
  /-- an obveznik poreza na dobit of the Federation -/
  taxpayer : Bool
  /-- the expense is a scholarship given to a pupil or student -/
  scholarship : Bool
  /-- the pupil or student is not a related person of the taxpayer (čl. 44 st. 3) -/
  notRelated : Bool
  /-- the pupil or student is in regular (full-time) schooling -/
  regularSchooling : Bool
  /-- that schooling is in Bosnia and Herzegovina -/
  schoolingInBiH : Bool
  /-- the amount does not exceed the amount free of income tax (ZPDoh čl. 6 tač. 7) -/
  withinTaxFreeAmount : Bool
  /-- the general conditions of čl. 7 st. 5 hold (documented, borne to earn profit, properly shown) -/
  generalConditions : Bool

/-- How the taxpayer treats the scholarship in its tax balance. -/
structure Conduct where
  /-- treated as a recognised expense (not added back) -/
  recognised : Bool

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Zakon o porezu na dobit čl. 11 st. 4: "Porezno priznatim rashodom smatraju se i date stipendije učenicima i
studentima, koji nisu povezana lica sa poreznim obveznikom a na redovnom su školovanju, do iznosa koji ne
podliježe oporezivanju prema propisima o porezu na dohodak." Conditions: a taxpayer; a scholarship; not related;
regular schooling; within the tax-free amount; the general conditions. No exception is written. -/
def lawRecognised : Permission Situation Conduct :=
  { source := zpd "čl. 11 st. 4"
    applies := fun s => s.taxpayer = true ∧ s.scholarship = true ∧ s.notRelated = true ∧
      s.regularSchooling = true ∧ s.withinTaxFreeAmount = true ∧ s.generalConditions = true
    allows := fun _ c => c.recognised = true }

/-- Pravilnik čl. 30 st. 1 tač. a, read *a contrario* ("ukoliko su kumulativno ispunjeni sljedeći uslovi"): a
scholarship to a pupil or student who is not "na redovnom školovanju u Bosni i Hercegovini" is no recognised
expense. Encoded for scholarships that meet every other condition of the article and of the law, so that
condition a alone decides. -/
def bylawNotRecognised : Duty Situation Conduct :=
  { source := pravilnik "čl. 30 st. 1 tač. a"
    applies := fun s => s.taxpayer = true ∧ s.scholarship = true ∧ s.notRelated = true ∧
      s.regularSchooling = true ∧ s.withinTaxFreeAmount = true ∧ s.generalConditions = true ∧
      s.schoolingInBiH = false
    compliant := fun _ c => c.recognised = false }

def a : Norm Situation Conduct := lawRecognised.toNorm
def b : Norm Situation Conduct := bylawNotRecognised.toNorm

/-- A monthly scholarship within the tax-free amount to an unrelated full-time student in Zagreb. -/
def witness : Situation :=
  { taxpayer := true, scholarship := true, notRelated := true, regularSchooling := true,
    schoolingInBiH := false, withinTaxFreeAmount := true, generalConditions := true }

theorem collision : PermissionConflict lawRecognised bylawNotRecognised :=
  ⟨witness, ⟨true⟩, ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, rfl,
    fun h => Bool.noConfusion h⟩

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- In the witness the law lets the company recognise the scholarship and the Pravilnik makes it add it back; a
bylaw against its law, neither yielding: no reconciling rule decides it. -/
theorem conflict : GenuineConflict a b := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).mp collision
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

/-- For schooling in BiH the Pravilnik's condition a is met and the two agree. -/
theorem agree_in_BiH (s : Situation) (h : s.schoolingInBiH = true) : ¬ Collide a b s := by
  intro ⟨_, ⟨⟨_, _, _, _, _, _, hb⟩, _⟩, _⟩
  rw [h] at hb
  exact Bool.noConfusion hb

end BihLaw.Findings.Bih0474CrossCheck
