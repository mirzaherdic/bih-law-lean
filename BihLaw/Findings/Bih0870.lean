import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0870: employment contract of academic staff for a fixed term, the period of election (Okvirni zakon o visokom obrazovanju čl. 33 st. 4) vs a fixed term 'ako ugovorom nije drukčije određeno' (Kanton 10 Zakon o visokom obrazovanju čl. 75 st. 2)

Formalized in MH-3028, on the reading of the clause the certified BIH-0793 takes.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 33:
* st. 2: 'Redovni profesor zaključuje ugovor o radu na neodređeno vrijeme.'
* st. 4: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na period na
  koji je izabran. Nakon isteka tog perioda visokoškolska ustanova dužna je zaključiti novi ugovor o radu sa svakim članom
  akademskog osoblja koji je izabran u isto ili više akademsko zvanje.'

Zakon o visokom obrazovanju (Narodne novine Hercegbosanske županije 9/09; no amending act found):
* čl. 75 st. 2: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, ako ugovorom nije
  drukčije određeno. Nakon isteka tog razdoblja visokoškolska ustanova dužna je zaključiti novi ugovor o radu …'
* čl. 74 st. 1 tač. d: 'docent na razdoblje od pet godina s mogućnošću reizbora;' st. 2: 'Redoviti profesor zaključuje ugovor
  o radu na neodređeno vrijeme.'
* čl. 85 st. 1: 'Radni odnos u javnoj visokoškolskoj ustanovi zasniva se putem javnog natječaja, odnosno javnog oglasa.'

Modelling choices.
* Situation: a member of the academic staff concluding an employment contract with an institution under the Kanton 10 law.
  Conduct: the contract: its term in months (`none`: indefinite duration) and whether it ends without a re-election.
* **The clause** (`ClauseReading`), the finding's main doubt:
  - `.ownContract`, on which `conflict` rests: on its words the contract itself (or a collective agreement, also an
    'ugovor') may provide otherwise than a fixed term, or for whatever term it names. The paragraph repeats the framework's
    and puts this clause where the framework has 'i to na period na koji je izabran'.
  - `.lengthOnly`: the contract stays one for a fixed term and only its length is free. `conflict_lengthOnly`: still a
    conflict (one year for a docent elected for five).
  - `.lawOnly`: 'ugovorom' is a slip for 'zakonom'. Then the parties have no freedom, and nothing collides
    (`no_collision_lawOnly`), nor does the remaining rule, a fixed term (`no_collision_rule`).
* **Public institutions are inside**, unlike in BIH-0793: the ŽZH law (čl. 82 st. 1) adds 'a na razdoblje kako je određeno
  člankom 70.', the Kanton 10 čl. 85 st. 1 stops before it, and čl. 74 st. 1 fixes the period of the election, not of the
  contract. The Zakon o radu applies only 'ako ovim zakonom nije drukčije uređeno' (čl. 91). The theorem is proved for a
  public and a private institution.
* The framework (`FormReading`) as in BIH-0663, BIH-0734 and BIH-0793: the fixed term as the legal form of the contract, or
  enough that employment depends on the election. The theorems hold on both.
* Permanent election: framework st. 2 (full professor) is an `Exception` of st. 4, written for everyone elected permanently,
  so also the college professor of st. 3 (BIH-0366), and Kanton 10 čl. 74 st. 2 likewise; this only narrows both.
* Whom the cantonal law governs: institutions in the canton, and those the canton (co-)founded elsewhere (čl. 1, čl. 2 st. 1);
  taken as given in the situation type. Theological institutions are outside both laws (framework čl. 65 st. 1, Kanton 10
  čl. 163). Several public founders may agree which laws apply to their institution (čl. 15 st. 5; for the Sveučilište u
  Mostaru čl. 157 st. 6). Each is an `Exception`; the witness has neither.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms: the Kanton 10 law does not name the framework law, and
  framework čl. 63 st. 2 leaves to the cantons only what the framework does not regulate. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0870

/-- A member of the academic staff concluding a contract with an institution under the Kanton 10 law. -/
structure Staff where
  /-- The period of election in months (a docent: 60). -/
  electedMonths : Nat
  /-- Elected permanently ('trajno'). -/
  permanent : Bool
  /-- The institution is public ('javna visokoškolska ustanova'); no norm below asks for it. -/
  publicInstitution : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  /-- Its public founders agreed that other laws than this one apply to it (Kanton 10 čl. 15 st. 5, čl. 157 st. 6). -/
  otherLawAgreed : Bool
  deriving Repr

/-- The contract concluded. -/
structure Contract where
  /-- Its term in months; `none` is a contract of indefinite duration ('na neodređeno vrijeme'). -/
  term : Option Nat
  /-- It ends if the person is not elected again. -/
  endsWithoutElection : Bool
  deriving Repr

/-- How framework čl. 33 st. 4 'na određeno vrijeme, i to na period na koji je izabran' is read. -/
inductive FormReading where
  /-- The contract itself is a fixed-term one, for the period of election. -/
  | legalForm
  /-- It is enough that employment depends on the election. -/
  | tieToElection
  deriving Repr, DecidableEq

/-- How Kanton 10 čl. 75 st. 2 'ako ugovorom nije drukčije određeno' is read. -/
inductive ClauseReading where
  /-- The contract may provide otherwise, also for indefinite duration. -/
  | ownContract
  /-- The contract may only set another fixed term. -/
  | lengthOnly
  /-- A slip for 'zakonom': only a law may provide otherwise. -/
  | lawOnly
  deriving Repr, DecidableEq

/-- What the clause lets the parties agree on. -/
def ClauseReading.allows : ClauseReading → Contract → Prop
  | .ownContract, _ => True
  | .lengthOnly, c => c.term ≠ none
  | .lawOnly, _ => False

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def k10Source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Hercegbosanske županije 9/09",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Staff :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Kanton 10 čl. 163: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.' -/
def k10Theological : Exception Staff :=
  { source := k10Source "čl. 163", holds := fun s => s.theological = true }

/-- Kanton 10 čl. 15 st. 5: 'sporazumom osnivači (suosnivači) mogu odrediti koji će se zakonski propisi primjenjivati na tu
visokoškolsku ustanovu, bez obzira na njezino sjedište'; čl. 157 st. 6 says the same for the Sveučilište u Mostaru. -/
def k10Agreement : Exception Staff :=
  { source := k10Source "čl. 15 st. 5", holds := fun s => s.otherLawAgreed = true }

/-- Framework čl. 33 st. 2: 'Redovni profesor zaključuje ugovor o radu na neodređeno vrijeme.' Written for everyone
elected permanently. -/
def frameworkPermanent : Exception Staff :=
  { source := frameworkSource "čl. 33 st. 2", holds := fun s => s.permanent = true }

/-- Kanton 10 čl. 74 st. 2: 'Redoviti profesor zaključuje ugovor o radu na neodređeno vrijeme.' Written for everyone elected
permanently. -/
def k10Permanent : Exception Staff :=
  { source := k10Source "čl. 74 st. 2", holds := fun s => s.permanent = true }

/-- What the framework asks of the contract under each reading. -/
def FormReading.meets : FormReading → Staff → Contract → Prop
  | .legalForm, s, c => c.term = some s.electedMonths
  | .tieToElection, s, c => c.term = some s.electedMonths ∨ c.endsWithoutElection = true

/-- Framework čl. 33 st. 4: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to
na period na koji je izabran.'

Conditions encoded: a member of the academic staff concluding a contract (the situation type). Exceptions: permanent
election (st. 2), čl. 65 st. 1. Compliant: as the reading says. -/
def framework (r : FormReading) : Norm Staff Contract :=
  { source := frameworkSource "čl. 33 st. 4"
    scope := fun _ => True
    exceptions := [frameworkPermanent, frameworkTheological]
    deontic := .duty fun s c => r.meets s c }

/-- Kanton 10 čl. 75 st. 2, the clause: 'ako ugovorom nije drukčije određeno'.

Conditions encoded: a member of the academic staff concluding a contract (the situation type). Exceptions: permanent
election (čl. 74 st. 2), čl. 163, čl. 15 st. 5. Allowed: what the reading lets the contract provide. -/
def k10Clause (q : ClauseReading) : Norm Staff Contract :=
  { source := k10Source "čl. 75 st. 2"
    scope := fun _ => True
    exceptions := [k10Permanent, k10Theological, k10Agreement]
    deontic := .permission fun _ c => q.allows c }

/-- Kanton 10 čl. 75 st. 2 without the clause: 'Akademsko osoblje zaključuje ugovor o radu … na određeno vrijeme'. The
paragraph names no length. Used only as a control. -/
def k10Rule : Norm Staff Contract :=
  { source := k10Source "čl. 75 st. 2"
    scope := fun _ => True
    exceptions := [k10Permanent, k10Theological, k10Agreement]
    deontic := .duty fun _ c => c.term ≠ none }

/-- Witness: a docent elected for five years, at a public or a private university under the Kanton 10 law (a hypothetical
case). -/
def witness (isPublic : Bool) : Staff :=
  { electedMonths := 60, permanent := false, publicInstitution := isPublic, theological := false, otherLawAgreed := false }

/-- A contract of indefinite duration, with no word on a later election. -/
def openEnded : Contract := { term := none, endsWithoutElection := false }

/-- A contract for one year, with no word on a later election. -/
def oneYear : Contract := { term := some 12, endsWithoutElection := false }

theorem framework_applies (r : FormReading) (p : Bool) : (framework r).applies (witness p) :=
  ⟨trivial, by simp [framework, frameworkPermanent, frameworkTheological, witness]⟩

theorem k10_applies (q : ClauseReading) (p : Bool) : (k10Clause q).applies (witness p) :=
  ⟨trivial, by simp [k10Clause, k10Permanent, k10Theological, k10Agreement, witness]⟩

/-- The open-ended contract is not what the framework asks for, on either reading of it. -/
theorem openEnded_not_meets (r : FormReading) (p : Bool) : ¬ r.meets (witness p) openEnded := by
  cases r <;> simp [FormReading.meets, openEnded]

/-- Nor is the one-year contract. -/
theorem oneYear_not_meets (r : FormReading) (p : Bool) : ¬ r.meets (witness p) oneYear := by
  cases r <;> simp [FormReading.meets, oneYear, witness]

/-- The collision at a public and at a private institution. -/
theorem conflict_at (r : FormReading) (p : Bool) :
    GenuineConflictAt (framework r) (k10Clause .ownContract) (witness p) :=
  ⟨⟨framework_applies r p, k10_applies _ p, ⟨openEnded, trivial, openEnded_not_meets r p⟩⟩,
    unsettled_of_order_ne (show Jurisdiction.state ≠ .canton "10" by decide) (fun h => h) (fun h => h)⟩

/-- In the witness the Kanton 10 law lets the docent and the public university agree on a contract of indefinite duration;
the framework asks for a contract for the five years of the election. Different legal orders and no deferring clause:
genuine, on the words of the clause and on either reading of the framework. -/
theorem conflict (r : FormReading) : GenuineConflict (framework r) (k10Clause .ownContract) :=
  ⟨witness true, conflict_at r true⟩

/-- The conflict stays if the clause frees only the length of the fixed term: one year for a docent elected for five. -/
theorem conflict_lengthOnly (r : FormReading) : GenuineConflict (framework r) (k10Clause .lengthOnly) :=
  ⟨witness true, ⟨framework_applies r true, k10_applies _ true,
    ⟨oneYear, show oneYear.term ≠ none by decide, oneYear_not_meets r true⟩⟩,
    unsettled_of_order_ne (show Jurisdiction.state ≠ .canton "10" by decide) (fun h => h) (fun h => h)⟩

/-- If 'ugovorom' is a slip for 'zakonom', the parties have no such freedom and nothing collides. -/
theorem no_collision_lawOnly (r : FormReading) (s : Staff) : ¬ Collide (framework r) (k10Clause .lawOnly) s :=
  fun ⟨_, _, ⟨_, h, _⟩⟩ => h

/-- Then the rule that is left, a fixed term, is met together with the framework by a contract for the period of election. -/
theorem no_collision_rule (r : FormReading) (s : Staff) : ¬ Collide (framework r) k10Rule s :=
  fun ⟨_, _, h⟩ => h ⟨some s.electedMonths, false⟩
    ⟨by cases r <;> simp [framework, FormReading.meets], by simp [k10Rule]⟩

/-- Control: for a full professor nothing collides (both laws ask for a contract of indefinite duration). -/
theorem no_collision_permanent (r : FormReading) (q : ClauseReading) (s : Staff) (h : s.permanent = true) :
    ¬ Collide (framework r) (k10Clause q) s :=
  not_collide_of_defeated_left ⟨frameworkPermanent, by simp [framework], h⟩

end BihLaw.Findings.Bih0870
