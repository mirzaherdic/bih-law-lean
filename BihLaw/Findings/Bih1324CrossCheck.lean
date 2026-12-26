import BihLaw.Defeasible

/-!
# BIH-1324, cross-check (MH-1314)

Second formalization, written without reading `BihLaw.Findings.Bih1324` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1314 and the texts in `corpus/canton-10/zakon-o-radu/` and
`corpus/fbih/zakon-o-radu/`.

**Kanton 10**, čl. 24 st. 3: "Ako poslodavac ne zaključi ugovor o radu s radnikom u pisanoj formi, a radnik obavlja poslove za
poslodavca uz naknadu, smatra se da je zasnovan radni odnos na neodređeno vrijeme."

**Federation**, čl. 24 st. 3: the same, then ", ako poslodavac drugačije ne dokaže."

**Reading.** The cantonal sentence has no proviso, so what it deems is fixed once its two conditions hold: no written contract, and work
for pay. The federal law lets the employer prove otherwise, and once the employer has, the relation is what was proved. The sentences are
otherwise the same, so the missing proviso is the only difference. One could read 'smatra se' in the cantonal law as a presumption that
yields to proof even without the proviso; then the two would agree. But the federal law had to write the proviso to have that effect, and
the cantonal law, which follows its text, leaves it out. The witness is an oral contract of employment for a fixed term, so that it does
not turn on whether the person was a worker at all (a contract of another kind, cantonal čl. 163).

**After the comparison** (added once the blind module was committed; no definition or theorem changed). The first module makes the meaning
of the cantonal 'smatra se' an open term and proves the conflict only if the consequence stands against the employer's proof; this module
assumes that reading, so `conflict` holds only on it. The general rule read since then points the other way: "ne treba dokazivati činjenice
čije postojanje zakon pretpostavlja, ali je dopušteno dokazivati nepostojanje tih činjenica, ako zakonom nije drukčije određeno" (FBiH
Zakon o upravnom postupku, čl. 158 st. 3; the law on civil procedure was not in `corpus/` then).

**Rejected in MH-1627.** The FBiH Zakon o parničnom postupku (53/03, 73/05, 19/06, 98/15), read since, has the same rule for the court:
"Činjenice čije postojanje zakon pretpostavlja ne treba dokazivati, ali se može dokazivati da te činjenice ne postoje, ako zakonom nije što
drugo određeno" (čl. 125 st. 3). The cantonal law excludes no proof, so the presumption yields to it, and the reading this module assumes is
not taken. `conflict` below shows only what would follow from it; the reasons and `not_genuine` are in `BihLaw.Findings.Bih1324`.

**Exception, in both laws.** Čl. 27 st. 1 and 5: a director may work without employment, under another contract.

**Čl. 1 of both laws** ends with the same words, "ako drugim zakonom ili međunarodnim ugovorom nije drukčije (drugačije)
određeno". A third law with its own rule for the case (civil servants, police) is an exception to both norms (`thirdLaw`). The clause
does not make one labour law give way to the other: read so widely it would do it in both directions, and then too neither is settled
(`conflict_if_clause_reaches_the_other_law`). Čl. 181 of the federal law ("Nadležni organi kantona donijet će odnosno uskladiti
propise sa ovim zakonom") says that cantonal rules are to follow it, so a cantonal departure is not the 'other law' it leaves room for.

**Same situation.** The federal law applies in the whole Federation, Kanton 10 included; the cantonal law to work in the canton. They
are of different legal orders, so *lex specialis* and *lex posterior* do not order them.
-/

namespace BihLaw.Findings.Bih1324CrossCheck

open BihLaw

/-- What the employer proves about the relation. -/
inductive Proved where
  /-- employment, but agreed orally for a fixed term -/
  | fixedTermEmployment
  /-- no employment at all -/
  | noEmployment
  deriving Repr, DecidableEq

/-- A person working for an employer in Kanton 10, whose legal position a court or an inspector determines. -/
structure Situation where
  inKanton10 : Bool
  /-- a contract of employment was concluded in writing -/
  writtenContract : Bool
  /-- 'obavlja poslove za poslodavca uz naknadu' -/
  worksForPay : Bool
  /-- what the employer has proved against employment for an indefinite term, if anything -/
  proved : Option Proved
  /-- a director without employment (čl. 27 st. 5) -/
  directorWithoutEmployment : Bool
  otherLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- How the relation is treated. -/
inductive Status where
  | indefinite
  | fixedTerm
  | noEmployment
  deriving Repr, DecidableEq

/-- The Kanton 10 law, in the gazette version read. -/
def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu"
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

/-- The federal law, in the version read. -/
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of either law: "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno" (a third law or a treaty). -/
def thirdLaw (source : Source) : Exception Situation :=
  { source, holds := fun s => s.otherLawOtherwise = true }

/-- Čl. 27 st. 5 of either law: a director without employment has the rights of the contract with the employer. -/
def directorOut (source : Source) : Exception Situation :=
  { source, holds := fun s => s.directorWithoutEmployment = true }

/-- The relation that results from the proof, or from the lack of it. -/
def resulting : Option Proved → Status
  | none => .indefinite
  | some .fixedTermEmployment => .fixedTerm
  | some .noEmployment => .noEmployment

/-- Kanton 10 čl. 24 st. 3: without a written contract, work for pay is employment for an indefinite term. -/
def cantonal : Norm Situation Status :=
  { source := k10 "čl. 24 st. 3"
    scope := fun s => s.inKanton10 = true ∧ s.writtenContract = false ∧ s.worksForPay = true
    exceptions := [directorOut (k10 "čl. 27 st. 5"), thirdLaw (k10 "čl. 1")]
    deontic := .duty fun _ c => c = .indefinite }

/-- Federation čl. 24 st. 3: the same, "ako poslodavac drugačije ne dokaže"; if the employer does, the relation is what was proved. -/
def federal : Norm Situation Status :=
  { source := fbih "čl. 24 st. 3"
    scope := fun s => s.writtenContract = false ∧ s.worksForPay = true
    exceptions := [directorOut (fbih "čl. 27 st. 5"), thirdLaw (fbih "čl. 1")]
    deontic := .duty fun s c => c = resulting s.proved }

/-- A worker in Kanton 10 without a written contract, paid for the work; the employer proves an oral contract for a fixed term. -/
def witness : Situation :=
  { inKanton10 := true, writtenContract := false, worksForPay := true, proved := some .fixedTermEmployment
    directorWithoutEmployment := false, otherLawOtherwise := false }

theorem collide : Collide cantonal federal witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · simp [cantonal, directorOut, thirdLaw, witness]
  · simp [federal, directorOut, thirdLaw, witness]
  · intro c h
    exact absurd (h.1.symm.trans h.2) (by decide)

/-- For the worker of the witness the cantonal law holds employment for an indefinite term established whatever the employer proves; under
the federal law the proof counts, and the employment is for the fixed term. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Where the employer proves nothing the two laws agree: the conflict lies only in the proviso. -/
theorem agree_without_proof (s : Situation) (h : s.proved = none) (c : Status) :
    c = .indefinite ↔ c = resulting s.proved := by
  rw [h]; exact Iff.rfl

/-- A labour law that would give way to any other law, the other labour law included. -/
def Wide (n : Norm Situation Status) : Norm Situation Status :=
  { n with yields := fun src => src.rank = .law ∧ src.jurisdiction ≠ n.source.jurisdiction }

/-- If "drugim zakonom" in čl. 1 reached the other labour law, each would give way to the other, and neither would be settled. -/
theorem conflict_if_clause_reaches_the_other_law : GenuineConflict (Wide cantonal) (Wide federal) :=
  ⟨witness, collide,
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩),
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩)⟩

end BihLaw.Findings.Bih1324CrossCheck
