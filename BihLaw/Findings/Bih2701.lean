import BihLaw.Defeasible

/-!
# BIH-2701: who gives the medical finding in the first instance under the FBiH veterans' law: a commission of two specialists (čl. 47 st. 1) vs one physician of the Institute (rulebook 63/21 čl. 4 st. 1)

Formalized in MH-3077.

Zakon o pravima branilaca i članova njihovih porodica ("ZPB"), 33/04 to 6/26:
* čl. 46: 'Vojni invaliditet, pravo na dodatak za njegu i pomoć od drugog lica, ortopedski dodatak, nesposobnost za privređivanje, kao i uzrok smrti … utvrđuje se na osnovu nalaza i mišljenja nadležnih
  ljekarskih komisija iz člana 47. ovog Zakona.'
* čl. 47 st. 1: 'Ljekarsku komisiju koja daje nalaz i mišljenje nadležnom organu koji u prvom stepenu rješava o pravima, prema ovom Zakonu, čine dva člana i to ljekari specijalisti.'
* čl. 47 st. 8: 'Nadležni organ … može angažirati i specijaliziranu medicinsku ustanovu za vršenje poslova svih ili pojedinih ljekarskih komisija utvrđenih u ovom članu.'
* čl. 45 leaves one question, whether an illness arose or worsened in the war, to the Institute. It is kept out of the norm below.

Rulebook of the Institute, 63/21, in force on 10 September 2021 (čl. 45 st. 2, thirty days after 11 August):
* čl. 1: it governs the assessments made at the Institute, also in the field 'boračko-invalidske zaštite'; čl. 9 st. 4: on the request of the municipal or cantonal service for veterans.
* čl. 4 st. 1: 'Medicinsko vještačenje u prvostepenom postupku obavlja ljekar vještak (pojedinac), koji ima iskustvo na poslovima medicinskog vještačenja.'
* čl. 41 st. 1, 2: it applies to requests filed after its entry into force; st. 3: not in the control of legality under 82/09.
* čl. 40: rules on another way of assessment apply only 'ako nisu u suprotnosti s ovim Pravilnikom'. So it does not give way to ZPB čl. 47; a bylaw cannot give itself priority over a law.
* Lista invaliditeta (a part of the rulebook, čl. 42) čl. 1 st. 1: for those who gained their rights before it, the older rulebooks stay in use 'u svim postupcima'.

**The reading the conflict rests on.** The composition of čl. 47 st. 1 also binds the Institute when it does the work of the commission. For it: čl. 46 rests the rights on the finding of the commissions 'iz člana 47.', without an
exception; st. 8 gives the institution the work of the commissions 'utvrđenih u ovom članu', not another way of doing it. No clause says so in words. Two other readings remove the collision and are
proved as controls: st. 8 puts the institution in the place of the commission (`no_collision_if_institution_replaces`), and the law on the Institute (70/07) čl. 7 st. 1, which leaves the
'postupak medicinskog vještačenja' to its general act, covers the number of assessors against the older ZPB (`no_collision_if_delegated`).
-/

namespace BihLaw.Findings.Bih2701

open BihLaw

/-- What the medical finding is asked for. -/
inductive Question where
  /-- the percentage of military disability -/
  | percentage
  | careAllowance
  | orthopaedicAllowance
  /-- incapacity to earn, of a member of the family (ZPB čl. 20) -/
  | incapacityToEarn
  | causeOfDeath
  /-- whether an illness arose or worsened in the war: for the Institute (ZPB čl. 45) -/
  | originOfIllness
  deriving Repr, DecidableEq

/-- The field of law in which the finding is asked for (rulebook čl. 1). -/
inductive Field where
  | veterans
  | other
  deriving Repr, DecidableEq

/-- A medical finding asked for by a body that decides on a right. -/
structure Assessment where
  field : Field
  question : Question
  /-- the finding is for the body that decides in the first instance -/
  firstInstance : Bool
  /-- the finding is given at the Institute for medical assessment -/
  atInstitute : Bool
  /-- the Institute was engaged to do the work of the commissions (ZPB čl. 47 st. 8) -/
  engaged : Bool
  /-- day the request was filed, `YYYYMMDD` -/
  requested : Nat
  /-- the person had gained their rights before the Lista invaliditeta (its čl. 1 st. 1) -/
  earlierHolder : Bool
  /-- control of legality under 82/09, decided by the Federal Ministry -/
  controlOfLegality : Bool
  deriving Repr

/-- Who gives the finding. -/
structure Assessors where
  number : Nat
  /-- every one of them is a medical specialist -/
  allSpecialists : Bool
  /-- with experience in medical assessment -/
  experienced : Bool
  deriving Repr, DecidableEq

def zpb (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja"
    gazette := "Službene novine Federacije BiH 63/21", article }

/-- ZPB čl. 47 st. 1 with čl. 46 (quoted above): two members, both specialists.

Conditions: a right under the ZPB; the body decides in the first instance; one of the questions of čl. 46. The control of legality has its own law and body (82/09 čl. 7), so it is left out. -/
def commissionOfTwo : Norm Assessment Assessors :=
  { source := zpb "čl. 47 st. 1"
    enacted := 20040620
    scope := fun a => a.field = .veterans ∧ a.firstInstance = true ∧ a.question ≠ .originOfIllness ∧ a.controlOfLegality = false
    deontic := .duty fun _ c => c.number = 2 ∧ c.allSpecialists = true }

/-- Lista invaliditeta čl. 1 st. 1: 'Za lica korisnike prava … koji su svoja prava stekli do dana stupanja na snagu ove Liste invaliditeta u svim postupcima u primjeni ostaju svi pravilnici koji su bili na
snazi …', among them the rulebook on the work of the medical commissions, 41/04. -/
def earlierHolders : Exception Assessment :=
  { source := { rulebook "čl. 1 st. 1" with act := "Lista invaliditeta" }, holds := fun a => a.earlierHolder = true }

/-- Rulebook čl. 41 st. 3: 'U postupcima po Zakonu o provođenju kontrole zakonitosti … primjenjivati će se posebni zakonski i podzakonski propisi …' -/
def control : Exception Assessment :=
  { source := rulebook "čl. 41 st. 3", holds := fun a => a.controlOfLegality = true }

/-- Rulebook čl. 4 st. 1 (quoted above): one physician, with experience in assessment.

Conditions: an assessment at the Institute (čl. 1), in any field; in the first instance; requested after the entry into force (čl. 41 st. 1, 2). -/
def onePhysician : Norm Assessment Assessors :=
  { source := rulebook "čl. 4 st. 1"
    enacted := 20210910
    scope := fun a => a.atInstitute = true ∧ a.firstInstance = true ∧ 20210910 < a.requested
    exceptions := [earlierHolders, control]
    deontic := .duty fun _ c => c.number = 1 ∧ c.experienced = true }

/-- Every first claim of a veteran or a member of the family assessed at the Institute is a case of the collision. -/
theorem collide_of_rule (a : Assessment) (hf : a.field = .veterans) (h1 : a.firstInstance = true) (hq : a.question ≠ .originOfIllness)
    (hi : a.atInstitute = true) (hd : 20210910 < a.requested) (hh : a.earlierHolder = false) (hc : a.controlOfLegality = false) :
    Collide commissionOfTwo onePhysician a := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hf, h1, hq, hc⟩, ⟨⟨hi, h1, hd⟩, ?_⟩, ?_⟩
  · intro e he hs
    simp only [onePhysician, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [earlierHolders, hh] at hs
    · simp [control, hc] at hs
  · intro c ⟨h₂, h₁⟩
    have e₂ : c.number = 2 := h₂.1
    have e₁ : c.number = 1 := h₁.1
    omega

/-- A veteran whose war illness worsened in 2022 claims the status and the disability benefit for the first time in October 2022. The cantonal body has engaged the Institute for the work of the
first-instance commission, and the municipal service asks it for the percentage. -/
def witness : Assessment :=
  { field := .veterans, question := .percentage, firstInstance := true, atInstitute := true, engaged := true, requested := 20221003
    earlierHolder := false, controlOfLegality := false }

theorem unsettled : ¬ Settled commissionOfTwo onePhysician ∧ ¬ Settled onePhysician commissionOfTwo :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-2701.** The veteran has no earlier right and asks after 10 September 2021, so the Institute works by rulebook 63/21 and one physician gives the finding. The municipal service decides in the first instance on a right under
the ZPB, and the percentage is a question of čl. 46, so the finding is to come from two specialists. The rulebook is the lower act; no reconciling rule decides. -/
theorem conflict : GenuineConflict commissionOfTwo onePhysician :=
  ⟨witness, collide_of_rule witness rfl rfl (by decide) rfl (by decide) rfl rfl, unsettled⟩

/-- The same for the family: a widow under 45 claims the family benefit for the first time after the invalid's death in 2022, as incapable of earning (ZPB čl. 20 st. 1 item 1, 'ako ih nadležna ljekarska komisija
proglasi trajno nesposobnim za privređivanje'). This case does not depend on when a veteran's own claim lapses (čl. 35). -/
theorem collision_for_widow : Collide commissionOfTwo onePhysician { witness with question := .incapacityToEarn } :=
  collide_of_rule _ rfl rfl (by decide) rfl (by decide) rfl rfl

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails commissionOfTwo onePhysician witness := by
  have hc := collide_of_rule witness rfl rfl (by decide) rfl (by decide) rfl rfl
  exact (superior_beats_posterior (a := commissionOfTwo) (b := onePhysician) rfl (by decide) (fun h => h) (fun h => h) hc.1 hc.2.1).2

/-! ## Controls -/

/-- Nothing collides for those who gained their rights before the Lista invaliditeta: the older rulebooks stay in use. -/
theorem no_collision_for_earlier_holder (a : Assessment) (h : a.earlierHolder = true) : ¬ Collide commissionOfTwo onePhysician a :=
  not_collide_of_defeated_right ⟨earlierHolders, by simp [onePhysician], h⟩

/-- Nothing collides where the cantonal body's own commission gives the finding. -/
theorem no_collision_outside_institute (a : Assessment) (h : a.atInstitute = false) : ¬ Collide commissionOfTwo onePhysician a := by
  intro hc
  have hi : a.atInstitute = true := hc.2.1.1.1
  rw [h] at hi
  exact Bool.noConfusion hi

/-! ## Controls: the readings not taken -/

/-- ZPB čl. 47 st. 8 read as putting the engaged institution in the place of the commission, with its own way of work. -/
def commissionUnlessReplaced : Norm Assessment Assessors :=
  { commissionOfTwo with
    exceptions := [{ source := zpb "čl. 47 st. 8", holds := fun a => a.atInstitute = true ∧ a.engaged = true }] }

theorem no_collision_if_institution_replaces (a : Assessment) (h : a.engaged = true) : ¬ Collide commissionUnlessReplaced onePhysician a :=
  fun hc => hc.1.2 _ (List.mem_singleton.2 rfl) ⟨hc.2.1.1.1, h⟩

/-- Zakon o osnivanju Instituta (70/07, later than the ZPB) čl. 7 st. 1, 'Postupak medicinskog vještačenja … uređuju se Pravilima i općim aktom Instituta', read as covering the number and the
qualification of the assessors, also against the ZPB. -/
def commissionUnlessDelegated : Norm Assessment Assessors :=
  { commissionOfTwo with
    exceptions := [{ source := { jurisdiction := .fbih, rank := .law, act := "Zakon o osnivanju Instituta za medicinsko vještačenje zdravstvenog stanja"
                                 gazette := "Službene novine Federacije BiH 70/07, 26/14, 40/18, 25/22", article := "čl. 7 st. 1" }
                     holds := fun a => a.atInstitute = true }] }

theorem no_collision_if_delegated (a : Assessment) : ¬ Collide commissionUnlessDelegated onePhysician a :=
  fun hc => hc.1.2 _ (List.mem_singleton.2 rfl) hc.2.1.1.1

end BihLaw.Findings.Bih2701
