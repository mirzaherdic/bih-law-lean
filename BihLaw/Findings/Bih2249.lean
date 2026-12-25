import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2249 (rejected): a guardian keeps an entrusted thing of small value: st. 4 of čl. 290 alone applies

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1613.

The law, čl. 290: 'Ko s ciljem da sebi ili drugom pribavi imovinsku korist protupravno zadrži tuđu pokretninu koja mu je povjerena, kaznit će se
novčanom kaznom ili kaznom zatvora do jedne godine.' (st. 1). 'Staratelj koji učini krivično djelo iz stava 1. ovog člana, kaznit će se novčanom
kaznom ili kaznom zatvora do tri godine.' (st. 2). 'Ako je utajena stvar male vrijednosti, a učinitelj je postupao s ciljem pribavljanja imovinske
koristi takve vrijednosti, kaznit će se novčanom kaznom ili kaznom zatvora do šest mjeseci.' (st. 4). 'Učinitelj krivičnog djela iz st. 1., 4. i 5.
ovog člana koji utajenu stvar vrati …' (st. 6).

Why the finding is rejected.
* St. 2 reaches the guardian who commits 'krivično djelo iz stava 1'. Keeping a thing of small value is not that offence but the one of st. 4. St. 6 lists the
  offences 'iz st. 1., 4. i 5.' side by side, and čl. 286 st. 3 those of theft 'iz st. 1. i 2.'; were the small case also an offence of st. 1, naming it would add nothing.
* The law on theft shows what a reference to st. 1 means. Čl. 287 st. 1 and 2 punish aggravated theft where it is a 'krađa (član 286. stav 1.)', and st. 3
  has a band of its own for a small theft ('krađu (član 286. stav 2.)') in the same circumstances. A reference to st. 1 leaves the small case out; where the law
  wants the aggravating circumstance to count there too, it says so. In čl. 290 it does not.
* So the case of st. 4 is an exception of st. 1 and with it of st. 2: the guardian is punished under st. 4, and the guardianship counts within that band (čl. 49 st. 1).
* The other readings: if the graver paragraph took the case instead, st. 4 would not apply and again nothing would collide (`no_collision_if_graver_absorbs`). Only if
  both paragraphs applied at once would there be a conflict (`conflict_if_both_apply`); nothing in the article says that.
-/

namespace BihLaw.Findings.Bih2249

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum (čl. 43 st. 1) to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- A person unlawfully keeps another's movable thing. A thing of large value or special significance (st. 3) is left out. -/
structure Case where
  /-- The thing was entrusted to the person (st. 1). -/
  entrusted : Bool
  /-- The aim is a property gain for the person or another (st. 1). -/
  aimOfGain : Bool
  /-- The person is a guardian (st. 2). -/
  guardian : Bool
  /-- The thing is of small value (st. 4). -/
  smallValue : Bool
  /-- The aim was a gain of small value (st. 4). -/
  aimSmall : Bool
  deriving Repr

/-- What st. 1 describes, whatever the value. -/
def Embezzles (s : Case) : Prop := s.entrusted = true ∧ s.aimOfGain = true

/-- What st. 4 describes. -/
def SmallCase (s : Case) : Prop := Embezzles s ∧ s.smallValue = true ∧ s.aimSmall = true

/-- St. 2, quoted above, for 'krivično djelo iz stava 1': the case of st. 4 is an exception. The court may impose any punishment of the band. -/
def guardianBand : Norm Case Punishment :=
  { source := kzSource "čl. 290 st. 1, 2"
    scope := fun s => Embezzles s ∧ s.guardian = true
    exceptions := [{ source := kzSource "čl. 290 st. 4", holds := SmallCase }]
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- St. 4, quoted above. The court must stay within the band. -/
def smallBand : Norm Case Punishment :=
  { source := kzSource "čl. 290 st. 4"
    scope := SmallCase
    deontic := .duty fun _ p => fineOrPrisonTo 6 p }

/-- Wherever st. 4 applies, st. 2 does not: no situation has a genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict guardianBand smallBand := by
  intro ⟨_, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

/-- A guardian who keeps a ward's thing of small value, wanting no more. -/
def witness : Case := { entrusted := true, aimOfGain := true, guardian := true, smallValue := true, aimSmall := true }

/-- The guardian is not left unpunished: st. 4 applies. St. 2 does not. -/
theorem only_small_band : smallBand.applies witness ∧ ¬ guardianBand.applies witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl, rfl⟩,
    Norm.not_applies_of_defeated ⟨_, List.mem_singleton.2 rfl, ⟨⟨rfl, rfl⟩, rfl, rfl⟩⟩⟩

/-- St. 2 still has its own cases: a guardian who keeps a thing not of small value. -/
theorem guardian_band_applies : guardianBand.applies { witness with smallValue := false, aimSmall := false } := by
  refine ⟨⟨⟨rfl, rfl⟩, rfl⟩, ?_⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h.2.1

/-! ## The readings not taken -/

/-- St. 2 without the exception: every guardian who does what st. 1 describes. -/
def guardianBandWide : Norm Case Punishment := { guardianBand with exceptions := [] }

/-- St. 4 if the graver paragraph took the guardian's case from it. -/
def smallBandYielding : Norm Case Punishment :=
  { smallBand with exceptions := [{ source := kzSource "čl. 290 st. 2", holds := fun s => Embezzles s ∧ s.guardian = true }] }

theorem no_collision_if_graver_absorbs (s : Case) : ¬ Collide guardianBandWide smallBandYielding s := by
  intro h
  exact not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h.1.1⟩ h

/-- Only if both paragraphs applied at once would one year of prison be allowed by st. 2 and forbidden by st. 4. -/
theorem conflict_if_both_apply : GenuineConflict guardianBandWide smallBand :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl, rfl⟩,
      .prison 12, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with smallValue := false }) ⟨⟨rfl, rfl⟩, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := { witness with guardian := false }) ⟨⟨rfl, rfl⟩, rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2249
