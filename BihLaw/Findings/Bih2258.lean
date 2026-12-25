import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2258: a go-between in the bribery of an official: one to ten years (čl. 380 st. 1) vs six months to five years (čl. 381 st. 1); for a due act six months to five years (čl. 380 st. 2) vs a fine or up to three years (čl. 381 st. 2)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1621.

The law: 'Službena ili odgovorna osoba u Federaciji … koja zahtijeva ili primi dar ili kakvu drugu korist … ili koja primi obećanje dara …, da u okviru svoje funkcije učini što
ne bi smjela učiniti ili da ne učini što bi morala učiniti ili ko posreduje pri ovakvom podmićivanju službene ili odgovorne osobe, kaznit će se kaznom zatvora od jedne do deset
godina.' (čl. 380 st. 1); for an act the official had to do anyway, with the same clause on the go-between, six months to five years (st. 2). 'Ko službenoj ili odgovornoj osobi u
Federaciji … učini ili obeća dar ili kakvu drugu korist, da u okviru svoje funkcije učini što ne bi smjela učiniti …, ili ko posreduje pri ovakvom podmićivanju službene ili
odgovorne osobe, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' (čl. 381 st. 1); for a due act a fine or prison up to three years (st. 2).

Modelling choices.
* 'Pri ovakvom podmićivanju' is read as: in a bribery such as the paragraph describes, that is one where the official demands or takes (čl. 380), or one where somebody gives or
  promises (čl. 381). A bribe that changes hands is both. The conditions cross: a demand that is refused, and an offer that is refused.
* Is the go-between of čl. 380 only the one on the official's side, and that of čl. 381 the one on the giver's? The words are the same in both, 'podmićivanju službene ili
  odgovorne osobe'; čl. 382b, which means the side, says 'pasivnom' and 'aktivnom'. Even so, one who works for both sides would stand in both articles:
  `conflict_if_by_side`. Only if each go-between had to be put on one side alone would nothing collide: `no_collision_if_one_side`.
* One offence described twice (`docs/method/conflicts.md`, "Two penalty bands for one act"): the same go-between, the same act, the same bribe, the same harm to the office.
  Were they two, nothing would collide: `no_collision_if_two`.
* Čl. 382b st. 1 to 4 has its own go-betweens for bodies financed from public funds at the level of the Federation; it is written as an exception, and the witness is about
  a municipal official.
* The release of a giver who reports (čl. 381 st. 3) speaks of one who 'je dao mito'; it is not modelled.
* Conduct: the punishment for the act, a fine or months of prison. A band is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay
  within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo').
  As two duties only, overlapping bands would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
-/

namespace BihLaw.Findings.Bih2258

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum of 30 days (one month here) to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

/-- For whom the go-between works. -/
inductive Side where
  | official
  | giver
  | both

/-- A person mediates in the bribery of an official or responsible person. -/
structure Case where
  mediates : Bool
  /-- The official demands or takes a gift, benefit or promise (čl. 380). -/
  officialTakes : Bool
  /-- Somebody gives or promises the official a gift or benefit (čl. 381). -/
  giverGives : Bool
  /-- The act bought is one the official may not do, or an omission of a due one (st. 1); otherwise a due act (st. 2). -/
  forbiddenAct : Bool
  /-- The official serves in a body financed from public funds at the level of the Federation (čl. 382b). -/
  federalBody : Bool
  side : Side
  /-- The court finds particularly mitigating circumstances (čl. 50). -/
  mitigated : Bool

/-- Čl. 382b st. 1 to 4: 'ko posreduje u takvom pasivnom / aktivnom podmićivanju', the special rule for those bodies. -/
def special382b : Exception Case :=
  { source := kzSource "čl. 382b st. 1, 2, 3, 4", holds := fun s => s.federalBody = true }

/-- Čl. 380 st. 1, the go-between: the court may impose one to ten years. -/
def taking1 : Norm Case Punishment :=
  { source := kzSource "čl. 380 st. 1"
    scope := fun s => s.mediates = true ∧ s.officialTakes = true ∧ s.forbiddenAct = true
    exceptions := [special382b]
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- Čl. 381 st. 1, the go-between: the court must stay within six months to five years (with mitigation from 30 days, čl. 51 st. 1 tač. e). -/
def giving1 : Norm Case Punishment :=
  { source := kzSource "čl. 381 st. 1"
    scope := fun s => s.mediates = true ∧ s.giverGives = true ∧ s.forbiddenAct = true
    exceptions := [special382b]
    deontic := .duty fun s p => prisonFromTo (if s.mitigated then 1 else 6) 60 p }

/-- Witness: a person carries a citizen's money to a municipal official, who takes it for an unlawful permit. The go-between arranged it with both. -/
def witness : Case :=
  { mediates := true, officialTakes := true, giverGives := true, forbiddenAct := true, federalBody := false, side := .both, mitigated := false }

/-- The official demands money through the go-between and the citizen refuses: čl. 380 only. -/
def refusedDemand : Case := { witness with giverGives := false }

/-- The citizen offers money through the go-between and the official refuses: čl. 381 only. -/
def refusedOffer : Case := { witness with officialTakes := false }

theorem not_special {s : Case} (h : s.federalBody = false) : ∀ e ∈ [special382b], ¬ e.holds s := by
  intro e he hs
  cases List.mem_singleton.1 he
  exact Bool.noConfusion (h.symm.trans hs)

/-- The witness in words: the go-between carries the citizen's money to the municipal official, who takes it and issues an unlawful permit. The official took and the citizen
gave, so the go-between mediated in the bribery of čl. 380 st. 1 and in that of čl. 381 st. 1. Eight years are allowed by the first and above the ceiling of the second.
One act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict taking1 giving1 :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl⟩, not_special rfl⟩, ⟨⟨rfl, rfl, rfl⟩, not_special rfl⟩,
      .prison 96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := refusedDemand) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := refusedOffer) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## A due act (st. 2 of both articles) -/

/-- Čl. 380 st. 2, the go-between: six months to five years. -/
def taking2 : Norm Case Punishment :=
  { source := kzSource "čl. 380 st. 2"
    scope := fun s => s.mediates = true ∧ s.officialTakes = true ∧ s.forbiddenAct = false
    exceptions := [special382b]
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 381 st. 2, the go-between: a fine or prison up to three years. -/
def giving2 : Norm Case Punishment :=
  { source := kzSource "čl. 381 st. 2"
    scope := fun s => s.mediates = true ∧ s.giverGives = true ∧ s.forbiddenAct = false
    exceptions := [special382b]
    deontic := .duty fun _ p => fineOrPrisonTo 36 p }

/-- The same go-between when the permit was due: four years are allowed by čl. 380 st. 2 and above the ceiling of čl. 381 st. 2. -/
theorem conflict_due_act : GenuineConflict taking2 giving2 :=
  ⟨{ witness with forbiddenAct := false },
    ⟨⟨⟨rfl, rfl, rfl⟩, not_special rfl⟩, ⟨⟨rfl, rfl, rfl⟩, not_special rfl⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { refusedDemand with forbiddenAct := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := { refusedOffer with forbiddenAct := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The go-between judged by the side they work for -/

/-- Čl. 380 st. 1 if it reached only a go-between who works for the official (also for both). -/
def taking1BySide : Norm Case Punishment :=
  { taking1 with scope := fun s => taking1.scope s ∧ s.side ≠ .giver }

/-- Čl. 381 st. 1 if it reached only a go-between who works for the giver (also for both). -/
def giving1BySide : Norm Case Punishment :=
  { giving1 with scope := fun s => giving1.scope s ∧ s.side ≠ .official }

/-- Whoever works for both sides is still in both articles. -/
theorem conflict_if_by_side : GenuineConflict taking1BySide giving1BySide :=
  ⟨witness,
    ⟨⟨⟨⟨rfl, rfl, rfl⟩, fun h => Side.noConfusion h⟩, not_special rfl⟩, ⟨⟨⟨rfl, rfl, rfl⟩, fun h => Side.noConfusion h⟩, not_special rfl⟩,
      .prison 96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := refusedDemand) ⟨⟨rfl, rfl, rfl⟩, fun h => Side.noConfusion h⟩ (fun h => Bool.noConfusion h.1.2.1))
      (not_moreSpecific_of (t := refusedOffer) ⟨⟨rfl, rfl, rfl⟩, fun h => Side.noConfusion h⟩ (fun h => Bool.noConfusion h.1.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A go-between who works for one side only would be in one article only. -/
theorem no_collision_if_one_side (s : Case) (h : s.side ≠ .both) : ¬ Collide taking1BySide giving1BySide s := by
  intro hc
  have ha := hc.1.1.2
  have hb := hc.2.1.1.2
  cases hs : s.side with
  | official => exact hb hs
  | giver => exact ha hs
  | both => exact h hs

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The first band, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := taking1.source
    scope := taking1.scope
    exceptions := taking1.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 12 120 f.punishment }

/-- The second band, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := giving1.source
    scope := giving1.scope
    exceptions := giving1.exceptions
    deontic := .duty fun s f => f.first = false → prisonFromTo (if s.mitigated then 1 else 6) 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2258
