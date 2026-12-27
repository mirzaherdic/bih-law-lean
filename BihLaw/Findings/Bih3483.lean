import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3483: habitual organiser of unlicensed games of chance with a considerable gain: one to eight years (čl. 231 st. 3) vs one to five years (čl. 231 st. 5)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2466.

The law: 'Ko u namjeri da sebi ili drugom pribavi imovinsku korist, organizuje, učestvuje ili pomaže pri organizovanju igara na sreću za koje nije izdata dozvola nadležnog organa …' (čl. 231 st. 1; st. 2:
the same penalty for games in which players pay in and gain only if further players join). 'Ako je usljed djela iz st. 1. i 2. ovog člana ostvarena znatna imovinska korist ili je nanesena znatna
imovinska šteta, učinilac će se kazniti kaznom zatvora od jedne do osam godina i novčanom kaznom.' (st. 3). 'Ko se bavi vršenjem djela iz ovog člana, kazniće se kaznom zatvora od jedne do pet
godina i novčanom kaznom.' (st. 5).

Modelling choices.
* When a gain or damage is 'znatna' the code does not say (čl. 248 st. 2 and čl. 358 st. 2 use the word too, also without an amount): an open term, asked of the amount. The theorem takes it as a hypothesis for the gain of the witness.
* One act or many. The conduct of čl. 231 st. 5 is worded with a lasting verb ('bavi se vršenjem djela'), and 'kad je radnja krivičnog djela određena trajnim glagolom, krivično djelo postoji ako
  je radnja učinjena jednom ili više puta' (čl. 123 st. 1 tač. 22). So one act by a person who lives from such acts falls under čl. 231 st. 5, and several acts are one offence. The
  witness is one such act, not a sum of acts. Were čl. 231 st. 3 and čl. 231 st. 5 two offences (čl. 56 st. 1), each band would bound its own sentence: `no_collision_if_two`. Not read so:
  the paragraphs are forms of one offence, and the act of čl. 231 st. 5 is the very act that čl. 231 st. 3 grades.
* A continuing offence (čl. 57) that covers different forms 'će se pravno kvalifikovati kao najteže od tih krivičnih djela' (st. 3), here čl. 231 st. 3. Written as an exception of čl. 231 st. 5:
  `no_collision_if_continuing`. It speaks of several acts joined into one whole and does not reach the witness.
* Which paragraph gives way? The article has no word for it. St. 5 speaks of 'djela iz ovog člana' and so takes in the acts of
  st. 3; that puts the case under both, and does not say that st. 3 stops applying. Were st. 5 the special rule, living from such acts would lower the ceiling for the same gain from eight
  years to five.
  Both readings that would order them are proved as controls: `no_collision_if_graver_prevails` and `no_collision_if_habit_prevails`. As in BIH-2232 (two grounds of one article of
  the FBiH code), an unwritten priority is not supplied; a court may supply it, and that is the main doubt.
* Priority: one act, so posterior does not order them; the conditions cross (a single act can bring the gain, and an occupation can bring little), so specialis does not either.
* Conduct: the main punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission to choose within it, the other
  the duty to stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 53, 54) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
* Both paragraphs add a fine to the prison sentence; it is the same in both and left out.
-/

namespace BihLaw.Findings.Bih3483

/-- Conduct: the prison sentence determined for the act, in months. -/
structure Punishment where
  months : Nat
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prison (lo hi : Nat) (p : Punishment) : Prop := lo ≤ p.months ∧ p.months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- What is organised: games of chance without a licence (st. 1), or games in which players gain only if further players join (st. 2). -/
inductive Game where
  | unlicensed
  | chain
  | licensed
  deriving DecidableEq, Repr

structure Case where
  game : Game
  /-- With the aim of a gain for themselves or another (st. 1; in st. 2 an unlawful one). -/
  aimOfGain : Bool
  /-- The person organises the games, or takes part or helps in organising them. -/
  organises : Bool
  /-- The gain made by the act, in KM (st. 3). -/
  gain : Nat
  /-- The damage done by the act, in KM (st. 3). -/
  damage : Nat
  /-- The person lives from such acts ('bavi se vršenjem', st. 5). -/
  livesFromIt : Bool
  /-- The act is part of several acts joined into one continuing offence (čl. 57 st. 1). -/
  continuing : Bool
  deriving Repr

/-- The size of the gain or damage, in KM, that makes the graver form. -/
def considerable : OpenTerm Nat :=
  { term := "znatna"
    source := kzSource "čl. 231 st. 3"
    decidedBy := "the court trying the case"
    why := "the code sets no amount from which a gain or damage is considerable" }

/-- The offence of st. 1 or 2, which both paragraphs take over. -/
def Organising (s : Case) : Prop := s.game ≠ .licensed ∧ s.aimOfGain = true ∧ s.organises = true

/-- čl. 231 st. 3, quoted above. The court may impose any sentence of the band. -/
def graver : Norm Case Punishment :=
  { source := kzSource "čl. 231 st. 3"
    scope := fun s => Organising s ∧ ((0 < s.gain ∧ considerable.Holds s.gain) ∨ (0 < s.damage ∧ considerable.Holds s.damage))
    deontic := .permission fun _ p => prison 12 96 p }

/-- Čl. 57 st. 3: a continuing offence that covers different forms of the offence is judged as the gravest of them. -/
def continuingOffence : Exception Case :=
  { source := kzSource "čl. 57 st. 3", holds := fun s => s.continuing = true ∧ graver.scope s }

/-- čl. 231 st. 5, quoted above. The court must stay within the band. -/
def habitual : Norm Case Punishment :=
  { source := kzSource "čl. 231 st. 5"
    scope := fun s => Organising s ∧ s.livesFromIt = true
    exceptions := [continuingOffence]
    deontic := .duty fun _ p => prison 12 60 p }

/-- Witness: a person who lives from unlicensed betting runs a betting shop without a licence and makes 300,000 KM with it. -/
def witness : Case :=
  { game := .unlicensed, aimOfGain := true, organises := true, gain := 300000, damage := 0, livesFromIt := true, continuing := false }

/-- The same by a person who does it once: st. 3 only. -/
def singleAct : Case := { witness with livesFromIt := false }

/-- The same without any gain or damage: st. 5 only. -/
def smallHabit : Case := { witness with gain := 0 }

theorem habitual_applies : habitual.applies witness :=
  ⟨⟨⟨by decide, rfl, rfl⟩, rfl⟩, by
    intro e he hc
    cases List.mem_singleton.1 he
    exact Bool.noConfusion hc.1⟩

/-- The witness in words: a person who lives from unlicensed betting runs a betting shop without a licence and makes 300,000 KM with it. If the court finds that gain considerable, the act is one of st. 1 with
a considerable gain (st. 3), and an act of this article by one who lives from such acts (st. 5). Six years of prison are within the band of st. 3 and above the ceiling of st. 5, five years. -/
theorem conflict (h : Determined [considerable] witness.gain) : GenuineConflict graver habitual :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, rfl, rfl⟩, Or.inl ⟨by decide, h _ (List.mem_singleton.2 rfl)⟩⟩, habitual_applies, ⟨72⟩, ⟨by decide, by decide⟩, fun hb => absurd hb.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := singleAct) ⟨⟨by decide, rfl, rfl⟩, Or.inl ⟨by decide, h _ (List.mem_singleton.2 rfl)⟩⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := smallHabit) ⟨⟨by decide, rfl, rfl⟩, rfl⟩ (fun h => h.2.elim (fun h => absurd h.1 (by decide)) (fun h => absurd h.1 (by decide))))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- Acts joined into one continuing offence are judged by čl. 231 st. 3 alone. -/
theorem no_collision_if_continuing (s : Case) (hc : s.continuing = true) : ¬ Collide graver habitual s :=
  fun h => h.2.1.2 continuingOffence (List.mem_singleton.2 rfl) ⟨hc, h.1.1⟩

/-- čl. 231 st. 5 if the graver form took every case it describes. -/
def habitualIfGraverPrevails : Norm Case Punishment :=
  { habitual with exceptions := [{ source := kzSource "čl. 231 st. 3", holds := graver.scope }] }

theorem no_collision_if_graver_prevails (s : Case) : ¬ Collide graver habitualIfGraverPrevails s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

/-- čl. 231 st. 3 if čl. 231 st. 5 were the special rule for everyone who lives from such acts. -/
def graverIfHabitPrevails : Norm Case Punishment :=
  { graver with exceptions := [{ source := kzSource "čl. 231 st. 5", holds := habitual.scope }] }

theorem no_collision_if_habit_prevails (s : Case) : ¬ Collide graverIfHabitPrevails habitual s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 231 st. 3. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 231 st. 3, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := graver.source, scope := graver.scope, exceptions := graver.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prison 12 96 f.punishment }

/-- The band of čl. 231 st. 5, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := habitual.source, scope := habitual.scope, exceptions := habitual.exceptions
    deontic := .duty fun _ f => f.first = false → prison 12 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3483
