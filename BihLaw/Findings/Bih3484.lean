import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3484: extortion that causes a death, by a person who lives from extortion for reward: at least eight years (čl. 232 st. 5) vs three to twenty years (čl. 232 st. 6)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2466.

The law: 'Ko u namjeri da sebi ili drugom pribavi protivpravnu imovinsku korist, silom ili prijetnjom prinudi drugog da nešto učini ili ne učini na štetu svoje ili tuđe imovine …' (čl. 232
st. 1). 'Ako je krivičnim djelom iznude prouzrokovana smrt nekog lica, učinilac će se kazniti kaznom zatvora najmanje osam godina.' (st. 5). 'Ko se za nagradu bavi vršenjem djela iz ovog
člana, kazniće se kaznom zatvora od tri do dvadeset godina.' (st. 6). 'Kazna zatvora ne može biti kraća od tri mjeseca, ni duža od trideset godina.' (čl. 46 st. 1).

Modelling choices.
* 'Najmanje osam godina' ends at the general maximum of thirty years (čl. 46 st. 1): 96 to 360 months.
* The death. Čl. 34 lets the penalty for a graver consequence be imposed where the person was negligent as to it, 'a izuzetno i umišljajno ako time nisu ostvarena obilježja nekog drugog
  krivičnog djela'. Both are conditions of st. 5 here. The witness is negligent.
* One act or many. The conduct of čl. 232 st. 6 is worded with a lasting verb ('bavi se vršenjem djela'), and 'kad je radnja krivičnog djela određena trajnim glagolom, krivično djelo postoji ako
  je radnja učinjena jednom ili više puta' (čl. 123 st. 1 tač. 22). So one act by a person who lives from such acts falls under čl. 232 st. 6, and several acts are one offence. The
  witness is one such act, not a sum of acts. Were čl. 232 st. 5 and čl. 232 st. 6 two offences (čl. 56 st. 1), each band would bound its own sentence: `no_collision_if_two`. Not read so:
  the paragraphs are forms of one offence, and the act of čl. 232 st. 6 is the very act that čl. 232 st. 5 grades.
* A continuing offence (čl. 57) that covers different forms 'će se pravno kvalifikovati kao najteže od tih krivičnih djela' (st. 3), here čl. 232 st. 5. Written as an exception of čl. 232 st. 6:
  `no_collision_if_continuing`. It speaks of several acts joined into one whole and does not reach the witness.
* Which paragraph gives way? The article has no word for it. St. 6 speaks of 'djela iz ovog člana' and so takes in the deadly
  extortion of st. 5 (st. 4 names 'st. 1, 2. i 3.' where it means only some); that puts the case under both, and does not say that st. 5 stops applying. Were st. 6 the special rule, acting for reward
  and as a living would lower the ceiling for a death from thirty years to twenty.
  Both readings that would order them are proved as controls: `no_collision_if_graver_prevails` and `no_collision_if_habit_prevails`. As in BIH-2232 (two grounds of one article of
  the FBiH code), an unwritten priority is not supplied; a court may supply it, and that is the main doubt.
* Priority: one act, so posterior does not order them; the conditions cross (a death can come from a single extortion, and most habitual extortion kills nobody), so specialis does not either.
* Conduct: the main punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission to choose within it, the other
  the duty to stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 53, 54) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
-/

namespace BihLaw.Findings.Bih3484

/-- Conduct: the prison sentence determined for the act, in months. -/
structure Punishment where
  months : Nat
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prison (lo hi : Nat) (p : Punishment) : Prop := lo ≤ p.months ∧ p.months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- An act of a person against another's property interests. -/
structure Case where
  /-- With the aim of an unlawful gain for themselves or another (st. 1). -/
  aimOfGain : Bool
  /-- By force or threat the person makes another do or omit something (st. 1). -/
  forces : Bool
  /-- To the detriment of that person's or another's property (st. 1). -/
  harmsProperty : Bool
  /-- The extortion caused someone's death (st. 5). -/
  death : Bool
  /-- Negligent as to the death (čl. 34). -/
  negligentAsToDeath : Bool
  /-- The person intended the death (čl. 34). -/
  intendedDeath : Bool
  /-- With that intent the act has the elements of another offence (čl. 34), as murder. -/
  otherOffence : Bool
  /-- The person lives from such acts ('bavi se vršenjem', st. 6). -/
  livesFromIt : Bool
  /-- They do so for reward ('za nagradu', st. 6). -/
  forReward : Bool
  /-- The act is part of several acts joined into one continuing offence (čl. 57 st. 1). -/
  continuing : Bool
  deriving Repr

/-- The offence of extortion (st. 1), which every paragraph takes over. -/
def Extortion (s : Case) : Prop := s.aimOfGain = true ∧ s.forces = true ∧ s.harmsProperty = true

/-- čl. 232 st. 5, quoted above. The court may impose any sentence of the band. -/
def graver : Norm Case Punishment :=
  { source := kzSource "čl. 232 st. 5"
    scope := fun s => Extortion s ∧ s.death = true ∧ (s.negligentAsToDeath = true ∨ (s.intendedDeath = true ∧ s.otherOffence = false))
    deontic := .permission fun _ p => prison 96 360 p }

/-- Čl. 57 st. 3: a continuing offence that covers different forms of the offence is judged as the gravest of them. -/
def continuingOffence : Exception Case :=
  { source := kzSource "čl. 57 st. 3", holds := fun s => s.continuing = true ∧ graver.scope s }

/-- čl. 232 st. 6, quoted above. The court must stay within the band. -/
def habitual : Norm Case Punishment :=
  { source := kzSource "čl. 232 st. 6"
    scope := fun s => Extortion s ∧ s.livesFromIt = true ∧ s.forReward = true
    exceptions := [continuingOffence]
    deontic := .duty fun _ p => prison 36 240 p }

/-- Witness: a debt collector who lives from extortion for reward threatens a debtor with a beating; the debtor runs off across a road in panic and is killed by a car. -/
def witness : Case :=
  { aimOfGain := true, forces := true, harmsProperty := true, death := true, negligentAsToDeath := true, intendedDeath := false, otherOffence := false,
    livesFromIt := true, forReward := true, continuing := false }

/-- The same by a person who does it once, for themselves: st. 5 only. -/
def singleAct : Case := { witness with livesFromIt := false, forReward := false }

/-- The same and nobody dies: st. 6 only. -/
def smallHabit : Case := { witness with death := false }

theorem habitual_applies : habitual.applies witness :=
  ⟨⟨⟨rfl, rfl, rfl⟩, rfl, rfl⟩, by
    intro e he hc
    cases List.mem_singleton.1 he
    exact Bool.noConfusion hc.1⟩

/-- The witness in words: a hired debt collector who lives from extortion threatens a debtor so that they pay; the debtor flees in panic across a road and is killed, which the collector should have foreseen. The
extortion caused a death (st. 5), and it is an act of this article by a person who lives from such acts for reward (st. 6). Twenty-five years of prison are within the band of st. 5 and above
the ceiling of st. 6, twenty years. -/
theorem conflict : GenuineConflict graver habitual :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl, Or.inl rfl⟩, habitual_applies, ⟨300⟩, ⟨by decide, by decide⟩, fun hb => absurd hb.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := singleAct) ⟨⟨rfl, rfl, rfl⟩, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := smallHabit) ⟨⟨rfl, rfl, rfl⟩, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- Acts joined into one continuing offence are judged by čl. 232 st. 5 alone. -/
theorem no_collision_if_continuing (s : Case) (hc : s.continuing = true) : ¬ Collide graver habitual s :=
  fun h => h.2.1.2 continuingOffence (List.mem_singleton.2 rfl) ⟨hc, h.1.1⟩

/-- čl. 232 st. 6 if the graver form took every case it describes. -/
def habitualIfGraverPrevails : Norm Case Punishment :=
  { habitual with exceptions := [{ source := kzSource "čl. 232 st. 5", holds := graver.scope }] }

theorem no_collision_if_graver_prevails (s : Case) : ¬ Collide graver habitualIfGraverPrevails s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

/-- čl. 232 st. 5 if čl. 232 st. 6 were the special rule for everyone who lives from such acts. -/
def graverIfHabitPrevails : Norm Case Punishment :=
  { graver with exceptions := [{ source := kzSource "čl. 232 st. 6", holds := habitual.scope }] }

theorem no_collision_if_habit_prevails (s : Case) : ¬ Collide graverIfHabitPrevails habitual s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 232 st. 5. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 232 st. 5, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := graver.source, scope := graver.scope, exceptions := graver.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prison 96 360 f.punishment }

/-- The band of čl. 232 st. 6, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := habitual.source, scope := habitual.scope, exceptions := habitual.exceptions
    deontic := .duty fun _ f => f.first = false → prison 36 240 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3484
