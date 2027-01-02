import BihLaw.Defeasible

/-!
# BIH-2875 (rejected): fine on a legal person that hinders the veterinary inspector: 3.000 to 15.000 KM or 500 KM on the spot (FBiH Zakon o veterinarstvu čl. 144 st. 1 tač. 34, čl. 147 st. 1 tač. 3) and 2.600 KM (state Zakon o veterinarstvu u BiH čl. 94 st. 1 tač. i)

Decided in MH-2018 from Službene novine Federacije BiH 46/00 and Službeni glasnik BiH 34/02.

Why the finding fails.
* **Each fine is for its own misdemeanour.** The candidate assumed one amount that must honour both laws.
* **State Zakon o prekršajima (41/07 to 65/20)**: it covers 'prekršaji propisani zakonima … institucija Bosne i Hercegovine' (čl. 1, 4). Čl. 21 st. 1: 'Ukoliko okrivljeni, jednom ili sa više radnji, počini više prekršaja, novčana kazna
  bit će utvrđena za svaki pojedini prekršaj, a onda će se izreći jedinstvena novčana kazna na osnovu tako utvrđenih novčanih kazni.'
* **FBiH Zakon o prekršajima (63/14, 19/25)**: čl. 12 st. 1 names the laws of BiH, the Federation and the cantons; by st. 3 these bodies 'mogu propisivati prekršajne kazne i zaštitne mjere samo za povrede propisa koje oni donose'. Čl. 15
  gives the courts in the Federation all these misdemeanours, and čl. 24 has the rule of čl. 21 above.
* So one act that breaks both veterinary laws is two misdemeanours, and each amount bounds the fine for its own (`no_collision`, `not_genuine`), as between a canton and the Federation (BIH-0887, BIH-0709).
* **The veterinary laws do not choose between the fines.** State čl. 99 tells the entities to bring 46/00 into line within a year, čl. 98 st. 2 keeps bylaws only, čl. 102 repeals three other laws.

This is an inference: no article says in words that a breach of a state law and of an entity law by one act is two misdemeanours. Protocol No. 7 to the European Convention, čl. 4 st. 1, forbids a second punishment for a 'djelo' already
finally decided. Where it stops a second set of proceedings, only one of the two amounts is applied, and again nothing collides (`no_collision_if_second_barred`).

The inspector enforces both laws (state čl. 83 st. 1, 2; FBiH čl. 126), and each has its own duty to let the inspector work (state čl. 85 st. 2, FBiH čl. 127 st. 2). The inspector or the
court can impose 2.600 KM for the state misdemeanour and, for the FBiH one, 3.000 to 15.000 KM (`not_genuine`) or 500 KM on the spot (`both_on_the_spot`). Control: if the act were one misdemeanour, no amount would meet both laws
(`conflict_if_one_misdemeanour`, `conflict_on_the_spot_if_one_misdemeanour`).
-/

namespace BihLaw.Findings.Bih2875

open BihLaw

/-- A legal person under veterinary inspection. -/
structure Case where
  /-- One of those FBiH čl. 127 st. 2 binds: a veterinary organisation, institution, practice or service. -/
  veterinaryBody : Bool
  /-- It does not let the inspector work. -/
  hinders : Bool
  /-- It withholds needed information (named only in the FBiH law). -/
  withholdsInformation : Bool
  /-- Only for the controls: already finally punished for this act under the state law. -/
  finallyPunished : Bool
  deriving DecidableEq, Repr

/-- What is imposed for the act, in KM. -/
structure Decision where
  /-- Fixed for the misdemeanour of the state law. -/
  stateFine : Nat
  /-- Fixed for the misdemeanour of the FBiH law. -/
  fbihFine : Nat
  /-- The single fine of a court that decides both, 0 where the inspector collects on the spot (state Zakon o prekršajima čl. 21, FBiH čl. 24). -/
  single : Nat
  deriving DecidableEq, Repr

/-- St. 2 of both articles: higher than each fine fixed and not above their sum. -/
def Decision.concurrence (d : Decision) : Prop :=
  d.stateFine < d.single ∧ d.fbihFine < d.single ∧ d.single ≤ d.stateFine + d.fbihFine

def fbihLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu"
    gazette := "Službene novine Federacije BiH 46/00", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 34/02", article }

/-- State čl. 94 st. 1 tač. i: 'Novčanom kaznom od 2.600 KM, koja se naplaćuje odmah na licu mjesta, za prekršaj će se kazniti pravno lice: … ako ne omogući neometano obavljanje inspekcijske kontrole (član 85. stav 2.)'. In force on the eighth day after 22. 11. 2002 (čl. 103). -/
def stateFineRule : Norm Case Decision :=
  { source := stateLaw "čl. 94 st. 1 tač. i"
    enacted := 20021130
    scope := fun c => c.hinders = true
    deontic := .duty fun _ d => d.stateFine = 2600 }

/-- FBiH čl. 144 st. 1 tač. 34: 'Novčanom kaznom u iznosu od 3.000 do 15.000 KM kaznit će se za prekršaj pravno lice ako: … onemogućava veterinarskog inspektora u obavljanju inspekcijskog nadzora ili mu ne pruži potrebna obavještenja i
podatke (član 127. stav 2.)'. In force on the eighth day after 2. 11. 2000 (čl. 154). -/
def fbihFineRule : Norm Case Decision :=
  { source := fbihLaw "čl. 144 st. 1 tač. 34"
    enacted := 20001110
    scope := fun c => c.veterinaryBody = true ∧ (c.hinders = true ∨ c.withholdsInformation = true)
    deontic := .duty fun _ d => 3000 ≤ d.fbihFine ∧ d.fbihFine ≤ 15000 }

/-- 2600 KM for the state misdemeanour, 3000 KM for the FBiH one; a court that decides both imposes 5000 KM. -/
def lawful : Decision := { stateFine := 2600, fbihFine := 3000, single := 5000 }

/-- One decision honours both laws and the rule on several misdemeanours. -/
theorem honours_all :
    (lawful.stateFine = 2600) ∧ (3000 ≤ lawful.fbihFine ∧ lawful.fbihFine ≤ 15000) ∧ lawful.concurrence := by
  simp [lawful, Decision.concurrence]

theorem no_collision (c : Case) : ¬ Collide fbihFineRule stateFineRule c :=
  fun ⟨_, _, h⟩ => h lawful ⟨honours_all.2.1, honours_all.1⟩

/-- The rejection: two misdemeanours by one act, each with the fine of its own law. -/
theorem not_genuine : ¬ GenuineConflict fbihFineRule stateFineRule :=
  fun ⟨c, h, _⟩ => no_collision c h

/-! ## The fine on the spot -/

/-- FBiH čl. 147 st. 1 tač. 3: 'Za učinjeni prekršaj pravnoj osobi i imaocu radnje može se na licu mjesta naplatiti novčana kazna u iznosu od 500 KM i to : … ako onemogućava veterinarskog inspektora u obavljanju inspekcijskog nadzora ili mu ne pruži potrebna obavještenja i podatke (član 127. stav 2.)'. An
option ('može se'). The inspector may collect 500 KM for the FBiH misdemeanour beside the 2.600 KM for the state one. -/
theorem both_on_the_spot : ∃ d : Decision, d.stateFine = 2600 ∧ d.fbihFine = 500 :=
  ⟨{ stateFine := 2600, fbihFine := 500, single := 0 }, rfl, rfl⟩

/-! ## Controls: one misdemeanour, one amount -/

/-- The state amount as the one fine for the act. -/
def stateOneAmount : Norm Case Nat :=
  { source := stateLaw "čl. 94 st. 1 tač. i"
    enacted := 20021130
    scope := fun c => c.hinders = true
    deontic := .duty fun _ fine => fine = 2600 }

/-- The FBiH range as a bound on that same amount. -/
def fbihOneAmount : Norm Case Nat :=
  { source := fbihLaw "čl. 144 st. 1 tač. 34"
    enacted := 20001110
    scope := fun c => c.veterinaryBody = true ∧ (c.hinders = true ∨ c.withholdsInformation = true)
    deontic := .duty fun _ fine => 3000 ≤ fine ∧ fine ≤ 15000 }

/-- A veterinary station does not let a cantonal inspector in. -/
def witness : Case := { veterinaryBody := true, hinders := true, withholdsInformation := false, finallyPunished := false }

/-- The reading not taken. Two legal orders, and neither law yields to the other, so nothing would settle it. -/
theorem conflict_if_one_misdemeanour : GenuineConflict fbihOneAmount stateOneAmount := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro fine ⟨(h₁ : 3000 ≤ fine ∧ fine ≤ 15000), (h₂ : fine = 2600)⟩
  omega

/-- The 500 KM on the spot as an option for that same amount. -/
def fbihSpotOneAmount : Norm Case Nat :=
  { source := fbihLaw "čl. 147 st. 1 tač. 3"
    enacted := 20001110
    scope := fun c => c.veterinaryBody = true ∧ (c.hinders = true ∨ c.withholdsInformation = true)
    deontic := .permission fun _ fine => fine = 500 }

theorem conflict_on_the_spot_if_one_misdemeanour : GenuineConflict fbihSpotOneAmount stateOneAmount := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl rfl, 500, rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro (h : 500 = 2600)
  omega

/-- Protocol No. 7 čl. 4 st. 1: 'Nikome se ne može suditi niti se može ponovo kazniti u krivičnom postupku u nadležnosti iste države za djelo zbog koga je već bio pravosnažno oslobođen ili osuđen …'. -/
def secondBarred : Exception Case :=
  { source :=
      { jurisdiction := .state, rank := .law
        act := "Protokol broj 7 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda"
        gazette := "Službeni glasnik BiH 6/99", article := "čl. 4 st. 1" }
    holds := fun c => c.finallyPunished = true }

/-- If a fine under the state law is such a final decision, the FBiH fine gives way, also for one and the same amount. -/
theorem no_collision_if_second_barred (c : Case) (h : c.finallyPunished = true) :
    ¬ Collide { fbihOneAmount with exceptions := [secondBarred] } stateOneAmount c :=
  fun hc => hc.1.2 secondBarred (List.mem_singleton.mpr rfl) h

end BihLaw.Findings.Bih2875
