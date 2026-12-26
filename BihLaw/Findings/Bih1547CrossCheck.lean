import BihLaw.Defeasible

/-!
# BIH-1547, cross-check (MH-1762)

A second formalization, written from the articles without the first one. How long after its period
does the police collective agreement of Kanton Sarajevo still bind the parties?

* Kolektivni ugovor (Službene novine KS 13/26) čl. 81: applied "u vremenskom periodu od 01.01.2026.
  godine do 31.12.2027. godine"; čl. 74 st. 2: afterwards it "ostaje na snazi do zaključivanja novog
  Kolektivnog ugovora, a najduže tri mjeseca".
* FBiH Zakon o radu čl. 140 st. 3: an agreement "prestaje da važi istekom roka …, a primjenjivaće se
  najduže 90 dana nakon isteka roka na koji je zaključen".

The situation is one calendar day after 31 December 2027, the conduct whether the agreement is
applied to the employees on that day.

Added after the comparison with the first module (the norms and proofs are as committed blind): `extended`
is a fact, a separate agreement to extend, which the witness lacks. Whether čl. 74 st. 2 is itself such an
extension is a question of reading the text leaves open. `conflict` therefore holds only on the reading
that it is not; the first module says so in its statement, with the open term `prolonged`. The finding stays
a candidate.
-/

namespace BihLaw.Findings.Bih1547CrossCheck

/-- A day after the period of čl. 81 has run out. -/
structure Day where
  /-- Calendar days after 31 December 2027: 1 is 1 January 2028. -/
  day : Nat
  /-- The parties have concluded a new collective agreement by that day. -/
  newAgreement : Bool
  /-- The parties extended this agreement under čl. 140 st. 4 of the Zakon o radu, at the latest 30
  days before it expired. -/
  extended : Bool

/-- What the employer does on the day: applies the agreement or does not. -/
inductive Conduct where
  | applies
  | doesNotApply
  deriving DecidableEq

/-- January, February (2028 is a leap year) and March 2028. -/
def threeMonths : Nat := 31 + 29 + 31

/-- Three months from 31 December 2027 end on 31 March 2028, the 91st day (a period in months ends on
the day with the same number: Zakon o obligacionim odnosima čl. 77 st. 2). -/
theorem threeMonths_eq : threeMonths = 91 := rfl

/-- The 90th day is 30 March 2028: 60 days of January and February, then 30 of March. -/
theorem ninetieth_day : 90 = 31 + 29 + 30 := rfl

/-- Kolektivni ugovor čl. 74 st. 2: "Nakon isteka vremenskog perioda na koji je zaključen ovaj
Kolektivni ugovor, ukoliko se ugovorne strane ne dogovore blagovremeno o zaključenju novog
Kolektivnog ugovora, postojeći Kolektivni ugovor ostaje na snazi do zaključivanja novog Kolektivnog
ugovora, a najduže tri mjeseca." The period ends on 31. 12. 2027 (čl. 81). While in force it binds
the Government, the Ministry and the police administration (čl. 2 st. 1), who must see to its full
execution (čl. 2 st. 2).

Conditions: the period is over, no new agreement, at most three months. No clause of the agreement
gives way to the law on this point; čl. 3 st. 3 (the most favourable right) stands in the lower act
and orders rights of employees, so it is no priority over the law. -/
def agreement : Norm Day Conduct where
  source := {
    jurisdiction := .canton "Sarajevo"
    rank := .bylaw
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 13/26"
    article := "čl. 74 st. 2, čl. 81" }
  enacted := 20260325
  scope := fun s => 0 < s.day ∧ s.newAgreement = false ∧ s.day ≤ threeMonths
  deontic := .duty fun _ c => c = .applies

/-- Zakon o radu čl. 140 st. 4: "Kolektivni ugovor iz stava 2. ovog člana može se produžiti
sporazumom strana koje su ga zaključile najkasnije 30 dana prije isteka važenja tog ugovora." An
extended agreement has not expired on 31. 12. 2027, so the 90 days do not run from that day. -/
def extension : Exception Day where
  source := {
    jurisdiction := .fbih
    rank := .law
    act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
    article := "čl. 140 st. 4" }
  holds := fun s => s.extended = true

/-- Zakon o radu čl. 140 st. 3: "Kolektivni ugovor prestaje da važi istekom roka iz stava 2. ovog
član, a primjenjivaće se najduže 90 dana nakon isteka roka na koji je zaključen." St. 2 is the fixed
term of at most three years; that of this agreement is two (čl. 81). The first day is the day after
the expiry (Zakon o obligacionim odnosima čl. 77 st. 1).

Condition: more than 90 days have passed since the period ran out. The law binds the canton's
Government as a party to a collective agreement (čl. 138 st. 3). It has no clause that gives way to
an agreement here; čl. 19 st. 2 and 3 speak of rights of employees. -/
def law : Norm Day Conduct where
  source := {
    jurisdiction := .fbih
    rank := .law
    act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
    article := "čl. 140 st. 3" }
  scope := fun s => 90 < s.day
  exceptions := [extension]
  deontic := .duty fun _ c => c = .doesNotApply

/-- 31 March 2028, no new agreement, no extension. -/
def witness : Day := { day := 91, newAgreement := false, extended := false }

/-- On 31 March 2028 the parties have no new agreement and have not extended the old one. It is the
last day of the three months, so čl. 74 st. 2 keeps the agreement in force and the police
administration must apply it; it is the 91st day after the expiry, so čl. 140 st. 3 says it is no
longer applied. The law does not yield, and the two stand in different orders and ranks. -/
theorem conflict : GenuineConflict agreement law := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [agreement, witness, threeMonths])
  · refine ⟨by simp [law, witness], ?_⟩
    intro e he
    simp [law] at he
    subst he
    simp [extension, witness]
  · intro c ⟨h1, h2⟩
    have h1 : c = .applies := h1
    have h2 : c = .doesNotApply := h2
    rw [h1] at h2
    cases h2

/-- The only day on which the two collide is the 91st: 31 March 2028. -/
theorem only_day {s : Day} (h : Collide agreement law s) : s.day = 91 := by
  have h1 : s.day ≤ 31 + 29 + 31 := h.1.1.2.2
  have h2 : 90 < s.day := h.2.1.1
  omega

/-- Control, the other reading of čl. 74 st. 2: the parties agreed it on 25 March 2026, more than 30
days before the expiry, so if the clause is itself the extension of čl. 140 st. 4, every day it
covers is an extended one and nothing collides. -/
theorem no_collision_if_clause_extends {s : Day} (h : s.extended = true) :
    ¬ Collide agreement law s :=
  not_collide_of_defeated_right ⟨extension, by simp [law], h⟩

end BihLaw.Findings.Bih1547CrossCheck
