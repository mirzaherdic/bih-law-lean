import BihLaw.Defeasible

/-!
# BIH-3357: limitation of a telephone, broadcasting or subscription claim between legal persons, three years or one

FBiH Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; the
corpus text is ekavian and not a gazette page).

* čl. 374 st. 1: "Međusobna potraživanja pravnih lica iz ugovora o prometu robe i usluga kao i potraživanja naknade za
  izdatke učinjene u vezi s tim ugovorima, zastarevaju za tri godine."
* čl. 378 st. 1: "Zastarevaju za jednu godinu: … 2) potraživanje radio-stanice i radio-televizijske stanice za upotrebu
  radio-prijemnika i televizijskog prijemnika; 3) potraživanje pošte, telegrafa i telefona za upotrebu telefona i poštanskih
  pregradaka, kao i druga njihova potraživanja koja se naplaćuju u tromesečnim ili kraćim rokovima; 4) potraživanje
  pretplate na povremene publikacije, računajući od isteka vremena za koje je publikacija naručena."

**42/11 čl. 1** deleted 'društvenih' before 'pravnih lica' in čl. 374 st. 1 (in force 2011). It is an amendment inside one act
and left the period alone, so čl. 374 is not a later act: both norms have the same `act` and *lex posterior* does not order
them. `settled_if_later_act` shows what the other view would give.
-/

namespace BihLaw.Findings.Bih3357

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- What the claim is for. Čl. 378 st. 1 tač. 1 (energy, water, cleaning) is limited to households and left out. -/
inductive Kind where
  /-- tač. 2: 'za upotrebu radio-prijemnika i televizijskog prijemnika', claim of the broadcaster. -/
  | receiver
  /-- tač. 3: 'za upotrebu telefona i poštanskih pregradaka', claim of the post, telegraph and telephone. -/
  | phone
  /-- tač. 3: 'druga njihova potraživanja koja se naplaćuju u tromesečnim ili kraćim rokovima'. -/
  | otherPostalShortTerm
  /-- tač. 4: 'pretplate na povremene publikacije'. -/
  | periodical
  /-- Any other claim. -/
  | other
  deriving Repr, DecidableEq

/-- A claim before a court that decides on limitation. -/
structure Claim where
  /-- Both sides are 'pravna lica' (čl. 374 st. 1). -/
  bothLegalPersons : Bool
  /-- 'iz ugovora o prometu robe i usluga', or 'naknade za izdatke učinjene u vezi s tim ugovorima' (čl. 374 st. 1). -/
  goodsOrServicesContract : Bool
  kind : Kind
  /-- The debtor pleads limitation (čl. 360 st. 3). -/
  pleaded : Bool
  /-- 'utvrđena pravnosnažnom sudskom odlukom ili odlukom drugog nadležnog organa, ili poravnanjem' (čl. 379 st. 1). -/
  adjudicated : Bool
  /-- Full months since limitation began to run by čl. 361 st. 1, not counting any suspension or interruption. -/
  monthsRun : Nat
  /-- Full months since the end of the time for which the publication was ordered (čl. 378 st. 1 tač. 4). -/
  monthsSinceSubscriptionEnd : Nat
  deriving Repr

/-- How the court decides on the plea. -/
inductive Ruling where
  | barred
  | notBarred
  deriving Repr, DecidableEq

/-- The court must find the claim barred exactly when the period has run (čl. 360 st. 1, 2). -/
def rulesBy (period elapsed : Nat) (r : Ruling) : Prop := r = .barred ↔ period ≤ elapsed

/-- Čl. 379 st. 1: adjudicated claims have ten years, 'pa i ona za koja zakon inače predviđa kraći rok zastarelosti'. -/
def adjudicatedException : Exception Claim :=
  { source := zoo "čl. 379 st. 1", holds := fun s => s.adjudicated = true }

/-- Čl. 374 st. 1: mutual claims of legal persons from contracts on trade in goods and services, three years. -/
def threeYears : Norm Claim Ruling :=
  { source := zoo "čl. 374 st. 1"
    scope := fun s => s.bothLegalPersons = true ∧ s.goodsOrServicesContract = true ∧ s.pleaded = true
    exceptions := [adjudicatedException]
    deontic := .duty fun s r => rulesBy 36 s.monthsRun r }

/-- Čl. 378 st. 1 tač. 3: claims of the post, telegraph and telephone, one year. Unlike tač. 1 it has no condition on the
debtor ('za potrebe domaćinstva'). -/
def oneYearPhone : Norm Claim Ruling :=
  { source := zoo "čl. 378 st. 1 tač. 3"
    scope := fun s => (s.kind = .phone ∨ s.kind = .otherPostalShortTerm) ∧ s.pleaded = true
    exceptions := [adjudicatedException]
    deontic := .duty fun s r => rulesBy 12 s.monthsRun r }

/-- Čl. 378 st. 1 tač. 2: claims of a radio or television station for the use of a receiver, one year. -/
def oneYearReceiver : Norm Claim Ruling :=
  { source := zoo "čl. 378 st. 1 tač. 2"
    scope := fun s => s.kind = .receiver ∧ s.pleaded = true
    exceptions := [adjudicatedException]
    deontic := .duty fun s r => rulesBy 12 s.monthsRun r }

/-- Čl. 378 st. 1 tač. 4: subscriptions to periodicals, one year from the end of the time ordered. -/
def oneYearPeriodical : Norm Claim Ruling :=
  { source := zoo "čl. 378 st. 1 tač. 4"
    scope := fun s => s.kind = .periodical ∧ s.pleaded = true
    exceptions := [adjudicatedException]
    deontic := .duty fun s r => rulesBy 12 s.monthsSinceSubscriptionEnd r }

/-- A telephone company sues a trading company for the use of a telephone, two years after limitation began to run (after the
amendment of 2011); limitation is pleaded and there is no earlier decision. -/
def witness : Claim :=
  { bothLegalPersons := true, goodsOrServicesContract := true, kind := .phone, pleaded := true, adjudicated := false,
    monthsRun := 24, monthsSinceSubscriptionEnd := 24 }

theorem applies_of {n : Norm Claim Ruling} {s : Claim} (hn : n.exceptions = [adjudicatedException])
    (h : n.scope s) (ha : s.adjudicated = false) : n.applies s := by
  refine ⟨h, ?_⟩
  rw [hn]
  intro e he hs
  cases List.mem_singleton.1 he
  exact Bool.noConfusion (ha.symm.trans hs)

/-- After 24 months one period has run and the other has not: no ruling follows both. -/
theorem clash (r : Ruling) : ¬ (rulesBy 36 24 r ∧ rulesBy 12 24 r) :=
  fun h => absurd (h.1.1 (h.2.2 (by decide))) (by decide)

/-- The conditions cross: čl. 374 sorts by the parties and the contract, čl. 378 by the service, also towards a natural
person. One act, no clause on priority. -/
theorem unsettled : ¬ Settled threeYears oneYearPhone ∧ ¬ Settled oneYearPhone threeYears :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with kind := .other }) ⟨rfl, rfl, rfl⟩
      (fun h => h.1.elim Kind.noConfusion Kind.noConfusion))
    (not_moreSpecific_of (t := { witness with bothLegalPersons := false }) ⟨Or.inl rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- In the witness čl. 374 st. 1 applies (two legal persons, a contract on services) and the claim is not barred after two
years; čl. 378 st. 1 tač. 3 applies (use of a telephone) and it is barred after one. -/
theorem conflict : GenuineConflict threeYears oneYearPhone :=
  ⟨witness, ⟨applies_of rfl ⟨rfl, rfl, rfl⟩ rfl, applies_of rfl ⟨Or.inl rfl, rfl⟩ rfl, clash⟩, unsettled⟩

/-- The same for tač. 2: the broadcaster's claim for a receiver used by a legal person. It assumes that this claim comes from
a contract on services; a fee owed by law would not fall under čl. 374. -/
theorem conflict_receiver : GenuineConflict threeYears oneYearReceiver :=
  ⟨{ witness with kind := .receiver }, ⟨applies_of rfl ⟨rfl, rfl, rfl⟩ rfl, applies_of rfl ⟨rfl, rfl⟩ rfl, clash⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := witness) ⟨rfl, rfl, rfl⟩ (fun h => Kind.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with kind := .receiver, bothLegalPersons := false }) ⟨rfl, rfl⟩
        (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same for tač. 4: a subscription ordered by a legal person, two years after the subscription ended and the price fell
due. -/
theorem conflict_periodical : GenuineConflict threeYears oneYearPeriodical :=
  ⟨{ witness with kind := .periodical }, ⟨applies_of rfl ⟨rfl, rfl, rfl⟩ rfl, applies_of rfl ⟨rfl, rfl⟩ rfl, clash⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := witness) ⟨rfl, rfl, rfl⟩ (fun h => Kind.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with kind := .periodical, bothLegalPersons := false }) ⟨rfl, rfl⟩
        (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- Čl. 374 st. 1 if 42/11 counted as a later act of its own (published 13. 7. 2011; only the order of the dates matters). -/
def threeYearsLaterAct : Norm Claim Ruling :=
  { threeYears with
    source := { zoo "čl. 374 st. 1" with act := "Zakon o izmjeni Zakona o obligacionim odnosima",
                                         gazette := "Službene novine Federacije BiH 42/11" }
    enacted := 20110713 }

/-- Čl. 378 with the date of the law (čl. 1109: 1 October 1978). -/
def oneYearPhoneDated : Norm Claim Ruling := { oneYearPhone with enacted := 19781001 }

/-- Then *lex posterior* would settle the pair for the three years. -/
theorem settled_if_later_act : Settled threeYearsLaterAct oneYearPhoneDated := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact Bool.noConfusion (hp.2.2.1 { witness with bothLegalPersons := false } ⟨Or.inl rfl, rfl⟩).1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express => exact hp.elim id And.left

/-- Čl. 374 st. 1 if čl. 378 were meant as an exception for the services it names. -/
def threeYearsGeneral : Norm Claim Ruling :=
  { threeYears with exceptions := [{ source := zoo "čl. 378 st. 1 tač. 3", holds := oneYearPhone.scope }, adjudicatedException] }

theorem no_collision_if_378_is_exception : ¬ GenuineConflict threeYearsGeneral oneYearPhone := by
  intro ⟨_, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h.1.2.1.1⟩) h

end BihLaw.Findings.Bih3357
