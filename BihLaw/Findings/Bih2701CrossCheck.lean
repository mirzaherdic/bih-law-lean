import BihLaw.Defeasible

/-!
# BIH-2701, second formalization (MH-3941)

Written from the claim and the articles alone. Under the FBiH veterans' law (33/04 with its later changes) military disability, the
allowances that follow from it and incapacity for work are found on the basis of the finding and opinion of the medical commissions of
čl. 47 (čl. 46); the one that serves the body deciding in the first instance "čine dva člana i to ljekari specijalisti" (čl. 47 st. 1). The
rulebook of the Institute (63/21) gives first-instance assessment, also in the veterans' field, to "ljekar vještak (pojedinac)" (čl. 4 st. 1).

What the result rests on:

* **The Institute does the commission's work.** Čl. 47 st. 8 of the law lets the cantonal body engage "specijaliziranu medicinsku ustanovu
  za vršenje poslova svih ili pojedinih ljekarskih komisija utvrđenih u ovom članu"; the law on the Institute (70/07, 26/14, 40/18, 25/22)
  čl. 8 st. 1 gives it assessment in the field of "boračko-invalidske zaštite". Where commissions appointed by name do the work the
  rulebook does not apply (its čl. 1: assessment "koje se vrši na Institutu").
* **The composition stays when an institution does the work.** St. 8 hands over the work of the commissions "utvrđenih u ovom članu", it does
  not say that they fall away, and čl. 46 asks for the finding of a commission of čl. 47 without exception. An inference: if st. 8 took
  such cases out of st. 1, nothing would collide (`no_conflict_if_engagement_displaces`).
* **No law gives the Institute's assessment to one physician.** The law on the Institute names two instances (čl. 5, 9), speaks of "ljekara
  vještaka i komisija" (čl. 5 st. 1, 6) and leaves the procedure to the Institute's own acts (čl. 7, 20), with no word on departing from
  another law.
* **Čl. 40 of the rulebook is no clause that gives way**: other rules for a kind of procedure apply only "ako nisu u suprotnosti s ovim
  Pravilnikom".
* **A bylaw against a law**: neither its later date nor its narrower case settles that (`unsettled_of_rank_ne`).
* The internal controller (rulebook čl. 31 to 33) confirms the finding or returns it and does not give it. An inference too: counted as the
  second member, the controller would let one conduct keep both rules (`both_kept_if_controller_counts`).

Changed after the comparison with the first module (the blind version is the commit before): the exception of the Lista invaliditeta čl. 1
st. 1 for earlier holders (`earlierHolders`) was missing, and the witness was a wound claimed in 2026, which čl. 35 st. 1 of the law lets lapse
three years after the law or the wound. It is now an illness that worsened in 2022, claimed in October 2022.
-/

namespace BihLaw.Findings.Bih2701CrossCheck

/-- What the finding is asked for (law čl. 46, 45). -/
inductive Matter where
  | militaryDisability
  | careAllowance
  | orthopaedicAllowance
  | incapacityForWork
  | causeOfDeath
  /-- Whether an illness arose or got worse in service: čl. 45 gives this to the Institute itself, not to a commission of čl. 47. -/
  | originOfIllness
  deriving Repr, DecidableEq

/-- At what point of the procedure the finding is given (law čl. 47 st. 1 to 4). -/
inductive Stage where
  | firstInstance
  | appeal
  | revision
  | supervision
  deriving Repr, DecidableEq

/-- A medical finding in a procedure on rights of the veterans' field. -/
structure Situation where
  /-- The body decides on rights under the veterans' law 33/04 ("o pravima, prema ovom Zakonu"). -/
  underVeteransLaw : Bool
  /-- The procedure is one of the veterans' field at all (rulebook čl. 1, 9 st. 4). -/
  veteransField : Bool
  matter : Matter
  stage : Stage
  /-- The cantonal body has engaged the Institute and the assessment is done there (law čl. 47 st. 8; rulebook čl. 1). -/
  atInstitute : Bool
  /-- A body named in čl. 9 st. 4 of the rulebook has asked for the assessment. -/
  askedByCompetentBody : Bool
  /-- The request was filed after the rulebook entered into force (rulebook čl. 41 st. 1, 2). -/
  filedUnderRulebook : Bool
  /-- A procedure under the law on the control of veterans' benefits 82/09 (rulebook čl. 41 st. 3). -/
  control82_09 : Bool
  /-- The person gained their rights before the Lista invaliditeta entered into force (its čl. 1 st. 1). -/
  earlierHolder : Bool
  deriving Repr, DecidableEq

/-- Who gives the finding and opinion. -/
structure Conduct where
  /-- The physicians who give it. -/
  physicians : Nat
  /-- How many of them are specialists. -/
  specialists : Nat
  /-- All are assessors with experience in medical assessment ("ljekar vještak … koji ima iskustvo"). -/
  experienced : Bool
  /-- Internal controllers who are specialists and sign the form (rulebook čl. 33 st. 2). -/
  controllers : Nat
  deriving Repr, DecidableEq

def veteransLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja"
    gazette := "Službene novine Federacije BiH 63/21", article }

/-- Čl. 47 st. 1: "Ljekarsku komisiju koja daje nalaz i mišljenje nadležnom organu koji u prvom stepenu rješava o pravima, prema ovom
Zakonu, čine dva člana i to ljekari specijalisti." Čl. 46: "Vojni invaliditet, pravo na dodatak za njegu i pomoć od drugog lica, ortopedski
dodatak, nesposobnost za privređivanje, kao i uzrok smrti … utvrđuje se na osnovu nalaza i mišljenja nadležnih ljekarskih komisija iz člana
47. ovog Zakona." In force 20 June 2004; no later act changed either article. -/
def commissionOfTwo : Norm Situation Conduct :=
  { source := veteransLaw "čl. 47 st. 1", enacted := 20040620
    scope := fun s => s.underVeteransLaw = true ∧ s.stage = .firstInstance ∧ s.matter ≠ .originOfIllness
    deontic := .duty fun _ c => c.physicians = 2 ∧ c.specialists = 2 }

/-- Čl. 41 st. 3: "U postupcima po Zakonu o provođenju kontrole zakonitosti korištenja prava iz oblasti branilačko-invalidske zaštite …
primjenjivati će se posebni zakonski i podzakonski propisi iz oblasti boračko-invalidske zaštite." -/
def controlProcedure : Exception Situation :=
  { source := rulebook "čl. 41 st. 3", holds := fun s => s.control82_09 = true }

/-- Lista invaliditeta (a part of the rulebook, its čl. 42) čl. 1 st. 1: "Za lica korisnike prava u Federaciji Bosne i Hercegovine koji su
svoja prava stekli do dana stupanja na snagu ove Liste invaliditeta u svim postupcima u primjeni ostaju svi pravilnici koji su bili na
snazi", among them the rulebook on the work of the medical commissions, 41/04. -/
def earlierHolders : Exception Situation :=
  { source := { rulebook "čl. 1 st. 1" with act := "Lista invaliditeta" }, holds := fun s => s.earlierHolder = true }

/-- Čl. 4 st. 1: "Medicinsko vještačenje u prvostepenom postupku obavlja ljekar vještak (pojedinac), koji ima iskustvo na poslovima
medicinskog vještačenja." Čl. 1: assessment "koje se vrši na Institutu", among others in the field "boračko-invalidske zaštite". Čl. 9 st. 4:
"Postupak medicinskog vještačenja za oblast boračkoinvalidske zaštite pokreće se na zahtjev općinske/gradske ili kantonalne službe … kod
mjesno nadležnog Odjeljenja za prvostepeni postupak". Čl. 41 st. 2: "Na zahtjeve podnesene nakon stupanja na snagu ovog Pravilnika
primjenjivati će se odredbe ovog Pravilnika." Published 11 August 2021, in force thirty days later. -/
def onePhysician : Norm Situation Conduct :=
  { source := rulebook "čl. 4 st. 1; čl. 9 st. 4", enacted := 20210910
    scope := fun s =>
      s.veteransField = true ∧ s.atInstitute = true ∧ s.stage = .firstInstance ∧ s.askedByCompetentBody = true ∧
      s.filedUnderRulebook = true
    exceptions := [controlProcedure, earlierHolders]
    deontic := .duty fun _ c => c.physicians = 1 ∧ c.experienced = true }

/-- A veteran whose war illness worsened in 2022 claims personal disability benefit for the first time in October 2022. The cantonal body has
engaged the Institute for the commissions' work, and the municipal service asks its department for the finding on the percentage. -/
def witness : Situation :=
  { underVeteransLaw := true, veteransField := true, matter := .militaryDisability, stage := .firstInstance, atInstitute := true
    askedByCompetentBody := true, filedUnderRulebook := true, control82_09 := false
    earlierHolder := false }

theorem unsettled : ¬ Settled commissionOfTwo onePhysician ∧ ¬ Settled onePhysician commissionOfTwo :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem onePhysician_applies {s : Situation} (h : onePhysician.scope s) (hc : s.control82_09 = false)
    (hh : s.earlierHolder = false) : onePhysician.applies s := by
  refine ⟨h, ?_⟩
  intro e he hs
  simp only [onePhysician, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [controlProcedure, hc] at hs
  · simp [earlierHolders, hh] at hs

theorem clash (s : Situation) : Deontic.Clash commissionOfTwo.deontic onePhysician.deontic s := by
  rintro c ⟨⟨h2, _⟩, ⟨h1, _⟩⟩
  omega

/-- **BIH-2701.** In the witness situation the law asks for the finding of two specialists and the rulebook for that of one physician. -/
theorem conflict : GenuineConflict commissionOfTwo onePhysician :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    onePhysician_applies ⟨rfl, rfl, rfl, rfl, rfl⟩ rfl rfl, clash _⟩, unsettled⟩

/-- The law is the one to apply in the witness situation. -/
theorem law_prevails : Prevails commissionOfTwo onePhysician witness :=
  (superior_beats_posterior (a := commissionOfTwo) (b := onePhysician) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩) (onePhysician_applies ⟨rfl, rfl, rfl, rfl, rfl⟩ rfl rfl)).2

/-- Control: čl. 47 st. 8 read as taking the cases given to an institution out of st. 1. -/
def withEngagementException : Norm Situation Conduct :=
  { commissionOfTwo with exceptions := [{ source := veteransLaw "čl. 47 st. 8", holds := fun s => s.atInstitute = true }] }

theorem no_conflict_if_engagement_displaces : ¬ GenuineConflict withEngagementException onePhysician := by
  rintro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self .., hg.1.2.1.1.2.1⟩) hg

/-- Control: commissions appointed by name, without the Institute, are outside the rulebook. -/
theorem no_collision_outside_institute {s : Situation} (h : s.atInstitute = false) : ¬ GenuineConflictAt commissionOfTwo onePhysician s := by
  intro hg
  have h' := hg.1.2.1.1.2.1
  rw [h] at h'
  cases h'

/-- Control: in a procedure under 82/09 the rulebook gives way by its own words. -/
theorem no_collision_in_control {s : Situation} (h : s.control82_09 = true) : ¬ GenuineConflictAt commissionOfTwo onePhysician s :=
  not_genuine_of_defeated (Or.inr ⟨controlProcedure, List.mem_cons_self .., h⟩)

/-- Control: for an earlier holder the older rulebooks stay in use. -/
theorem no_collision_for_earlier_holder {s : Situation} (h : s.earlierHolder = true) : ¬ GenuineConflictAt commissionOfTwo onePhysician s :=
  not_genuine_of_defeated (Or.inr ⟨earlierHolders, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩)

/-- Control: čl. 47 st. 1 with the controller counted as a member of the commission. -/
def withControllerCounted : Norm Situation Conduct :=
  { commissionOfTwo with deontic := .duty fun _ c => c.physicians + c.controllers = 2 ∧ c.specialists + c.controllers = 2 }

/-- One specialist and one controller would then keep both rules in every situation. -/
theorem both_kept_if_controller_counts (s : Situation) : ¬ Collide withControllerCounted onePhysician s := by
  intro h
  exact h.2.2 { physicians := 1, specialists := 1, experienced := true, controllers := 1 } ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih2701CrossCheck
