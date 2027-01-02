import BihLaw.Defeasible

/-!
# BIH-2770: fish caught before the closed season and sold after its first 48 hours: forbidden (čl. 44 st. 1), allowed with written proof (čl. 44 st. 2)

FBiH Zakon o slatkovodnom ribarstvu (Službene novine Federacije BiH 64/04, 27/10, 10/25; no amendment touched čl. 2, 43, 44 or 52). Formalized in MH-1990.

* Čl. 44 st. 1: 'Ribe koje su ulovljene prije ustanovljenja lovostaja ne mogu se stavljati u promet poslije isteka 48 sati od ustanovljenja lovostaja.'
* Čl. 44 st. 2: 'U vrijeme lovostaja fizičko i pravno lice može stavljati u promet ribu na koju se odnosi lovostaj, ako ima pismeni dokaz o: porijeklu, odnosno uvozniku ribe; vrsti i količini ribe; datumu i mjestu ulova, odnosno kupovini
  ribe.'
* Čl. 2: 'lovostaj je vrijeme u kojem se pojedine vrste riba, osim riba iz akvakulture, ne mogu loviti i stavljati u promet'.
* Čl. 43: 'Udruženja, organizacije sportskih ribolovaca, ribiči i građani ne mogu ulovljenu ribu u sportsko-rekreacionom ribolovu stavljati u promet.'
* Čl. 52 st. 1 fines a legal person that 'stavlja u promet ribe koje su ulovljene prije, odnosno 48 sati nakon ustanovljenja lovostaja i ako za ribe za koje se lovostaj odnosi stavlja u promet i ne posjeduje pismeni dokaz …
  (član 44. st. 1. i 2.)'.

**How the words are read.** Each paragraph as written. The conditions cross: st. 1 also covers fish without proof; st. 2 also covers fish not caught before the season (imported, caught abroad while it runs) and the first 48 hours.
Neither is the narrower rule, both stand in one article, and no clause orders them (`conflict`).

**The open doubts**, which no words decide, so the finding stays a candidate:
* St. 2 may be the exception of st. 1: with proof fish may be sold throughout, without it for 48 hours. Čl. 52 can be read so, as its item joins the 48 hours and the missing proof with 'i' (`no_collision_if_proof_excepts`).
  Likewise if only the case both share is compared, the permission for it is the narrower rule (`settled_if_shared_case_alone`).
* St. 1 may be the limit of st. 2, which is then left with fish not caught before the season (`no_collision_if_ban_limits`). But st. 2 names no such limit and asks for the date of the catch.

**Left out**: undersized fish (čl. 45). The 48 hours run from the 'ustanovljenje' of the season; whether that is its start or the act that sets it does not matter for the witness, where both lie more than 48 hours back.
-/

namespace BihLaw.Findings.Bih2770

/-- A person offers a quantity of fish for sale. -/
structure Offer where
  /-- The closed season for this fish is running ('U vrijeme lovostaja'). -/
  inSeason : Bool
  /-- The closed season concerns this fish: its species, and not from aquaculture (čl. 2, čl. 44 st. 2 'na koju se odnosi lovostaj'). -/
  covered : Bool
  /-- 'ulovljene prije ustanovljenja lovostaja' -/
  caughtBefore : Bool
  /-- Full hours since the season was established. -/
  hours : Nat
  /-- Written proof of everything st. 2 lists. -/
  proof : Bool
  /-- Caught in sport fishing and offered by those of čl. 43. -/
  sportCatch : Bool
  deriving Repr

inductive Conduct where
  | sell
  | withhold
  deriving Repr, DecidableEq

def zsr (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o slatkovodnom ribarstvu",
    gazette := "Službene novine Federacije BiH 64/04, 27/10, 10/25", article }

/-- Čl. 44 st. 1 (quoted above). Conditions: a running closed season that concerns the fish, a catch before it, more than 48 hours since. Compliant: no sale. -/
def ban : Norm Offer Conduct :=
  { source := zsr "čl. 44 st. 1"
    enacted := 20041128
    scope := fun s => s.inSeason = true ∧ s.covered = true ∧ s.caughtBefore = true ∧ 48 < s.hours
    deontic := .duty fun _ c => c ≠ .sell }

/-- Čl. 43 (quoted above): a sport catch may not be sold at all. -/
def sportBan : Exception Offer := { source := zsr "čl. 43", holds := fun s => s.sportCatch = true }

/-- Čl. 44 st. 2 (quoted above). Conditions: a running closed season that concerns the fish, and the written proof. Allowed: the sale. -/
def permission : Norm Offer Conduct :=
  { source := zsr "čl. 44 st. 2"
    enacted := 20041128
    scope := fun s => s.inSeason = true ∧ s.covered = true ∧ s.proof = true
    exceptions := [sportBan]
    deontic := .permission fun _ c => c = .sell }

/-- On the fifth day of the season a trader offers trout caught commercially the day before it began, with every proof. -/
def trader : Offer := { inSeason := true, covered := true, caughtBefore := true, hours := 100, proof := true, sportCatch := false }

/-- The same trout without papers: st. 1 only. -/
def noPapers : Offer := { trader with proof := false }

/-- Imported trout caught abroad while the season runs here, with every proof: st. 2 only. -/
def imported : Offer := { trader with caughtBefore := false }

theorem permission_applies : permission.applies trader := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he h
  simp only [permission, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion h

theorem collide : Collide permission ban trader :=
  ⟨permission_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, .sell, rfl, fun h => h rfl⟩

/-- The witness in words: the trader above. The fish was caught before the closed season and more than 48 hours have passed, so st. 1 forbids the sale; the season is running and the trader holds the written proof, so st. 2 allows it.
The fish is no sport catch and does not come from aquaculture. The conditions cross, in one article without a clause between its paragraphs. -/
theorem conflict : GenuineConflict permission ban :=
  ⟨trader, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := imported) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (not_moreSpecific_of (t := noPapers) ⟨rfl, rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings that remove the conflict -/

/-- St. 1, with the proof of st. 2 as its exception. -/
def banUnlessProof : Norm Offer Conduct :=
  { ban with exceptions := [{ source := zsr "čl. 44 st. 2", holds := fun s => s.proof = true }] }

theorem no_collision_if_proof_excepts (s : Offer) : ¬ Collide permission banUnlessProof s :=
  fun ⟨hp, hb, _⟩ => hb.2 _ (List.mem_singleton.2 rfl) hp.1.2.2

/-- St. 2, with the ban of st. 1 as its limit. -/
def permissionWithinBan : Norm Offer Conduct :=
  { permission with exceptions := [sportBan, { source := zsr "čl. 44 st. 1", holds := ban.scope }] }

theorem no_collision_if_ban_limits (s : Offer) : ¬ Collide permissionWithinBan ban s :=
  fun ⟨hp, hb, _⟩ => hp.2 { source := zsr "čl. 44 st. 1", holds := ban.scope } (by simp [permissionWithinBan]) hb.1

/-- St. 2 taken only for the fish of st. 1. -/
def permissionShared : Norm Offer Conduct :=
  { permission with scope := fun s => ban.scope s ∧ s.proof = true }

theorem settled_if_shared_case_alone : Settled permissionShared ban :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨noPapers, ⟨rfl, rfl, rfl, by decide⟩, fun h => Bool.noConfusion h.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2770
