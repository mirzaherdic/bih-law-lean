import BihLaw.Defeasible

/-!
# BIH-3468: cross-check (MH-2571)

Second formalization, written from the claim and the articles in `corpus/` without the first one. The staff of the Ministry of
Internal Affairs of Unsko-sanski kanton: by the last census (law, čl. 5) or by the census of 1991 until Annex 7 is fully implemented
(Constitution of the canton, čl. IV.5).

Conduct: the national composition of the whole staff of the Ministry, the Police Administration included ('kantonalna uprava u
sastavu Ministarstva', law čl. 3 st. 1). The two censuses are part of the situation; the figures of the witness are illustrative
and no census result is asserted.
-/

namespace BihLaw.Findings.Bih3468CrossCheck

/-- Persons by group: a census of the territory, or the staff of a body. -/
structure Groups where
  bosniaks : Nat
  croats : Nat
  serbs : Nat
  others : Nat

def Groups.total (g : Groups) : Nat := g.bosniaks + g.croats + g.serbs + g.others

/-- One group's share of the staff is within `k` posts in a hundred of its share of the population. -/
def ShareWithin (k staff staffTotal people peopleTotal : Nat) : Prop :=
  100 * (staff * peopleTotal) ≤ 100 * (people * staffTotal) + k * (staffTotal * peopleTotal) ∧
    100 * (people * staffTotal) ≤ 100 * (staff * peopleTotal) + k * (staffTotal * peopleTotal)

/-- The composition `c` follows the census `p`, with a margin of `k` points in a hundred for each group. -/
def Follows (k : Nat) (p c : Groups) : Prop :=
  ShareWithin k c.bosniaks c.total p.bosniaks p.total ∧ ShareWithin k c.croats c.total p.croats p.total ∧
    ShareWithin k c.serbs c.total p.serbs p.total ∧ ShareWithin k c.others c.total p.others p.total

inductive Body where
  | ministryOfInternalAffairs
  | otherMinistry
  | otherBody
  deriving DecidableEq

structure Situation where
  /-- A body of Unsko-sanski kanton. -/
  body : Body
  /-- Structure of the canton's population by the census of 1991. -/
  census1991 : Groups
  /-- The same by the last census in Bosnia and Herzegovina. -/
  lastCensus : Groups

def constitutionSource : Source := {
    jurisdiction := .canton "Unsko-sanski"
    rank := .constitution
    act := "Ustav Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04"
    article := "čl. IV.5 st. 1, 2" }

/-- 'do potpune provedbe Aneksa 7.': no text read names a body or a test that would establish it. -/
def annex7 : OpenTerm Situation where
  term := "do potpune provedbe Aneksa 7."
  source := constitutionSource
  decidedBy := "not named in the texts; the bodies that apply the constitution, in the end the Constitutional Court of the Federation"
  why := "whether Annex 7 (return of refugees and displaced persons) is fully implemented is a judgment on its results"

/-- USK Zakon o unutrašnjim poslovima čl. 5: 'Sastav zaposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu
stanovništva na teritoriji koju obuhvata Kanton, prema posljednjem popisu stanovništva u Bosni i Hercegovini.' Scope: the staff of
that Ministry, with its Police Administration. In force on the eighth day after 1. 9. 2016 (čl. 101). A staff exists. -/
def law (k : Nat) : Norm Situation Groups where
  source := {
    jurisdiction := .canton "Unsko-sanski"
    rank := .law
    act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24"
    article := "čl. 5; čl. 3 st. 1" }
  enacted := 20160909
  scope s := s.body = .ministryOfInternalAffairs
  deontic := .duty fun s c => 0 < c.total ∧ Follows k s.lastCensus c

/-- USK Constitution čl. IV.5: the canton 'će … osiguravati da konstitutivni narodi i pripadnici grupe ostalih budu proporcionalno
zastupljeni u ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine, do
potpune provedbe Aneksa 7.' Scope: every ministry, while Annex 7 is not fully implemented. Čl. V.B.5 e) on the police names no
census and takes no ministry out of this rule; čl. X.11 uses the results of 1991 too. -/
def constitution (k : Nat) : Norm Situation Groups where
  source := constitutionSource
  enacted := 19950527
  scope s := (s.body = .ministryOfInternalAffairs ∨ s.body = .otherMinistry) ∧ ¬ annex7.Holds s
  deontic := .duty fun s c => 0 < c.total ∧ Follows k s.census1991 c

/-- The Ministry, with one group at 21 in a hundred in 1991 and 3 in a hundred in the last census (illustrative). -/
def witness : Situation where
  body := .ministryOfInternalAffairs
  census1991 := ⟨70, 3, 21, 6⟩
  lastCensus := ⟨90, 2, 3, 5⟩

theorem clash (j k : Nat) (h : j + k < 18) (c : Groups) :
    ¬ ((0 < c.total ∧ Follows j witness.lastCensus c) ∧ (0 < c.total ∧ Follows k witness.census1991 c)) := by
  intro ⟨⟨h0, h1⟩, ⟨_, h2⟩⟩
  have a := h1.2.2.1.1
  have b := h2.2.2.1.2
  have e1 : Groups.total witness.lastCensus = 100 := rfl
  have e2 : Groups.total witness.census1991 = 100 := rfl
  have e3 : witness.lastCensus.serbs = 3 := rfl
  have e4 : witness.census1991.serbs = 21 := rfl
  rw [e1, e3] at a
  rw [e2, e4] at b
  have hm : (j + k + 1) * c.total ≤ 18 * c.total := Nat.mul_le_mul_right _ h
  have a' : j * (c.total * 100) = 100 * (j * c.total) := by
    rw [← Nat.mul_assoc, Nat.mul_comm]
  have b' : k * (c.total * 100) = 100 * (k * c.total) := by
    rw [← Nat.mul_assoc, Nat.mul_comm]
  rw [a'] at a
  rw [b'] at b
  rw [Nat.add_mul, Nat.add_mul] at hm
  omega

/-- With any margins that together stay under the difference between the censuses. -/
theorem conflict_for_margins (j k : Nat) (h : j + k < 18) (ha : ¬ annex7.Holds witness) :
    GenuineConflict (law j) (constitution k) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, ha⟩, clash j k h⟩,
    unsettled_of_rank_ne (by simp [law, constitution, constitutionSource]) (fun h => h) (fun h => h)⟩

/-- The Ministry's staff cannot have a group at about 3 in a hundred (last census) and at about 21 in a hundred (1991); here each
share may be off by one point. The law stands below the canton's constitution, so *lex superior* names the norm to apply and
settles nothing. -/
theorem conflict (ha : ¬ annex7.Holds witness) : GenuineConflict (law 1) (constitution 1) :=
  conflict_for_margins 1 1 (by decide) ha

theorem constitution_prevails (ha : ¬ annex7.Holds witness) : Prevails (constitution 1) (law 1) witness :=
  (superior_beats_posterior (a := constitution 1) (b := law 1) rfl (by simp [law, constitution, constitutionSource, Rank.Above, Rank.level]) (fun h => h)
    (fun h => h) (Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, ha⟩) (Norm.applies_of_no_exceptions rfl rfl)).2

/-- Control: once Annex 7 is fully implemented the constitution's rule on 1991 is over. -/
theorem no_collision_after_annex7 (j k : Nat) (s : Situation) (h : annex7.Holds s) :
    ¬ Collide (law j) (constitution k) s :=
  fun hc => hc.2.1.1.2 h

/-- Control: if 'u ministarstvima kantona' meant all ministries added together, the others could make up the difference: this
Ministry by the last census and an equally large rest together give 70, 3, 21, 6 in a hundred. The rule is on each ministry's
representation as read here; and other cantonal law orders the last census for those ministries too (Zakon o državnoj službi čl. 4). -/
theorem all_ministries_together :
    ∃ ministry rest : Groups, Follows 0 witness.lastCensus ministry ∧
      Follows 0 witness.census1991 ⟨ministry.bosniaks + rest.bosniaks, ministry.croats + rest.croats,
        ministry.serbs + rest.serbs, ministry.others + rest.others⟩ :=
  ⟨⟨90, 2, 3, 5⟩, ⟨50, 4, 39, 7⟩, by unfold Follows ShareWithin; decide, by unfold Follows ShareWithin; decide⟩

end BihLaw.Findings.Bih3468CrossCheck
