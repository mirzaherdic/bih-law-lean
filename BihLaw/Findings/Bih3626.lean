import BihLaw.Findings.Bih3625

/-!
# BIH-3626: intercourse without consent with a child older than 15 who is in the perpetrator's care or whose weakness is used: five to 15 years (Brčko Krivični zakon čl. 200 st. 3) vs one to ten years (čl. 207e st. 1, 2)

Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2649; ranges, mitigation and concurrence as in
`BihLaw.Findings.Bih3625`.

The law: 'Ko krivično djelo iz stavova 1 i 2 ovoga člana učini prema … djetetu starijem od 15 godina … kaznit će se kaznom zatvora od pet do 15 godina.' (čl. 200 st. 3; st. 1:
's drugim licem bez njegovog pristanka'). 'Srodnik po krvi … nastavnik, vaspitač, ljekar, vjerski službenik ili drugo lice koja učini obljubu ili s njom izjednačenu spolnu
radnju s djetetom koje je navršilo 15 godina koje mu je povjereno na čuvanje, učenje, vaspitanje, staranje ili njegu … kaznit će se kaznom zatvora od jedne do deset
godina.' (čl. 207e st. 1). 'Kaznom iz stava 1 ovoga člana kaznit će se i ko učini obljubu … s djetetom starijim od 15 godina, iskoristivši njegovu psihičku nezrelost ili
lakomislenost ili stanje nemoći' (st. 2).

Modelling choices.
* **Consent.** 'Pristanak … postoji ako je lice svojom voljom odlučilo stupiti u spolni odnos … i bilo je sposobno donijeti i izraziti takvu odluku.' (čl. 200 st. 5). Unlike the
  FBiH law (čl. 203 st. 7) the paragraph does not list the abuse of a position. Čl. 207e does not mention consent, either way. Both witnesses refuse, so they lack it on any
  reading.
* **One offence.** Both articles protect the same child against the same act. Čl. 207e adds the trust or the weakness, čl. 200 the refusal. `no_collision_if_two` proves the
  other reading, which is stronger here than in the FBiH twin: there the consent paragraph itself names the abuse of dependence.
* **Readings that end the conflict**: čl. 207e covers only acts the child agreed to (`not_genuine_if_only_with_consent`); care of the child always excludes consent
  (`settled_if_care_excludes_consent`); a helpless child cannot refuse (`settled_if_helpless_cannot_refuse`, for that alternative of st. 2 alone). The text says none of
  the first two; the witness for st. 2 uses immaturity, not helplessness.
* Čl. 202 st. 2 (use of the position towards an entrusted juvenile, six months to five years) can meet the same act: BIH-3640. It is not needed here; the witness teacher
  only teaches the pupil and uses no position.
-/

namespace BihLaw.Findings.Bih3626

open Bih3625

/-- A completed intercourse with another person by a perpetrator who knew the victim's age and, where it was missing, that there was no consent. -/
structure Case where
  /-- The victim's age in months (15 years are 180, 18 years 216). -/
  age : Nat
  /-- No consent (čl. 200 st. 1, 5), or force (st. 2). -/
  noConsent : Bool := false
  /-- The child is entrusted to the perpetrator for keeping, teaching, upbringing, custody or care (čl. 207e st. 1). -/
  entrusted : Bool := false
  /-- The child's mental immaturity or recklessness is exploited (čl. 207e st. 2). -/
  immaturityUsed : Bool := false
  /-- The child's helpless state is exploited (čl. 207e st. 2). -/
  helplessnessUsed : Bool := false
  /-- Another circumstance of čl. 200 st. 3 than the victim's age (family member, cruelty, hatred, grievous injury, pregnancy, …). -/
  otherCircumstance : Bool := false
  /-- The victim died of the act (čl. 200 st. 4). -/
  death : Bool := false

/-- Čl. 200 st. 3 (quoted above). Conditions: no consent (st. 1) or force (st. 2), and a child older than 15 (under 18: čl. 2 st. 13) or another circumstance of st. 3.
Exception: death (st. 4). Range: five to 15 years. -/
def rape : Penalty Case :=
  { article := "čl. 200 st. 3"
    scope := fun s => s.noConsent ∧ ((180 < s.age ∧ s.age < 216) ∨ s.otherCircumstance)
    exceptions := [⟨kz "čl. 200 st. 4", fun s => s.death⟩]
    min := 60, max := 180 }

/-- Čl. 207e st. 1 (quoted above). Conditions: a child who has turned 15, entrusted to the perpetrator. Range: one to ten years. -/
def care : Penalty Case :=
  { article := "čl. 207e st. 1"
    scope := fun s => 180 ≤ s.age ∧ s.age < 216 ∧ s.entrusted
    min := 12, max := 120 }

/-- Čl. 207e st. 2 (quoted above). Conditions: a child older than 15 whose immaturity, recklessness or helpless state is exploited. Range: that of st. 1. -/
def weakness : Penalty Case :=
  { article := "čl. 207e st. 2"
    scope := fun s => 180 < s.age ∧ s.age < 216 ∧ (s.immaturityUsed ∨ s.helplessnessUsed)
    min := 12, max := 120 }

/-- A teacher has intercourse with a pupil of 16 who refuses; no force is used. -/
def pupil : Case := { age := 198, noConsent := true, entrusted := true }

/-- A pupil of 16 who agrees: čl. 207e st. 1 only. -/
def agreeingPupil : Case := { age := 198, entrusted := true }

/-- A stranger and a child of 16 who refuses: čl. 200 st. 3 only. -/
def stranger : Case := { age := 198, noConsent := true }

/-- A stranger uses the immaturity of a child of 16 to be alone with them; the child refuses the intercourse. -/
def immature : Case := { age := 198, noConsent := true, immaturityUsed := true }

/-- A child of 16 who agrees out of recklessness: čl. 207e st. 2 only. -/
def reckless : Case := { age := 198, immaturityUsed := true }

/-- A teacher has intercourse with a pupil of 16 who refuses. There was no consent and the child is older than 15, so čl. 200 st. 3 allows 12 years. The pupil is entrusted to
the teacher and has turned 15, so čl. 207e st. 1 forbids more than ten. Neither paragraph is the special one: the first covers a stranger, the second a pupil who agrees. -/
theorem conflict : GenuineConflict rape.allows care.binds :=
  Penalty.genuine (s := pupil) (t := stranger) (u := agreeingPupil) 144
    (by simp [Norm.applies, Penalty.allows, rape, pupil]) (by simp [Norm.applies, Penalty.binds, care, pupil])
    (by simp [Penalty.Within, rape]) (by simp [Penalty.Within, care])
    (by simp [care, rape, stranger]) (by simp [care, rape, agreeingPupil])

/-- The same case the other way round: čl. 207e st. 1 allows two years, čl. 200 st. 3 no less than five (no ground for mitigation supposed). -/
theorem conflict_below_floor : GenuineConflict care.allows rape.binds :=
  Penalty.genuine (s := pupil) (t := agreeingPupil) (u := stranger) 24
    (by simp [Norm.applies, Penalty.allows, care, pupil]) (by simp [Norm.applies, Penalty.binds, rape, pupil])
    (by simp [Penalty.Within, care]) (by simp [Penalty.Within, rape])
    (by simp [care, rape, agreeingPupil]) (by simp [care, rape, stranger])

/-- A stranger exploits the immaturity of a child of 16, who refuses. Čl. 200 st. 3 allows 12 years, čl. 207e st. 2 no more than ten. -/
theorem conflict_weakness : GenuineConflict rape.allows weakness.binds :=
  Penalty.genuine (s := immature) (t := stranger) (u := reckless) 144
    (by simp [Norm.applies, Penalty.allows, rape, immature]) (by simp [Norm.applies, Penalty.binds, weakness, immature])
    (by simp [Penalty.Within, rape]) (by simp [Penalty.Within, weakness])
    (by simp [weakness, rape, stranger]) (by simp [weakness, rape, reckless])

/-! ## Controls: the readings not taken -/

theorem no_collision_if_two (s : Case) :
    ¬ Collide rape.allowsIfTwo care.bindsIfTwo s ∧ ¬ Collide rape.allowsIfTwo weakness.bindsIfTwo s :=
  ⟨Penalty.not_collide_if_two (by decide) s, Penalty.not_collide_if_two (by decide) s⟩

/-- A paragraph of čl. 207e read as covering only acts the child agreed to. -/
def onlyWithConsent (p : Penalty Case) : Penalty Case :=
  { p with exceptions := ⟨kz "čl. 200 st. 1", fun s => s.noConsent⟩ :: p.exceptions }

theorem not_genuine_if_only_with_consent (p : Penalty Case) : ¬ GenuineConflict rape.allows (onlyWithConsent p).binds := by
  intro ⟨_, ⟨hr, hp, _⟩, _⟩
  exact hp.2 _ (List.Mem.head _) hr.1.1

/-- Čl. 207e st. 1 if an entrusted child could never decide 'svojom voljom' (čl. 200 st. 5). -/
def careWithoutConsent : Penalty Case := { care with scope := fun s => 180 < s.age ∧ care.scope s ∧ s.noConsent }

/-- On that reading čl. 207e st. 1 is the special rule and its milder range prevails. The 15th birthday itself, which čl. 200 st. 3 does not reach, is left out. -/
theorem settled_if_care_excludes_consent : Settled careWithoutConsent.binds rape.allows :=
  Penalty.settled (t := stranger) (fun _ h => ⟨h.2.2, Or.inl ⟨h.1, h.2.1.2.1⟩⟩) (by simp [careWithoutConsent, care, rape, stranger])

/-- The alternative 'stanje nemoći' of čl. 207e st. 2 alone, where the child was not 'sposobno donijeti i izraziti takvu odluku' (čl. 200 st. 5). -/
def helplessWithoutConsent : Penalty Case :=
  { weakness with scope := fun s => 180 < s.age ∧ s.age < 216 ∧ s.helplessnessUsed ∧ s.noConsent }

/-- Taken alone, that alternative is the special rule and prevails. -/
theorem settled_if_helpless_cannot_refuse : Settled helplessWithoutConsent.binds rape.allows :=
  Penalty.settled (t := stranger) (fun _ h => ⟨h.2.2.2, Or.inl ⟨h.1, h.2.1⟩⟩) (by simp [helplessWithoutConsent, rape, stranger])

end BihLaw.Findings.Bih3626
