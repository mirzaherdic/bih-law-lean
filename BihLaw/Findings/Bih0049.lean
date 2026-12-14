import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0049: the seniority uplift fixed twice in one article (Zakon o radu u institucijama BiH čl. 48 st. 2 vs st. 4 tač. a)

Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10,
32/13, 93/17, 59/22, 88/23; the Parliamentary Assembly's unofficial consolidated text of June 2025).
Formalized in MH-282.

St. 2 computes the salary as the base times the coefficient, and increases that total by 0.5% for
each started year of *radni staž*, at most 20%. St. 4 tač. a gives the employee an allowance on the
basic salary for "uvećanje na osnovu radnog staža": 0.50% for each started year of *efektivni staž*,
at most 20%. For an employee whose two kinds of service differ, the two paragraphs fix the one
seniority uplift at two amounts.

Reading chosen: **one entitlement, not two.** Both paragraphs name the same thing (st. 2 'uvećava za
… radnog staža', st. 4 tač. a 'uvećanje na osnovu radnog staža'), at the same rate (0.5% / 0.50%)
and with the same cap (20%), on the same base (st. 2's 'osnov za obračun plaće množi s
koeficijentom', read as the basic salary of st. 4). Read as cumulative, the law would pay 1% per
year of service up to 40% for one title, which neither paragraph says and which would make st. 4
tač. a's own label ('uvećanje na osnovu radnog staža') a second payment of st. 2's uplift. On the
cumulative reading there is no collision and the finding is to be rejected; the explanation says so.

Modelling choices.
* Situation: an employee under the act (čl. 1 st. 2, čl. 2 tač. b), whether a budget user, and the
  number of *started* years of radni staž and of efektivni staž. 'Efektivni staž' is not defined in
  the act; the witness needs only that it can be shorter than radni staž, as its ordinary meaning
  (time actually worked) allows. If the two always coincide, the amounts coincide and nothing
  collides.
* Conduct: the seniority uplift paid, in hundredths of a percent of the basic salary.
* Budget users are carved out of both paragraphs: their salaries are governed by the Zakon o plaćama i
  naknadama u institucijama BiH (st. 3), and so is the amount of their st. 4 allowance (st. 6). Both
  are `Exception`s; for other employees, the employer's act sets salaries and the allowance 'ako
  zakonom nije drugačije određeno' (st. 3, st. 6), and st. 2 and st. 4 tač. a are that law.
* Priority: one act, one rank, the same scope (both `True`, the carve-outs are exceptions), and no
  clause on priority between the two paragraphs. Čl. 1 st. 2 tač. c ('ako drugim zakonom nije
  drugačije određeno') reserves other laws and bears on neither paragraph against the other, so it
  is not modelled.
-/

namespace BihLaw.Findings.Bih0049

open BihLaw

/-- An employee under the Zakon o radu u institucijama BiH (čl. 1 st. 2, čl. 2 tač. b). -/
structure Employee where
  /-- 'budžetski korisnici' (čl. 48 st. 3 and 6). -/
  budgetUser : Bool
  /-- Started years of 'radni staž' (st. 2: 'za svaku godinu započetog radnog staža'). -/
  radniStaz : Nat
  /-- Started years of 'efektivni staž' (st. 4 tač. a: 'za svaku započetu godinu efektivnog staža'). -/
  efektivniStaz : Nat
  deriving Repr

/-- The uplift for `years` started years at 0.5% each, capped at 20%, in hundredths of a percent. -/
def uplift (years : Nat) : Nat := min (50 * years) 2000

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23",
    article }

/-- St. 3: "Plaće zaposlenika, koji su budžetski korisnici, uređuju se Zakonom o plaćama i naknadama
u institucijama Bosne i Hercegovine, …". -/
def budgetUsersSalary : Exception Employee :=
  { source := src "čl. 48 st. 3", holds := fun e => e.budgetUser = true }

/-- St. 6: "Visinu dodatka na osnovnu plaću iz stava 4. ovoga člana za zaposlenike koji su budžetski
korisnici uređuju se Zakonom o plaćama i naknadama u institucijama Bosne i Hercegovine, …". -/
def budgetUsersAllowance : Exception Employee :=
  { source := src "čl. 48 st. 6", holds := fun e => e.budgetUser = true }

/-- St. 2: "Plaće se određuju tako što se osnov za obračun plaće množi s koeficijentom, te se ukupan
iznos uvećava za 0,5% za svaku godinu započetog radnog staža, a najviše 20%."

Conditions: every employee of the act (budget users excepted by st. 3). Compliant: the uplift is
0.5% per started year of radni staž, at most 20%. -/
def totalUplift : Norm Employee Nat :=
  { source := src "čl. 48 st. 2"
    scope := fun _ => True
    exceptions := [budgetUsersSalary]
    deontic := .duty fun e c => c = uplift e.radniStaz }

/-- St. 4 tač. a: "Zaposlenici imaju pravo na dodatak na osnovnu plaću za: a) uvećanje na osnovu
radnog staža, i to kao dodatak od 0,50% na osnovnu plaću za svaku započetu godinu efektivnog staža, a
najviše do 20% od osnovne plaće;"

Conditions: every employee of the act ('Zaposlenici'; budget users excepted by st. 6 as to the
amount). Compliant: the uplift is 0.50% per started year of efektivni staž, at most 20%. -/
def allowanceUplift : Norm Employee Nat :=
  { source := src "čl. 48 st. 4 tač. a"
    scope := fun _ => True
    exceptions := [budgetUsersAllowance]
    deontic := .duty fun e c => c = uplift e.efektivniStaz }

/-- An employee of a legal person founded by BiH institutions (čl. 1 st. 2 tač. c), not a budget user,
with 10 started years of radni staž and 8 of efektivni staž (two years of service that were not
time actually worked). -/
def witness : Employee := { budgetUser := false, radniStaz := 10, efektivniStaz := 8 }

theorem witness_applies_total : totalUplift.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp [totalUplift] at he
  subst he
  simp [budgetUsersSalary, witness]

theorem witness_applies_allowance : allowanceUplift.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp [allowanceUplift] at he
  subst he
  simp [budgetUsersAllowance, witness]

/-- St. 2 requires an uplift of 5% (500), st. 4 tač. a one of 4% (400): no amount meets both. -/
theorem collide : Collide totalUplift allowanceUplift witness :=
  ⟨witness_applies_total, witness_applies_allowance, fun c h => by
    have h₁ : c = 500 := h.1
    have h₂ : c = 400 := h.2
    omega⟩

/-- The witness, in words: an employee of a public enterprise of BiH who is not a budget user has 10
started years of radni staž and 8 of efektivni staž. St. 2 increases the salary by 5% for seniority;
st. 4 tač. a sets the seniority uplift at 4% of the basic salary. Read as one uplift, no amount
honours both. Two paragraphs of one article with the same scope and no clause on priority: no rule
settles it. -/
theorem conflict : GenuineConflict totalUplift allowanceUplift :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Where the two kinds of service coincide, the paragraphs fix the same amount: the collision needs
an employee whose efektivni staž is shorter (or longer) than radni staž, below the cap. -/
theorem agree_of_same_staz (e : Employee) (h : e.radniStaz = e.efektivniStaz) (c : Nat)
    (hc : c = uplift e.radniStaz) : c = uplift e.efektivniStaz := by
  rw [hc, h]

end BihLaw.Findings.Bih0049
