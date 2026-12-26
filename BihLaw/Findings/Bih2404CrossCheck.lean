import BihLaw.Patterns.Numeric

/-!
# BIH-2404, blind cross-check (MH-2209)

Written from the claim and the corpus text, before the first formalization was opened.

* Zakon o upravnim sporovima BiH čl. 83 st. 1: 'Novčanom kaznom od 1.500 do 5.000 KM kaznit će se za prekršaj nadležna institucija: 1) ako po zahtjevu
  stranke ne donese rješenje u predviđenom roku (član 18. stav 2.); 2) ako ne dostavi Sudu sve spise koji se odnose na predmet (član 28. stav 3.); 3) ako
  ne postupi onako kako je u presudi određeno … 4) ako ne donese novi upravni akt u roku … 5) …'. St. 2 fines the responsible person besides.
* Čl. 4: 'Institucije Bosne i Hercegovine, u smislu ovog zakona, su: ministarstva Bosne i Hercegovine i njihova tijela, javne agencije, javne
  korporacije, Komisija za imovinske zahtjeve …, institucije Brčko Distrikta Bosne i Hercegovine i druge organizacije utvrđene zakonom države Bosne i
  Hercegovine koje vrše javna ovlaštenja … (u daljem tekstu: nadležna institucija).'
* Zakon o prekršajima BiH čl. 15d st. 1: 'Bosna i Hercegovina, Federacija Bosne i Hercegovine, Republika Srpska, Brčko Distrikt Bosne i Hercegovine i
  kanton ne mogu prekršajno odgovarati.' St. 3: that exclusion 'ne isključuje mogućnost prekršajne odgovornosti odgovornog lica za taj prekršaj u
  organima iz st. (1) i (2) ovog člana'. St. 3 speaks of an offence committed in the bodies ('organi') of st. 1, for which the liability of BiH is
  excluded: a ministry is such a body, not a legal person beside BiH. Units of local self-government (st. 2) are liable for some acts, so st. 1, without
  that limit, covers acts in the exercise of public powers too.

Čl. 15d came with 36/14 (in force 20. 5. 2014), čl. 83 with 19/02; neither law has a clause on the other.
-/

namespace BihLaw.Findings.Bih2404CrossCheck

open BihLaw BihLaw.Patterns

/-- Who committed the misdemeanour. -/
inductive Offender where
  /-- 'ministarstva Bosne i Hercegovine i njihova tijela', without legal personality of their own -/
  | ministry
  /-- an institution of Brčko District -/
  | brckoInstitution
  /-- an agency, corporation or organisation of čl. 4 that is a legal person of its own -/
  | separateInstitution
  /-- the Federation, Republika Srpska or a canton -/
  | entityOrCanton
  /-- any other legal person -/
  | otherLegal
  deriving DecidableEq, Repr

/-- 'nadležna institucija' (čl. 4). -/
def Offender.Competent (o : Offender) : Prop := o = .ministry ∨ o = .brckoInstitution ∨ o = .separateInstitution

/-- Čl. 15d st. 1 with st. 3: BiH, the entities, the District and the cantons, with their bodies. -/
def Offender.Immune (o : Offender) : Prop := o = .ministry ∨ o = .brckoInstitution ∨ o = .entityOrCanton

/-- The misdemeanour: one of the five points of čl. 83 st. 1, or another of the law of BiH. -/
inductive Offence where
  | noDecisionOnSuspension
  | fileNotSent
  | judgmentNotFollowed
  | noNewActOrContrary
  | requestIgnored
  | other
  deriving DecidableEq, Repr

/-- A misdemeanour of the law of BiH has been committed and is decided on. -/
structure Case where
  offender : Offender
  offence : Offence
  deriving DecidableEq, Repr

/-- The decision on the offender itself (not on the responsible person). -/
structure Decision where
  liable : Bool
  fine : Option (Qty .fening)
  deriving DecidableEq

def disputes : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnim sporovima Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 19/02, 88/07, 83/08, 74/10", article := "čl. 83 st. 1, čl. 4" }

def misdemeanourLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := "čl. 15d st. 1, čl. 15d st. 3" }

/-- 'Kaznit će se': the offender is held liable and fined 1.500 to 5.000 KM. -/
def Fined (d : Decision) : Prop := d.liable = true ∧ ∃ q, d.fine = some q ∧ km 1500 ≤ q ∧ q ≤ km 5000

/-- Čl. 83 st. 1 for one kind of institution of čl. 4. The kinds are different addressees, joined as alternatives, so they are compared with čl. 15d one
by one (`docs/method/conflicts.md`, "Which conditions to compare for specialis"); `whole` below is the other division. In force on 2. 8. 2002. -/
def fineFor (o : Offender) : Norm Case Decision where
  source := disputes
  enacted := 20020802
  scope s := s.offender = o ∧ o.Competent ∧ s.offence ≠ .other
  deontic := .duty fun _ d => Fined d

/-- Čl. 15d st. 1: BiH and the others named cannot be liable, whatever the misdemeanour. -/
def immunity : Norm Case Decision where
  source := misdemeanourLaw
  enacted := 20140520
  scope s := s.offender.Immune
  deontic := .duty fun _ d => d.liable = false ∧ d.fine = none

theorem special : PrevailsBy .specialis (fineFor .ministry) immunity :=
  ⟨rfl, rfl, fun _ h => Or.inl h.1, ⟨.ministry, .other⟩, Or.inl rfl, by simp [fineFor]⟩

theorem later (o : Offender) : PrevailsBy .posterior immunity (fineFor o) := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [immunity, fineFor, disputes, misdemeanourLaw]

theorem clash : ∀ d, ¬ (Fined d ∧ d.liable = false ∧ d.fine = none) := by
  intro d ⟨h, h', _⟩
  rw [h.1] at h'
  cases h'

theorem conflict_each {s : Case} (h : s.offender = .ministry) (ho : s.offence ≠ .other) :
    GenuineConflictAt (fineFor .ministry) immunity s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨h, Or.inl rfl, ho⟩, Norm.applies_of_no_exceptions rfl (Or.inl h), clash⟩,
    unsettled_specialis_posterior special (later _)⟩

/-- Witness: a ministry of BiH is sued in an administrative dispute and does not send the Court the file. Čl. 83 st. 1 t. 2 has it fined; čl. 15d says
that BiH, whose body it is, cannot be liable. The rule on this offence is the earlier one, the rule on all misdemeanours the later. -/
theorem conflict : GenuineConflict (fineFor .ministry) immunity :=
  ⟨⟨.ministry, .fileNotSent⟩, conflict_each rfl (by decide)⟩

/-! ## The other readings -/

/-- Čl. 83 st. 1 compared whole, for all institutions of čl. 4 together. -/
def whole : Norm Case Decision where
  source := disputes
  enacted := 20020802
  scope s := s.offender.Competent ∧ s.offence ≠ .other
  deontic := .duty fun _ d => Fined d

/-- Compared whole, with some institutions of čl. 4 legal persons outside čl. 15d, the conditions cross. Čl. 83 is then not special, and the later
čl. 15d prevails: no genuine conflict. -/
theorem settled_if_whole : Settled immunity whole := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, ?_, ?_, ?_⟩, ?_⟩
  · simp [immunity, whole, disputes, misdemeanourLaw]
  · simp [whole]
  · simp [immunity, whole]
  intro β h
  cases β with
  | specialis =>
    have hs : immunity.scope ⟨.separateInstitution, .fileNotSent⟩ := h.2.2.1 _ ⟨Or.inr (Or.inr rfl), by decide⟩
    rcases hs with hs | hs | hs <;> cases hs
  | posterior => exact absurd h.2.2.2.2 (by simp [immunity, whole])
  | superior =>
    obtain ⟨h, _⟩ := h
    rcases h with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    rcases h with h | ⟨h, _⟩
    · exact h
    · exact h

/-- Čl. 15d for BiH, the entities, the District and the cantons alone, a ministry not being meant. St. 3 speaks against it. -/
def immunityNarrow : Norm Case Decision :=
  { immunity with scope := fun s => s.offender = .entityOrCanton }

theorem no_conflict_if_bodies_not_covered (o : Offender) : ¬ GenuineConflict (fineFor o) immunityNarrow := by
  intro ⟨s, hc, _⟩
  have h : s.offender = o ∧ o.Competent ∧ s.offence ≠ .other := hc.1.1
  have h' : s.offender = .entityOrCanton := hc.2.1.1
  obtain ⟨h1, h2, _⟩ := h
  rw [← h1, h'] at h2
  rcases h2 with h2 | h2 | h2 <;> cases h2

/-- An institution that is a legal person of its own is outside čl. 15d: only čl. 83 governs it. -/
theorem no_collision_separate (s : Case) : ¬ Collide (fineFor .separateInstitution) immunity s := by
  intro hc
  have h : s.offender = .separateInstitution := hc.1.1.1
  have h' : s.offender.Immune := hc.2.1.1
  rw [h] at h'
  rcases h' with h' | h' | h' <;> cases h'

end BihLaw.Findings.Bih2404CrossCheck
