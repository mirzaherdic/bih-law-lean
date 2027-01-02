import BihLaw.Defeasible

/-!
# BIH-2874 (rejected): fine on a legal person for not reporting an infectious animal disease: 8.000 to 40.000 KM (FBiH Zakon o veterinarstvu čl. 143 st. 1 tač. 14) and 4.350 to 87.000 KM (state Zakon o veterinarstvu u BiH čl. 93 st. 1 tač. 6)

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

Point 14 of the FBiH law joins two omissions ('ne prijavi …, te ne izolira …'). It is encoded as printed; the result does not depend on it. Control: if the act were one misdemeanour, the state law would allow 60.000 KM and the FBiH law would
bar it (`conflict_if_one_misdemeanour`), though some amounts would still lie in both ranges (`common_amount`).
-/

namespace BihLaw.Findings.Bih2874

open BihLaw

/-- A legal person that keeps an animal with signs of an infectious disease. -/
structure Case where
  /-- It tells nobody (state čl. 12 st. 1, FBiH čl. 36 st. 1). -/
  tellsNobody : Bool
  /-- It does not keep the animal or the carcass apart (state čl. 12 st. 2, FBiH čl. 36 st. 3). -/
  notIsolated : Bool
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

/-- State čl. 93 st. 1 tač. 6: 'Novčanom kaznom u iznosu od 4.350 KM do 87.000 KM kažnjava se za prekršaj pravno lice: … ako postupa u suprotnosti sa članom 12. st. 1. i 2.' Read as a breach of either paragraph. In force on the eighth day after 22. 11. 2002 (čl. 103). -/
def stateFineRule : Norm Case Decision :=
  { source := stateLaw "čl. 93 st. 1 tač. 6"
    enacted := 20021130
    scope := fun c => c.tellsNobody = true ∨ c.notIsolated = true
    deontic := .duty fun _ d => 4350 ≤ d.stateFine ∧ d.stateFine ≤ 87000 }

/-- FBiH čl. 143 st. 1 tač. 14: 'Novčanom kaznom u iznosu od 8.000 do 40.000 KM kaznit će se za prekršaj pravno lice ako: … ne prijavi pojavu zarazne bolesti ili pojavu znakova …, te ne izolira oboljelu životinju ili lešinu do veterinarskog
pregleda … (član 36.)'. In force on the eighth day after 2. 11. 2000 (čl. 154). -/
def fbihFineRule : Norm Case Decision :=
  { source := fbihLaw "čl. 143 st. 1 tač. 14"
    enacted := 20001110
    scope := fun c => c.tellsNobody = true ∧ c.notIsolated = true
    deontic := .duty fun _ d => 8000 ≤ d.fbihFine ∧ d.fbihFine ≤ 40000 }

/-- 5000 KM for the state misdemeanour, 8000 KM for the FBiH one; a court that decides both imposes 12000 KM. -/
def lawful : Decision := { stateFine := 5000, fbihFine := 8000, single := 12000 }

/-- One decision honours both laws and the rule on several misdemeanours. -/
theorem honours_all :
    (4350 ≤ lawful.stateFine ∧ lawful.stateFine ≤ 87000) ∧ (8000 ≤ lawful.fbihFine ∧ lawful.fbihFine ≤ 40000) ∧ lawful.concurrence := by
  simp [lawful, Decision.concurrence]

theorem no_collision (c : Case) : ¬ Collide fbihFineRule stateFineRule c :=
  fun ⟨_, _, h⟩ => h lawful ⟨honours_all.2.1, honours_all.1⟩

/-- The rejection: two misdemeanours by one act, each with the fine of its own law. -/
theorem not_genuine : ¬ GenuineConflict fbihFineRule stateFineRule :=
  fun ⟨c, h, _⟩ => no_collision c h

/-! ## Controls: one misdemeanour, one amount -/

/-- The state range as a permission: it allows 60.000 KM for the act. -/
def stateOneAmount : Norm Case Nat :=
  { source := stateLaw "čl. 93 st. 1 tač. 6"
    enacted := 20021130
    scope := fun c => c.tellsNobody = true ∨ c.notIsolated = true
    deontic := .permission fun _ fine => fine = 60000 }

/-- The FBiH range as a bound on that same amount. -/
def fbihOneAmount : Norm Case Nat :=
  { source := fbihLaw "čl. 143 st. 1 tač. 14"
    enacted := 20001110
    scope := fun c => c.tellsNobody = true ∧ c.notIsolated = true
    deontic := .duty fun _ fine => 8000 ≤ fine ∧ fine ≤ 40000 }

/-- A farm tells nobody of a dead cow with signs of anthrax and leaves the carcass open to people and animals. -/
def witness : Case := { tellsNobody := true, notIsolated := true, finallyPunished := false }

/-- The reading not taken. Two legal orders, and neither law yields to the other, so nothing would settle it. -/
theorem conflict_if_one_misdemeanour : GenuineConflict fbihOneAmount stateOneAmount := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  exact ⟨60000, rfl, fun (h : 8000 ≤ 60000 ∧ 60000 ≤ 40000) => by omega⟩

/-- Even then a fine of 10.000 KM would lie in both ranges. -/
theorem common_amount : (8000 ≤ 10000 ∧ 10000 ≤ 40000) ∧ (4350 ≤ 10000 ∧ 10000 ≤ 87000) := by omega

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

end BihLaw.Findings.Bih2874
