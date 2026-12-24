import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1400 (rejected): acting head of an administration in Tuzlanski kanton, up to six months without a competition (TK Zakon o državnoj službi čl. 24 st. 4) and the FBiH appointments law (čl. 3, 4, 6)

Tuzlanski kanton: Закон о државној служби у Тузланском кантону (ZDS; Službene novine Tuzlanskog kantona 11/24 – prečišćeni
tekst). Federation: Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine (Službene novine
Federacije BiH 12/03, 34/03, 65/13). Formalized in MH-1018.

* ZDS čl. 24 st. 1, 2: the Government, the mayor or the municipal head appoints the head of an independent administration or
  administrative organisation, and of one within a ministry or a municipal service.
* ZDS čl. 24 st. 3: "Именовања лица из ставова (1) и (2) овог члана врше се у складу са Законом о министарским, владиним и
  другим именовањима у Федерацији Босне и Херцеговине".
* ZDS čl. 24 st. 4: "У случају да лицу из ставова (1) и (2) овог члана престане мандат или то лице из других разлога није у
  могућности обављати дужност у дужем временском периоду, орган који га је именовао може без конкурса именовати вршиоца
  дужности који ће дужност обављати до окончања поступка именовања новог лица на ту позицију, а најдуже шест мјесеци."
* Appointments law čl. 2 st. 1 tač. 1.5: "'Regulirani organ ili organi' … je: (i) organ u kojem vlada, kantonalni, gradski ili
  općinski organi vlasti imaju pravni interes …; (ii) nije obuhvaćen Zakonom o državnoj službi niti je izričito izuzet
  navedenim zakonima i (iii) u kojem vlada … odnosno kantonalni, gradski ili općinski organi vlasti … imaju zakonito pravo da
  vrše nominaciju, odnosno imenovanje u taj organ."
* Appointments law čl. 6 st. 1: "… da se nijedno konačno imenovanje u regulirane organe ne izvrši ukoliko nisu primijenjene
  odredbe ovog zakona"; čl. 3 st. 2 excepts what čl. 4 names; čl. 4: "Nominacije/imenovanja na kraći period su nominacije ili
  imenovanja na najviše tri mjeseca koja se ne mogu ponoviti."

**Why nothing collides.** The federal law binds appointments to a 'regulirani organ', and point (ii) of the definition, joined
to the others by 'i', leaves out a *body* the civil service law covers. An administration or administrative organisation is
such a body: ZDS čl. 2 st. 1 names "органи управе, управне организације, службе за управу"; the FBiH Zakon o državnoj službi
covers "organima državne uprave" (čl. 1 st. 1) and lists the heads of administrations among its posts (čl. 6 st. 1 tač. a). That
the ZDS does not class its heads as civil servants (čl. 9 st. 2) does not matter: the point speaks of the body, and the ZDS
regulates the heads' status all the same. So the federal law does not reach these appointments of its own force
(`not_genuine`).

It reaches them only because ZDS čl. 24 st. 3 refers to it, and st. 4 of the same article takes the acting head out
("може без конкурса"): in every case of st. 4 the reference is defeated by its own exception (`reference_not_collide`).

**The other reading.** If point (ii) were about the *post*, so that a body whose head is no civil servant were regulated, an
acting appointment of more than three months would collide with the federal law and nothing would settle the pair
(`conflict_if_heads_regulated`).
-/

namespace BihLaw.Findings.Bih1400

open BihLaw

/-- The body whose head is appointed. -/
inductive Body where
  /-- an administration or administrative organisation, independent or within a ministry or service (ZDS čl. 24 st. 1, 2) -/
  | administration
  /-- another body in which the authorities have a legal interest (an institution, a company, a fund); whether a civil service
  law covers it, or it is expressly exempted -/
  | other (covered exempted : Bool)
  deriving DecidableEq

/-- Appointments law čl. 2 st. 1 tač. 1.5 (ii), first half: the civil service law covers the body. -/
def Body.coveredByCivilServiceLaw : Body → Prop
  | .administration => True
  | .other covered _ => covered = true

/-- Tač. 1.5 (ii), second half: expressly exempted. -/
def Body.exempted : Body → Prop
  | .administration => False
  | .other _ e => e = true

/-- An appointment to be made by a public authority. -/
structure Case where
  body : Body
  /-- (i): the authorities have a legal interest in the body -/
  legalInterest : Bool
  /-- (iii): they have the lawful right to appoint to it -/
  rightToAppoint : Bool
  /-- the head's mandate has ended, or the head cannot do the duty for a longer time (ZDS čl. 24 st. 4) -/
  headMissing : Bool

/-- How the post is filled. -/
structure Appointment where
  /-- by the open competition of the appointments law -/
  competition : Bool
  months : Nat
  /-- a repeated short appointment -/
  repeated : Bool

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article }

/-- ZDS čl. 24 st. 4 (quoted above). Conditions: a head of st. 1 or 2, whose mandate ended or who is long unable to act.
Allowed: an acting head without a competition, for at most six months. -/
def actingHead : Norm Case Appointment :=
  { source := cantonSrc "čl. 24 st. 4",
    scope := fun k => k.body = .administration ∧ k.rightToAppoint = true ∧ k.headMissing = true,
    deontic := .permission fun _ a => a.competition = false ∧ a.months ≤ 6 }

/-- What the appointments law asks: the open competition, unless the appointment is for at most three months and not
repeated (čl. 3 st. 1, 2, čl. 4, čl. 6 st. 1). -/
def openUnlessShort (a : Appointment) : Prop :=
  a.competition = true ∨ (a.months ≤ 3 ∧ a.repeated = false)

/-- 'Regulirani organ', čl. 2 st. 1 tač. 1.5: (i), (ii) and (iii) together. -/
def regulated (k : Case) : Prop :=
  k.legalInterest = true ∧ (¬ k.body.coveredByCivilServiceLaw ∧ ¬ k.body.exempted) ∧ k.rightToAppoint = true

/-- Appointments law čl. 3, 4, 6 st. 1 (quoted above). Condition: an appointment to a regulated body. An acting appointment is
counted as an appointment under the law, the reading most favourable to the candidate. -/
def openProcedure : Norm Case Appointment :=
  { source := fbihSrc "čl. 6 st. 1", scope := regulated, deontic := .duty fun _ a => openUnlessShort a }

/-- The two norms share no situation. -/
theorem no_shared_case (k : Case) : ¬ (actingHead.scope k ∧ openProcedure.scope k) := by
  intro ⟨⟨hb, _⟩, _, ⟨hc, _⟩, _⟩
  rw [hb] at hc
  exact hc trivial

theorem not_genuine : ¬ GenuineConflict actingHead openProcedure :=
  fun ⟨k, h⟩ => no_shared_case k ⟨h.1.1.1, h.1.2.1.1⟩

/-- ZDS čl. 24 st. 3 (quoted above): the heads are appointed under the appointments law; st. 4 is its exception. -/
def reference : Norm Case Appointment :=
  { source := cantonSrc "čl. 24 st. 3",
    scope := fun k => k.body = .administration ∧ k.rightToAppoint = true,
    exceptions := [{ source := cantonSrc "čl. 24 st. 4", holds := fun k => k.headMissing = true }],
    deontic := .duty fun _ a => openUnlessShort a }

/-- Nor does the cantonal reference bring the three months in: st. 4 takes the acting head out of st. 3. -/
theorem reference_not_collide (k : Case) : ¬ Collide actingHead reference k :=
  fun h => not_collide_of_defeated_right ⟨_, List.Mem.head _, h.1.1.2.2⟩ h

/-- The reading not taken: point (ii) read of the post, so that these bodies are regulated. -/
def openProcedureForHeads : Norm Case Appointment :=
  { openProcedure with scope := fun k => k.legalInterest = true ∧ k.rightToAppoint = true }

/-- On that reading an acting head appointed for five months without a competition is allowed by one law and barred by the
other, and nothing settles the pair. -/
theorem conflict_if_heads_regulated : GenuineConflict actingHead openProcedureForHeads := by
  refine ⟨⟨.administration, true, true, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨false, 5, false⟩, ⟨rfl, by decide⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h
  rcases h with h | h
  · exact Bool.noConfusion h
  · exact absurd h.1 (by decide)

end BihLaw.Findings.Bih1400
