import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0413: the Federal Ministry of Internal Affairs takes over a cantonal ministry's federal tasks on its own finding (Zakon o unutrašnjim poslovima FBiH čl. 67) vs a federal body executes a canton's federal tasks only on the Government's decision (Zakon o organizaciji organa uprave čl. 85 st. 3)

Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine (Službene novine Federacije BiH 81/14) and
Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 35/05),
both as published (no amending act of either found, MH-499, MH-513). Rejected candidate, proved here (MH-523).

A cantonal ministry of internal affairs does not implement a federal law of the Federal Ministry's
competence that federal law entrusts to it; the Federal Ministry has warned it in writing; the
Government of the Federation has taken no decision. 81/14 čl. 67, read on its own words, makes the
Federal Ministry (or the Federal Police Administration) perform the tasks directly ('neposredno će
izvršavati te zadatke') whenever the cantonal ministry, despite a warning, does not implement the law,
**or** refusing to implement it could cause serious harm. The Zakon o organizaciji organa uprave gives a
federal body the cantonal body's federal tasks only through its čl. 85: a written warning (st. 1), then,
if the failure persists **and** delay could cause serious harm, a notice to the Government (st. 2), and the
Government either seeks agreement with the canton or decides to order the federal body to execute the
law directly (st. 3). Read with its čl. 5 st. 2 (the cantonal bodies are competent for the tasks a
federal law delegates to the canton) and čl. 4 st. 2 (bodies act within the powers the law gives them),
st. 3 says a contrario that the federal body does not take over without that decision.

Two readings of 81/14 čl. 67, which says the Ministry performs the tasks 'u skladu sa odredbama čl. 85.
i 86. Zakona o organizaciji uprave':

* (i) the reference brings in the procedure of čl. 85, Government decision included: then the Ministry
  takes over only on that decision, and the two laws never govern one case in opposite ways
  (`compatible_incorporated`).
* (ii) the reference governs only the manner of the takeover and its costs (čl. 86), and čl. 67's own
  conditions decide when: then the two collide (`collide`) where the cantonal ministry fails despite a
  warning and the Government has not decided. Even so the collision is settled: both are laws of the
  Federation, 81/14 is the later act (in force 11 October 2014; the Zakon o organizaciji organa uprave
  on 28 June 2005), and the federal norm is not the narrower one (it covers every federal body and
  every federal law entrusted to a canton, 81/14 only the internal-affairs tasks), so *lex posterior*
  decides for 81/14 and nothing points back (`settled`). The reference to čl. 85–86 is not a clause
  that gives way ('ako zakonom nije drugačije određeno'); it is not encoded as `yields`.

On neither reading is there a genuine conflict (`not_genuine`).

Modelling choices. The situation type is a case in which a federal law entrusts tasks to a cantonal
body (for 81/14, a cantonal ministry of internal affairs) and that body does not perform them. Conduct:
whether the federal body performs the tasks directly. 'teže štetne posljedice' is an open term of 81/14
čl. 67 (`seriousHarm`); no theorem here needs it to hold, as the witness falls under čl. 67's first
alternative.
-/

namespace BihLaw.Findings.Bih0413

/-- A federal law's tasks that a federal law entrusts to a cantonal body, which does not perform them. -/
structure Case where
  /-- The law is one 'iz nadležnosti Federalnog ministarstva i Uprave policije' and the cantonal body a
  cantonal ministry of internal affairs (81/14 čl. 66 st. 1, 67). -/
  internalAffairs : Bool
  /-- The federal body has warned the cantonal body in writing (ZOOU čl. 85 st. 1; 'i pored upozorenja',
  81/14 čl. 67). -/
  warned : Bool
  /-- The cantonal body still does not implement the law after the warning. -/
  stillFails : Bool
  /-- The Government of the Federation has decided to order the federal body to execute the law directly
  (ZOOU čl. 85 st. 3). -/
  govDecision : Bool
  deriving Repr

def zoouSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article }

def zupSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 81/14", article }

/-- 81/14 čl. 67, second alternative. -/
def seriousHarm : OpenTerm Case :=
  { term := "ako bi odbijanje tog provođenja moglo izazvati teže štetne posljedice po interese Federacije ili Bosne i Hercegovine"
    source := zupSource "čl. 67"
    decidedBy := "the Federal Ministry of Internal Affairs or the Federal Police Administration, which establishes it ('utvrdi'), under review of the courts"
    why := "the law gives no measure of which consequences are serious ('teže')" }

/-- 81/14 čl. 67, reading (ii): "Ako Federalno ministarstvo, odnosno Uprava policije utvrdi da kantonalno
ministarstvo, i pored upozorenja, ne provodi federalne zakone ili propise iz nadležnosti Federalnog
ministarstva i Uprave policije ili ako bi odbijanje tog provođenja moglo izazvati teže štetne posljedice
po interese Federacije ili Bosne i Hercegovine, Federalno ministarstvo, odnosno Uprava policije
neposredno će izvršavati te zadatke u skladu sa odredbama čl. 85. i 86. Zakona o organizaciji uprave dok
se ne uspostave uvjeti da kantonalna ministarstva izvrše te zadatke."

Conditions encoded: an internal-affairs law of the Federal Ministry's competence entrusted to a cantonal
ministry, and either the failure despite a warning or the open term. Compliant: the federal body performs
the tasks directly. In force on the eighth day after publication on 3 October 2014 (čl. 103). -/
def directExecution : Norm Case Bool :=
  { source := zupSource "čl. 67"
    enacted := 20141011
    scope := fun s => s.internalAffairs = true ∧
      ((s.warned = true ∧ s.stillFails = true) ∨ seriousHarm.Holds s)
    deontic := .duty fun _ c => c = true }

/-- 81/14 čl. 67, reading (i): the same, the reference to čl. 85 bringing in the Government's decision. -/
def directExecutionIncorporated : Norm Case Bool :=
  { source := zupSource "čl. 67"
    enacted := 20141011
    scope := fun s => s.internalAffairs = true ∧
      ((s.warned = true ∧ s.stillFails = true) ∨ seriousHarm.Holds s) ∧ s.govDecision = true
    deontic := .duty fun _ c => c = true }

/-- ZOOU čl. 85 st. 3 (a contrario), read with čl. 5 st. 2 and čl. 4 st. 2. St. 3: "Vlada Federacije odmah
će obavijestiti vladu kantona, odnosno općinskog načelnika i gradonačelnika radi dogovora o rješavanju
spornog pitanja, odnosno donijet će odluku kojom će narediti nadležnom federalnom organu uprave da
neposredno izvršava federalni propis i međunarodni ugovor, dok te poslove ne počne obavljati nadležni
kantonalni, odnosno općinski, ili gradski organ uprave." čl. 5 st. 2: "Kantonalni, općinski i gradski
organi nadležni su da obavljaju i upravne i stručne poslove koji se federalnim, odnosno kantonalnim
zakonom delegiraju ili prenesu na kanton, općinu, odnosno grad." čl. 4 st. 2: "Organi uprave poslove
uprave iz svoje nadležnosti obavljaju samostalno u granicama ovlaštenja utvrđenih u ustavu, zakonu i
drugim propisima."

Conditions encoded: a federal law's tasks delegated to a cantonal body (every `Case`) and no decision of
the Government. Compliant: the federal body does not perform them directly. In force on the eighth day
after publication on 20 June 2005 (čl. 156). -/
def onlyByDecision : Norm Case Bool :=
  { source := zoouSource "čl. 85 st. 3 (a contrario), with čl. 5 st. 2 and čl. 4 st. 2"
    enacted := 20050628
    scope := fun s => s.govDecision = false
    deontic := .duty fun _ c => c = false }

/-- A cantonal ministry of internal affairs that does not implement a federal law of the Federal
Ministry's competence after a written warning, with no decision of the Government. -/
def witness : Case := { internalAffairs := true, warned := true, stillFails := true, govDecision := false }

/-- On reading (ii) the two collide: čl. 67 has the Federal Ministry perform the tasks, the Zakon o
organizaciji organa uprave keeps them with the cantonal body until the Government decides. -/
theorem collide : Collide directExecution onlyByDecision witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun c ⟨h1, h2⟩ => by subst h1; cases h2⟩

/-- A case outside 81/14: a federal law of another ministry entrusted to a cantonal body. -/
def otherFederalLaw : Case :=
  { internalAffairs := false, warned := true, stillFails := true, govDecision := false }

/-- Same legal order and rank, two acts, 81/14 the later one, and the Zakon o organizaciji organa uprave
not narrower (it also governs `otherFederalLaw`): *lex posterior* settles the collision for 81/14, and
no rule points back. The rejection of BIH-0413 on reading (ii), proved. -/
theorem settled : Settled directExecution onlyByDecision := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 otherFederalLaw rfl
    exact Bool.noConfusion h.1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- On reading (i) the two never govern one case in opposite ways: čl. 67 then needs the Government's
decision, and the a contrario rule of čl. 85 st. 3 governs only where there is none. -/
theorem compatible_incorporated : ∀ s, ¬ Collide directExecutionIncorporated onlyByDecision s := by
  intro s ⟨ha, hb, _⟩
  have h1 : s.govDecision = true := ha.1.2.2
  have h2 : s.govDecision = false := hb.1
  rw [h1] at h2
  exact Bool.noConfusion h2

/-- No genuine conflict on either reading, in any case. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt directExecution onlyByDecision s :=
  fun _ => not_genuine_of_settled (.inl settled)

theorem not_genuine_incorporated : ∀ s, ¬ GenuineConflictAt directExecutionIncorporated onlyByDecision s :=
  fun s hg => compatible_incorporated s hg.1

end BihLaw.Findings.Bih0413
