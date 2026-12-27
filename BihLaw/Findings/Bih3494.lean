import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3494: occupying land in a national park to possess and use it: six months to five years and a fine (čl. 391 st. 1) vs one to five years (čl. 238 st. 3)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2469.

The law: 'Ko protivpravno zauzme tuđe zemljište …' (čl. 238 st. 1). 'Ako je zauzeto zemljište dio zaštitne šume, nacionalnog parka ili drugog zemljišta sa posebnom namjenom, učinilac će se kazniti
kaznom zatvora od jedne do pet godina.' (čl. 238 st. 3). 'Ko u namjeri posjedovanja i korištenja zauzme nekretninu koja je proglašena kao dobro od opšteg značaja, spomenik kulture, prirodna rijetkost
ili drugo prirodno bogatstvo, kazniće se kaznom zatvora od šest mjeseci do pet godina i novčanom kaznom.' (čl. 391 st. 1).

Modelling choices.
* Is there land that is both? The RS laws on national parks and on nature protection are not in corpus/. The law on agricultural land is (Zakon o poljoprivrednom zemljištu, Službeni glasnik
  Republike Srpske 93/06 to 106/22): 'Пољопривредно земљиште као природно богатство и добро од општег интереса' (čl. 1 st. 2). A meadow in a national park is part of the park (čl. 238 st. 3) and land a law
  names a natural wealth and a good of general interest (čl. 391 st. 1). That such a naming in a law is 'proglašena', and 'opšti interes' the 'opšti značaj', is an inference. Were a separate act of
  proclamation needed, the witness is a meadow that has one: the theorem needs only the condition, `proclaimed`.
* The conditions cross. Čl. 391 covers all real property, so buildings and monuments, and does not ask that it be another's; čl. 238 st. 3 covers special-purpose land that is not proclaimed and asks
  for no aim. If only another's land were compared, and all proclaimed land had a special purpose, čl. 391 would be special and prevail: `settled_if_land_compared_apart`. Not taken: 'nekretnina' is a
  class, compared whole.
* Only the minimum differs. The witness has no ground for a sentence below it (čl. 53; čl. 246 lets the court forgo punishment for čl. 238 after sincere repentance); with one the minimum of čl. 238
  st. 3 falls to three months (čl. 54 st. 1 tač. 6). A court can avoid the clash by a sentence of a year or more.
* One offence: the same person occupies the same land. Only čl. 238 names the owner ('tuđe'); the special value of the land is in both. The chapters differ (property; environment), which decides
  nothing alone. Whoever takes čl. 238 to protect the owner and čl. 391 nature alone has two offences: this is the main doubt.
* Conduct: the term of prison the court determines for the act, in months. A fine beside it is left out: it does not change whether the term is within a band. A statutory band bounds the
  court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands would not collide.
* Were the act two offences, čl. 56 st. 1 would have a sentence determined for each and nothing would collide: `no_collision_if_two`. The test is in
  `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act".
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence (as čl. 249 st. 1 does).
-/

namespace BihLaw.Findings.Bih3494

/-- 'Kaznom zatvora od … do …', in months; 'do …' starts at the general minimum of three months (čl. 46 st. 1). -/
def prisonFromTo (lo hi : Nat) (months : Nat) : Prop := lo ≤ months ∧ months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- Someone unlawfully occupies real property ('protivpravno', čl. 238; heading 'Protivzakonito zauzimanje', čl. 391). -/
structure Case where
  /-- It is land; otherwise a building or another immovable thing. -/
  land : Bool
  /-- It is another's (čl. 238). -/
  anothers : Bool
  /-- It is part of a protective forest, a national park or other land with a special purpose (čl. 238 st. 3). -/
  specialPurpose : Bool
  /-- It is proclaimed a good of general significance, a cultural monument, a natural rarity or another natural wealth (čl. 391 st. 1). -/
  proclaimed : Bool
  /-- The aim is to possess and use it (čl. 391 st. 1). -/
  toPossessAndUse : Bool
  /-- There is a ground for a sentence below the minimum (čl. 53, 246). -/
  mitigated : Bool
  deriving Repr

/-- Čl. 391 st. 1, quoted above. The court may impose any term of the band. -/
def natural391 : Norm Case Nat :=
  { source := kzSource "čl. 391 st. 1"
    scope := fun s => s.proclaimed = true ∧ s.toPossessAndUse = true
    exceptions := []
    deontic := .permission fun _ m => prisonFromTo 6 60 m }

/-- Čl. 238 st. 3 with the conditions of st. 1, quoted above. The court must stay within the band; the minimum falls to three months where the sentence may be mitigated. -/
def land238 : Norm Case Nat :=
  { source := kzSource "čl. 238 st. 3"
    scope := fun s => s.land = true ∧ s.anothers = true ∧ s.specialPurpose = true
    exceptions := []
    deontic := .duty fun s m => prisonFromTo (if s.mitigated then 3 else 12) 60 m }

/-- Witness: a public meadow in a national park, fenced off to be kept and used. -/
def witness : Case := { land := true, anothers := true, specialPurpose := true, proclaimed := true, toPossessAndUse := true, mitigated := false }

/-- A house that is a cultural monument: čl. 391 only. -/
def monument : Case := { witness with land := false, specialPurpose := false }

/-- Land with a special purpose that is not proclaimed: čl. 238 only. -/
def notProclaimed : Case := { witness with proclaimed := false }

/-- The witness in words: a person fences off a public meadow in a national park to keep and use it, without mitigating circumstances. The meadow is a natural wealth and a good of general interest
by law and is taken to possess and use it (čl. 391 st. 1); it is another's land in a national park, unlawfully occupied (čl. 238 st. 3). Eight months of prison are within the first band and below the
second, which begins at one year. Each article has cases the other lacks. -/
theorem conflict : GenuineConflict natural391 land238 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, 8, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := monument) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := notProclaimed) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- With mitigation nothing collides: the minimum of čl. 238 st. 3 falls below that of čl. 391. -/
theorem no_collision_if_mitigated (s : Case) (hm : s.mitigated = true) : ¬ Collide natural391 land238 s := by
  intro ⟨_, _, m, hp, hn⟩
  apply hn
  have hp' : 6 ≤ m ∧ m ≤ 60 := hp
  simp only [hm, if_true, prisonFromTo]
  exact ⟨by omega, hp'.2⟩

/-- Čl. 391 st. 1, only for another's land, if all proclaimed land had a special purpose. -/
def natural391Land : Norm Case Nat :=
  { natural391 with scope := fun s => s.land = true ∧ s.anothers = true ∧ s.specialPurpose = true ∧ s.proclaimed = true ∧ s.toPossessAndUse = true }

/-- Not taken: on that reading čl. 391 st. 1 is the special offence and prevails. -/
theorem settled_if_land_compared_apart : Settled natural391Land land238 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, h.2.2.1⟩, notProclaimed, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the offence of `natural391`. -/
structure Fixing where
  first : Bool
  months : Nat

/-- The band of `natural391`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := natural391.source, scope := natural391.scope, exceptions := natural391.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.months }

/-- The band of `land238`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := land238.source, scope := land238.scope, exceptions := land238.exceptions
    deontic := .duty fun s f => f.first = false → prisonFromTo (if s.mitigated then 3 else 12) 60 f.months }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3494
