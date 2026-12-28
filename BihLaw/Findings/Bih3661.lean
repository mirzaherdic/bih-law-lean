import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3661: a go-between in the bribery of an arbitrator or official: one to ten years (čl. 374 st. 1) vs six months to five years (čl. 375 st. 1); for a due act six months to five years (čl. 374 st. 2) vs a fine or up to three years (čl. 375 st. 2)

Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; the consolidated text with 3/24 and 14/24 applied in corpus/). Formalized in MH-2646.

The law: 'Službeno ili odgovorno lice u institucijama Brčko distrikta … ili međunarodnog službenika ili arbitra ili sudiju porotnika, koje zahtijeva ili primi dar ili kakvu drugu korist … ili koja
primi obećanje dara …, da u okviru svoje funkcije izvrši što ne bi smjelo izvršiti … ili ko posreduje pri ovakvom podmićivanju službenog ili odgovornog lica, međunarodnog službenika ili
arbitra ili sudije porotnika, kaznit će se kaznom zatvora od jedne do deset godina.' (čl. 374 st. 1); for a due act six months to five years (st. 2). 'Ko službenom ili odgovornom licu … ili
arbitra ili sudiju porotnika učini ili obeća dar …, ili ko posreduje pri ovakvom podmićivanju službene ili odgovorne osobe, međunarodnog službenika ili arbitra ili sudije porotnika, kaznit će
se kaznom zatvora od šest mjeseci do pet godina.' (čl. 375 st. 1); for a due act a fine or prison up to three years (st. 2).

Modelling choices.
* Čl. 376b (inserted by 3/24) has its own go-betweens for service in any body financed 'u cijelosti ili djelimično … iz javnih sredstava na nivou Brčko distrikta': 'ko posreduje u takvom
  pasivnom podmićivanju' (st. 1, one to ten years and a fine; st. 2), 'aktivnom' (st. 3, six months to five years and a fine; st. 4). It takes nearly every official of the District, so it is
  written as an `Exception` of both norms (an inference: it has no clause), and the witness is about an arbitrator chosen by the parties (čl. 2 st. 10), whom čl. 374 and 375 name and no
  public fund pays. For the bodies of čl. 376b its own st. 1 and 3 stand in the same place: `conflict_376b`.
* 'Pri ovakvom podmićivanju' is read as: in a bribery such as the paragraph describes, that is one where the arbitrator demands or takes (čl. 374), or one where somebody gives or promises
  (čl. 375). A bribe that changes hands is both. The conditions cross: a demand that is refused, and an offer that is refused.
* If each article reached only the go-between of its own side, one who works for both would stand in both: `conflict_if_by_side`. Only if each had to be put on one side alone would nothing
  collide: `no_collision_if_one_side`.
* The go-between uses no position or influence of their own; čl. 376 is about those who do.
* One offence: the same go-between, act, bribe and harm to the office.
* The release of a giver who reports (čl. 375 st. 3) speaks of one who 'je dao mito'; it is not modelled.
* Mitigation (čl. 50, 51) never lifts a ceiling: the witness sentence is above one.
* Conduct: the punishment determined for the act. A statutory band is a permission for the court to choose within it and a duty to stay within it (čl. 49 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'), as in BIH-0096. As two duties only, overlapping bands would not collide.
  Prison has the general minimum of 30 days and maximum of 20 years (čl. 43 st. 1), written as 1 and 240 months; terms counted in days are not modelled.
* One offence described twice, or two (čl. 54 st. 1)? The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Were they two, each band
  would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other.
-/

namespace BihLaw.Findings.Bih3661

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- For whom the go-between works. -/
inductive Side where
  | official
  | giver
  | both

/-- A person mediates in the bribery of an official, responsible person, international official, arbitrator or lay judge. -/
structure Case where
  mediates : Bool
  /-- The bribed person demands or takes a gift, benefit or promise (čl. 374). -/
  officialTakes : Bool
  /-- Somebody gives or promises them a gift or benefit (čl. 375). -/
  giverGives : Bool
  /-- The act bought is one they may not do, or an omission of a due one (st. 1); otherwise a due act (st. 2). -/
  forbiddenAct : Bool
  /-- They serve in a body financed wholly or partly from public funds at the level of the District (čl. 376b). -/
  publicBody : Bool
  side : Side

/-- Čl. 376b st. 1 to 4, the special rule for those bodies. -/
def special376b : Exception Case :=
  { source := kzSource "čl. 376b st. 1, 2, 3, 4", holds := fun s => s.publicBody = true }

/-- Čl. 374 st. 1, the go-between: the court may impose one to ten years. -/
def taking1 : Norm Case Punishment :=
  { source := kzSource "čl. 374 st. 1"
    scope := fun s => s.mediates = true ∧ s.officialTakes = true ∧ s.forbiddenAct = true
    exceptions := [special376b]
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- Čl. 375 st. 1, the go-between: the court must stay within six months to five years. -/
def giving1 : Norm Case Punishment :=
  { source := kzSource "čl. 375 st. 1"
    scope := fun s => s.mediates = true ∧ s.giverGives = true ∧ s.forbiddenAct = true
    exceptions := [special376b]
    deontic := .duty fun _ p => prisonFromTo 6 60 p }

/-- Witness: a person carries a party's money to an arbitrator, who takes it for an award they may not make. The go-between arranged it with both. -/
def witness : Case :=
  { mediates := true, officialTakes := true, giverGives := true, forbiddenAct := true, publicBody := false, side := .both }

/-- The arbitrator demands money through the go-between and the party refuses: čl. 374 only. -/
def refusedDemand : Case := { witness with giverGives := false }

/-- The party offers money through the go-between and the arbitrator refuses: čl. 375 only. -/
def refusedOffer : Case := { witness with officialTakes := false }

theorem not_special {s : Case} (h : s.publicBody = false) : ∀ e ∈ [special376b], ¬ e.holds s := by
  intro e he hs
  cases List.mem_singleton.1 he
  exact Bool.noConfusion (h.symm.trans hs)

/-- The witness in words: the go-between carries a party's money to the arbitrator, who takes it and makes an award they may not make. The arbitrator took and the party gave, so the
go-between mediated in the bribery of čl. 374 st. 1 and in that of čl. 375 st. 1. Eight years are allowed by the first and above the ceiling of the second. -/
theorem conflict : GenuineConflict taking1 giving1 :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl⟩, not_special rfl⟩, ⟨⟨rfl, rfl, rfl⟩, not_special rfl⟩,
      .prison 96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := refusedDemand) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := refusedOffer) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## A due act (st. 2 of both articles) -/

/-- Čl. 374 st. 2, the go-between: six months to five years. -/
def taking2 : Norm Case Punishment :=
  { source := kzSource "čl. 374 st. 2"
    scope := fun s => s.mediates = true ∧ s.officialTakes = true ∧ s.forbiddenAct = false
    exceptions := [special376b]
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 375 st. 2, the go-between: a fine or prison up to three years. -/
def giving2 : Norm Case Punishment :=
  { source := kzSource "čl. 375 st. 2"
    scope := fun s => s.mediates = true ∧ s.giverGives = true ∧ s.forbiddenAct = false
    exceptions := [special376b]
    deontic := .duty fun _ p => fineOrPrisonTo 36 p }

/-- The same go-between when the act was due: four years are allowed by čl. 374 st. 2 and above the ceiling of čl. 375 st. 2. -/
theorem conflict_due_act : GenuineConflict taking2 giving2 :=
  ⟨{ witness with forbiddenAct := false },
    ⟨⟨⟨rfl, rfl, rfl⟩, not_special rfl⟩, ⟨⟨rfl, rfl, rfl⟩, not_special rfl⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { refusedDemand with forbiddenAct := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := { refusedOffer with forbiddenAct := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The bodies of čl. 376b

Both paragraphs add a fine to the prison; only the prison is compared. -/

/-- Čl. 376b st. 1, 'ko posreduje u takvom pasivnom podmićivanju': one to ten years. -/
def passive376b : Norm Case Punishment :=
  { source := kzSource "čl. 376b st. 1"
    scope := fun s => s.mediates = true ∧ s.officialTakes = true ∧ s.forbiddenAct = true ∧ s.publicBody = true
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- Čl. 376b st. 3, 'ko posreduje u takvom aktivnom podmićivanju': six months to five years. -/
def active376b : Norm Case Punishment :=
  { source := kzSource "čl. 376b st. 3"
    scope := fun s => s.mediates = true ∧ s.giverGives = true ∧ s.forbiddenAct = true ∧ s.publicBody = true
    deontic := .duty fun _ p => prisonFromTo 6 60 p }

/-- Where čl. 376b takes over, the go-between for both sides meets the same two bands. -/
theorem conflict_376b : GenuineConflict passive376b active376b :=
  ⟨{ witness with publicBody := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      .prison 96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { refusedDemand with publicBody := true }) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := { refusedOffer with publicBody := true }) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The go-between judged by the side they work for -/

/-- Čl. 374 st. 1 if it reached only a go-between who works for the bribed person (also for both). -/
def taking1BySide : Norm Case Punishment :=
  { taking1 with scope := fun s => taking1.scope s ∧ s.side ≠ .giver }

/-- Čl. 375 st. 1 if it reached only a go-between who works for the giver (also for both). -/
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

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `taking1`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `taking1`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := taking1.source
    scope := taking1.scope
    exceptions := taking1.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 12 120 f.punishment }

/-- `giving1`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := giving1.source
    scope := giving1.scope
    exceptions := giving1.exceptions
    deontic := .duty fun _ f => f.first = false → prisonFromTo 6 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3661
