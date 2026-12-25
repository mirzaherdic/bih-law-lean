import BihLaw.Defeasible

/-!
# BIH-2009: an employer with up to 30 workers outside the listed activities and without professional staff does the safety work itself (FBiH rulebook 34/21 čl. 5 st. 1) vs engages an authorised organisation (Zakon o zaštiti na radu čl. 33 st. 2, 4)

Formalized in MH-1441. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020. "Rulebook": Pravilnik o načinu i uvjetima
obavljanja poslova zaštite na radu kod poslodavca, 34/21, issued under ZZNR čl. 33 st. 5, published 30. 4. 2021, in force the next day (čl. 10).

* ZZNR čl. 33 st. 2: 'Ako se u nedostatku stručnog osoblja poslovi zaštite i prevencije ne mogu organizovati kod poslodavca, poslodavac će angažovati
  ovlaštenu organizaciju za zaštitu na radu.'
* ZZNR čl. 33 st. 4: 'Poslove zaštite na radu poslodavac može da obavlja sam u djelatnostima trgovine, … i u stambeno-komunalnim djelatnostima, ako ima do
  30 radnika.'
* Rulebook čl. 5 st. 1: the same list, then 'kao i u drugim djelatnostima, ako ima do 30 radnika, te ukoliko je internim aktom o zaštiti na radu, a na osnovu
  akta o procjeni rizika, utvrđeno da kod poslodavca ne postoje poslovi sa povećanim rizikom.'
* Rulebook čl. 6 st. 1: 'Ako se u nedostatku stručnog osoblja iz člana 5. ovog pravilnika poslovi iz oblasti zaštite na radu ne mogu organizovati kod
  poslodavca, poslodavac iz člana 5. ovog pravilnika će angažovati ovlaštenu organizaciju za zaštitu na radu.'

**The open term.** The duty of st. 2 needs more than missing staff: for want of it the work 'cannot be organised' at the employer's. Neither act says when that
is so. The theorem takes it as a hypothesis (`cannotOrganise`). For it speaks st. 4: were small employers without staff able to organise the work in every
activity, the list would have no effect.

**Čl. 6 st. 1 of the rulebook** repeats st. 2, and what it means for the employers of čl. 5 st. 1 decides the finding. It speaks of the staff 'iz člana 5.', and
čl. 5 asks for staff only in st. 2, of employers with more than 30 workers. An employer of st. 1 lacks no staff that čl. 5 asks for, so the exception is read as
reaching those of st. 2 only. If it reached st. 1 as well, with the condition of the law, the two acts would say the same (`no_conflict_if_article_6_reaches`).

**The minister's power (čl. 33 st. 5)** covers the manner and conditions of the work by risk, activity and number of workers. A condition added to st. 4 is within it
(BIH-1994); freeing from st. 2 employers whom st. 4 does not free is not setting a condition. If the clause did allow it, nothing would collide
(`no_conflict_if_delegated`).
-/

namespace BihLaw.Findings.Bih2009

open BihLaw

structure Employer where
  /-- one of the activities listed in ZZNR čl. 33 st. 4 -/
  listedActivity : Bool
  workers : Nat
  /-- has professional staff for safety at work -/
  professionalStaff : Bool
  /-- the internal act, on the basis of the risk assessment, establishes that there are no jobs with increased risk -/
  noRiskJobsEstablished : Bool
  deriving Repr

/-- Who does the safety work. -/
inductive Performer where
  /-- the employer itself, no organisation engaged -/
  | employer
  | organisation
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
    gazette := "Službene novine Federacije BiH 79/20", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu i uvjetima obavljanja poslova zaštite na radu kod poslodavca",
    gazette := "Službene novine Federacije BiH 34/21", article }

def cannotOrganise : OpenTerm Employer :=
  { term := "poslovi zaštite i prevencije ne mogu organizovati kod poslodavca"
    source := law "čl. 33 st. 2"
    decidedBy := "the labour inspectorate, under court review"
    why := "neither act says when the work cannot be organised at an employer that has no professional staff" }

/-- Rulebook čl. 6 st. 1 (quoted above), on the reading taken: the staff 'iz člana 5.' is that of čl. 5 st. 2, asked of employers with more than 30 workers. -/
def article6 : Exception Employer :=
  { source := rulebook "čl. 6 st. 1"
    holds := fun s => 30 < s.workers ∧ s.professionalStaff = false ∧ cannotOrganise.Holds s }

/-- Rulebook čl. 5 st. 1 (quoted above). Conditions: any activity ('kao i u drugim djelatnostima'); up to 30 workers; no jobs with increased risk, established by
the internal act. No staff is asked for. Allowed: the employer does the work itself. -/
def alone : Norm Employer Performer :=
  { source := rulebook "čl. 5 st. 1"
    enacted := 20210501
    scope := fun s => s.workers ≤ 30 ∧ s.noRiskJobsEstablished = true
    exceptions := [article6]
    deontic := .permission fun _ c => c = .employer }

/-- ZZNR čl. 33 st. 4 (quoted above): the employers the law itself frees. -/
def listed : Exception Employer :=
  { source := law "čl. 33 st. 4"
    holds := fun s => s.listedActivity = true ∧ s.workers ≤ 30 }

/-- ZZNR čl. 33 st. 2 (quoted above). Conditions: no professional staff; for want of it the work cannot be organised at the employer's (open term).
Exception: st. 4. Compliant: an authorised organisation is engaged for the work. -/
def engage : Norm Employer Performer :=
  { source := law "čl. 33 st. 2"
    enacted := 20201107
    scope := fun s => s.professionalStaff = false ∧ cannotOrganise.Holds s
    exceptions := [listed]
    deontic := .duty fun _ c => c = .organisation }

/-- A garment workshop with ten workers, no professional staff and no job with increased risk. -/
def witness : Employer :=
  { listedActivity := false, workers := 10, professionalStaff := false, noRiskJobsEstablished := true }

theorem unsettled : ¬ Settled alone engage ∧ ¬ Settled engage alone :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness in words: a garment workshop with ten workers, whose internal act says that it has no job with increased risk, has nobody trained in safety at
work. Making garments is not on the list of čl. 33 st. 4. If for want of staff the work cannot be organised there, the law orders it to engage an authorised
organisation; the rulebook lets it do the work itself. -/
theorem conflict (h : Determined [cannotOrganise] witness) : GenuineConflict alone engage :=
  ⟨witness,
    ⟨⟨⟨by decide, rfl⟩, fun e he => by
        cases List.mem_singleton.1 he
        exact fun hx => absurd hx.1 (by decide)⟩,
      ⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, fun e he => by
        cases List.mem_singleton.1 he
        exact fun hx => Bool.false_ne_true hx.1⟩,
      .employer, rfl, fun hc => Performer.noConfusion hc⟩,
    unsettled⟩

/-! ## Controls -/

/-- In the listed activities the two acts agree: the law frees the small employer too. -/
theorem listed_no_conflict (s : Employer) (hl : s.listedActivity = true) : ¬ GenuineConflictAt alone engage s :=
  fun h => h.1.2.1.2 listed (List.mem_singleton.2 rfl) ⟨hl, h.1.1.1.1⟩

/-- Rulebook čl. 5 st. 1 if čl. 6 st. 1 reached its employers with the very condition of the law. -/
def aloneUnderArticle6 : Norm Employer Performer :=
  { alone with exceptions := [{ source := rulebook "čl. 6 st. 1", holds := fun s => s.professionalStaff = false ∧ cannotOrganise.Holds s }] }

theorem no_conflict_if_article_6_reaches : ¬ GenuineConflict aloneUnderArticle6 engage :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- ZZNR čl. 33 st. 2 if st. 5 let the minister free further employers from it. -/
def engageUnlessFreed : Norm Employer Performer :=
  { engage with exceptions := [listed, { source := rulebook "čl. 5 st. 1", holds := alone.scope }] }

theorem no_conflict_if_delegated : ¬ GenuineConflict alone engageUnlessFreed :=
  fun ⟨_, h, _⟩ => h.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) h.1.1

end BihLaw.Findings.Bih2009
