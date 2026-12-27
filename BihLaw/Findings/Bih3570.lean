import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3570: destroying in an attack a cultural object under special protection: at least five years (čl. 183 st. 2) vs at least ten years or long-term imprisonment (čl. 173 st. 2 tač. a)

Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23;
37/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-2451.

The law: 'Ko kršeći pravila međunarodnog prava za vrijeme rata ili oružanog sukoba uništava kulturne, historijske ili religijske spomenike, građevine ili ustanove …' (čl. 183 st. 1);
'Ako je krivičnim djelom iz stava 1. ovog člana uništen jasno prepoznatljiv objekt koji je kao kulturno i duhovno naslijeđe naroda pod posebnom zaštitom međunarodnog prava, učinilac će se kazniti
kaznom zatvora najmanje pet godina.' (čl. 183 st. 2). 'Kaznom iz stava 1. ovog člana kaznit će se ko kršeći pravila međunarodnog prava za vrijeme rata, oružanog sukoba ili okupacije naredi ili
učini koje od ovih djela: a) napad na objekte posebno zaštićene međunarodnim pravom …' (čl. 173 st. 2); st. 1: 'kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora'.

Modelling choices.
* Situation: the offender's own act on one object that belongs to those of čl. 183 st. 1 where `heritage` is true. Orders and dangerous installations (čl. 173 st. 2 tač. a) are left out.
* 'Napad' is not defined for čl. 173. Taken: an attack is not every destruction. Čl. 173 itself names 'uništavanje' of property (st. 1 tač. f) beside 'napad' (st. 1 tač. a, b; st. 2), and čl. 183
  says 'uništava'. An object destroyed without an attack (torn down or blown up by those who hold the place) then falls under čl. 183 only, and an attack that does not destroy under
  čl. 173 only: the conditions cross.
* The other reading: any violent destruction of an object is an attack on it. Then čl. 183 st. 2 is strictly narrower, the special rule for heritage, and prevails with its milder band:
  `settled_if_every_destruction_is_attack`. The text does not exclude it; the finding depends on this choice.
* One offence described twice: the same person, act, object and interest (what international law specially protects). Were they two offences, each band would bound its own sentence:
  `no_collision_if_two`.
* Conduct: the punishment for the act. A band is read as in BIH-0096: a permission to impose any punishment within it and a duty to stay within it (čl. 48 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). Both directions are compared.
* Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: the case below a floor has no mitigating circumstances, and long-term imprisonment above a ceiling is not touched by it.
* One act of parliament: posterior does not order its provisions, and none of them names the other or yields to it.
-/

namespace BihLaw.Findings.Bih3570

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- The punishment for the act: prison in months (čl. 42: at most twenty years), or long-term imprisonment (čl. 42b). -/
inductive Punishment where
  | prison (months : Nat)
  | longTerm (years : Nat)

/-- Prison from `lo` to `hi` months; no long-term imprisonment. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .prison m => lo ≤ m ∧ m ≤ hi
  | .longTerm _ => False

/-- 'Kaznom zatvora najmanje … ili kaznom dugotrajnog zatvora': prison from `lo` months to twenty years, or long-term imprisonment. -/
def prisonOrLongTerm (lo : Nat) : Punishment → Prop
  | .prison m => lo ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

/-- An act of the offender against one object. -/
structure Case where
  /-- 'Za vrijeme rata ili oružanog sukoba' (both articles). -/
  war : Bool
  /-- 'Okupacije' (čl. 173 only). -/
  occupation : Bool
  /-- 'Kršeći pravila međunarodnog prava'. -/
  breach : Bool
  /-- 'Posebno zaštićene međunarodnim pravom' (čl. 173), 'pod posebnom zaštitom međunarodnog prava' (čl. 183). -/
  speciallyProtected : Bool
  /-- 'Jasno prepoznatljiv objekt', the cultural and spiritual heritage of a people (čl. 183 st. 2). -/
  heritage : Bool
  /-- The act is an attack on the object ('napad'). -/
  attack : Bool
  /-- The object is destroyed ('uništen'). -/
  destroyed : Bool

/-- Čl. 183 st. 2 with st. 1: war or armed conflict, breach of international law, and the destruction of a clearly recognisable object specially protected as heritage. -/
def Scope183 (s : Case) : Prop :=
  s.war = true ∧ s.breach = true ∧ s.destroyed = true ∧ s.heritage = true ∧ s.speciallyProtected = true

/-- Čl. 173 st. 2 tač. a): war, armed conflict or occupation, breach of international law, and an attack on a specially protected object. -/
def Scope173 (s : Case) : Prop :=
  (s.war = true ∨ s.occupation = true) ∧ s.breach = true ∧ s.attack = true ∧ s.speciallyProtected = true

/-- Čl. 183 st. 2: the court may impose any prison sentence from five to twenty years. -/
def heritageMay : Norm Case Punishment :=
  { source := kzSource "čl. 183 st. 2", scope := Scope183, deontic := .permission fun _ p => prisonFromTo 60 240 p }

/-- Čl. 183 st. 2: the court must stay between five and twenty years; no long-term imprisonment is laid down. -/
def heritageMust : Norm Case Punishment :=
  { heritageMay with deontic := .duty fun _ p => prisonFromTo 60 240 p }

/-- Čl. 173 st. 2 tač. a) with st. 1: the court must impose at least ten years or long-term imprisonment. -/
def attackMust : Norm Case Punishment :=
  { source := kzSource "čl. 173 st. 2", scope := Scope173, deontic := .duty fun _ p => prisonOrLongTerm 120 p }

/-- Čl. 173 st. 2 tač. a) with st. 1: the court may impose any of these punishments. -/
def attackMay : Norm Case Punishment :=
  { attackMust with deontic := .permission fun _ p => prisonOrLongTerm 120 p }

/-- Witness: a gunner shells a clearly marked old shrine under special international protection until it is destroyed. -/
def witness : Case :=
  { war := true, occupation := false, breach := true, speciallyProtected := true, heritage := true, attack := true, destroyed := true }

/-- The shrine torn down by those who hold the town, without an attack: čl. 183 only. -/
def tornDown : Case := { witness with attack := false }

/-- The shrine shelled and left standing: čl. 173 only. -/
def leftStanding : Case := { witness with destroyed := false }

theorem collide : Collide heritageMay attackMust witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩,
    .prison 84, ⟨by decide, by decide⟩, fun h => absurd (show 120 ≤ 84 ∧ 84 ≤ 240 from h).1 (by decide)⟩

/-- The witness in words: in an armed conflict a gunner shells a clearly marked old shrine under special international protection until it is destroyed. A recognisable object of heritage is
destroyed (čl. 183 st. 2) in an attack on a specially protected object (čl. 173 st. 2 tač. a). Seven years of prison are within the first band and below the floor of the second. Each norm has
cases the other lacks, and no clause orders them. -/
theorem conflict : GenuineConflict heritageMay attackMust :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := tornDown) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (not_moreSpecific_of (t := leftStanding) ⟨Or.inl rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other direction, which mitigation does not touch: long-term imprisonment is allowed by čl. 173 and not laid down in čl. 183 st. 2. -/
theorem conflict_ceiling : GenuineConflict attackMay heritageMust :=
  ⟨witness,
    ⟨collide.2.1, collide.1, .longTerm 25, ⟨by decide, by decide⟩, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := leftStanding) ⟨Or.inl rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (not_moreSpecific_of (t := tornDown) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other reading of 'napad' -/

/-- Čl. 173 st. 2 tač. a) if every destruction of an object is an attack on it. -/
def wideAttackMust : Norm Case Punishment :=
  { attackMust with
    scope := fun s => (s.war = true ∨ s.occupation = true) ∧ s.breach = true ∧ (s.attack = true ∨ s.destroyed = true) ∧ s.speciallyProtected = true }

/-- Then čl. 183 st. 2 is the special rule and prevails. -/
theorem settled_if_every_destruction_is_attack : Settled heritageMay wideAttackMust :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.1, h.2.1, Or.inr h.2.2.1, h.2.2.2.2⟩, leftStanding, ⟨Or.inl rfl, rfl, Or.inl rfl, rfl⟩, fun h => Bool.noConfusion h.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The first band, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := heritageMay.source, scope := heritageMay.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 60 240 f.punishment }

/-- The second band, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := attackMust.source, scope := attackMust.scope
    deontic := .duty fun _ f => f.first = false → prisonOrLongTerm 120 f.punishment }

/-- On that reading nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3570
