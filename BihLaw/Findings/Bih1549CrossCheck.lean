import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1549, cross-check (MH-1426)

Second formalization, written without reading `BihLaw.Findings.Bih1549` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1426 and the texts in
`corpus/canton-posavski/zakon-o-pravobraniteljstvu/` (4/21 with 11/25 applied by the project),
`corpus/canton-posavski/zakon-o-placama-i-naknadama-u-tijelima-vlasti-zupanije-posavske/` (9/23 with 2/25 applied by
the project) and `corpus/fbih/zakon-o-placama-i-naknadama-u-organima-vlasti-federacije-bosne-i-hercegovine/`
(45/10 with 111/12 and 20/17 applied by the project). None is an official consolidated text.

**The canton.**

* Zakon o pravobraniteljstvu čl. 33 st. 2: "Koeficijent za utvrđivanje plaće pravobranitelja i njegovog zamjenika
  reguliran je županijskim propisom o plaćama i naknadama u tijelima vlasti." The law governs the cantonal and the
  city and municipal attorneys alike (čl. 1 st. 1, čl. 6, čl. 9), and čl. 33 makes no distinction.
* Zakon o plaćama čl. 11: "Utvrđuju se sljedeći platni razredi i koeficijenti za plaće za … općinske pravobranitelje i
  zamjenike općinskih pravobranitelja": "V | Općinski pravobranitelj | 14,00", "VII | Zamjenik općinskog
  pravobranitelja | 12,00". Čl. 1 has the municipal attorneys in the law's scope; čl. 2 tač. 5 counts
  "općinska pravobraniteljstva" among the "tijelo državne službe" "u smislu ovog Zakona"; čl. 50: applied from
  1. 8. 2023. It names only the municipal attorney, not the city one 11/25 brought into the other law.

**The Federation.** Zakon o plaćama i naknadama u organima vlasti čl. 60 st. 1 (as replaced by 111/12): "Koeficijenti
i platni razredi zaposlenih u organima vlasti kantona, općine i grada se utvrđuju zakonima o plaćama i naknadama
zaposlenih u organima vlasti kantona, odnosno odlukama gradskih i općinskih vijeća o plaćama i naknadama zaposlenih u
općinskim odnosno gradskim organima vlasti." Čl. 1: the law also governs its own application in cantons, cities and
municipalities. 'Odnosno' distributes: the canton's law for the canton's bodies, the council's decision for the
municipality's or the city's.

**The open question.** The federal law does not define 'organi vlasti općine'. For: a municipal attorney's office is
founded by the municipal council (čl. 7 st. 3 of the attorney law), its attorney is appointed and dismissed by the
council (čl. 19 st. 2, čl. 27 st. 4), reports to it (čl. 31 st. 2) and protects the municipality's property (čl. 10
st. 3). Against: the office is a 'samostalno tijelo' (čl. 1 st. 2) paid from the canton's budget (čl. 36 st. 1; pay
law čl. 3), while čl. 58 of the federal law pays the staff of municipal bodies from the municipality's budget; and
the laws on local self-government name only the council and the mayor as bodies of the unit (FBiH 49/06 čl. 12,
canton čl. 17). No text decides it, so it is an `OpenTerm` and a hypothesis of every conflict below.

Added after the comparison with the first module (the norms and proofs are unchanged): two provisions the first session
cites and this one had not read, FBiH 35/05 čl. 147 ('pravobranilaštva … Federacije, kantona, grada i općine') and the
canton's civil service law čl. 6 st. 2 (municipal attorneys beside councillors and mayors), speak for the municipal body.
They do not say that the office is one of the municipality's 'organi vlasti': čl. 147 names the attorney's offices beside
the 'organi izvršne vlasti' and 'organi zakonodavne vlasti', not among them. The term stays open.

**The collision.** The attorney of the municipality of Odžak, appointed by its council, in office in 2025. Čl. 60 st. 1
lets the municipal council fix the coefficient by its decision; the canton's laws let only the canton's pay law fix it.

**Priority.** A federal and a cantonal law are of different legal orders, and none has a clause giving way to the
other: genuine (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1549CrossCheck

open BihLaw

/-- Whose attorney's office it is (čl. 6 of the attorney law). -/
inductive Office where
  | cantonal
  | municipal
  | city
  deriving Repr, DecidableEq

/-- The posts the canton's provisions name. -/
inductive Post where
  | attorney
  | deputy
  | otherStaff
  deriving Repr, DecidableEq

/-- A person whose pay coefficient has to be fixed, working in an attorney's office in Županija Posavska. -/
structure Situation where
  office : Office
  post : Post
  /-- the day for which the coefficient is fixed, `YYYYMMDD` -/
  day : Nat
  deriving Repr, DecidableEq

/-- The act by which a coefficient is fixed. -/
inductive Instrument where
  /-- the canton's law on pay in its bodies of authority -/
  | cantonalPayLaw
  /-- a decision of the city or municipal council -/
  | councilDecision
  deriving Repr, DecidableEq

/-- The coefficient (in hundredths) and the act that fixes it. -/
structure Conduct where
  instrument : Instrument
  coefficient : Nat
  deriving Repr, DecidableEq

def attorneySrc : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o pravobraniteljstvu",
    gazette := "Narodne novine Županije Posavske 4/21, 11/25", article := "čl. 33 st. 2" }

def paySrc : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske",
    gazette := "Narodne novine Županije Posavske 9/23, 2/25", article := "čl. 11" }

def fbihSrc : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article := "čl. 60 st. 1" }

/-- Čl. 60 st. 1: whether a person in the attorney's office is employed in the municipality's or the city's bodies of
authority. -/
def employedInMunicipalBody : OpenTerm Situation :=
  { term := "zaposlenih u općinskim odnosno gradskim organima vlasti", source := fbihSrc,
    decidedBy := "the Federal Ministry of Justice and the Federal Ministry of Finance, which supervise the law (čl. 64), and the court in a dispute over the pay",
    why := "the law does not define a municipality's bodies of authority, and the features of a municipal attorney's office point both ways: founded and filled by the municipal council, but a 'samostalno tijelo' paid from the canton's budget" }

/-- Attorney law čl. 33 st. 2. Conditions: an attorney or a deputy, of any of the three kinds of office; the law in
force (27. 3. 2021). Only the canton's pay regulation fixes the coefficient. -/
def attorneyLaw : Norm Situation Conduct :=
  { source := attorneySrc, enacted := 20210327,
    scope := fun s => (s.post = .attorney ∨ s.post = .deputy) ∧ 20210327 ≤ s.day,
    deontic := .duty fun _ c => c.instrument = .cantonalPayLaw }

/-- The coefficient čl. 11 of the canton's pay law gives (hundredths), where it names the post. -/
def tableCoefficient : Office → Post → Option Nat
  | .cantonal, .attorney => some 1450
  | .municipal, .attorney => some 1400
  | .cantonal, .deputy => some 1250
  | .municipal, .deputy => some 1200
  | _, _ => none

/-- Pay law čl. 11. Conditions: a post in an attorney's office that the table names; the law applied (čl. 50: from
1. 8. 2023). The coefficient is the one of the table, fixed by this law. -/
def payLaw : Norm Situation Conduct :=
  { source := paySrc, enacted := 20230722,
    scope := fun s => (tableCoefficient s.office s.post).isSome = true ∧ 20230801 ≤ s.day,
    deontic := .duty fun s c =>
      c.instrument = .cantonalPayLaw ∧ some c.coefficient = tableCoefficient s.office s.post }

/-- FBiH čl. 60 st. 1, second limb. Conditions: a person employed in a city's or municipality's bodies of authority
(open term; a cantonal office is none); the text of 111/12 in force (3. 1. 2013). -/
def councilScope (s : Situation) : Prop :=
  (s.office = .municipal ∨ s.office = .city) ∧ employedInMunicipalBody.Holds s ∧ 20130103 ≤ s.day

/-- The limb as a power: the council may fix the coefficient by its decision. The figure is left to it here; the
ceiling of st. 2 (elected officials, executive functions, advisers) and st. 3 (civil servants, employees) do not name
the attorney, and the witness's 7,00 keeps below the federal attorney's 7,60 (čl. 9) should they reach the post. -/
def council : Norm Situation Conduct :=
  { source := fbihSrc, enacted := 20130103, scope := councilScope,
    deontic := .permission fun _ c => c.instrument = .councilDecision ∧ c.coefficient ≤ 760 }

/-- The same limb read as 'se utvrđuju … odlukama': only the council's decision fixes the coefficient. -/
def councilOnly : Norm Situation Conduct :=
  { source := fbihSrc, enacted := 20130103, scope := councilScope,
    deontic := .duty fun _ c => c.instrument = .councilDecision }

/-- The attorney of the municipality of Odžak, 1 October 2025. -/
def witness : Situation := { office := .municipal, post := .attorney, day := 20251001 }

/-- The council's decision giving the attorney the coefficient 7,00. -/
def decision : Conduct := { instrument := .councilDecision, coefficient := 700 }

theorem council_applies (h : Determined [employedInMunicipalBody] witness) : council.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, h _ (by simp), by decide⟩

theorem attorneyLaw_applies : attorneyLaw.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide⟩

theorem payLaw_applies : payLaw.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩

/-- The attorney of the municipality of Odžak in October 2025, if employed in a municipal body of authority: čl. 60
st. 1 lets the municipal council fix the coefficient, čl. 33 st. 2 of the canton's attorney law reserves it to the
canton's pay law. -/
theorem conflict (h : Determined [employedInMunicipalBody] witness) : GenuineConflict council attorneyLaw :=
  ⟨witness, ⟨council_applies h, attorneyLaw_applies, decision, ⟨rfl, by decide⟩, fun e => nomatch e⟩,
    unsettled_of_order_ne (by decide) (fun e => e) (fun e => e)⟩

/-- The same attorney: čl. 11 of the canton's pay law fixes the coefficient itself (14,00). -/
theorem conflict_payLaw (h : Determined [employedInMunicipalBody] witness) : GenuineConflict council payLaw :=
  ⟨witness, ⟨council_applies h, payLaw_applies, decision, ⟨rfl, by decide⟩, fun e => nomatch e.1⟩,
    unsettled_of_order_ne (by decide) (fun e => e) (fun e => e)⟩

/-- Read as a duty of the council, the federal rule collides too: no act that fixes the coefficient honours both. -/
theorem conflict_duty (h : Determined [employedInMunicipalBody] witness) : GenuineConflict councilOnly attorneyLaw :=
  ⟨witness, ⟨council_applies h, attorneyLaw_applies, fun c ⟨h₁, h₂⟩ =>
      nomatch (Eq.trans (Eq.symm h₁) h₂ : Instrument.councilDecision = .cantonalPayLaw)⟩,
    unsettled_of_order_ne (by decide) (fun e => e) (fun e => e)⟩

/-- Control: where the person is not employed in a municipal or city body of authority, čl. 60 st. 1 gives the council
nothing and nothing collides. The finding rests on the open term. -/
theorem no_collision_if_not_municipal_body {s : Situation} (h : ¬ employedInMunicipalBody.Holds s) :
    ¬ Collide council attorneyLaw s ∧ ¬ Collide council payLaw s :=
  ⟨fun hc => h hc.1.1.2.1, fun hc => h hc.1.1.2.1⟩

/-- Control: the cantonal attorney's coefficient is the canton's to fix under both orders. -/
theorem no_collision_cantonal {s : Situation} (h : s.office = .cantonal) :
    ¬ Collide council attorneyLaw s ∧ ¬ Collide council payLaw s := by
  have key : ¬ council.applies s := by
    intro ⟨⟨ho, _⟩, _⟩
    rw [h] at ho
    rcases ho with ho | ho <;> cases ho
  exact ⟨fun hc => key hc.1, fun hc => key hc.1⟩

/-- Control: the table of čl. 11 names no city attorney; for that post only čl. 33 st. 2 collides. -/
theorem payLaw_not_city {s : Situation} (h : s.office = .city) : ¬ payLaw.applies s := by
  intro ⟨⟨ht, _⟩, _⟩
  rw [h] at ht
  cases hp : s.post <;> rw [hp] at ht <;> cases ht

end BihLaw.Findings.Bih1549CrossCheck
