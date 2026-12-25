import BihLaw.Defeasible

/-!
# BIH-1830, cross-check (MH-1697): the census the staff of the Federal Ministry of Internal Affairs is measured by

Second formalization, written without reading `BihLaw.Findings.Bih1830` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1697 and the articles in `corpus/fbih/`. The census as the conduct
follows the cantonal analogue BIH-0748 (its cross-check module).

* Zakon o unutrašnjim poslovima FBiH (ZUP; 81/14) čl. 11: "Struktura uposlenika Federalnog ministarstva i Uprave
  policije odražava nacionalnu strukturu stanovništva prema posljednjem važećem popisu stanovništva u Bosni i
  Hercegovini." Čl. 2: "Uprava policije je federalna uprava u sastavu Federalnog ministarstva …".
* Ustav FBiH čl. IX.11a: "Konstitutivni narodi i grupa Ostalih će biti proporcionalno zastupljeni u javnim institucijama
  u Federaciji BiH. Kao ustavni princip, takva proporcionalna zastupljenost će se bazirati na popisu iz 1991. godine, dok
  se Aneks 7. u potpunosti ne provede, u skladu sa Zakonom o državnoj službi Bosne i Hercegovine. Ovaj opći princip će se
  precizirati entitetskim zakonima. Entitetski zakoni će utvrditi konkretne rokove i reguliraće pomenuti princip, u skladu
  sa regionalnom etničkom strukturom entiteta i kantona. Javne institucije u smislu ovog člana su ministarstva u Vladi
  Federacije BiH i vladama kantona, …"
* Ustav FBiH čl. IX.7 st. 1: "Objavljeni rezultati popisa stanovništva iz 1991. godine na odgovarajući način će se
  koristiti za sva izračunavanja koja zahtijevaju demografske podatke dok se Aneks 7. u potpunosti ne provede." St. 2
  (Amandman CXXVIII, 79/22): "Izuzetno od odredbe stava (1) ovog člana, objavljeni rezultati posljednjeg popisa
  stanovništva u Bosni i Hercegovini koristit će se za izračunavanja koja zahtijevaju demografske podatke a potrebna su
  za izbor delegata u Dom naroda."

**The mandate to entity laws** in čl. IX.11a (to make the principle precise, set deadlines, regulate it in line with the
regional ethnic structure) is no clause by which the Constitution gives way to ZUP: it develops 'pomenuti princip', of
which the 1991 basis until Annex 7 is implemented is a part. The other entity laws on the same staff keep 1991 (Zakon o
državnoj službi u FBiH čl. 2 st. 2; Zakon o namještenicima u organima državne službe u FBiH čl. 4 st. 2). So `yields` is
not set.

**'Posljednji važeći popis'** is not read as the 1991 census: the Constitution itself uses 'posljednji popis' for another
one (čl. IX.7 st. 2, an exception to st. 1). `no_collision_if_last_is_1991` shows what that reading would do.
-/

namespace BihLaw.Findings.Bih1830CrossCheck

open BihLaw

/-- Whose national composition is determined. -/
inductive Staff where
  /-- the employees of the Federal Ministry of Internal Affairs, its Police Administration included (ZUP čl. 2) -/
  | internalAffairs
  /-- the employees of another ministry in the Government of the Federation -/
  | otherFederalMinistry
  /-- staff of a public institution of čl. IX.11a that is no federal ministry (cantonal ministry, municipal body, court) -/
  | otherPublicInstitution
  /-- staff outside the last sentence of čl. IX.11a -/
  | outside
  deriving Repr, DecidableEq

/-- What a calculation with demographic data is for. -/
inductive Use where
  | staffComposition (staff : Staff)
  | delegatesToHouseOfPeoples
  deriving Repr, DecidableEq

/-- One calculation that needs demographic data. -/
structure Calculation where
  use : Use
  /-- the year of the last valid census in Bosnia and Herzegovina -/
  lastCensus : Nat
  deriving Repr, DecidableEq

def zup : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 81/14", article := "čl. 11" }

def ustav (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article }

/-- Annex 7 of the General Framework Agreement is not yet fully implemented. -/
def annex7Pending : OpenTerm Calculation :=
  { term := "dok se Aneks 7. u potpunosti ne provede"
    source := ustav "čl. IX.11a"
    decidedBy := "not named by the Constitution; in a dispute, the Constitutional Court of the Federation"
    why := "the Constitution names neither a criterion nor a body for when Annex 7 is fully implemented" }

/-- ZUP čl. 11 with čl. 2 (quoted above). Condition: the composition of the ministry's and the Administration's employees
is determined. No exception, no time limit. Published 3 October 2014, in force on the eighth day (čl. 103). -/
def lastCensusRule : Norm Calculation Nat :=
  { source := zup, enacted := 20141011
    scope := fun s => s.use = .staffComposition .internalAffairs
    deontic := .duty fun s year => year = s.lastCensus }

/-- Čl. IX.11a (quoted above). Conditions: the staff of a public institution of its last sentence, among them the
ministries in the Government of the Federation; Annex 7 not fully implemented (open term). -/
def publicInstitutions : Norm Calculation Nat :=
  { source := ustav "čl. IX.11a"
    scope := fun s => (s.use = .staffComposition .internalAffairs ∨ s.use = .staffComposition .otherFederalMinistry ∨
      s.use = .staffComposition .otherPublicInstitution) ∧ annex7Pending.Holds s
    deontic := .duty fun _ year => year = 1991 }

/-- Čl. IX.7 st. 2, added by Amendment CXXVIII (quoted above). -/
def houseOfPeoples : Exception Calculation :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution
        act := "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 79/22, ispravka 80/22", article := "Amandman CXXVIII" }
    holds := fun s => s.use = .delegatesToHouseOfPeoples }

/-- Čl. IX.7 st. 1 (quoted above). Condition: any calculation that needs demographic data (every `Calculation`), Annex 7
not fully implemented. 'Na odgovarajući način' leaves room for how the 1991 results are used, not for another census. -/
def allCalculations : Norm Calculation Nat :=
  { source := ustav "čl. IX.7 st. 1"
    scope := fun s => annex7Pending.Holds s
    exceptions := [houseOfPeoples]
    deontic := .duty fun _ year => year = 1991 }

/-- The composition of the ministry's staff is determined after a census later than that of 1991. The year 2013 is not from
the corpus; `conflict_of_later_census` needs only that it is not 1991. -/
def witness : Calculation := { use := .staffComposition .internalAffairs, lastCensus := 2013 }

/-- Law against constitution, neither giving way: never settled. -/
theorem unsettled : ¬ Settled lastCensusRule publicInstitutions ∧ ¬ Settled publicInstitutions lastCensusRule :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Every calculation of the ministry's composition with a last census other than that of 1991 is a case. -/
theorem conflict_of_later_census (s : Calculation) (hu : s.use = .staffComposition .internalAffairs)
    (h7 : annex7Pending.Holds s) (hy : s.lastCensus ≠ 1991) :
    GenuineConflictAt lastCensusRule publicInstitutions s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hu, Norm.applies_of_no_exceptions rfl ⟨Or.inl hu, h7⟩,
      fun _ hc => hy (Eq.trans (Eq.symm hc.1) hc.2)⟩, unsettled⟩

/-- **ZUP čl. 11 against čl. IX.11a.** The staff of the ministry with its Police Administration is measured by the last
census under the law and by that of 1991 under the Constitution, while Annex 7 is not fully implemented. -/
theorem conflict (h : Determined [annex7Pending] witness) : GenuineConflict lastCensusRule publicInstitutions :=
  ⟨witness, conflict_of_later_census witness rfl (h annex7Pending (List.mem_singleton.2 rfl)) (by decide)⟩

/-- **ZUP čl. 11 against čl. IX.7**, in the same case: its exception is for the House of Peoples only. -/
theorem conflict_all_calculations (h : Determined [annex7Pending] witness) :
    GenuineConflict lastCensusRule allCalculations := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨h annex7Pending (List.mem_singleton.2 rfl), ?_⟩,
    fun _ hc => absurd (Eq.trans (Eq.symm hc.1) hc.2) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he hs
  rw [List.mem_singleton.1 he] at hs
  exact absurd hs (by simp [houseOfPeoples, witness])

/-- The rule to apply is the Constitution's: *lex superior*. It decides but does not reconcile. -/
theorem constitution_superior : PrevailsBy .superior publicInstitutions lastCensusRule :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Controls -/

theorem no_collision_after_annex7 (s : Calculation) (h : ¬ annex7Pending.Holds s) :
    ¬ Collide lastCensusRule publicInstitutions s :=
  fun hc => h hc.2.1.1.2

theorem no_collision_if_last_is_1991 (s : Calculation) (h : s.lastCensus = 1991) :
    ¬ Collide lastCensusRule publicInstitutions s :=
  fun hc => hc.2.2 1991 ⟨Eq.symm h, rfl⟩

/-! ## The same clash for the staff itself -/

/-- Whatever the margin `t` (per thousand) that 'odražava' and 'proporcionalno' leave: a staff share within `t` of a
group's share in both censuses exists only if the two shares differ by at most `2 * t`. The corpus holds no census
results, so the difference is a hypothesis. -/
theorem no_share_reflects_both (t share1991 shareLast staff : Nat)
    (h : share1991 + 2 * t < shareLast ∨ shareLast + 2 * t < share1991) :
    ¬ ((staff ≤ share1991 + t ∧ share1991 ≤ staff + t) ∧ (staff ≤ shareLast + t ∧ shareLast ≤ staff + t)) := by
  omega

end BihLaw.Findings.Bih1830CrossCheck
