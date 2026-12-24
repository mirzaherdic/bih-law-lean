import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1326: temporary and occasional work of a student in Kanton 10: at most 60 days a year and not work done under employment contracts (K10 čl. 163 st. 1) vs up to 180 days a year, for seasonal and auxiliary work (FBiH čl. 166a st. 1–3)

Formalized in MH-1002. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o radu
(Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "FBiH"; the corpus's consolidation, not an official one).
Čl. 166a was added by 39/24, in force since June 2024; the cantonal law is in force since 21 September 2022. Both govern since June 2024.

* K10 čl. 163 st. 1: 'Za obavljanje privremenih i povremenih poslova može se zaključiti ugovor o obavljanju privremenih i povremenih
  poslova, pod uvjetima: a. da su privremeni i povremeni poslovi utvrđeni u kolektivnom ugovoru ili u pravilniku o radu, b. da privremeni i
  povremeni poslovi ne predstavljaju poslove za koje se zaključuje ugovor o radu na određeno ili neodređeno vrijeme, s punim ili nepunim
  radnim vremenom i da ne traju dulje od 60 dana u tijeku kalendarske godine.' Čl. 168 st. 1 item 68 fines an employer who 'postupi suprotno
  odredbama čl. 163. i 164. ovoga zakona'.
* FBiH čl. 166a st. 1: 'Izuzetno od člana 166. za obavljanje privremenih i povremenih poslova može se zaključiti ugovor o obavljanju
  privremenih i povremenih poslova i sa studentom, …'. St. 2: '… isključivo za poslove koji nisu poslovi sa povećanim rizikom …, te za poslove
  za koje se kod poslodavca zaključuje ugovor o radu na određeno vrijeme (sezonski i pomoćni poslovi), sa punim ili nepunim radnim
  vremenom.' St. 3: '… najviše dva puta u toku jedne kalendarske godine, na period koji može ukupno trajati najduže 180 dana u toku
  kalendarske godine.' St. 4: proof of the status. St. 5: 18 to 26 years of age.

**Readings.**
* 'pod uvjetima' with the fine of čl. 168 makes the cantonal conditions limits: a contract outside them is forbidden.
* The federal exception is written against the federal čl. 166 ('Izuzetno od člana 166.'), whose words the cantonal čl. 163 copies. It does
  not name cantonal law, so it is no exception to čl. 163.
* The two limbs of FBiH st. 2 are read together (no raised risk, and work of the kind done under fixed-term contracts), the narrower
  reading. The witness meets both, so it stands on the wider one too.

**Priority (čl. 1 of both laws).** Both laws govern employment 'ako drugim zakonom ili međunarodnim ugovorom nije drugačije
(drukčije) određeno'. Neither general labour law is a 'drugi zakon' for the other (decided for all MH-973 candidates in MH-1001,
BIH-1320, and followed here): the federal law names 'propis kantona' beside 'zakon' wherever it gives way to a canton (čl. 33, 40 st. 1,
53 st. 6, 63 st. 1, 81), and orders the cantons to align their regulations with it (čl. 181); the cantonal law copies the clause and
names the federal labour law where it means it (čl. 43 st. 5). So neither norm `yields`. The clause covers special laws, encoded as
an exception to both norms. If the same words made both laws yield, the conflict would stand (`conflict_if_both_yield`); it would be
settled only if one yielded and the other did not. Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices.
* Situation: the person and the work. Conduct: how many contracts are concluded with the person in the calendar year and for how
  many days in all; 0 days means that none is.
* Whether st. 1 of FBiH čl. 166a also lifts čl. 166 st. 1 a (work named in the collective agreement or work rules) is left open: the
  condition is kept in the federal norm, and the witness meets it.
-/

namespace BihLaw.Findings.Bih1326

/-- A person and the temporary or occasional work an employer in Kanton 10 offers. -/
structure Case where
  /-- 'lice upisano na akreditovanu visokoškolsku ustanovu', with the proof of st. 4 (FBiH čl. 166a st. 1 and 4). -/
  studentWithProof : Bool
  /-- Age in full years (FBiH čl. 166a st. 5). -/
  age : Nat
  /-- The work is named as temporary and occasional in the collective agreement or the work rules (item a of both laws). -/
  namedInRules : Bool
  /-- 'poslovi sa povećanim rizikom' (FBiH čl. 166a st. 2). -/
  raisedRisk : Bool
  /-- Seasonal or auxiliary work for which the employer concludes fixed-term employment contracts (FBiH čl. 166a st. 2; K10 item b). -/
  fixedTermWork : Bool
  /-- Work for which contracts of indefinite duration are concluded (K10 item b). -/
  indefiniteWork : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

/-- What is concluded with the person in one calendar year. -/
structure Year where
  contracts : Nat
  days : Nat
  deriving Repr

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- K10 čl. 163 st. 1 (quoted above).

Conditions encoded: any contract on temporary and occasional work. Exception: čl. 1. Compliant: if one is concluded, the work is named in
the rules, is not work done under employment contracts, and lasts at most 60 days in the year. -/
def cantonalLimit : Norm Case Year :=
  { source := k10Src "čl. 163 st. 1"
    enacted := 20220921
    scope := fun _ => True
    exceptions := [specialLaw (k10Src "čl. 1")]
    deontic := .duty fun s y => 0 < y.days →
      s.namedInRules = true ∧ s.fixedTermWork = false ∧ s.indefiniteWork = false ∧ y.days ≤ 60 }

/-- FBiH čl. 166a st. 1–5 (quoted above).

Conditions encoded: a student with proof, 18 to 26 years old; work named in the rules, without raised risk, of the seasonal or auxiliary
kind. Exception: čl. 1. Allowed: up to two contracts and 180 days in the year. -/
def federalStudent : Norm Case Year :=
  { source := fbihSrc "čl. 166a st. 3"
    scope := fun s => s.studentWithProof = true ∧ 18 ≤ s.age ∧ s.age ≤ 26 ∧ s.namedInRules = true ∧
      s.raisedRisk = false ∧ s.fixedTermWork = true
    exceptions := [specialLaw (fbihSrc "čl. 1")]
    deontic := .permission fun _ y => y.contracts ≤ 2 ∧ y.days ≤ 180 }

/-- A student of 20 and auxiliary work in a hotel in the winter season. -/
def witness : Case :=
  { studentWithProof := true, age := 20, namedInRules := true, raisedRisk := false, fixedTermWork := true,
    indefiniteWork := false, specialLaw := false }

theorem collision : Collide federalStudent cantonalLimit witness := by
  refine ⟨⟨⟨rfl, by decide, by decide, rfl, rfl, rfl⟩, ?_⟩, ⟨trivial, ?_⟩, ⟨1, 120⟩, ⟨by decide, by decide⟩, ?_⟩
  · simp [federalStudent, specialLaw, witness]
  · simp [cantonalLimit, specialLaw, witness]
  · intro h
    exact absurd (h (by decide)).2.2.2 (by decide)

/-- A hotel in Kupres concludes one contract with a student of 20 for 120 days of auxiliary work in the season, work its rules name and
for which it also concludes fixed-term employment contracts. The federal law allows it; the cantonal law forbids it, for its length and
for the kind of work. -/
theorem conflict : GenuineConflict federalStudent cantonalLimit :=
  ⟨witness, collision, unsettled_of_order_ne (by simp [federalStudent, cantonalLimit, fbihSrc, k10Src]) (fun h => h) (fun h => h)⟩

/-- Control: if čl. 1 made each law yield to the other, the conflict would stand. -/
theorem conflict_if_both_yield :
    GenuineConflict { federalStudent with yields := fun src => src.jurisdiction = .canton "10" }
      { cantonalLimit with yields := fun src => src.jurisdiction = .fbih } :=
  ⟨witness, collision, fun h => h.2 .express (Or.inl rfl), fun h => h.2 .express (Or.inl rfl)⟩

/-- The cantonal limit of 60 days taken alone, without the condition on the kind of work. -/
def cantonalDaysOnly : Norm Case Year :=
  { cantonalLimit with deontic := .duty fun _ y => y.days ≤ 60 }

/-- The number of days collides by itself. -/
theorem days_alone_collide : Collide federalStudent cantonalDaysOnly witness :=
  ⟨collision.1, collision.2.1, ⟨1, 120⟩, ⟨by decide, by decide⟩, by show ¬ (120 ≤ 60); decide⟩

/-- The kind of work collides by itself: also a contract of 30 days is allowed by one law and forbidden by the other. -/
theorem kind_of_work_collides :
    (∃ y : Year, y.days = 30 ∧ y.contracts ≤ 2 ∧ y.days ≤ 180 ∧
      ¬ (0 < y.days → witness.namedInRules = true ∧ witness.fixedTermWork = false ∧ witness.indefiniteWork = false ∧ y.days ≤ 60)) :=
  ⟨⟨1, 30⟩, rfl, by decide, by decide, fun h => Bool.noConfusion (h (by decide)).2.1⟩

/-- Control: for a person who is no student with proof nothing collides; the federal čl. 166 then has the canton's own limits. -/
theorem no_collision_not_student (s : Case) (h : s.studentWithProof = false) : ¬ Collide federalStudent cantonalLimit s := by
  intro ⟨⟨⟨hs, _⟩, _⟩, _⟩
  rw [h] at hs
  exact Bool.noConfusion hs

end BihLaw.Findings.Bih1326
