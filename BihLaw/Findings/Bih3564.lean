import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3564: refusing a weapon in wartime: one to ten years (čl. 246p st. 1) vs at least five years or long-term prison (čl. 246p st. 3)

Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15,
40/15, 35/18, 46/21, 31/23, 47/23; 37/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-2450.

The law: 'Vojno lice koje protivno propisima i bez opravdanog razloga odbije primiti oružje ili ga upotrijebiti po naređenju ili po pravilima službe,
kaznit će se kaznom zatvora od jedne do pet godina.' (čl. 246b, one paragraph, no number). 'Ko počini krivično djelo iz … člana 246 b. (Odbijanje
primanja i upotrebe oružja) … za vrijeme ratnog stanja ili vanrednog stanja ili kad je izdato naređenje za angažiranje i upotrebu Oružanih snaga Bosne i
Hercegovine, kaznit će se kaznom zatvora od jedne do deset godina.' (čl. 246p st. 1). 'Ko počini krivično djelo iz … člana 246 b. stava (1) … za vrijeme
ratnog stanja ili vanrednog stanja ili kad je izdato naređenje …, kaznit će se kaznom zatvora najmanje pet godina ili kaznom dugotrajnog zatvora.' (st. 3).

Modelling choices.
* One offence, one article, two bands: no question of several offences (čl. 53) arises.
* 'Stava (1)' of an article with one unnumbered paragraph is read as that paragraph. St. 1 and 3 then have the same conditions. The other reading, that st. 3
  names a paragraph that does not exist and so reaches nobody, is `no_collision_if_no_first_paragraph`. It empties words of the law, and is not taken.
* Čl. 246p lists each other offence in one of its paragraphs only (as čl. 246c: st. 1 in its st. 1, st. 2 to 4 in its st. 3), so nothing in it says that two bands are meant.
* 'Bez opravdanog razloga' is for the court to decide: an open term. Both paragraphs take it over from čl. 246b.
* Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: the witness sentence is above the ceiling of st. 1.
* Priority: one act, equal conditions, no clause.
* Conduct: the punishment determined for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 48 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within
  it, the other the duty to stay within it. As two duties only, overlapping bands would not collide. Prison runs from 30 days to 20 years (čl. 42 st. 1),
  written as 1 to 240 months.
-/

namespace BihLaw.Findings.Bih3564

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | prison (months : Nat)
  /-- 'Kazna dugotrajnog zatvora', 21 to 45 years (čl. 42b st. 1). -/
  | longTerm (years : Nat)
  deriving DecidableEq, Repr

/-- St. 1: 'kaznom zatvora od jedne do deset godina'. -/
def band1 : Punishment → Prop
  | .prison m => 12 ≤ m ∧ m ≤ 120
  | .longTerm _ => False

/-- St. 3: 'kaznom zatvora najmanje pet godina ili kaznom dugotrajnog zatvora'. -/
def band3 : Punishment → Prop
  | .prison m => 60 ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- A person faced with a weapon they are to take or use. -/
structure Case where
  /-- 'Vojno lice' (čl. 1 st. 11). -/
  soldier : Bool
  /-- Refuses to take the weapon, or to use it as ordered or under the rules of service. -/
  refuses : Bool
  /-- 'Protivno propisima'. -/
  againstRegulations : Bool
  /-- A state of war or of emergency, or the order to engage and use the Armed Forces has been given. -/
  wartime : Bool
  deriving DecidableEq, Repr

/-- 'Opravdan razlog' (čl. 246b). -/
def justifiedReason : OpenTerm Case :=
  { term := "opravdanog razloga"
    source := kzSource "čl. 246b"
    decidedBy := "the court trying the case"
    why := "the law does not say which reasons for refusing a weapon are justified" }

/-- The offence of čl. 246b, quoted above, in full. -/
def Refusal (s : Case) : Prop :=
  s.soldier = true ∧ s.refuses = true ∧ s.againstRegulations = true ∧ ¬ justifiedReason.Holds s

/-- Čl. 246p st. 3, quoted above: the offence of 'člana 246 b. stava (1)' in wartime. The court may impose any punishment of the band. -/
def paragraph3 : Norm Case Punishment :=
  { source := kzSource "čl. 246p st. 3"
    scope := fun s => Refusal s ∧ s.wartime = true
    deontic := .permission fun _ p => band3 p }

/-- Čl. 246p st. 1, quoted above: the offence of 'člana 246 b.' in wartime. The court must stay within the band. -/
def paragraph1 : Norm Case Punishment :=
  { source := kzSource "čl. 246p st. 1"
    scope := fun s => Refusal s ∧ s.wartime = true
    deontic := .duty fun _ p => band1 p }

/-- Witness: in a state of war a soldier refuses, against the regulations, the rifle they are ordered to take. -/
def witness : Case := { soldier := true, refuses := true, againstRegulations := true, wartime := true }

theorem scope_witness (h : ¬ justifiedReason.Holds witness) : Refusal witness ∧ witness.wartime = true :=
  ⟨⟨rfl, rfl, rfl, h⟩, rfl⟩

/-- Neither paragraph is settled over the other, whatever the court finds about the reason. -/
theorem unsettled : ¬ Settled paragraph3 paragraph1 ∧ ¬ Settled paragraph1 paragraph3 :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a soldier refuses the rifle in wartime, and the court finds no justified reason. That is the offence of čl. 246b, which st. 1 and st. 3 of
čl. 246p both name. Twelve years are within the band of st. 3 and above the ceiling of st. 1, ten years. -/
theorem conflict (h : ¬ justifiedReason.Holds witness) : GenuineConflict paragraph3 paragraph1 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (scope_witness h), Norm.applies_of_no_exceptions rfl (scope_witness h),
      .prison 144, ⟨by decide, by decide⟩, fun hb => absurd hb.2 (by decide)⟩,
    unsettled⟩

/-- The same at the other end: two years are within the band of st. 1 and below the floor of st. 3 (without mitigation, čl. 49). -/
theorem two_years_only_paragraph1 : band1 (.prison 24) ∧ ¬ band3 (.prison 24) :=
  ⟨⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- Were there a justified reason, there would be no offence and nothing would collide. -/
theorem no_collision_if_justified (s : Case) (h : justifiedReason.Holds s) : ¬ Collide paragraph3 paragraph1 s :=
  fun hc => hc.1.1.1.2.2.2 h

/-! ## The reading not taken -/

/-- St. 3 read as naming a paragraph that čl. 246b does not have: as to that article it reaches nobody. -/
def paragraph3Empty : Norm Case Punishment := { paragraph3 with scope := fun _ => False }

theorem no_collision_if_no_first_paragraph (s : Case) : ¬ Collide paragraph3Empty paragraph1 s :=
  fun hc => hc.1.1

end BihLaw.Findings.Bih3564
