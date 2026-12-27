import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3485: habitual usurer who gains over 50,000 KM or acts in an organised criminal group: three to fifteen years (čl. 235 st. 4) vs two to twelve years (čl. 235 st. 5)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2466.

The law: 'Ko za davanje novca ili drugih potrošnih stvari na zajam ili za vršenje usluge koju učini nekom licu, primi ili ugovori za sebe ili drugog nesrazmjernu imovinsku korist iskorištavajući
njegovo teško imovinsko stanje, teške prilike, nuždu, nedovoljno iskustvo, lakomislenost ili nedovoljnu sposobnost za rasuđivanje oštećenog …' (čl. 235 st. 1). 'Ako je djelom iz stava 1. ovog
člana pribavljena imovinska korist u iznosu koji prelazi 50.000 KM ili je djelo izvršeno od strane organizovane kriminalne grupe, učinilac će se kazniti kaznom zatvora od tri do petnaest godina
i novčanom kaznom.' (st. 4). 'Ko se bavi vršenjem djela zelenaštva, kazniće se kaznom zatvora od dvije do dvanaest godina i novčanom kaznom.' (st. 5).

Modelling choices.
* Whether a gain is 'nesrazmjerna' is for the court: an open term of st. 1, which both paragraphs take over, asked of the loan agreed. The theorem takes it as a hypothesis for the one loan of the witness.
* One act or many. The conduct of čl. 235 st. 5 is worded with a lasting verb ('bavi se vršenjem djela'), and 'kad je radnja krivičnog djela određena trajnim glagolom, krivično djelo postoji ako
  je radnja učinjena jednom ili više puta' (čl. 123 st. 1 tač. 22). So one act by a person who lives from such acts falls under čl. 235 st. 5, and several acts are one offence. The
  witness is one such act, not a sum of acts. Were čl. 235 st. 4 and čl. 235 st. 5 two offences (čl. 56 st. 1), each band would bound its own sentence: `no_collision_if_two`. Not read so:
  the paragraphs are forms of one offence, and the act of čl. 235 st. 5 is the very act that čl. 235 st. 4 grades.
* A continuing offence (čl. 57) that covers different forms 'će se pravno kvalifikovati kao najteže od tih krivičnih djela' (st. 3), here čl. 235 st. 4. Written as an exception of čl. 235 st. 5:
  `no_collision_if_continuing`. It speaks of several acts joined into one whole and does not reach the witness.
* Which paragraph gives way? The article has no word for it. St. 5 speaks of 'djela zelenaštva', the offence of the whole article,
  and st. 4 of 'djelom iz stava 1'; neither names the other. Were st. 5 the special rule, living from usury would lower the ceiling from fifteen years to twelve and the floor from three to two.
  Both readings that would order them are proved as controls: `no_collision_if_graver_prevails` and `no_collision_if_habit_prevails`. As in BIH-2232 (two grounds of one article of
  the FBiH code), an unwritten priority is not supplied; a court may supply it, and that is the main doubt.
* Priority: one act, so posterior does not order them; the conditions cross (one loan can bring the sum, and habitual usury can stay small), so specialis does not either.
* Conduct: the main punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission to choose within it, the other
  the duty to stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 53, 54) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
* Both paragraphs add a fine to the prison sentence; it is the same in both and left out.
-/

namespace BihLaw.Findings.Bih3485

/-- Conduct: the prison sentence determined for the act, in months. -/
structure Punishment where
  months : Nat
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prison (lo hi : Nat) (p : Punishment) : Prop := lo ≤ p.months ∧ p.months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- A loan, or a service for which a gain is taken. -/
structure Loan where
  /-- Money or other consumable things lent, or the value of the service, in KM. -/
  lent : Nat
  /-- The gain received or agreed for it, in KM. -/
  agreedGain : Nat
  /-- The lender exploits the other's hard financial state, need, inexperience, recklessness or weak judgement (st. 1). -/
  exploits : Bool
  deriving DecidableEq, Repr

structure Case where
  loan : Loan
  /-- The gain obtained by the act so far, in KM ('pribavljena', st. 4). -/
  obtained : Nat
  /-- The act was done by an organised criminal group (st. 4; čl. 123 st. 1 tač. 10). -/
  organisedGroup : Bool
  /-- The person lives from such acts ('bavi se vršenjem', st. 5). -/
  livesFromIt : Bool
  /-- The act is part of several acts joined into one continuing offence (čl. 57 st. 1). -/
  continuing : Bool
  deriving Repr

/-- The gain that makes a loan usury. -/
def disproportionate : OpenTerm Loan :=
  { term := "nesrazmjernu imovinsku korist"
    source := kzSource "čl. 235 st. 1"
    decidedBy := "the court trying the case"
    why := "the law sets no rate or amount from which a gain is out of proportion to the loan" }

/-- The offence of usury (st. 1), which both paragraphs take over. -/
def Usury (s : Case) : Prop := s.loan.exploits = true ∧ disproportionate.Holds s.loan

/-- čl. 235 st. 4, quoted above. The court may impose any sentence of the band. -/
def graver : Norm Case Punishment :=
  { source := kzSource "čl. 235 st. 4"
    scope := fun s => Usury s ∧ (50000 < s.obtained ∨ s.organisedGroup = true)
    deontic := .permission fun _ p => prison 36 180 p }

/-- Čl. 57 st. 3: a continuing offence that covers different forms of the offence is judged as the gravest of them. -/
def continuingOffence : Exception Case :=
  { source := kzSource "čl. 57 st. 3", holds := fun s => s.continuing = true ∧ graver.scope s }

/-- čl. 235 st. 5, quoted above. The court must stay within the band. -/
def habitual : Norm Case Punishment :=
  { source := kzSource "čl. 235 st. 5"
    scope := fun s => Usury s ∧ s.livesFromIt = true
    exceptions := [continuingOffence]
    deontic := .duty fun _ p => prison 24 144 p }

/-- Witness: a person who lives from usury lends 40,000 KM to someone whose house is about to be sold for debts, takes back that sum and 60,000 KM more. -/
def witness : Case :=
  { loan := { lent := 40000, agreedGain := 60000, exploits := true }, obtained := 60000, organisedGroup := false, livesFromIt := true, continuing := false }

/-- The same loan by a person who never gave another: st. 4 only. -/
def singleAct : Case := { witness with livesFromIt := false }

/-- The same loan, of whose gain only 5,000 KM have been paid so far: st. 5 only. -/
def smallHabit : Case := { witness with obtained := 5000 }

theorem habitual_applies (h : Determined [disproportionate] witness.loan) : habitual.applies witness :=
  ⟨⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, rfl⟩, by
    intro e he hc
    cases List.mem_singleton.1 he
    exact Bool.noConfusion hc.1⟩

/-- The witness in words: a person who lives from lending at usurious terms gains 60,000 KM from one loan to a person in need. If the court finds that gain out of proportion, the act is usury with a gain over 50,000 KM
(st. 4) and an act of one who lives from usury (st. 5). Fourteen years of prison are within the band of st. 4 and above the ceiling of st. 5, twelve years. -/
theorem conflict (h : Determined [disproportionate] witness.loan) : GenuineConflict graver habitual :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, Or.inl (by decide)⟩, habitual_applies h, ⟨168⟩, ⟨by decide, by decide⟩, fun hb => absurd hb.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := singleAct) ⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, Or.inl (by decide)⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := smallHabit) ⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, rfl⟩ (fun h => h.2.elim (fun h => absurd h (by decide)) (fun h => Bool.noConfusion h)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- Acts joined into one continuing offence are judged by čl. 235 st. 4 alone. -/
theorem no_collision_if_continuing (s : Case) (hc : s.continuing = true) : ¬ Collide graver habitual s :=
  fun h => h.2.1.2 continuingOffence (List.mem_singleton.2 rfl) ⟨hc, h.1.1⟩

/-- čl. 235 st. 5 if the graver form took every case it describes. -/
def habitualIfGraverPrevails : Norm Case Punishment :=
  { habitual with exceptions := [{ source := kzSource "čl. 235 st. 4", holds := graver.scope }] }

theorem no_collision_if_graver_prevails (s : Case) : ¬ Collide graver habitualIfGraverPrevails s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

/-- čl. 235 st. 4 if čl. 235 st. 5 were the special rule for everyone who lives from such acts. -/
def graverIfHabitPrevails : Norm Case Punishment :=
  { graver with exceptions := [{ source := kzSource "čl. 235 st. 5", holds := habitual.scope }] }

theorem no_collision_if_habit_prevails (s : Case) : ¬ Collide graverIfHabitPrevails habitual s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 235 st. 4. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 235 st. 4, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := graver.source, scope := graver.scope, exceptions := graver.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prison 36 180 f.punishment }

/-- The band of čl. 235 st. 5, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := habitual.source, scope := habitual.scope, exceptions := habitual.exceptions
    deontic := .duty fun _ f => f.first = false → prison 24 144 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3485
