import BihLaw.Defeasible

/-!
# BIH-3804, cross-check (MH-2731): Brčko peaceful assembly law, fines for natural persons from 20 KM (čl. 29 st. 3, 4, čl. 30) vs no fine for a natural person under 30 KM (Zakon o prekršajima čl. 12 st. 4)

Written from the claim and the corpus only, before the first formalization was opened.

* Zakon o mirnom okupljanju (29/20, adopted 29. 7. 2020), "ZMO":
  * čl. 29 st. 1: 'Novčanom kaznom … kaznit će se za prekršaj pravno lice organizator mirnog okupljanja ako: a) ne dostavi Policiji obavještenje o održavanju mirnog okupljanja u skladu s članom 11
    stavom 1 ovog zakona; b) održi mirno okupljanje koje je zabranjeno rješenjem Policije (član 15 stav 1 ovog zakona); c) postupi suprotno članu 18 stavu 2 ovog zakona.'
  * čl. 29 st. 3: 'Za prekršaj iz stava 1 ovog člana kaznit će se fizičko lice organizator mirnog okupljanja novčanom kaznom od 20,00 KM do 500,00 KM.'
  * čl. 29 st. 4: 'Novčanom kaznom od 20,00 KM do 500,00 KM kaznit će se za prekršaj voditelj ako postupi suprotno članu 19 stavu 3 ovog zakona.'
  * čl. 30: 'Novčanom kaznom od 20,00 KM do 100,00 KM kaznit će se za prekršaj redar ako postupi suprotno članu 20 stavovima 2 i 3 ovog zakona.'
  * The leader and the steward are natural persons by definition (čl. 19 st. 2, čl. 20 st. 1: 'je fizičko lice određeno od organizatora').
* Zakon o prekršajima Brčko distrikta BiH, "ZP":
  * čl. 12 st. 4 (figure for a natural person from 6/22, adopted 9. 2. 2022; 20 KM before): 'Novčana kazna za fizičko lice ne može se propisati u iznosu nižem od 30,00 KM, za odgovorno lice u pravnom
    licu i preduzetnika u iznosu nižem od 50,00 KM, a za pravno lice u iznosu nižem od 500,00 KM.'
  * čl. 12 st. 3 (from 29/16): 'Kada sud utvrdi da postoje naročito olakšavajuće okolnosti …, sud može učiniocu ublažiti novčanu kaznu do visine propisane stavom 4 ovog člana.'

**The reading.** Čl. 12 st. 4 is worded for whoever lays a fine down ('ne može se propisati'). It is read as also binding whoever imposes one, because st. 3 stops the court there even when it lowers a fine for specially
mitigating circumstances. That is an inference; `no_collision_if_legislator_only` proves the other reading.

**Priority.** The gathering law is special and earlier, the limit general and later; neither law has a clause on the other (ZP čl. 9 st. 3 ranks ZP over the criminal laws only, čl. 93 st. 2 ends contrary provisions
on procedure before other bodies; ZMO čl. 3 speaks of the administrative procedure). So nothing settles the pair.

**Left out of the situation, for both norms alike**: an offender under 16 when the offence was committed (ZP čl. 25 st. 2, čl. 26 st. 1: no fine), and an offence before 6/22 entered into force. A reprimand (čl. 17) or a
conditional sentence (čl. 15) is another sanction and does not move the lowest fine. Amounts are in fening.
-/

namespace BihLaw.Findings.Bih3804CrossCheck

/-- In which of the four classes of čl. 12 st. 4 the offender is fined. -/
inductive Offender where
  | natural | responsible | entrepreneur | legal
  deriving Repr, DecidableEq

/-- The offender's part in the gathering (ZMO čl. 18 st. 1, čl. 19 st. 2, čl. 20 st. 1). -/
inductive Role where
  | organiser | leader | steward | none
  deriving Repr, DecidableEq

/-- A misdemeanour against a regulation in force in the District, by a person of at least 16, after 6/22 entered into force. -/
structure Case where
  offender : Offender
  role : Role
  /-- The regulation is being made (the Assembly lays the fine down); otherwise a fine is imposed for an offence. -/
  layingDown : Bool
  /-- čl. 29 st. 1 a: the notice due under čl. 11 st. 1 was not given. -/
  noNotice : Bool
  /-- čl. 11 st. 3: for specially justified reasons notice was given at least 48 hours before. -/
  shortNoticeExcused : Bool
  /-- čl. 12 st. 1: a gathering of which the police are not notified (spontaneous, or indoors as listed), and not one of st. 2. -/
  noticeNotDue : Bool
  /-- čl. 29 st. 1 b: the gathering was held although a decision of the police forbade it. -/
  heldThoughBanned : Bool
  /-- čl. 18 st. 2, for the leader through čl. 19 st. 3: a duty of the organiser was breached. -/
  duty18 : Bool
  /-- čl. 20 st. 2 or 3: a duty of the steward was breached. The article cites both paragraphs; the breach of either is enough. -/
  duty20 : Bool
  deriving Repr, DecidableEq

def zmo (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o mirnom okupljanju",
    gazette := "Službeni glasnik Brčko distrikta BiH 29/20", article }

def zp (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o prekršajima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22", article }

/-- The misdemeanour of čl. 29 st. 1, items a to c. -/
def Breach29 (c : Case) : Prop :=
  (c.noNotice = true ∧ c.shortNoticeExcused = false ∧ c.noticeNotDue = false) ∨ c.heldThoughBanned = true ∨ c.duty18 = true

/-- ZMO čl. 29 st. 3. Conditions: a natural person, organiser, one of the breaches of st. 1. Allowed: 20 to 500 KM. The day of publication was not found: dated by 8 January 2021, the latest day a law
of the 2020 gazette can have entered into force. -/
def organiserRange : Norm Case Nat :=
  { source := zmo "čl. 29 st. 3"
    enacted := 20210108
    scope := fun c => c.layingDown = false ∧ c.offender = .natural ∧ c.role = .organiser ∧ Breach29 c
    deontic := .permission fun _ f => 2000 ≤ f ∧ f ≤ 50000 }

/-- ZMO čl. 29 st. 4. Conditions: the leader (a natural person), a breach of čl. 19 st. 3 (the duties of čl. 18 st. 2). Allowed: 20 to 500 KM. -/
def leaderRange : Norm Case Nat :=
  { source := zmo "čl. 29 st. 4"
    enacted := 20210108
    scope := fun c => c.layingDown = false ∧ c.offender = .natural ∧ c.role = .leader ∧ c.duty18 = true
    deontic := .permission fun _ f => 2000 ≤ f ∧ f ≤ 50000 }

/-- ZMO čl. 30. Conditions: a steward (a natural person), a breach of čl. 20 st. 2 or 3. Allowed: 20 to 100 KM. -/
def stewardRange : Norm Case Nat :=
  { source := zmo "čl. 30"
    enacted := 20210108
    scope := fun c => c.layingDown = false ∧ c.offender = .natural ∧ c.role = .steward ∧ c.duty20 = true
    deontic := .permission fun _ f => 2000 ≤ f ∧ f ≤ 10000 }

/-- The lowest fine of čl. 12 st. 4 for each class, with the figure `n` for a natural person. -/
def least (n : Nat) : Offender → Nat
  | .natural => n
  | .responsible | .entrepreneur => 5000
  | .legal => 50000

/-- ZP čl. 12 st. 4, read with st. 3 as binding whoever lays down or imposes a fine. No condition but a fine for a misdemeanour. Dated by the adoption of 6/22, the earliest day possible. -/
def floor : Norm Case Nat :=
  { source := zp "čl. 12 st. 4"
    enacted := 20220209
    scope := fun _ => True
    deontic := .duty fun c f => least 3000 c.offender ≤ f }

/-- A citizen organises a protest and does not warn those present to respect the law (čl. 18 st. 2 f). -/
def organiserWitness : Case :=
  { offender := .natural, role := .organiser, layingDown := false, noNotice := false, shortNoticeExcused := false,
    noticeNotDue := false, heldThoughBanned := false, duty18 := true, duty20 := false }

/-- The leader the organiser named does not do so. -/
def leaderWitness : Case := { organiserWitness with role := .leader }

/-- A steward wears no vest and no sign (čl. 20 st. 3). -/
def stewardWitness : Case := { organiserWitness with role := .steward, duty18 := false, duty20 := true }

/-- A driver: a misdemeanour with no gathering. -/
def other : Case := { organiserWitness with role := .none, duty18 := false }

/-- An earlier law's norm that is not met by `other` is narrower and earlier than the limit: the rules point opposite ways. -/
theorem unsettled {r : Norm Case Nat} (hj : r.source.jurisdiction = .brcko) (hr : r.source.rank = .law)
    (ha : r.source.act = "Zakon o mirnom okupljanju") (hd : r.enacted = 20210108) (ho : ¬ r.scope other) :
    ¬ Settled r floor ∧ ¬ Settled floor r :=
  unsettled_specialis_posterior
    ⟨hj, hr, fun _ _ => trivial, other, trivial, ho⟩
    ⟨hj.symm, hr.symm, by rw [ha]; decide, by rw [hd]; decide, by rw [hd]; decide⟩

/-- A fine of 20 KM for the organiser of `organiserWitness` is within čl. 29 st. 3 and under the 30 KM of čl. 12 st. 4. The gathering law is special and earlier, the limit general and later: nothing decides. -/
theorem conflict : GenuineConflict organiserRange floor :=
  ⟨organiserWitness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, .inr (.inr rfl)⟩, Norm.applies_of_no_exceptions rfl trivial,
    2000, ⟨by decide, by decide⟩, by decide⟩,
   unsettled rfl rfl rfl rfl (fun h => by cases h.2.2.1)⟩

/-- The same for the leader (čl. 29 st. 4). -/
theorem conflict_leader : GenuineConflict leaderRange floor :=
  ⟨leaderWitness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    2000, ⟨by decide, by decide⟩, by decide⟩,
   unsettled rfl rfl rfl rfl (fun h => by cases h.2.2.1)⟩

/-- The same for the steward (čl. 30). -/
theorem conflict_steward : GenuineConflict stewardRange floor :=
  ⟨stewardWitness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    2000, ⟨by decide, by decide⟩, by decide⟩,
   unsettled rfl rfl rfl rfl (fun h => by cases h.2.2.1)⟩

/-! ## Controls -/

/-- The reading not taken: čl. 12 st. 4 speaks only to whoever lays a fine down. -/
def floorLegislator : Norm Case Nat := { floor with scope := fun c => c.layingDown = true }

theorem no_collision_if_legislator_only (c : Case) :
    ¬ Collide organiserRange floorLegislator c ∧ ¬ Collide leaderRange floorLegislator c ∧ ¬ Collide stewardRange floorLegislator c := by
  refine ⟨?_, ?_, ?_⟩ <;>
  · intro h
    have h1 := h.1.1.1
    have h2 : c.layingDown = true := h.2.1.1
    rw [h1] at h2
    cases h2

/-- The limit before 6/22: 20 KM for a natural person. The ranges of 2020 kept to it, so the conflict came with the amendment. -/
def floorBefore : Norm Case Nat :=
  { floor with enacted := 20071231, deontic := .duty fun c f => least 2000 c.offender ≤ f }

theorem no_collision_before_amendment (c : Case) :
    ¬ Collide organiserRange floorBefore c ∧ ¬ Collide leaderRange floorBefore c ∧ ¬ Collide stewardRange floorBefore c := by
  refine ⟨?_, ?_, ?_⟩ <;>
  · intro h
    have ho : c.offender = .natural := h.1.1.2.1
    obtain ⟨f, hf, hn⟩ := h.2.2
    apply hn
    show least 2000 c.offender ≤ f
    rw [ho]
    exact hf.1

end BihLaw.Findings.Bih3804CrossCheck
