import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2136, cross-check (MH-3032)

Second formalization, written from the claim and the articles without reading the first module or the
finding's explanation (`docs/method/cross-check.md`).

* Zakon o socijalnoj zaštiti … Kantona Sarajevo, čl. 6: "Prava po ovom zakonu ne mogu ostvariti osobe koje nisu
  državljani Bosne i Hercegovine, ukoliko ovim zakonom nije drugačije propisano." The law provides otherwise in
  čl. 132 st. 3, 148a and 156 st. 2, not for the release from preschool costs (čl. 162 st. 2).
* Okvirni zakon o predškolskom odgoju i obrazovanju u BiH, čl. 3: the competent authorities "obavezni su …
  osigurati odgoj i obrazovanje pod jednakim uvjetima za svu djecu"; čl. 6 st. 1: "Svako dijete ima jednako pravo
  pristupa i jednake mogućnosti učešća … bez diskriminacije na bilo kojoj osnovi"; st. 2: "osiguranje jednakih
  uvjeta i prilika za sve". Čl. 51: the cantons must bring their laws into line.
* Čl. 44 of the same law: the social protection body, "u skladu s odgovarajućim zakonima … kantona", co-finances part
  of the costs for listed children, among them children with disabilities, with no word on citizenship.

Two questions the texts leave open. Whether the difference is a 'diskriminacija' is an `OpenTerm`, so the conflict is
conditional on it. Whether čl. 44 leaves to the cantonal law who is helped ("u skladu s") would settle the pair; I
read those words as asking for conformity, and prove the other reading (`settled_if_cl44_refers`).
The Canton's own preschool law (čl. 3 and 7, same words) is *not* in genuine conflict with čl. 6: one legal order and
rank, and čl. 6 was last written later (`settled_within_canton`). Added after the comparison with the first module:
28/18 only added the words 'ukoliko ovim zakonom nije drugačije propisano', so the bar itself is older than the
preschool law; dated so, the preschool law prevails (`settled_within_canton_older_bar`). Either way that pair is settled.
-/

namespace BihLaw.Findings.Bih2136CrossCheck

open BihLaw

/-- A preschool child in Kanton Sarajevo for whom release from the costs of kindergarten is sought. -/
structure Child where
  /-- the child and the family are citizens of BiH -/
  citizen : Bool
  /-- the child attends, or is to attend, a preschool institution in the Canton -/
  preschool : Bool
  /-- one of the eight groups of čl. 162 st. 2 (e.g. a child with a disability) -/
  releasedGroup : Bool
  /-- resident in the Canton for a year before the request (čl. 7), and without the same right elsewhere (čl. 8) -/
  otherConditions : Bool

/-- The release is granted (`true`) or refused. -/
abbrev Released := Bool

/-- What a citizen child in the same position gets under čl. 162 st. 2. -/
def CitizenWouldGet (c : Child) : Prop := c.releasedGroup = true ∧ c.otherConditions = true

def cantonSource : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .law
  act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
  gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"
  article := "čl. 6 (with čl. 162 st. 2)"

def stateSource : Source where
  jurisdiction := .state
  rank := .law
  act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
  gazette := "Službeni glasnik BiH 88/07"
  article := "čl. 3, čl. 6 st. 1 and 2"

def preschoolSource : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .law
  act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo"
  gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22"
  article := "čl. 3, čl. 7 st. 1"

/-- Whether refusing the release for want of citizenship alone is a discrimination in access to preschool. -/
def discrimination : OpenTerm Child where
  term := "bez diskriminacije na bilo kojoj osnovi"
  source := stateSource
  decidedBy := "the authority deciding on the release, and the court that reviews it"
  why := "The law does not define discrimination or say when a difference by citizenship in a social benefit has a sufficient reason."

/-- Čl. 6: a person who is not a citizen cannot obtain a right under the law; for the release no article provides
otherwise. Last written by 28/18 (5. 7. 2018, in force on the eighth day). -/
def citizensOnly : Norm Child Released where
  source := cantonSource
  enacted := 20180713
  scope := fun c => c.citizen = false
  deontic := .duty fun _ r => r = false

/-- Čl. 3 and 6: preschool education under equal conditions for all children: a child is released exactly when a
citizen child in the same position is, where treating it otherwise is discrimination. -/
def equalConditions : Norm Child Released where
  source := stateSource
  scope := fun c => c.preschool = true ∧ discrimination.Holds c
  deontic := .duty fun c r => r = true ↔ CitizenWouldGet c

/-- A foreign child with a disability who has lived with its family in Sarajevo for years (permanent residence). -/
def witness : Child where
  citizen := false
  preschool := true
  releasedGroup := true
  otherConditions := true

theorem collide (h : Determined [discrimination] witness) : Collide citizensOnly equalConditions witness := by
  have hd : discrimination.Holds witness := h _ (List.mem_singleton.mpr rfl)
  refine ⟨⟨rfl, ?_⟩, ⟨⟨rfl, hd⟩, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro r ⟨h0, h1⟩
    have h2 : r = true := h1.2 ⟨rfl, rfl⟩
    have h0' : r = false := h0
    rw [h2] at h0'
    cases h0'

/-- **The conflict**, if the difference is a discrimination. The child of the witness meets every condition of the
release but citizenship: the cantonal law refuses it, the state law asks for the same conditions as for a citizen
child. State against cantonal law: no reconciling rule orders them. -/
theorem conflict (h : Determined [discrimination] witness) : GenuineConflict citizensOnly equalConditions :=
  ⟨witness, collide h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: čl. 44 read as leaving to the cantonal law whom it helps with the costs. -/
def equalConditionsYielding : Norm Child Released :=
  { equalConditions with yields := fun src => src.act = cantonSource.act }

theorem settled_if_cl44_refers : Settled citizensOnly equalConditionsYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by unfold SameOrder; decide)
  | posterior => exact absurd h.1 (by unfold SameOrder; decide)
  | superior => exact h.2 rfl
  | express => rcases h with h | h
               · exact h
               · exact h.1

/-- The Canton's preschool law, čl. 3 and 7 (26/08 of 24. 7. 2008, in force on the eighth day, čl. 72; neither article
was amended since): the same duty of equal conditions, without the open term, so at its strongest. -/
def cantonEqualConditions : Norm Child Released where
  source := preschoolSource
  enacted := 20080801
  scope := fun c => c.preschool = true
  deontic := .duty fun c r => r = true ↔ CitizenWouldGet c

/-- Inside the Canton's own law the later čl. 6 prevails: the conditions cross, so *specialis* orders neither. -/
theorem settled_within_canton : Settled citizensOnly cantonEqualConditions := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    have := h.2.2.1 { witness with citizen := true } rfl
    cases this
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h
  | express => rcases h with h | h
               · exact h
               · exact h.1

/-- Added after the comparison: čl. 6 with the date `d` of the bar itself, before the preschool law. -/
def citizensOnlyDated (d : Nat) : Norm Child Released := { citizensOnly with enacted := d }

/-- Dated by the bar, not by the reservation 28/18 added to it, čl. 6 gives way to the later preschool law. -/
theorem settled_within_canton_older_bar (d : Nat) (h0 : 0 < d) (h1 : d < 20080801) :
    Settled cantonEqualConditions (citizensOnlyDated d) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by show preschoolSource.act ≠ cantonSource.act; decide, h0, h1⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    have := h.2.2.1 { witness with preschool := false } rfl
    cases this
  | posterior => exact Nat.lt_asymm h1 h.2.2.2.2
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by show ¬ Rank.Above .law .law; decide)
    · exact absurd h.1 (by show ¬ (Jurisdiction.canton "Sarajevo" = .state); decide)
    · exact h
  | express => rcases h with h | h
               · exact h
               · exact h.1

end BihLaw.Findings.Bih2136CrossCheck
