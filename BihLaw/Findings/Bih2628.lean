import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2628: proof of a wartime injury or death without an official report: issued written evidence (Law čl. 40 st. 1 to 3) vs media reports or 'other sources' (instruction 6/24 point 7 a)

Formalized in MH-3071.

Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 60/23; "the Law"):
* čl. 40 st. 1: 'Dokazivanje u postupku utvrđivanja statusa civilne žrtve rata u skladu sa članom 10. ovog zakona, vrši se pisanim dokaznim sredstvima, izdatim u skladu sa propisima o upravnom postupku.'
* čl. 40 st. 2: 'Pisanim dokaznim sredstvima, iz stava (1) ovog člana, smatra se medicinska dokumentacija o liječenju izdata neposredno nakon nastanka oštećenja organizma, kao i drugi odgovarajući
  dokaz izdat od strane nadležne institucije o nastanku okolnosti u skladu sa članom 10. ovog zakona.'
* čl. 40 st. 3: '… smatra se i dokumentacija izdata od strane udruženja građana …' (accredited).
* čl. 40 st. 5: the minister 'će podzakonskim aktom bliže regulisati pitanja koja se odnose na … potrebnu dokumentaciju, vrednovanje dokumentacije u postupku …'
* čl. 5: the rules on administrative procedure apply 'izuzev u dijelu postupka koji je odredbama ovog zakona posebno uređen'.

Uputstvo o postupku za priznavanje statusa civilne žrtve rata (Službene novine Federacije BiH 6/24; "the instruction"), point 7 a) 1), and in the same words c) 1):
* 'zapisnik nadležne službe unutrašnjih poslova … ili uvjerenje lokalne službe civilne zaštite …, a ukoliko ovaj zapisnik ili uvjerenje ne postoje iz opravdanih razloga (uništena dokumentacija ili slučaj nije
  dokumentiran zbog ratnih okolnosti), moguće je koristiti druge relevantne izvore: činjenice iz sudskih presuda, ili činjenice iz dokumentacionih studija o ratnim događajima, ili pisane ovjerene izjave o
  događaju najmanje dva svjedoka, ili medijske izvještaje ili druge izvore iz kojih se može potvrditi događaj.'
* Its lead-in takes these papers 'Osim dokumentacije kojom se dokazuje ispunjenost uslova propisanih Zakonom': beside the Law's evidence, not as a part of it.

Readings the proof rests on, each with the other one as a control.
* Čl. 40 st. 1 says how the status is proved and leaves no other way; st. 2 and 3 say what counts (`no_collision_if_examples`: they name examples, and with the Zakon o upravnom postupku (Službene novine Federacije
  BiH 2/98, 48/99, 61/22) čl. 157 st. 2 anything suitable is proof).
* Čl. 40 st. 5 lets the minister regulate 'bliže'; it is not read as giving way to other kinds of proof (`settled_if_law_yields`).

Modelling choices.
* 'Iz opravdanih razloga' is modelled by the two reasons the brackets name, so no open term is needed.
* Court judgments, documentary studies and certified statements of two witnesses are granted to the Law as proof: the first is issued by an institution, the others may be. The clash is then shown for media reports and 'other
  sources' alone, the strongest case.
-/

namespace BihLaw.Findings.Bih2628

open BihLaw

/-- On what the status is asked for (Law čl. 10; instruction point 7). -/
inductive Ground where
  /-- 7 a) 1): injured in the events of the war -/
  | injuredInWarEvents
  /-- 7 a) 2) -/
  | torture
  /-- 7 a) 3) -/
  | leftoverExplosive
  /-- 7 b) -/
  | specialCategory
  /-- 7 c) 1): family of a person killed in the events of the war -/
  | familyOfKilled
  /-- 7 c) 2) -/
  | familyOfMissing
  deriving DecidableEq, Repr

structure Claim where
  ground : Ground
  /-- the police record or the civil defence certificate exists -/
  officialReport : Bool
  /-- 'uništena dokumentacija' -/
  destroyed : Bool
  /-- 'slučaj nije dokumentiran zbog ratnih okolnosti' -/
  undocumentedBecauseOfWar : Bool
  deriving DecidableEq, Repr

/-- The evidence on which the circumstances of the injury or death are found proved. -/
inductive Evidence where
  | medicalRecords
  | institution
  | association
  | judgment
  | study
  | twoCertifiedStatements
  | mediaReport
  | otherSource
  deriving DecidableEq, Repr

def instructionAct : String := "Uputstvo o postupku za priznavanje statusa civilne žrtve rata"

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

def instructionSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := instructionAct, gazette := "Službene novine Federacije BiH 6/24", article }

/-- The instruction, point 7 a) 1) and c) 1) (quoted above).

Conditions: an injury or a death in the events of the war; no police record and no civil defence certificate; for one of the reasons in the brackets. Allowed: the sources it lists. -/
def instruction : Norm Claim Evidence :=
  { source := instructionSource "čl. 7 tač. a"
    enacted := 20240125
    scope := fun s => (s.ground = .injuredInWarEvents ∨ s.ground = .familyOfKilled) ∧ s.officialReport = false ∧
      (s.destroyed = true ∨ s.undocumentedBecauseOfWar = true)
    deontic := .permission fun _ c =>
      c = .judgment ∨ c = .study ∨ c = .twoCertifiedStatements ∨ c = .mediaReport ∨ c = .otherSource }

/-- The Law, čl. 40 st. 1 with st. 2 and 3 (quoted above).

Conditions: a procedure on the status under čl. 10 (the situation type). Compliant: proof by the written evidence of st. 2 and 3; judgments, studies and certified statements are granted (see above). -/
def law : Norm Claim Evidence :=
  { source := lawSource "čl. 40 st. 1"
    enacted := 20230817
    scope := fun _ => True
    deontic := .duty fun _ c => c ≠ .mediaReport ∧ c ≠ .otherSource }

theorem collide_of_scope (s : Claim) (h : instruction.scope s) : Collide instruction law s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    .mediaReport, Or.inr (Or.inr (Or.inr (Or.inl rfl))), fun hc => hc.1 rfl⟩

def witness : Claim :=
  { ground := .injuredInWarEvents, officialReport := false, destroyed := true, undocumentedBecauseOfWar := false }

/-- A man was wounded by shelling in 1993 and the police file burned. He shows a newspaper report on the shelling that names him. The instruction lets the body find the circumstances proved by it; the Law has them
proved by written evidence issued under the rules of administrative procedure, and a newspaper report is none. A bylaw against its law: no reconciling rule decides. -/
theorem conflict : GenuineConflict instruction law :=
  ⟨witness, collide_of_scope witness ⟨Or.inl rfl, rfl, Or.inl rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control, the other reading of čl. 40: st. 2 and 3 name examples, and any suitable evidence proves the case. -/
def lawExamples : Norm Claim Evidence := { law with deontic := .duty fun _ _ => True }

theorem no_collision_if_examples (s : Claim) : ¬ Collide instruction lawExamples s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn trivial

/-- Control, the other reading of čl. 40 st. 5: the Law gives way to what the minister lays down on the documents. -/
def lawYields : Norm Claim Evidence := { law with yields := fun src => src.act = instructionAct }

theorem settled_if_law_yields : Settled instruction lawYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion hp.2.1
  | posterior => exact Rank.noConfusion hp.2.1
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih2628
