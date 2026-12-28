import BihLaw.Temporal

/-!
# BIH-3249, cross-check (MH-2775): a police collective agreement extended after its term

Written from the articles, before the first module was opened.

* Kolektivni ugovor za policijske službenike u MUP SBK (7/25) čl. 74 st. 1: 'Ovaj ugovor se zaključuje na period od 1 (jedne) godine.' St. 2: 'Ukoliko se ovaj
  Ugovor ne produži do njegovog isteka, primjenjivat će se još 90 dana.' Čl. 80: '… a primjenjivat će se od 01. 05. 2025.godine.'
* Sporazum o produženju (8/26, signed 14 July 2026) čl. 1: 'produžava se važenje Kolektivnog ugovora … na period od 1. augusta 2026. godine do 31. jula 2026.
  godine.'
* FBiH Zakon o radu čl. 140 st. 2: 'Kolektivni ugovor može se zaključiti na određeno vrijeme, koje ne može biti duže od tri godine.' St. 3: 'Kolektivni ugovor
  prestaje da važi istekom roka iz stava 2. ovog član, a primjenjivaće se najduže 90 dana nakon isteka roka na koji je zaključen.' St. 4: 'Kolektivni ugovor iz
  stava 2. ovog člana može se produžiti sporazumom strana koje su ga zaključile najkasnije 30 dana prije isteka važenja tog ugovora.'

**The labour law governs.** SBK police officials law čl. 97: 'Zakon o radu Federacije Bosne i Hercegovine … te kolektivni ugovori … primjenjuju se na policijske
službenike … ako nije drugačije određeno ovim zakonom.' That law says nothing on the term of a collective agreement.

**When the year began** is not written in čl. 74. Čl. 80 points to 1 May 2025; the other days that can be meant are the signature (14 May), the number and date (15
May) and the publication (30 May 2025). `conflict_whatever_start` proves the collision for every start up to 30 May 2025.

No priority rule needs the dates of the two acts: their ranks differ.

**The year 2026 at the end of the period** is a misprint: the period would end before it begins. The Croatian edition of the same issue has 31 July 2027
(the act's `meta.json`). `no_collision_as_printed` is the literal reading.

**A new agreement?** Čl. 140 does not forbid the parties to conclude a new agreement with the old content after the term. Čl. 1 does not say that: it extends the
validity ('produžava se važenje') of the agreement of 2025. If it were read as a new agreement nothing would collide (`no_collision_if_new_agreement`). An inference
from its words; the text of st. 4 would otherwise be without effect, since every late extension could be called a new agreement.

**After the comparison** (added once the first module was read; no norm or proof changed). The first module has this question as an open term and as a hypothesis of its
theorem, which is the more exact: `conflict` here has the answer built in. The FBiH law on obligations čl. 106 (a void contract that meets the conditions of
another one holds as that other one, if this agrees with the parties' aim) speaks for the other answer, so the finding stays a candidate.
-/

namespace BihLaw.Findings.Bih3249CrossCheck

/-- An agreement that extends another: the day it was signed. -/
structure Extension where
  signed : Date

/-- A day on which an employer decides whether a fixed-term collective agreement is to be applied to its employees. -/
structure Situation where
  /-- it is the police agreement of 7/25, and the employee a police official of the Ministry -/
  sbkPolice : Bool
  /-- concluded for a fixed term (čl. 140 st. 2) -/
  fixedTerm : Bool
  /-- the last day of the term for which it was concluded -/
  termEnds : Date
  /-- the agreement of its parties that extends it, if any -/
  extension : Option Extension
  /-- the day in question -/
  day : Date

/-- Whether the employer applies the collective agreement on that day. -/
inductive Conduct where
  | applies | doesNotApply
  deriving DecidableEq

def extensionSource : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .bylaw
  act := "Sporazum o produženju važenja Kolektivnog ugovora za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona"
  gazette := "Službene novine Srednjobosanskog kantona 8/26"
  article := "čl. 1"

def labourSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o radu"
  gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
  article := article

def signedOn : Date := ⟨2026, 7, 14⟩

/-- Čl. 1 of the extension with the last day `last`: the police agreement, extended by the agreement signed on 14 July 2026, is in force, and so applied (čl. 75 of
7/25: 'obavezan za strane koje su ga potpisale'), from 1 August 2026 to `last`. -/
def extendedUntil (last : Date) : Norm Situation Conduct where
  source := extensionSource
  scope s := s.sbkPolice = true ∧ s.fixedTerm = true ∧ (∃ e, s.extension = some e ∧ e.signed = signedOn) ∧
    (⟨2026, 8, 1⟩ : Date) ≤ s.day ∧ s.day ≤ last
  deontic := .duty fun _ c => c = .applies

/-- The extension with the misprint corrected. -/
def extension : Norm Situation Conduct := extendedUntil ⟨2027, 7, 31⟩

/-- Čl. 140 st. 4: the extension was agreed 'najkasnije 30 dana prije isteka važenja tog ugovora'. -/
def Timely (s : Situation) : Prop := ∃ e, s.extension = some e ∧ e.signed.addDays 30 ≤ s.termEnds

/-- Čl. 140 st. 3: a collective agreement for a fixed term is applied 'najduže 90 dana nakon isteka roka na koji je zaključen'; so not on a later day. Exception of
st. 4: it was extended in time. -/
def cap : Norm Situation Conduct where
  source := labourSource "čl. 140 st. 3"
  scope s := s.fixedTerm = true ∧ s.termEnds.addDays 90 < s.day
  exceptions := [{ source := labourSource "čl. 140 st. 4", holds := Timely }]
  deontic := .duty fun _ c => c = .doesNotApply

/-- 1 October 2026, for a term that began on `start`. -/
def october (start : Date) : Situation :=
  { sbkPolice := true, fixedTerm := true, termEnds := start.addDays 364, extension := some ⟨signedOn⟩, day := ⟨2026, 10, 1⟩ }

/-- The days from which the year may be counted: application, signature, date of the agreement, publication. -/
def starts : List Date := [⟨2025, 5, 1⟩, ⟨2025, 5, 14⟩, ⟨2025, 5, 15⟩, ⟨2025, 5, 30⟩]

theorem unsettled (last : Date) : ¬ Settled (extendedUntil last) cap ∧ ¬ Settled cap (extendedUntil last) :=
  unsettled_of_rank_ne (by simp [extendedUntil, cap, extensionSource, labourSource]) (fun h => h) (fun h => h)

theorem clash (last : Date) (s : Situation) : Deontic.Clash (extendedUntil last).deontic cap.deontic s := by
  intro c h
  have h1 : c = .applies := h.1
  have h2 : c = .doesNotApply := h.2
  rw [h1] at h2
  cases h2

theorem all_late : ∀ d ∈ starts, (d.addDays 364).addDays 90 < (⟨2026, 10, 1⟩ : Date) ∧ ¬ signedOn.addDays 30 ≤ d.addDays 364 := by
  decide +kernel

theorem after_start : (⟨2026, 8, 1⟩ : Date) ≤ ⟨2026, 10, 1⟩ := by decide +kernel

theorem in_period : (⟨2026, 10, 1⟩ : Date) ≤ ⟨2027, 7, 31⟩ := by decide +kernel

attribute [local irreducible] Date.addDays in
/-- Whatever day of `starts` the year is counted from, on 1 October 2026 the 90 days are over, the extension was not made in time, and čl. 1 has the agreement
applied. -/
theorem conflict_whatever_start : ∀ d ∈ starts, GenuineConflictAt extension cap (october d) := by
  intro d hd
  have hdates := all_late d hd
  refine ⟨⟨⟨⟨rfl, rfl, ⟨_, rfl, rfl⟩, after_start, in_period⟩, ?_⟩, ⟨⟨rfl, hdates.1⟩, ?_⟩, clash _ _⟩, unsettled _⟩
  · intro e he
    cases he
  · intro e he
    simp only [cap, List.mem_singleton] at he
    subst he
    rintro ⟨x, hx, ht⟩
    cases hx
    exact hdates.2 ht

/-- **The conflict.** The witness: 1 October 2026. The agreement was concluded for one year and applied from 1 May 2025, so its term ended on 30 April 2026 and the 90
days on 29 July 2026. The extension was signed on 14 July 2026, after the term. It has the agreement applied on that day; čl. 140 st. 3 does not let it be applied,
and st. 4 does not help, for the extension was not made 30 days before the term ended. -/
theorem conflict : GenuineConflict extension cap :=
  ⟨october ⟨2025, 5, 1⟩, conflict_whatever_start _ (by decide)⟩

/-- The dates of the witness: end of the term and last of the 90 days. -/
theorem dates : (⟨2025, 5, 1⟩ : Date).addDays 364 = ⟨2026, 4, 30⟩ ∧ (⟨2026, 4, 30⟩ : Date).addDays 90 = ⟨2026, 7, 29⟩ := by
  decide +kernel

/-- Control: an extension made in time collides with nothing. -/
theorem no_collision_if_timely (last : Date) (s : Situation) (h : Timely s) : ¬ Collide (extendedUntil last) cap s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Control: with the year as printed (31 July 2026) the period has no day, and nothing collides. -/
theorem no_collision_as_printed (s : Situation) : ¬ Collide (extendedUntil ⟨2026, 7, 31⟩) cap s := by
  intro h
  have h1 := h.1.1.2.2.2.1
  have h2 := h.1.1.2.2.2.2
  exact absurd (Nat.le_trans h1 h2) (by decide)

/-- Čl. 140 st. 3 if the agreement of 14 July 2026 were a new collective agreement with the old content, whose own term runs. -/
def capNewAgreement : Norm Situation Conduct :=
  { cap with exceptions := cap.exceptions ++
      [{ source := labourSource "čl. 140 st. 1, 2", holds := fun s => ∃ e, s.extension = some e }] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_new_agreement (s : Situation) : ¬ Collide extension capNewAgreement s := by
  intro h
  obtain ⟨e, he, _⟩ := h.1.1.2.2.1
  exact h.2.1.2 _ (List.mem_append_right _ (List.mem_singleton.2 rfl)) ⟨e, he⟩

end BihLaw.Findings.Bih3249CrossCheck
