import BihLaw.Defeasible

/-!
# BIH-1697, cross-check (MH-1511)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A copy of the identity card with a request for a diplomatic passport: the state Zakon o ličnoj karti čl. 3 st. 7 lets it be
asked for only in citizenship revision or loss, or where a law prescribes it; the Pravilnik o izdavanju diplomatskih
pasoša čl. 6 tač. a requires it.

Read for a law that prescribes the copy: the Zakon o putnim ispravama, under which the rulebook was made. Its čl. 19 st. 1 has
the applicant only show the card ('daje na uvid ličnu kartu ili drugu javnu ispravu'), and čl. 13 st. 2 and 32 only name the
issuing ministry and call for regulations 'usklađene sa ovim zakonom'.
-/

namespace BihLaw.Findings.Bih1697CrossCheck

/-- A request for a diplomatic passport. -/
structure Request where
  /-- the person the passport is for is a 'državljanin BiH' and holds an identity card -/
  holderIsCitizenWithIdCard : Bool
  /-- the person belongs to a group of čl. 3 of the rulebook -/
  entitledUnderArt3 : Bool
  /-- the procedure is one 'revizije ili prestanka državljanstva BiH' -/
  citizenshipRevisionOrLoss : Bool
  /-- a law (not a bylaw) prescribes that a copy of the identity card be given in this procedure -/
  copyPrescribedByLaw : Bool

/-- What the Ministry of Foreign Affairs asks for with the request. -/
structure Demand where
  idCardCopy : Bool
  /-- the card is shown, not copied -/
  idCardShown : Bool

/-- čl. 3 st. 7: 'Od državljanina BiH može se tražiti kopija lične karte, samo u postupku revizije ili prestanka
državljanstva BiH i kada je to zakonom propisano.' The 'samo' forbids asking for a copy in every other case. 'I kada' is
read as a second allowed case (the reading that forbids less; read as a further condition of the first, the ban is wider and the
conflict the same). 'Zakonom' is a law, not a rulebook or decision. The card is the citizen's
own, and only the citizen can give a copy of it, also where an institution files the request (rulebook čl. 5): a rule that
the copy be enclosed asks it of the citizen. In force from 18/12. -/
def idCardLaw : Norm Request Demand :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12", article := "čl. 3 st. 7" }
    scope := fun s => s.holderIsCitizenWithIdCard = true
    deontic := .duty fun s c => c.idCardCopy = true →
      s.citizenshipRevisionOrLoss = true ∨ s.copyPrescribedByLaw = true }

/-- čl. 6: 'Za izdavanje diplomatskog pasoša prilaže se sljedeće: a) fotokopija lične karte'. No group of čl. 3 is excepted
(tač. b and c have exceptions, tač. a none). A diplomatic passport is issued to the persons of čl. 3. -/
def rulebook : Norm Request Demand :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o izdavanju diplomatskih pasoša",
        gazette := "Službeni glasnik BiH 95/14, 28/18, 36/20", article := "čl. 6 tač. a" }
    enacted := 20141217
    scope := fun s => s.entitledUnderArt3 = true ∧ s.holderIsCitizenWithIdCard = true
    deontic := .duty fun _ c => c.idCardCopy = true }

/-- An employee with diplomatic status at the seat of the ministry (čl. 3 st. 1 tač. c), a citizen with an identity card. -/
def diplomat : Request :=
  { holderIsCitizenWithIdCard := true, entitledUnderArt3 := true, citizenshipRevisionOrLoss := false,
    copyPrescribedByLaw := false }

/-- The rulebook requires the copy of the diplomat's identity card; the law forbids asking for it. -/
theorem conflict : GenuineConflict idCardLaw rulebook := by
  refine ⟨diplomat, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have := h1 h2
  simp [diplomat] at this

/-- Control: if a law prescribed the copy in this procedure, nothing would collide. -/
theorem no_collision_if_law_prescribes (s : Request) (h : s.copyPrescribedByLaw = true) :
    ¬ Collide idCardLaw rulebook s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨fun _ => .inr h, rfl⟩

end BihLaw.Findings.Bih1697CrossCheck
