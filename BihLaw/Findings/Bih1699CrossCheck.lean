import BihLaw.Defeasible

/-!
# BIH-1699, cross-check (MH-1511)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A copy of the identity card of a bank's founder with the request for a banking licence: the state Zakon o ličnoj karti čl. 3
st. 7 lets it be asked for only in citizenship revision or loss, or where a law prescribes it; the FBiH Banking Agency's Odluka
o uslovima i postupku … čl. 13 st. 3 tač. a requires 'ovjerenu fotokopiju lične karte, odnosno pasoša'.

'Odnosno' leaves the founder a way out only if a passport copy may be given instead. A founder without a passport has none
(`conflict`). A citizen with a passport meets the same ban in the state Zakon o putnim ispravama čl. 2 st. 3
(`no_lawful_demand`).

Read for a law that prescribes the copy: the FBiH Zakon o bankama. Čl. 10 st. 2 names no identity document, and st. 3 leaves the
documents to the Agency ('Agencija će propisati dokumente').
-/

namespace BihLaw.Findings.Bih1699CrossCheck

/-- A founder in a request for a banking licence. -/
structure Founder where
  naturalPerson : Bool
  /-- the evidence of čl. 13 st. 2 is due for this founder: a qualified or significant participation or, where nobody has
  one, a place among the 20 largest shareholders -/
  evidenceDueUnderSt2 : Bool
  /-- a 'državljanin BiH' with an identity card -/
  citizenWithIdCard : Bool
  hasPassport : Bool
  /-- the procedure is one 'revizije ili prestanka državljanstva BiH' -/
  citizenshipRevisionOrLoss : Bool
  /-- a law (not a bylaw) prescribes that a copy of the identity card be given in this procedure -/
  copyPrescribedByLaw : Bool
  /-- a law expressly prescribes that a copy of the passport be given in this procedure -/
  passportCopyPrescribedByLaw : Bool

/-- What the Agency asks for. -/
structure Demand where
  idCardCopy : Bool
  passportCopy : Bool

/-- čl. 3 st. 7: 'Od državljanina BiH može se tražiti kopija lične karte, samo u postupku revizije ili prestanka
državljanstva BiH i kada je to zakonom propisano.' The 'samo' forbids asking for a copy in every other case. 'I kada' is
read as a second allowed case (the reading that forbids less; read as a further condition of the first, the ban is wider and the
conflict the same). 'Zakonom' is a law, not a rulebook or decision. The law binds whoever asks,
bodies of the entities included: 'Sve odredbe ovog zakona odnose se jednako na sve državljane BiH' (čl. 1 st. 3). In force from 18/12. -/
def idCardLaw : Norm Founder Demand :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12", article := "čl. 3 st. 7" }
    scope := fun s => s.citizenWithIdCard = true
    deontic := .duty fun s c => c.idCardCopy = true →
      s.citizenshipRevisionOrLoss = true ∨ s.copyPrescribedByLaw = true }

/-- Zakon o putnim ispravama čl. 2 st. 3: 'Kopija putne isprave može se tražiti samo u postupku revizije državljanstva,
prestanka državljanstva i u drugim slučajevima kada je to izričito zakonom propisano.' Here for a passport of BiH. -/
def travelDocumentsLaw : Norm Founder Demand :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
        article := "čl. 2 st. 3" }
    scope := fun s => s.citizenWithIdCard = true ∧ s.hasPassport = true
    deontic := .duty fun s c => c.passportCopy = true →
      s.citizenshipRevisionOrLoss = true ∨ s.passportCopyPrescribedByLaw = true }

/-- čl. 13 st. 3: 'Dokumentacija iz stava (2) ovog člana uključuje: a) za fizička lica - ovjerenu fotokopiju lične karte,
odnosno pasoša'. St. 2: evidence for the founders 'koji će imati kvalificirano ili značajno učešće', 'a ako nema takvih učešća,
podatke o 20 najvećih dioničara'. 'Odnosno' is read as widely as it can be: either copy will do, if the founder has the document. -/
def agencyDecision : Norm Founder Demand :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke",
        gazette := "Službene novine Federacije BiH 90/17", article := "čl. 13 st. 3 tač. a" }
    enacted := 20171130
    scope := fun s => s.naturalPerson = true ∧ s.evidenceDueUnderSt2 = true ∧
      (s.citizenWithIdCard = true ∨ s.hasPassport = true)
    deontic := .duty fun s c => (s.citizenWithIdCard = true ∧ c.idCardCopy = true) ∨
      (s.hasPassport = true ∧ c.passportCopy = true) }

/-- A citizen of BiH, without a passport, who will have a qualified participation in the bank. -/
def founder : Founder :=
  { naturalPerson := true, evidenceDueUnderSt2 := true, citizenWithIdCard := true, hasPassport := false,
    citizenshipRevisionOrLoss := false, copyPrescribedByLaw := false, passportCopyPrescribedByLaw := false }

/-- The Agency must have a copy of the founder's identity card, the only document there is; the state law forbids asking for
it. -/
theorem conflict : GenuineConflict idCardLaw agencyDecision := by
  refine ⟨founder, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inl rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  rcases h2 with ⟨_, h⟩ | ⟨h, _⟩
  · have := h1 h
    simp [founder] at this
  · simp [founder] at h

/-- For a citizen with both documents, no demand meets the decision and both state laws, outside the cases these laws allow. -/
theorem no_lawful_demand (s : Founder) (hr : s.citizenshipRevisionOrLoss = false)
    (hi : s.copyPrescribedByLaw = false) (hp : s.passportCopyPrescribedByLaw = false) (c : Demand)
    (h1 : c.idCardCopy = true → s.citizenshipRevisionOrLoss = true ∨ s.copyPrescribedByLaw = true)
    (h2 : c.passportCopy = true → s.citizenshipRevisionOrLoss = true ∨ s.passportCopyPrescribedByLaw = true) :
    ¬ ((s.citizenWithIdCard = true ∧ c.idCardCopy = true) ∨ (s.hasPassport = true ∧ c.passportCopy = true)) := by
  rintro (⟨_, h⟩ | ⟨_, h⟩)
  · have := h1 h
    simp [hr, hi] at this
  · have := h2 h
    simp [hr, hp] at this

/-- Control: with a passport, and the identity card law alone, the passport copy honours both. The passport ban is what closes
that way. -/
theorem no_collision_with_passport_alone (s : Founder) (h : s.hasPassport = true) :
    ¬ Collide idCardLaw agencyDecision s :=
  fun hc => hc.2.2 ⟨false, true⟩ ⟨fun h => absurd h (by decide), .inr ⟨h, rfl⟩⟩

end BihLaw.Findings.Bih1699CrossCheck
