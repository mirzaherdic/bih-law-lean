import BihLaw.Defeasible

/-!
# BIH-2980: fine on the pension institute that denies the ministry insight into a case of early retirement: 500–5.000 KM (FBiH ZPP čl. 21 st. 1 item 7) vs 2.000–10.000 KM (FBiH PIO čl. 139 st. 1 tač. b)

Formalized in MH-3082. "ZPP": Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata (41/13, in force 30. 5. 2013; čl. 21 and 22 never amended). "PIO": Zakon o penzijskom i
invalidskom osiguranju (13/18, in force 1. 3. 2018; the amendments left čl. 137 and 139 as they were).

* ZPP čl. 21 st. 1: 'Novčanom kaznom od 500,00 KM do 5.000,00 KM bit će kažnjena za prekršaj ustanova, odnosno drugo pravno lice, ako: … 7. Federalnom ministarstvu rada i socijalne politike ili Komisiji koja
  vrši nadzor nad primjenom zakona onemogući uvid u upravno rješavanje, ne dostavi potrebne podatke, spise i obavještenja o pitanjima koja se odnose na upravne stvari …'
* PIO čl. 139 st. 1: 'Novčanom kaznom od 2.000 KM do 10.000 KM kazniće se za prekršaj nosilac osiguranja ako: … b) Ministarstvima koje vrše nadzor nad primjenom zakona, onemogući uvid u upravno rješavanje, ne
  dostavi potrebne podatke, spise i obavještenja o pitanjima koja se rješavaju u upravnom postupku'
* ZPP čl. 22: 'Na sva pitanja koja nisu regulirana ovim zakonom primjenjivat će se odredbe Zakona o PIO, ukoliko nisu u suprotnosti sa odredbama ovog zakona.'

**One misdemeanour** (`docs/method/conflicts--fines-and-penalties.md`, "Two fine ranges for one act"). Two laws of one body, the same offender, the same refusal to the same ministry, in nearly the same words. The
PIO puts the ministry's supervision over the whole work of the institute (čl. 137 st. 1), and its item b names neither the PIO nor a kind of case, so the files on early pensions are within it.

**Priority.** The rules point opposite ways. ZPP čl. 22 puts the PIO behind the ZPP (`overrides`); the PIO is later. Compared whole the conditions cross: the ZPP item also protects the Commission of čl. 20 and
binds every institution, the PIO item every case of the institute. Compared on the institute and the ministry alone the ZPP is also the special law, and the conflict stays (`conflict_on_shared_case`).

**Readings not taken**, each of which no words exclude:
* two misdemeanours: item b is about cases under the PIO, and insight into cases 'iz ovog zakona' is owed under ZPP čl. 19 st. 3 alone (`no_collision_if_two_rules`).
* čl. 22 binds no later law: then the PIO prevails (`settled_if_clause_does_not_bind`).
* čl. 22 decides between these two laws whatever their dates: then the ZPP prevails (`settled_if_clause_decides`).

A range bounds the court and lets it choose within it: the PIO range is written as a permission, the ZPP range as a duty, as in BIH-0096. The fine is above a ceiling, so mitigation (ZP čl. 19) plays no part.
-/

namespace BihLaw.Findings.Bih2980

open BihLaw

inductive Offender where
  /-- the Federal pension institute, 'nosilac osiguranja' -/
  | institute
  /-- another institution or legal person -/
  | otherLegalPerson
  deriving DecidableEq, Repr

inductive Supervisor where
  /-- the Federal ministry of labour and social policy -/
  | labourMinistry
  /-- the Federal veterans' ministry (ZPP čl. 19) -/
  | veteransMinistry
  /-- the Commission of ZPP čl. 20 -/
  | commission
  deriving DecidableEq, Repr

/-- A refusal of insight into administrative cases. -/
structure Refusal where
  offender : Offender
  supervisor : Supervisor
  /-- the case is on a right under the ZPP -/
  earlyRetirement : Bool
  deriving DecidableEq, Repr

/-- The fine, in KM. -/
abbrev Fine := Nat

def zppAct : String := "Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata"
def pioAct : String := "Zakon o penzijskom i invalidskom osiguranju"

/-- PIO čl. 139 st. 1 tač. b (quoted above). Conditions: the institute; a ministry. Allowed: 2.000 to 10.000 KM. -/
def pension : Norm Refusal Fine :=
  { source := { jurisdiction := .fbih, rank := .law, act := pioAct,
                gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article := "čl. 139 st. 1 tač. b" }
    enacted := 20180301
    scope := fun s => s.offender = .institute ∧ s.supervisor ≠ .commission
    deontic := .permission fun _ c => 2000 ≤ c ∧ c ≤ 10000 }

/-- ZPP čl. 21 st. 1 item 7 (quoted above). Conditions: a legal person; the ministry of labour or the Commission; a case under the ZPP. Compliant: 500 to 5.000 KM. Čl. 22 (quoted above) puts it before the PIO. -/
def veterans : Norm Refusal Fine :=
  { source := { jurisdiction := .fbih, rank := .law, act := zppAct,
                gazette := "Službene novine Federacije BiH 41/13, 90/17, 29/22, 6/26", article := "čl. 21 st. 1 tač. 7" }
    enacted := 20130530
    scope := fun s => s.supervisor ≠ .veteransMinistry ∧ s.earlyRetirement = true
    overrides := fun src => src.act = pioAct
    deontic := .duty fun _ c => 500 ≤ c ∧ c ≤ 5000 }

/-- The institute refuses the ministry of labour the files on early pensions. -/
def witness : Refusal := ⟨.institute, .labourMinistry, true⟩

theorem clash (s : Refusal) : Deontic.Clash pension.deontic veterans.deontic s :=
  ⟨8000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem collide : Collide pension veterans witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, clash _⟩

theorem later : PrevailsBy .posterior pension veterans := ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem clause : PrevailsBy .express veterans pension := Or.inr ⟨rfl, rfl, rfl⟩

/-- The witness in words: the institute refuses the ministry of labour and social policy insight into its decisions on early pensions. The court may fine it 8.000 KM under the pension insurance law; the early
retirement law allows no more than 5.000. The later law is the one, the law whose clause puts the other behind it is the other: the rules point opposite ways. -/
theorem conflict : GenuineConflict pension veterans :=
  ⟨witness, collide, fun h => h.2 .express clause, fun h => h.2 .posterior later⟩

/-! ## The comparison of the shared case alone -/

/-- ZPP item 7 for the institute and the ministry alone, without the clause. -/
def veteransShared : Norm Refusal Fine :=
  { veterans with
    scope := fun s => (s.offender = .institute ∧ s.supervisor = .labourMinistry) ∧ s.earlyRetirement = true
    overrides := fun _ => False }

/-- There the ZPP is special and earlier, so the conflict stays even without čl. 22. -/
theorem conflict_on_shared_case : GenuineConflict pension veteransShared :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl⟩, clash witness⟩,
    (unsettled_specialis_posterior (a := veteransShared) (b := pension)
      ⟨rfl, rfl, fun _ h => ⟨h.1.1, fun e => Supervisor.noConfusion (h.1.2.symm.trans e)⟩,
        ⟨⟨.institute, .labourMinistry, false⟩, ⟨rfl, by decide⟩, fun h => Bool.noConfusion h.2⟩⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩).symm⟩

/-! ## The readings not taken -/

/-- Item b for cases under the PIO only. -/
def pensionOwnCases : Norm Refusal Fine :=
  { pension with scope := fun s => (s.offender = .institute ∧ s.supervisor ≠ .commission) ∧ s.earlyRetirement = false }

theorem no_collision_if_two_rules (s : Refusal) : ¬ Collide pensionOwnCases veterans s :=
  fun h => Bool.noConfusion (h.1.1.2.symm.trans h.2.1.1.2)

/-- The ZPP item if čl. 22 bound no later law. -/
def veteransNoClause : Norm Refusal Fine := { veterans with overrides := fun _ => False }

theorem settled_if_clause_does_not_bind : Settled pension veteransNoClause := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 ⟨.otherLegalPerson, .labourMinistry, true⟩ ⟨by decide, rfl⟩).1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- The PIO item if its later date did not count against čl. 22. -/
def pensionUndated : Norm Refusal Fine := { pension with enacted := 0 }

theorem settled_if_clause_decides : Settled veterans pensionUndated := by
  refine ⟨⟨.express, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 ⟨.institute, .labourMinistry, false⟩ ⟨rfl, by decide⟩).2 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih2980
