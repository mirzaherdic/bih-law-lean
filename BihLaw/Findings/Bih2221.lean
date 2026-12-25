import BihLaw.Findings.Bih2220

/-!
# BIH-2221: intercourse without consent with a child older than 15 who is in the perpetrator's care or whose weakness is used: three to 12 years (KZ čl. 203 st. 4) vs one to ten years (čl. 210d st. 1, 2)

Krivični zakon Federacije Bosne i Hercegovine (KZ; 36/03 with the amending acts to 58/25 applied in corpus/). Formalized in MH-1616; ranges, mitigation and concurrence
as in `BihLaw.Findings.Bih2220`.

The law: 'Ko krivično djelo iz stava (1) ovog člana učini prema … djetetu starijem od 15 godina … kaznit će se kaznom zatvora od tri do 12 godina.' (čl. 203 st. 4; st. 1:
's drugom osobom bez njezina pristanka'). 'Srodnik po krvi … nastavnik, vaspitač, ljekar, vjerski službenik ili druga osoba koja izvrši obljubu ili s njom izjednačenu
spolnu radnju s djetetom koje je navršilo 15 godina koje mu je povjereno na čuvanje, učenje, vaspitanje, staranje ili njegu … kaznit će se kaznom zatvora od jedne do deset
godina.' (čl. 210d st. 1). 'Kaznom iz stava (1) ovog člana kaznit će se i ko izvrši obljubu … s djetetom starijim od 15 godina, iskoristivši njegovu psihičku nezrelost ili
lakomislenost ili stanje nemoći' (st. 2).

Modelling choices.
* **Consent.** By čl. 203 st. 7 there is consent if the person decided 'svojom voljom' and could decide and say so; none, among others, where the act is done 'uz upotrebu
  prijetnje, prijevare, zloupotrebe položaja prema osobi koja se prema učinitelju nalazi u odnosu zavisnosti, iskorištavanja stanja osobe zbog kojeg ona nije bila sposobna
  izraziti svoje odbijanje'. Čl. 210d does not mention consent, either way. The witnesses lack it on any reading: a pupil who refuses, a child who was deceived.
* **One offence.** Čl. 203 st. 7 counts the abuse of a position and of a helpless state among the cases without consent, so both articles protect the same child against the
  same act. `no_collision_if_two` proves the other reading.
* **Readings on which nothing remains open**: čl. 210d covers only acts the child agreed to (`not_genuine_if_only_with_consent`); care of the child always excludes consent
  (`settled_if_care_excludes_consent`: čl. 210d st. 1 is then special and prevails); the helpless state is one in which the child could not refuse
  (`settled_if_helpless_cannot_refuse`, for that alternative of st. 2 alone). The text says none of the first two; the witness for st. 2 uses immaturity, not helplessness.
-/

namespace BihLaw.Findings.Bih2221

open Bih2220

/-- A completed intercourse with another person by a perpetrator who knew the victim's age and, where it was missing, that there was no consent. -/
structure Case where
  /-- The victim's age in months (15 years are 180, 18 years 216). -/
  age : Nat
  /-- No consent (čl. 203 st. 1, 7). -/
  noConsent : Bool := false
  /-- The child is entrusted to the perpetrator for keeping, teaching, upbringing, custody or care (čl. 210d st. 1). -/
  entrusted : Bool := false
  /-- The child's mental immaturity or recklessness is exploited (čl. 210d st. 2). -/
  immaturityUsed : Bool := false
  /-- The child's helpless state is exploited (čl. 210d st. 2). -/
  helplessnessUsed : Bool := false
  /-- Another circumstance of čl. 203 st. 4 than the victim's age (family member, weapon, cruelty, pregnancy, …). -/
  otherCircumstance : Bool := false
  /-- Forced, in the manner of čl. 203 st. 3. -/
  force : Bool := false
  /-- The victim died of the act (čl. 203 st. 6). -/
  death : Bool := false

/-- Čl. 203 st. 4 (quoted above). Conditions: no consent (st. 1) and a child older than 15 (under 18: čl. 2 st. 12) or another circumstance of st. 4. Exceptions: force
(st. 5), death (st. 6). Range: three to 12 years. -/
def rape : Penalty Case :=
  { article := "čl. 203 st. 4"
    scope := fun s => s.noConsent ∧ ((180 < s.age ∧ s.age < 216) ∨ s.otherCircumstance)
    exceptions := [⟨kz "čl. 203 st. 5", fun s => s.force⟩, ⟨kz "čl. 203 st. 6", fun s => s.death⟩]
    min := 36, max := 144 }

/-- Čl. 210d st. 1 (quoted above). Conditions: a child who has turned 15, entrusted to the perpetrator. Range: one to ten years. -/
def care : Penalty Case :=
  { article := "čl. 210d st. 1"
    scope := fun s => 180 ≤ s.age ∧ s.age < 216 ∧ s.entrusted
    min := 12, max := 120 }

/-- Čl. 210d st. 2 (quoted above). Conditions: a child older than 15 whose immaturity, recklessness or helpless state is exploited. Range: that of st. 1. -/
def weakness : Penalty Case :=
  { article := "čl. 210d st. 2"
    scope := fun s => 180 < s.age ∧ s.age < 216 ∧ (s.immaturityUsed ∨ s.helplessnessUsed)
    min := 12, max := 120 }

/-- A teacher has intercourse with a pupil of 16 who refuses; no force is used. -/
def pupil : Case := { age := 198, noConsent := true, entrusted := true }

/-- A pupil of 16 who agrees: čl. 210d st. 1 only. -/
def agreeingPupil : Case := { age := 198, entrusted := true }

/-- A stranger and a child of 16 who refuses: čl. 203 st. 4 only. -/
def stranger : Case := { age := 198, noConsent := true }

/-- A stranger uses the immaturity of a child of 16 and deceives them ('prijevare', čl. 203 st. 7). -/
def deceived : Case := { age := 198, noConsent := true, immaturityUsed := true }

/-- A child of 16 who agrees out of recklessness: čl. 210d st. 2 only. -/
def reckless : Case := { age := 198, immaturityUsed := true }

theorem rape_applies_pupil : rape.binds.applies pupil := by simp [Norm.applies, Penalty.binds, rape, pupil]
theorem care_applies_pupil : care.allows.applies pupil := by simp [Norm.applies, Penalty.allows, care, pupil]

/-- A teacher has intercourse with a pupil of 16 who refuses. The pupil is entrusted to them and has turned 15, so čl. 210d st. 1 allows two years. There was no consent and
the child is older than 15, so čl. 203 st. 4 forbids less than three. Neither paragraph is the special one: the first covers a pupil who agrees, the second a stranger. -/
theorem conflict : GenuineConflict care.allows rape.binds :=
  Penalty.genuine (s := pupil) (t := agreeingPupil) (u := stranger) 24 care_applies_pupil rape_applies_pupil
    (by simp [Penalty.Within, care]) (by simp [Penalty.Within, rape])
    (by simp [care, rape, agreeingPupil]) (by simp [care, rape, stranger])

/-- The same case the other way round: čl. 203 st. 4 allows 11 years, čl. 210d st. 1 at most ten. -/
theorem conflict_above_ceiling : GenuineConflict rape.allows care.binds :=
  Penalty.genuine (s := pupil) (t := stranger) (u := agreeingPupil) 132 rape_applies_pupil care_applies_pupil
    (by simp [Penalty.Within, rape]) (by simp [Penalty.Within, care])
    (by simp [care, rape, stranger]) (by simp [care, rape, agreeingPupil])

/-- A stranger uses the immaturity of a child of 16 and deceives them into intercourse. Čl. 210d st. 2 allows two years; deceit excludes consent (čl. 203 st. 7), so čl. 203
st. 4 forbids less than three. -/
theorem conflict_weakness : GenuineConflict weakness.allows rape.binds :=
  Penalty.genuine (s := deceived) (t := reckless) (u := stranger) 24
    (by simp [Norm.applies, Penalty.allows, weakness, deceived]) (by simp [Norm.applies, Penalty.binds, rape, deceived])
    (by simp [Penalty.Within, weakness]) (by simp [Penalty.Within, rape])
    (by simp [weakness, rape, reckless]) (by simp [weakness, rape, stranger])

/-! ## Controls: the readings not taken -/

theorem no_collision_if_two (s : Case) :
    ¬ Collide care.allowsIfTwo rape.bindsIfTwo s ∧ ¬ Collide weakness.allowsIfTwo rape.bindsIfTwo s :=
  ⟨Penalty.not_collide_if_two (by decide) s, Penalty.not_collide_if_two (by decide) s⟩

/-- A paragraph of čl. 210d read as covering only acts the child agreed to. -/
def onlyWithConsent (p : Penalty Case) : Penalty Case :=
  { p with exceptions := ⟨kz "čl. 203 st. 1", fun s => s.noConsent⟩ :: p.exceptions }

theorem not_genuine_if_only_with_consent (p : Penalty Case) : ¬ GenuineConflict (onlyWithConsent p).allows rape.binds := by
  intro ⟨_, ⟨hp, hr, _⟩, _⟩
  exact hp.2 _ (List.Mem.head _) hr.1.1

/-- Čl. 210d st. 1 if intercourse with an entrusted child were always an abuse of position that excludes consent (čl. 203 st. 7). -/
def careWithoutConsent : Penalty Case := { care with scope := fun s => 180 < s.age ∧ care.scope s ∧ s.noConsent }

/-- On that reading čl. 210d st. 1 is the special rule and its milder range prevails. The 15th birthday itself, which čl. 203 st. 4 does not reach, is left out. -/
theorem settled_if_care_excludes_consent : Settled careWithoutConsent.binds rape.allows :=
  Penalty.settled (t := stranger) (fun _ h => ⟨h.2.2, Or.inl ⟨h.1, h.2.1.2.1⟩⟩) (by simp [careWithoutConsent, care, rape, stranger])

/-- The alternative 'stanje nemoći' of čl. 210d st. 2 alone, where the child could not refuse and so did not consent (čl. 203 st. 7). -/
def helplessWithoutConsent : Penalty Case :=
  { weakness with scope := fun s => 180 < s.age ∧ s.age < 216 ∧ s.helplessnessUsed ∧ s.noConsent }

/-- Taken alone, that alternative is the special rule and prevails. -/
theorem settled_if_helpless_cannot_refuse : Settled helplessWithoutConsent.binds rape.allows :=
  Penalty.settled (t := stranger) (fun _ h => ⟨h.2.2.2, Or.inl ⟨h.1, h.2.1⟩⟩) (by simp [helplessWithoutConsent, rape, stranger])

end BihLaw.Findings.Bih2221
