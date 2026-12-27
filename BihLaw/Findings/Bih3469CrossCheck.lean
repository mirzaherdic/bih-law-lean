import BihLaw.Defeasible

/-!
# BIH-3469: cross-check (MH-2571)

Second formalization, written from the claim and the articles in `corpus/` without the first one. Civil servants and employees
(namještenici) of the ministries and municipal bodies of Unsko-sanski kanton: broadly by the last census (Zakon o državnoj službi
čl. 4 st. 1) or by the census of 1991 until Annex 7 is fully implemented (Constitution of the canton čl. IV.5, VI.3).

Conduct: the national composition of the body's civil servants and employees, who are its staff. The censuses are part of the
situation, for the territory the body serves; the witness's figures are illustrative and no census result is asserted.
-/

namespace BihLaw.Findings.Bih3469CrossCheck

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
  | ministry
  | municipalAdministration
  | otherBody
  deriving DecidableEq

structure Situation where
  /-- A body of state service of Unsko-sanski kanton or of a municipality in it. -/
  body : Body
  /-- A special law of the canton provides otherwise for a body čl. 93 names. -/
  specialLawOtherwise : Bool
  census1991 : Groups
  lastCensus : Groups

def constitutionSource : Source := {
    jurisdiction := .canton "Unsko-sanski"
    rank := .constitution
    act := "Ustav Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04"
    article := "čl. IV.5 st. 1, 2; čl. VI.3 st. 1, 2" }

def lawSource : Source := {
    jurisdiction := .canton "Unsko-sanski"
    rank := .law
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25"
    article := "čl. 4 st. 1; čl. 93" }

/-- 'do potpune provedbe Aneksa 7.': no text read names a body or a test that would establish it. -/
def annex7 : OpenTerm Situation where
  term := "do potpune provedbe Aneksa 7."
  source := constitutionSource
  decidedBy := "not named in the texts; the bodies that apply the constitution, in the end the Constitutional Court of the Federation"
  why := "whether Annex 7 (return of refugees and displaced persons) is fully implemented is a judgment on its results"

/-- 'okvirno odražava': how near is near enough is not said. A term on a composition in a situation. -/
def broadly : OpenTerm (Situation × Groups) where
  term := "okvirno odražava"
  source := lawSource
  decidedBy := "the Government of the canton or the other competent body that supervises representation (čl. 4 st. 2)"
  why := "the law gives no margin for 'okvirno'"

/-- USK Zakon o državnoj službi čl. 4 st. 1: 'Struktura državnih službenika i namještenika u organima državne službe okvirno odražava
nacionalnu strukturu stanovništva prema posljednjem popisu stanovništva.' Čl. 1: the administrative bodies of the canton, so its
ministries; čl. 93: also the municipal administrations, 'ako posebnim zakonom nije drugačije propisano' (the exception).
In force 16. 8. 2017 (čl. 99). -/
def law : Norm Situation Groups where
  source := lawSource
  enacted := 20170816
  scope s := s.body = .ministry ∨ s.body = .municipalAdministration
  exceptions := [{ source := lawSource, holds := fun s => s.body = .municipalAdministration ∧ s.specialLawOtherwise = true }]
  deontic := .duty fun s c => 0 < c.total ∧ broadly.Holds (s, c)

/-- USK Constitution čl. IV.5: 'proporcionalno zastupljeni u ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je
sa popisom stanovništva iz 1991. godine, do potpune provedbe Aneksa 7.'; čl. VI.3: 'proporcionalno zastupljeni u općinskim organima
vlasti. Takva zastupljenost će odražavati popis stanovništva iz 1991. godine, do potpune provedbe Aneksa 7.' `k` is the margin, in
points, that 'proporcionalno' leaves. -/
def constitution (k : Nat) : Norm Situation Groups where
  source := constitutionSource
  enacted := 19950527
  scope s := (s.body = .ministry ∨ s.body = .municipalAdministration) ∧ ¬ annex7.Holds s
  deontic := .duty fun s c => 0 < c.total ∧ Follows k s.census1991 c

/-- A body with one group at 21 in a hundred in 1991 and 3 in a hundred in the last census (illustrative). -/
def case (b : Body) : Situation where
  body := b
  specialLawOtherwise := false
  census1991 := ⟨70, 3, 21, 6⟩
  lastCensus := ⟨90, 2, 3, 5⟩

def witness : Situation := case .ministry

theorem clash (b : Body) (j k : Nat) (h : j + k < 18) (c : Groups) (h0 : 0 < c.total)
    (h1 : Follows j (case b).lastCensus c) (h2 : Follows k (case b).census1991 c) : False := by
  have a := h1.2.2.1.1
  have b' := h2.2.2.1.2
  have e1 : Groups.total (case b).lastCensus = 100 := rfl
  have e2 : Groups.total (case b).census1991 = 100 := rfl
  have e3 : (case b).lastCensus.serbs = 3 := rfl
  have e4 : (case b).census1991.serbs = 21 := rfl
  rw [e1, e3] at a
  rw [e2, e4] at b'
  have hm : (j + k + 1) * c.total ≤ 18 * c.total := Nat.mul_le_mul_right _ h
  have a1 : j * (c.total * 100) = 100 * (j * c.total) := by rw [← Nat.mul_assoc, Nat.mul_comm]
  have b1 : k * (c.total * 100) = 100 * (k * c.total) := by rw [← Nat.mul_assoc, Nat.mul_comm]
  rw [a1] at a
  rw [b1] at b'
  rw [Nat.add_mul, Nat.add_mul] at hm
  omega

/-- For a ministry and for a municipal administration alike, whatever margin `j` the supervising body gives 'okvirno', as long as it
and the constitution's margin `k` stay under the difference between the censuses. -/
theorem conflict_for_margins (b : Body) (hb : b = .ministry ∨ b = .municipalAdministration) (j k : Nat) (h : j + k < 18)
    (ha : ¬ annex7.Holds (case b)) (hj : ∀ c, broadly.Holds (case b, c) → Follows j (case b).lastCensus c) :
    GenuineConflict law (constitution k) := by
  refine ⟨case b, ⟨⟨hb, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hb, ha⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [law, lawSource, constitution, constitutionSource]) (fun h => h) (fun h => h)⟩
  · intro e he hh
    cases he with
    | head => exact absurd hh.2 (by simp [case])
    | tail _ h => cases h
  · intro c ⟨hc, hd⟩
    exact clash b j k h c hc.1 (hj c hc.2) hd.2

/-- A ministry cannot have a group at broadly 3 in a hundred, understood as at most ten points off, and at 21 in a hundred within
one point. The law stands below the canton's constitution: *lex superior* names the norm to apply and settles nothing. -/
theorem conflict (ha : ¬ annex7.Holds witness)
    (hj : ∀ c, broadly.Holds (witness, c) → Follows 10 witness.lastCensus c) :
    GenuineConflict law (constitution 1) :=
  conflict_for_margins .ministry (Or.inl rfl) 10 1 (by decide) ha hj

/-- Control: once Annex 7 is fully implemented nothing collides. -/
theorem no_collision_after_annex7 (k : Nat) (s : Situation) (h : annex7.Holds s) : ¬ Collide law (constitution k) s :=
  fun hc => hc.2.1.1.2 h

/-- Control: if 'okvirno' were wide enough to take in the structure of 1991, nothing would collide. -/
theorem no_collision_if_broad_enough (h : broadly.Holds (witness, witness.census1991)) :
    ¬ Collide law (constitution 1) witness := by
  intro hc
  exact hc.2.2 witness.census1991 ⟨⟨by decide, h⟩, by decide, by unfold Follows ShareWithin; decide⟩

end BihLaw.Findings.Bih3469CrossCheck
