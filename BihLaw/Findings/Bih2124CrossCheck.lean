import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2124, cross-check (MH-3032)

Second formalization, written from the claim and the articles without reading the first module or the
finding's explanation (`docs/method/cross-check.md`).

* Zakon o socijalnoj zaštiti … Kantona Sarajevo, čl. 162 st. 2: "Pravo na oslobađanje troškova boravka djece u
  predškolskoj ustanovi mogu ostvariti porodice: … djece koja se sudskom odlukom povjeravaju na čuvanje i odgoj
  drugoj osobi." No condition on income or property.
* Uredba o subvencioniranju boravka djece …, čl. 8: "Pravo na subvencioniranje boravka ne može ostvariti dijete u
  čijem domaćinstvu je jedan ili više članova zajedničkog domaćinstva vlasnik privrednog društva ili ima
  registrovanu obrtničku ili srodnu djelatnost, osim ako je privredno društvo u postupku stečaja ili likvidacije."
  The decree calls the release a full subsidy: čl. 2 st. 3 ("potpuno ili djelimično oslobađanje"), čl. 5 tač. h.
* The same law's čl. 22 has the same bar, for the permanent financial aid only.
* Čl. 164: "Visinu subvencije smještaja djeteta u predškolsku ustanovu, te prava porodica koje smještaju više od
  jednog djetata kao i druge kriterije utvrdit će Vlada Kantona svojim propisom, u skladu sa materijalnim
  mogućnostima Kantona."

The pair collides as written (`conflict`). **Whether čl. 164 lets the Government add such a bar decides the result**
and the text leaves it open: 'druge kriterije' has no limit, but it stands beside the amount of the 'subvencija'
(the word of čl. 163), not the 'oslobađanje' of čl. 162. If it does, the decree prevails by the law's own clause
(`settled_if_cl164_covers_release`).
-/

namespace BihLaw.Findings.Bih2124CrossCheck

open BihLaw

/-- A request to be released from the costs of a preschool child's stay. -/
structure Request where
  /-- "sudskom odlukom povjeravaju na čuvanje i odgoj drugoj osobi" -/
  entrustedByCourt : Bool
  /-- one of the other seven groups of čl. 162 st. 2 -/
  otherGroup : Bool
  /-- citizen, resident in the Canton for a year, not having the same right elsewhere (čl. 6, 7, 8) -/
  generalConditions : Bool
  /-- a household member owns a company -/
  ownsCompany : Bool
  /-- that company is in bankruptcy or liquidation -/
  companyWindingUp : Bool
  /-- a household member has a registered craft or similar activity -/
  registeredCraft : Bool

/-- The release is granted (`true`) or not. -/
abbrev Granted := Bool

def lawSource : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .law
  act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
  gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"
  article := "čl. 162 st. 2"

def decreeSource : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .bylaw
  act := "Uredba o subvencioniranju boravka djece u predškolskim ustanovama na području Kantona Sarajevo"
  gazette := "Službene novine Kantona Sarajevo 9/20, 16/21, 22/22, 46/22, 46/23"
  article := "čl. 8"

/-- Čl. 162 st. 2: the families of the eight groups may obtain ("mogu ostvariti") the release, on the law's general
conditions (čl. 6 to 8). -/
def release : Norm Request Granted where
  source := lawSource
  scope := fun r => (r.entrustedByCourt = true ∨ r.otherGroup = true) ∧ r.generalConditions = true
  deontic := .permission fun _ c => c = true

/-- The decree's own exception, "osim ako je privredno društvo u postupku stečaja ili likvidacije": it frees the
owner of a company, not a craft beside it. -/
def windingUp : Exception Request where
  source := decreeSource
  holds := fun r => r.ownsCompany = true ∧ r.companyWindingUp = true ∧ r.registeredCraft = false

/-- Čl. 8: no subsidy, full or partial, where a household member owns a company or has a registered craft. -/
def bar : Norm Request Granted where
  source := decreeSource
  scope := fun r => r.ownsCompany = true ∨ r.registeredCraft = true
  exceptions := [windingUp]
  deontic := .duty fun _ c => c = false

/-- A child entrusted by a court to an aunt whose husband has a registered craft. -/
def witness : Request where
  entrustedByCourt := true
  otherGroup := false
  generalConditions := true
  ownsCompany := false
  companyWindingUp := false
  registeredCraft := true

theorem collide : Collide release bar witness := by
  refine ⟨⟨⟨Or.inl rfl, rfl⟩, ?_⟩, ⟨Or.inr rfl, ?_⟩, ⟨true, rfl, ?_⟩⟩
  · intro e he; cases he
  · intro e he
    simp only [bar, List.mem_singleton] at he
    subst he
    simp [windingUp, witness]
  · intro h; cases h

/-- **The conflict, on the reading that čl. 164 does not reach the release of čl. 162.** The child of the witness is
in a group the law releases without a word on property; the decree refuses it for the craft in the household. A bylaw
against its law: no reconciling rule decides it. -/
theorem conflict : GenuineConflict release bar :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading: 'druge kriterije' of čl. 164 takes in conditions of the release too, so čl. 162 gives way to
the decree made under it. -/
def releaseYielding : Norm Request Granted :=
  { release with yields := fun src => src.act = decreeSource.act }

theorem settled_if_cl164_covers_release : Settled bar releaseYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.2.1 (by unfold SameRank; decide)
  | posterior => exact absurd h.2.1 (by unfold SameRank; decide)
  | superior => exact h.2 rfl
  | express => rcases h with h | h
               · exact h
               · exact h.1

/-- On that reading there is no genuine conflict anywhere. -/
theorem not_genuine_if_cl164_covers_release : ¬ GenuineConflict releaseYielding bar :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_if_cl164_covers_release) h

end BihLaw.Findings.Bih2124CrossCheck
