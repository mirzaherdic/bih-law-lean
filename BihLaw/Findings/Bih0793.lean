import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0793: employment contract of academic staff for a fixed term, the period of election (Okvirni zakon o visokom obrazovanju čl. 33 st. 4) vs a fixed term 'ako ugovorom nije drukčije određeno' (Zapadnohercegovački kanton Zakon o visokom obrazovanju čl. 71 st. 2)

Formalized in MH-800.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 33:
* st. 2: 'Redovni profesor zaključuje ugovor o radu na neodređeno vrijeme.'
* st. 4: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na period na
  koji je izabran. Nakon isteka tog perioda visokoškolska ustanova dužna je zaključiti novi ugovor o radu sa svakim članom
  akademskog osoblja koji je izabran u isto ili više akademsko zvanje.'

Zakon o visokom obrazovanju (Narodne novine Županije Zapadnohercegovačke 10/09; no amending act found):
* čl. 71 st. 2: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, ako ugovorom nije
  drukčije određeno. Nakon isteka tog razdoblja visokoškolska ustanova dužna je zaključiti novi ugovor o radu sa svakim
  članom akademskog osoblja koji je izabran u isto ili više akademsko zvanje.'
* čl. 70 st. 1 tač. d: 'docent na razdoblje od pet godina s mogućnošću reizbora;' st. 2: 'Redoviti profesor zaključuje ugovor
  o radu na neodređeno vrijeme.'
* čl. 82 st. 1: 'Radni odnos u javnoj visokoškolskoj ustanovi zasniva se putem javnog natječaja, odnosno javnog oglasa, a na
  razdoblje kako je određeno člankom 70. ovoga Zakona.'
* čl. 15 st. 3: 'Visokoškolske ustanove mogu biti javne i privatne.'

Modelling choices.
* Situation: a member of the academic staff concluding an employment contract with an institution under the ŽZH law: the
  period of election, whether elected permanently, whether the institution is public, whether it is theological.
* Conduct: the contract concluded: its term in months (`none`: indefinite duration) and whether it ends when the person is
  not elected again.
* **The ŽZH clause** (`ClauseReading`), the finding's main doubt:
  - `.ownContract`, on which the theorem rests: on its words the contract itself (or a collective agreement, also an
    'ugovor') may provide otherwise than a fixed term, or for whatever term it names. The ŽZH paragraph repeats the framework's
    and puts this clause where the framework has 'i to na period na koji je izabran', so the term is no longer tied to the
    election. The second sentence, on the new contract after 'tog razdoblja', presupposes the fixed term of the rule; it
    does not say that a contract agreed otherwise ends with the election.
  - `.lawOnly`: 'ugovorom' is a slip for 'zakonom'. Then the parties may not depart from the rule, and
    `no_collision_lawOnly` proves that nothing collides.
* Public institutions: ŽZH čl. 82 st. 1 is read as the special rule that fixes the period there, an `Exception` of the
  permission. If it fixed only the period of the post, the permission would reach public institutions too; the theorem does
  not need that.
* The framework (`FormReading`) as in BIH-0663 and BIH-0734: the fixed term as the legal form of the contract, or enough
  that employment depends on the election. The theorem holds on both, because the ŽZH clause does not ask, unlike the TK and
  BPK laws, that the agreed contract end without a re-election. Framework čl. 33 st. 4 speaks of every 'visokoškolska
  ustanova', public or private.
* Permanent election: the framework's st. 2 (full professor) is an `Exception` of st. 4, written for everyone elected
  permanently, so also the college professor of st. 3 (BIH-0366), and ŽZH čl. 70 st. 2 likewise; this only narrows both.
* Theological institutions are outside both laws (framework čl. 65 st. 1, ŽZH čl. 160): an `Exception` of each norm.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms: the ŽZH law does not name the framework law, and framework
  čl. 63 st. 2 leaves to the cantons only what the framework does not regulate. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0793

/-- A member of the academic staff concluding a contract with an institution under the ŽZH law. -/
structure Staff where
  /-- The period of election in months (a docent: 60). -/
  electedMonths : Nat
  /-- Elected permanently ('trajno'). -/
  permanent : Bool
  /-- The institution is public ('javna visokoškolska ustanova', ŽZH čl. 82 st. 1). -/
  publicInstitution : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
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

/-- How ŽZH čl. 71 st. 2 'ako ugovorom nije drukčije određeno' is read. -/
inductive ClauseReading where
  /-- The contract may provide otherwise. -/
  | ownContract
  /-- A slip for 'zakonom': only a law may. -/
  | lawOnly
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 10/09",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Staff :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- ŽZH čl. 160: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.' -/
def zzhTheological : Exception Staff :=
  { source := zzhSource "čl. 160", holds := fun s => s.theological = true }

/-- Framework čl. 33 st. 2: 'Redovni profesor zaključuje ugovor o radu na neodređeno vrijeme.' Written for everyone
elected permanently. -/
def frameworkPermanent : Exception Staff :=
  { source := frameworkSource "čl. 33 st. 2", holds := fun s => s.permanent = true }

/-- ŽZH čl. 70 st. 2: 'Redoviti profesor zaključuje ugovor o radu na neodređeno vrijeme.' Written for everyone elected
permanently. -/
def zzhPermanent : Exception Staff :=
  { source := zzhSource "čl. 70 st. 2", holds := fun s => s.permanent = true }

/-- ŽZH čl. 82 st. 1: 'Radni odnos u javnoj visokoškolskoj ustanovi zasniva se … na razdoblje kako je određeno člankom 70.
ovoga Zakona.' -/
def zzhPublic : Exception Staff :=
  { source := zzhSource "čl. 82 st. 1", holds := fun s => s.publicInstitution = true }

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

/-- ŽZH čl. 71 st. 2: 'na određeno vrijeme, ako ugovorom nije drukčije određeno'.

Conditions encoded: a member of the academic staff concluding a contract (the situation type), on the `.ownContract`
reading. Exceptions: permanent election (čl. 70 st. 2), public institutions (čl. 82 st. 1), čl. 160. Allowed: whatever
duration the contract provides, a fixed term of any length (the rule) or another arrangement (the clause). -/
def zzhContract (q : ClauseReading) : Norm Staff Contract :=
  { source := zzhSource "čl. 71 st. 2"
    scope := fun _ => q = .ownContract
    exceptions := [zzhPermanent, zzhPublic, zzhTheological]
    deontic := .permission fun _ _ => True }

/-- Witness: a docent elected for five years at a private university under the ŽZH law (a hypothetical case). -/
def witness : Staff :=
  { electedMonths := 60, permanent := false, publicInstitution := false, theological := false }

/-- The contract the two conclude: of indefinite duration, with no word on a later election. -/
def openEnded : Contract := { term := none, endsWithoutElection := false }

theorem framework_applies (r : FormReading) : (framework r).applies witness :=
  ⟨trivial, by simp [framework, frameworkPermanent, frameworkTheological, witness]⟩

theorem zzh_applies : (zzhContract .ownContract).applies witness :=
  ⟨rfl, by simp [zzhContract, zzhPermanent, zzhPublic, zzhTheological, witness]⟩

/-- The open-ended contract is not what the framework asks for, on either reading of it. -/
theorem openEnded_not_meets (r : FormReading) : ¬ r.meets witness openEnded := by
  cases r <;> simp [FormReading.meets, openEnded]

/-- In the witness the ŽZH law lets the docent and the private university agree on a contract of indefinite duration; the
framework asks for a contract for the five years of the election. Different legal orders and no deferring clause: genuine,
on the words of the ŽZH clause and on either reading of the framework. -/
theorem conflict (r : FormReading) : GenuineConflict (framework r) (zzhContract .ownContract) :=
  ⟨witness, ⟨framework_applies r, zzh_applies, ⟨openEnded, trivial, openEnded_not_meets r⟩⟩,
    unsettled_of_order_ne (show Jurisdiction.state ≠ .canton "Zapadnohercegovački" by decide) (fun h => h) (fun h => h)⟩

/-- If 'ugovorom' is a slip for 'zakonom', the parties have no such freedom and nothing collides. -/
theorem no_collision_lawOnly (r : FormReading) (s : Staff) : ¬ Collide (framework r) (zzhContract .lawOnly) s :=
  fun ⟨_, ⟨h, _⟩, _⟩ => ClauseReading.noConfusion (show ClauseReading.lawOnly = ClauseReading.ownContract from h)

/-- Control: at a public institution (čl. 82 st. 1 fixes the period) nothing collides. -/
theorem no_collision_public (r : FormReading) (q : ClauseReading) (s : Staff) (h : s.publicInstitution = true) :
    ¬ Collide (framework r) (zzhContract q) s :=
  not_collide_of_defeated_right ⟨zzhPublic, by simp [zzhContract], h⟩

/-- Control: for a full professor nothing collides (both laws ask for a contract of indefinite duration). -/
theorem no_collision_permanent (r : FormReading) (q : ClauseReading) (s : Staff) (h : s.permanent = true) :
    ¬ Collide (framework r) (zzhContract q) s :=
  not_collide_of_defeated_left ⟨frameworkPermanent, by simp [framework], h⟩

end BihLaw.Findings.Bih0793
