import BihLaw.Findings.Bih2220

/-!
# BIH-2222: lewd act without consent on a child older than 15 whose weakness is used or who is in the perpetrator's care: one to five years (KZ čl. 208 st. 2) vs six months to five years (čl. 210d st. 3)

Krivični zakon Federacije Bosne i Hercegovine (KZ; 36/03 with the amending acts to 58/25 applied in corpus/). Formalized in MH-1616; ranges, mitigation and concurrence
as in `BihLaw.Findings.Bih2220`, consent as in `BihLaw.Findings.Bih2221`.

The law: 'Ko u slučajevima iz člana 203. (Silovanje) ovog zakona, kada nije učinjen ni pokušaj tog krivičnog djela, učini samo bludnu radnju …' (čl. 208 st. 1). 'Ko djelo
iz stava (1) ovog člana učini prema djetetu starijem od 15 godina ili ako djelo iz stava (1) ovog člana učini srodnik po krvi u pravoj liniji do bilo kojeg stepena, u
pobočnoj liniji zaključno s četvrtim stepenom, očuh, maćeha, usvojitelj, staratelj, nastavnik, vaspitač, ljekar, vjerski službenik ili druga osoba kojoj je dijete povjereno
radi učenja, vaspitanja, čuvanja, staranja ili njege, učinitelj će se kazniti kaznom zatvora od jedne godine do pet godina.' (st. 2). 'Ko pod uvjetima iz st. (1) i (2)
ovog člana izvrši bludnu radnju, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' (čl. 210d st. 3; st. 1 and 2 are quoted in `Bih2221`).

Modelling choices.
* 'U slučajevima iz člana 203.': no consent (st. 1) or force (st. 3).
* **The witness is a stranger who uses the child's immaturity**, not a teacher. Čl. 208 st. 2 has a second alternative for persons in charge of the child. Compared alone and
  for a child over 15 it is narrower than čl. 210d and prevails (`settled_teacher_if_alternative_alone`), so the teacher's case is open only when čl. 208 st. 2 is
  compared whole (`conflict_teacher`). The stranger's case is open on both ways of comparing (`conflict`, `conflict_alternatives`).
* **One offence**: both paragraphs punish the same lewd act on the same child; `no_collision_if_two` proves the other reading.
-/

namespace BihLaw.Findings.Bih2222

open Bih2220

/-- A lewd act, without an attempt of intercourse, on another person by a perpetrator who knew the victim's age and, where it was missing, that there was no consent. -/
structure Case where
  /-- The victim's age in months (15 years are 180, 18 years 216). -/
  age : Nat
  /-- No consent (čl. 203 st. 1, 7). -/
  noConsent : Bool := false
  /-- Forced, in the manner of čl. 203 st. 3. -/
  force : Bool := false
  /-- The perpetrator is one of the relatives or persons in charge of a child of čl. 208 st. 2. -/
  relativeOrInCharge : Bool := false
  /-- The child is entrusted to the perpetrator (čl. 210d st. 1). -/
  entrusted : Bool := false
  /-- The child's mental immaturity or recklessness is exploited (čl. 210d st. 2). -/
  immaturityUsed : Bool := false
  /-- The child's helpless state is exploited (čl. 210d st. 2). -/
  helplessnessUsed : Bool := false

/-- Čl. 208 st. 2 (quoted above). Conditions: a case of čl. 203, and a child older than 15 (under 18: čl. 2 st. 12) or a listed perpetrator. Range: one to five years. -/
def lewd : Penalty Case :=
  { article := "čl. 208 st. 2"
    scope := fun s => (s.noConsent ∨ s.force) ∧ ((180 < s.age ∧ s.age < 216) ∨ s.relativeOrInCharge)
    min := 12, max := 60 }

/-- Čl. 210d st. 3 (quoted above). Conditions: those of st. 1 (a child who has turned 15, entrusted to the perpetrator) or of st. 2 (a child older than 15 whose weakness is
exploited). Range: six months to five years. -/
def abuse : Penalty Case :=
  { article := "čl. 210d st. 3"
    scope := fun s => s.age < 216 ∧ ((180 ≤ s.age ∧ s.entrusted) ∨ (180 < s.age ∧ (s.immaturityUsed ∨ s.helplessnessUsed)))
    min := 6, max := 60 }

/-- A stranger uses the immaturity of a child of 16 and deceives them ('prijevare', čl. 203 st. 7) into a lewd act. -/
def deceived : Case := { age := 198, noConsent := true, immaturityUsed := true }

/-- A child of 16 who agrees out of recklessness: čl. 210d st. 3 only. -/
def reckless : Case := { age := 198, immaturityUsed := true }

/-- A stranger and a child of 16 who refuses: čl. 208 st. 2 only. -/
def stranger : Case := { age := 198, noConsent := true }

/-- A teacher and a pupil of 16 who refuses. -/
def pupil : Case := { age := 198, noConsent := true, relativeOrInCharge := true, entrusted := true }

/-- A stranger uses the immaturity of a child of 16 and deceives them into a lewd act. Čl. 210d st. 3 allows eight months. Deceit excludes consent (čl. 203 st. 7) and the
child is older than 15, so čl. 208 st. 2 forbids less than a year. Neither paragraph is the special one: the first covers a child who agrees out of recklessness, the
second a child who simply refuses. -/
theorem conflict : GenuineConflict abuse.allows lewd.binds :=
  Penalty.genuine (s := deceived) (t := reckless) (u := stranger) 8
    (by simp [Norm.applies, Penalty.allows, abuse, deceived]) (by simp [Norm.applies, Penalty.binds, lewd, deceived])
    (by simp [Penalty.Within, abuse]) (by simp [Penalty.Within, lewd])
    (by simp [abuse, lewd, reckless]) (by simp [abuse, lewd, stranger])

/-- Čl. 208 st. 2, its first alternative alone: a child older than 15. -/
def lewdOnChild : Penalty Case :=
  { lewd with scope := fun s => (s.noConsent ∨ s.force) ∧ 180 < s.age ∧ s.age < 216 }

/-- Čl. 210d st. 3 with st. 2, the exploited immaturity alone. -/
def abuseOfImmaturity : Penalty Case :=
  { abuse with scope := fun s => 180 < s.age ∧ s.age < 216 ∧ s.immaturityUsed }

/-- The same case with the alternatives of both paragraphs compared one by one: still open. -/
theorem conflict_alternatives : GenuineConflict abuseOfImmaturity.allows lewdOnChild.binds :=
  Penalty.genuine (s := deceived) (t := reckless) (u := stranger) 8
    (by simp [Norm.applies, Penalty.allows, abuseOfImmaturity, abuse, deceived])
    (by simp [Norm.applies, Penalty.binds, lewdOnChild, lewd, deceived])
    (by simp [Penalty.Within, abuseOfImmaturity, abuse]) (by simp [Penalty.Within, lewdOnChild, lewd])
    (by simp [abuseOfImmaturity, lewdOnChild, reckless]) (by simp [abuseOfImmaturity, lewdOnChild, stranger])

/-- The teacher's case, with both paragraphs compared whole. -/
theorem conflict_teacher : Collide abuse.allows lewd.binds pupil ∧ ¬ Settled abuse.allows lewd.binds ∧ ¬ Settled lewd.binds abuse.allows := by
  refine ⟨⟨by simp [Norm.applies, Penalty.allows, abuse, pupil], by simp [Norm.applies, Penalty.binds, lewd, pupil], 8, ?_, ?_⟩, ?_⟩
  · simp [Penalty.Within, abuse]
  · simp [Penalty.Within, lewd]
  · obtain ⟨_, _, h⟩ := conflict
    exact h

/-! ## Controls: the readings not taken -/

theorem no_collision_if_two (s : Case) : ¬ Collide abuse.allowsIfTwo lewd.bindsIfTwo s :=
  Penalty.not_collide_if_two (by decide) s

/-- Čl. 208 st. 2, its second alternative alone, for a child of 15 or more in the perpetrator's charge (a younger child falls under čl. 210c st. 7). -/
def lewdInCharge : Penalty Case :=
  { lewd with scope := fun s => (s.noConsent ∨ s.force) ∧ s.relativeOrInCharge ∧ s.entrusted ∧ 180 ≤ s.age ∧ s.age < 216 }

/-- So divided, čl. 208 st. 2 is the special rule for the teacher and its minimum of one year prevails. -/
theorem settled_teacher_if_alternative_alone : Settled lewdInCharge.binds abuse.allows :=
  Penalty.settled (t := reckless) (fun _ h => ⟨h.2.2.2.2, Or.inl ⟨h.2.2.2.1, h.2.2.1⟩⟩) (by simp [lewdInCharge, abuse, reckless])

/-- Čl. 210d st. 3 read as covering only acts the child agreed to. -/
def abuseWithConsent : Penalty Case :=
  { abuse with exceptions := [⟨kz "čl. 208 st. 1", fun s => s.noConsent ∨ s.force⟩] }

theorem not_genuine_if_only_with_consent : ¬ GenuineConflict abuseWithConsent.allows lewd.binds := by
  intro ⟨_, ⟨ha, hl, _⟩, _⟩
  exact ha.2 _ (List.Mem.head _) hl.1.1

end BihLaw.Findings.Bih2222
