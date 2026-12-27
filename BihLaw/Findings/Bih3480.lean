import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3480: destroying a protected natural object: six months to five years (čl. 244 st. 2) vs a fine or up to three years (čl. 375 st. 1)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2470.

The law: 'Kaznom iz stava 1. ovog člana kazniće se i ko protivpravno uništi ili ošteti spomenik kulture, zaštićeni objekat prirode ili drugi predmet koji je od posebnog kulturnog ili istorijskog
značaja, ili stvar koja predstavlja javno dobro.' (čl. 244 st. 2; st. 1: 'kaznom zatvora od šest mjeseci do pet godina'). 'Ko suprotno propisima uništi, hvata, uzima ili posjeduje zaštićene vrste životinja,
biljaka ili neku drugu zaštićenu prirodnu vrijednost ili zaštićeno dobro, kazniće se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 375 st. 1).

Modelling choices.
* Is the thing both? The code defines neither 'zaštićeni objekat prirode' nor 'zaštićena prirodna vrijednost'; the RS law on nature protection is not in `corpus/` and was not read. Both are open
  terms and the theorem takes them as hypotheses. If the two words excluded each other nothing would collide (`no_collision_if_terms_exclude`).
* Special offence? Čl. 244 st. 2 also reaches monuments, other objects and public goods, and damage short of destruction; čl. 375 st. 1 also reaches species, and catching, taking and possessing. The
  conditions cross, so specialis does not order them. The paragraphs are compared whole, as in BIH-2245. If only destruction of natural things were compared and every protected object were a protected
  value but not the other way round, čl. 244 st. 2 would be the narrower and prevail (`settled_if_only_destruction_of_nature`). The text does not say that the object is the narrower word.
* Graver forms left out of the situation, for both norms alike: a value 'od izuzetnog značaja' (čl. 375 st. 3, two to eight years) and great damage (čl. 244 st. 4). The act is intentional (čl. 375 st. 4 is for negligence).
* One offence or two? The person, the act, the thing and the harm (a protected piece of nature is lost) are the same. Čl. 244 stands among the offences against property, čl. 375 among those against the
  environment, but čl. 244 does not ask that the thing be another's: neither names a harm that the other leaves out. If they were two, nothing would collide (`no_collision_if_two`).
* Conduct: the main punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission to choose within it, the other
  the duty to stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 53, 54) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it. One act, so čl. 57 st. 5 (a continued offence, half
  above the ceiling) does not reach it.
-/

namespace BihLaw.Findings.Bih3480

/-- Conduct: the main punishment determined for the act; prison in months. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prisonBand (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- 'Novčanom kaznom ili kaznom zatvora do …', in months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => m ≤ hi

inductive Act where
  | destroys
  | damages
  | takes
  deriving DecidableEq, Repr

/-- Someone intentionally acts on a thing against the rules that protect it. The thing is not of exceptional significance and the damage is not great. -/
structure Case where
  /-- Against the law ('protivpravno', 'suprotno propisima'). -/
  unlawful : Bool
  /-- What is done: 'uništi', 'ošteti', or 'hvata, uzima ili posjeduje'. -/
  act : Act
  /-- A monument, an object of special cultural or historical significance, or a public good (čl. 244 st. 2). -/
  otherThing244 : Bool
  /-- A protected species of animals or plants (čl. 375 st. 1). -/
  protectedSpecies : Bool

/-- 'Zaštićeni objekat prirode' (čl. 244 st. 2). -/
def natureObject : OpenTerm Case :=
  { term := "zaštićeni objekat prirode", source := kzSource "čl. 244 st. 2", decidedBy := "the court trying the case, on the act that placed the thing under protection"
    why := "the code does not define it" }

/-- 'Zaštićena prirodna vrijednost ili zaštićeno dobro' (čl. 375 st. 1). -/
def natureValue : OpenTerm Case :=
  { term := "drugu zaštićenu prirodnu vrijednost ili zaštićeno dobro", source := kzSource "čl. 375 st. 1", decidedBy := "the court trying the case, on the act that placed the thing under protection"
    why := "the code does not define it" }

/-- Čl. 244 st. 2 with st. 1: the court may impose six months to five years. -/
def objectOffence : Norm Case Punishment :=
  { source := kzSource "čl. 244 st. 2"
    scope := fun s => s.unlawful = true ∧ (s.act = .destroys ∨ s.act = .damages) ∧ (natureObject.Holds s ∨ s.otherThing244 = true)
    deontic := .permission fun _ p => prisonBand 6 60 p }

/-- Čl. 375 st. 1: the court must stay within a fine or three years. -/
def natureOffence : Norm Case Punishment :=
  { source := kzSource "čl. 375 st. 1"
    scope := fun s => s.unlawful = true ∧ (s.act = .destroys ∨ s.act = .takes) ∧ (natureValue.Holds s ∨ s.protectedSpecies = true)
    deontic := .duty fun _ p => fineOrPrisonTo 36 p }

/-- Witness: a person smashes a protected stalagmite in a cave. -/
def witness : Case := { unlawful := true, act := .destroys, otherThing244 := false, protectedSpecies := false }

/-- A person damages a monument: čl. 244 only. -/
def monumentDamage : Case := { witness with act := .damages, otherThing244 := true }

/-- A person takes an animal of a protected species: čl. 375 only. -/
def speciesTaken : Case := { witness with act := .takes, protectedSpecies := true }

theorem not_narrower : ¬ MoreSpecific objectOffence natureOffence ∧ ¬ MoreSpecific natureOffence objectOffence :=
  ⟨not_moreSpecific_of (t := monumentDamage) ⟨rfl, Or.inr rfl, Or.inr rfl⟩ (fun h => h.2.1.elim (fun h => Act.noConfusion h) (fun h => Act.noConfusion h)),
    not_moreSpecific_of (t := speciesTaken) ⟨rfl, Or.inr rfl, Or.inr rfl⟩ (fun h => h.2.1.elim (fun h => Act.noConfusion h) (fun h => Act.noConfusion h))⟩

/-- The witness in words: a person smashes a protected stalagmite. If it is a protected natural object and a protected natural value, the act is described by čl. 244 st. 2 and by čl. 375 st. 1. Four years are within the band
of the first and above the ceiling of the second, three years. -/
theorem conflict (h : Determined [natureObject, natureValue] witness) : GenuineConflict objectOffence natureOffence :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, Or.inl (h _ (by simp))⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, Or.inl (h _ (by simp))⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h (by decide : ¬ (48 ≤ 36))⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2 (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- Čl. 375 st. 1 for the destruction of a natural value other than a species. -/
def valueDestroyed : Norm Case Punishment :=
  { natureOffence with scope := fun s => s.unlawful = true ∧ s.act = .destroys ∧ natureValue.Holds s }

/-- Čl. 244 st. 2 for the destruction of a natural object. -/
def objectDestroyed : Norm Case Punishment :=
  { objectOffence with scope := fun s => s.unlawful = true ∧ s.act = .destroys ∧ natureObject.Holds s }

/-- If only these were compared, every object were a value, and some value (`t`, say an area) no object, čl. 244 st. 2 would be the special rule. -/
theorem settled_if_only_destruction_of_nature (hsub : ∀ s, natureObject.Holds s → natureValue.Holds s)
    (t : Case) (hu : t.unlawful = true) (hd : t.act = .destroys) (hv : natureValue.Holds t) (ho : ¬ natureObject.Holds t) :
    Settled objectDestroyed valueDestroyed :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s h => ⟨h.1, h.2.1, hsub s h.2.2⟩, t, ⟨hu, hd, hv⟩, fun h => ho h.2.2⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- If the two words mean the same things, that comparison leaves the conflict. -/
theorem conflict_if_terms_same (hs : ∀ s, natureObject.Holds s ↔ natureValue.Holds s) (h : natureObject.Holds witness) :
    GenuineConflict objectDestroyed valueDestroyed :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (hs _).1 h⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h (by decide : ¬ (48 ≤ 36))⟩,
    unsettled_within_act rfl rfl (fun s => ⟨fun h => ⟨h.1, h.2.1, (hs s).1 h.2.2⟩, fun h => ⟨h.1, h.2.1, (hs s).2 h.2.2⟩⟩) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- If no protected object were a protected value or good, nothing would collide on these words. -/
theorem no_collision_if_terms_exclude (hx : ∀ s, natureObject.Holds s → ¬ natureValue.Holds s) (s : Case) :
    ¬ Collide objectDestroyed valueDestroyed s :=
  fun h => hx s h.1.1.2.2 h.2.1.1.2.2

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 244 st. 2. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 244 st. 2, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := objectOffence.source, scope := objectOffence.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonBand 6 60 f.punishment }

/-- The band of čl. 375 st. 1, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := natureOffence.source, scope := natureOffence.scope
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3480
