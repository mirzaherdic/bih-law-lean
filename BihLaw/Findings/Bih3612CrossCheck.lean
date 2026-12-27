import BihLaw.Defeasible

/-!
# BIH-3612, cross-check: first-instance court for a juvenile tried together with an adult in Republika Srpska

Second formalization (MH-2532), written from the articles before the first module was opened. "ZS": Zakon o sudovima Republike Srpske (37/12, in force 5. 5. 2012; čl. 30 not
amended). "ZM": Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (13/10, in force 1. 1. 2011, čl. 201; čl. 13, 14, 15 and 79 not amended).

* ZS čl. 30: 'Osnovni sud nadležan je da u prvom stepenu sudi: a) u krivičnim predmetima: … 4) za bilo koji krivični postupak protiv maloljetnika'. Item 1 has the words 'ako
  posebnim zakonom nije određena nadležnost drugog suda'; item 4 has not.
* ZM čl. 15 st. 2: 'Суд другог степена надлежан је да одлучује о жалбама против одлука првостепених судова, а у случајевима из члана 79. став 2. овог закона, суди у првом
  степену.'
* ZM čl. 79 st. 1, 2: 'Када је малољетник учествовао у извршењу кривичног дјела заједно са пунољетним лицем, поступак према њему се раздваја … Изузетно, након окончаног
  припремног поступка, а на образложен приједлог тужиоца, поступак према малољетнику може се спојити с поступком против пунољетног лица и спровести по одредбама овог закона
  само ако је спајање поступка неопходно за свестрано разјашњење ствари. О спајању поступка одлучује судија за малољетнике.' St. 5: no appeal against that ruling.
* ZM čl. 2 st. 3: a juvenile was 14 and not yet 18 at the time of the offence. Čl. 14, 72: jurisdiction over a juvenile ends at the age of 23.
* ZM čl. 11 (as last enacted by 68/20 čl. 5): 'Одредбе Кривичног законика …, Закона о кривичном поступку …, Закона о извршењу кривичних и прекршајних санкција … и други прописи
  примјењују се ако овим законом није другачије прописано.'
* ZM čl. 13: 'У кривичним предметима малољетника поступак воде судови одређени овим законом.'

**The two articles collide** in a joined trial: the basic court is never the second-instance court (ZS čl. 31 st. 2 tač. a: the district court hears appeals against basic courts).

**Priority.**
* ZM čl. 11 says that other regulations apply only where the ZM does not provide otherwise. 'Други прописи' has no limit that leaves the law on courts out, and čl. 13
  says of this very matter that the ZM names the courts. The clause was enacted whole again by 61/13 and by 68/20 (published 13. 7. 2020), so it is later than the ZS and speaks
  of the ZS as it found it. By `docs/method/conflicts.md`, "Two laws that each claim priority", a clause enacted again has the date of the amendment; the ZS has no clause of its
  own. So ZS čl. 30 gives way where ZM čl. 15 st. 2 names another court. It is written as an exception of the ZS rule, and nothing collides (`not_genuine`). That the clause
  reaches the law on courts, and by its later date prevails over it, is an inference from the words.
* Without the clause the ZM rule is strictly narrower and older, the ZS rule general and later: *specialis* and *posterior* point opposite ways and the conflict is genuine
  (`conflict_without_clause`). This is the control, and the answer if čl. 11 is held not to reach the law on courts.

Modelling choices.
* Joinder is a ruling of the juvenile judge that no appeal reaches; whether it is 'неопходно' is decided by that ruling, so the situation holds the ruling and not the judge's
  reasons.
* 'Maloljetnik' has one meaning in both laws, that of ZM čl. 2 st. 3 (age at the time of the offence); the ZS does not define it. If the ZS meant a person still under 18 at the
  trial, the conditions would cross, and without the clause the later ZS would prevail (`courts_law_prevails_if_minor_at_trial`): no genuine conflict on that reading either.
-/

namespace BihLaw.Findings.Bih3612CrossCheck

inductive Court where
  | basic
  | district
  | supreme
  deriving DecidableEq, Repr

/-- Criminal proceedings in Republika Srpska that have come to trial at first instance. -/
structure Trial where
  ageAtOffence : Nat
  ageAtTrial : Nat
  /-- The person took part in the offence together with an adult (ZM čl. 79 st. 1). -/
  withAdult : Bool
  /-- 'Након окончаног припремног поступка'. -/
  preparatoryEnded : Bool
  /-- 'На образложен приједлог тужиоца'. -/
  reasonedProposal : Bool
  /-- The juvenile judge ruled that the proceedings are joined, finding it necessary for clearing up the matter. -/
  joinedByRuling : Bool
  deriving Repr

/-- ZM čl. 2 st. 3. -/
def juvenile (t : Trial) : Prop := 14 ≤ t.ageAtOffence ∧ t.ageAtOffence < 18

/-- 'Случајеви из члана 79. став 2.' -/
def joined (t : Trial) : Prop :=
  t.withAdult = true ∧ t.preparatoryEnded = true ∧ t.reasonedProposal = true ∧ t.joinedByRuling = true

def courtsSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o sudovima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 37/12, 44/15, 100/17", article := "čl. 30 tač. a" }

def juvenileSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- ZS čl. 30 tač. a, item 4, by its own words: any criminal proceedings against a juvenile. Compliant: the basic court tries at first instance. -/
def basicCourtLiteral : Norm Trial Court :=
  { source := courtsSource, enacted := 20120505, scope := juvenile, deontic := .duty fun _ c => c = .basic }

/-- ZM čl. 15 st. 2 with čl. 79 st. 2, and the age limit of čl. 14 and 72. Compliant: the court of second instance for juvenile cases, the district court. -/
def secondInstanceCourt : Norm Trial Court :=
  { source := juvenileSource "čl. 15 st. 2", enacted := 20110101
    scope := fun t => juvenile t ∧ t.ageAtTrial < 23 ∧ joined t
    deontic := .duty fun _ c => c = .district }

/-- ZM čl. 11: 'други прописи примјењују се ако овим законом није другачије прописано'. The ZM provides otherwise where čl. 15 st. 2 names another court. -/
def clauseArt11 : Exception Trial :=
  { source := juvenileSource "čl. 11", holds := secondInstanceCourt.scope }

/-- ZS čl. 30 tač. a, item 4, with that clause. -/
def basicCourt : Norm Trial Court := { basicCourtLiteral with exceptions := [clauseArt11] }

/-- With the clause no situation falls under both rules. -/
theorem not_genuine : ¬ GenuineConflict basicCourt secondInstanceCourt :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨clauseArt11, List.mem_singleton_self _, h.1.2.1.1⟩) h

/-- The clause leaves the ZS rule its field: a juvenile tried alone comes before the basic court. -/
theorem basic_court_keeps_other_cases (t : Trial) (hj : juvenile t) (h : ¬ joined t) : basicCourt.applies t := by
  refine ⟨hj, ?_⟩
  intro e hmem
  rw [List.mem_singleton.1 hmem]
  exact fun hs => h hs.2.2

/-- Someone aged 17 committed a robbery with an adult; the investigation is over, the prosecutor gave a reasoned proposal and the juvenile judge joined the proceedings. The trial
begins a year later. -/
def witness : Trial :=
  { ageAtOffence := 17, ageAtTrial := 18, withAdult := true, preparatoryEnded := true, reasonedProposal := true, joinedByRuling := true }

theorem witness_joined : secondInstanceCourt.scope witness :=
  ⟨⟨by decide, by decide⟩, by decide, rfl, rfl, rfl, rfl⟩

/-- The collision by the words of the two articles alone. -/
theorem collision : Collide basicCourtLiteral secondInstanceCourt witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl witness_joined.1, Norm.applies_of_no_exceptions rfl witness_joined, ?_⟩
  intro c ⟨h1, h2⟩
  exact Court.noConfusion (h1.symm.trans h2)

theorem acts_differ : secondInstanceCourt.source.act ≠ basicCourtLiteral.source.act := by decide

/-- The ZM rule is strictly narrower: a juvenile tried alone falls only under the ZS. -/
theorem juvenile_law_special : PrevailsBy .specialis secondInstanceCourt basicCourtLiteral :=
  ⟨rfl, rfl, fun _ h => h.1, { witness with joinedByRuling := false }, ⟨by decide, by decide⟩, fun h => Bool.noConfusion h.2.2.2.2.2⟩

/-- The ZS is later than ZM čl. 15 and 79. -/
theorem courts_law_later : PrevailsBy .posterior basicCourtLiteral secondInstanceCourt :=
  ⟨rfl, rfl, acts_differ.symm, by decide, by decide⟩

/-- Control: if ZM čl. 11 did not reach the law on courts, the conflict would be genuine (an older special against a later general rule). Witness: the joined trial above. -/
theorem conflict_without_clause : GenuineConflict basicCourtLiteral secondInstanceCourt :=
  have h := unsettled_specialis_posterior juvenile_law_special courts_law_later
  ⟨witness, collision, h.2, h.1⟩

/-- ZS čl. 30 read as speaking of a person still under 18 at the trial. -/
def basicCourtMinorAtTrial : Norm Trial Court := { basicCourtLiteral with scope := fun t => juvenile t ∧ t.ageAtTrial < 18 }

/-- Control: on that reading, without the clause, the conditions cross and the later ZS prevails. -/
theorem courts_law_prevails_if_minor_at_trial : Settled basicCourtMinorAtTrial secondInstanceCourt := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, acts_differ.symm, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 witness witness_joined).2 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (show ¬ (20120505 : Nat) < 20110101 by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (show ¬ Rank.law.Above .law by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih3612CrossCheck
