import BihLaw.Defeasible

/-!
# BIH-4191: a pardon the pardon law excludes (RS Zakon o pomilovanju čl. 4, 6 st. 2, 8 st. 2) vs the President of the Republic grants pardons (Ustav Republike Srpske čl. 80 st. 1 tač. 5)

Formalized in MH-3673. The result rests on a reading of the Constitution, which is an inference: no clause says it.

**The pardon law** ("P", Službeni glasnik Republike Srpske 31/25):
* čl. 2 st. 1: the President of the Republic pardons. Čl. 2 st. 2, 3: for sanctions of a court in Republika Srpska and the legal consequences of a conviction, by full or partial release, a milder sentence, deletion of the conviction, or ending or
  shortening a legal consequence or a security measure (`Form`).
* čl. 4 st. 1: 'Помиловање се не може дати за кривична дјела геноцида, ратног злочина, злочина против човјечности, нити за кривична дјела прописана Кривичним закоником …: обљуба са дјететом млађим од петнаест година (члан 172), искориштавање дјеце
  за порнографију (члан 175), навођење дјетета на проституцију (члан 180), као и за кривична дјела из Главе XXIII'.
* čl. 4 st. 2: six security measures may be neither ended nor shortened. Čl. 6 st. 2: 'Помиловањем се не може брисати осуда на казну доживотног затвора и осуда за кривично дјело учињено на штету полног интегритета дјетета.'
* čl. 8 st. 2: on life imprisonment 'помиловање се не може дати прије него што је издржало двадесет пет година затвора' (also Krivični zakonik čl. 101 st. 2).

**The Constitution**, čl. 80 st. 1: 'Predsjednik Republike: … 5) daje pomilovanja;'. Nothing else in it speaks of pardons.

**Readings** (`Reading`):
* `.ownPower`, the theorem's: the Constitution gives the President the decision whom to pardon, and a law may order the procedure but not take cases away. Grounds: (1) the next item writes the reference to a law where it is meant, 'dodjeljuje
  odlikovanja i priznanja utvrđena zakonom', as do čl. 80 st. 3 tač. 1 and čl. 70 st. 1 tač. 8, 9, 11; (2) the Assembly has its own means of mercy, 'daje amnestiju' (čl. 70 st. 1 tač. 10), under the division of powers of čl. 69; (3) the Constitution
  of the Federation shows how a constitution writes such a limit: pardons 'osim za ratne zločine, zločine protiv čovječnosti i genocida' (čl. IV.B.7 a) VI). Support from outside: the Constitutional Court of Macedonia (U.br. 19/2016, 16 March 2016)
  annulled exclusions of offences from pardon, although that Constitution has the President pardon in accordance with a law. It binds nobody here.
* `.officeOnly`: čl. 80 only says which organ pardons, and the laws say what a pardon is and when it may be given: the Republic regulates 'organizaciju, nadležnosti i rad državnih organa' (čl. 68 tač. 10). Then P draws the limits of the power and
  nothing collides (`no_collision_if_office_only`).

No decision of the Constitutional Court of Republika Srpska on this was found: the keyword search of its site returned none for the pardon law.

**Priority.** Čl. 108 st. 1: laws must agree with the Constitution. It is the norm to apply (`constitution_prevails`); that does not cure the law.
-/

namespace BihLaw.Findings.Bih4191

open BihLaw

inductive Offence where
  /-- genocide, war crime, crime against humanity -/
  | internationalCrime
  /-- Krivični zakonik čl. 172, 175 or 180 -/
  | listedAgainstChild
  /-- another offence against the sexual integrity of a child -/
  | otherAgainstChild
  /-- Krivični zakonik, chapter XXIII -/
  | terrorism
  | other
  deriving Repr, DecidableEq

/-- What the pardon would do (P čl. 3 st. 1). -/
inductive Form where
  | release
  | milderSentence
  | deletion
  | legalConsequence
  /-- ending or shortening a security measure; `isProtected`: one of the six of čl. 4 st. 2 -/
  | securityMeasure (isProtected : Bool)
  deriving Repr, DecidableEq

/-- A pardon asked for by a person finally sentenced by a court in Republika Srpska (P čl. 2 st. 2, 8 st. 1). -/
structure Request where
  offence : Offence
  form : Form
  lifeSentence : Bool
  /-- full years of prison served -/
  yearsServed : Nat
  deriving Repr

/-- Whether the President grants it. -/
abbrev Grants := Bool

def pardonSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o pomilovanju", gazette := "Službeni glasnik Republike Srpske 31/25", article }

def ustavSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05, 48/11", article }

/-- A ban of P: in the cases of `scope` no pardon is given. -/
def ban (article : String) (scope : Request → Prop) : Norm Request Grants :=
  { source := pardonSource article, scope, deontic := .duty fun _ c => c = false }

/-- P čl. 4 st. 1 (quoted above): no pardon in any form for the listed offences. -/
def excludedOffences : Norm Request Grants :=
  ban "čl. 4 st. 1" fun s => s.offence = .internationalCrime ∨ s.offence = .listedAgainstChild ∨ s.offence = .terrorism

/-- P čl. 4 st. 2: the six security measures stay. -/
def protectedMeasures : Norm Request Grants := ban "čl. 4 st. 2" fun s => s.form = .securityMeasure true

/-- P čl. 6 st. 2 (quoted above): these convictions are not deleted. -/
def noDeletion : Norm Request Grants :=
  ban "čl. 6 st. 2" fun s => s.form = .deletion ∧ (s.lifeSentence = true ∨ s.offence = .listedAgainstChild ∨ s.offence = .otherAgainstChild)

/-- P čl. 8 st. 2 (quoted above): on life imprisonment not before twenty-five years. -/
def lifeTooEarly : Norm Request Grants := ban "čl. 8 st. 2" fun s => s.lifeSentence = true ∧ s.yearsServed < 25

inductive Reading where
  | ownPower
  | officeOnly
  deriving Repr, DecidableEq

/-- Some ban of P covers the request. -/
def Excluded (s : Request) : Prop := excludedOffences.scope s ∨ protectedMeasures.scope s ∨ noDeletion.scope s ∨ lifeTooEarly.scope s

/-- Ustav RS čl. 80 st. 1 tač. 5 (quoted above). No condition of its own. Allowed: to grant the pardon. On the second reading the cases the law excludes are an exception. -/
def presidentPardons (r : Reading) : Norm Request Grants :=
  { source := ustavSource "čl. 80 st. 1 tač. 5"
    scope := fun _ => True
    exceptions := [{ source := pardonSource "čl. 4, 6 st. 2, 8 st. 2", holds := fun s => r = .officeOnly ∧ Excluded s }]
    deontic := .permission fun _ c => c = true }

theorem president_applies (s : Request) : (presidentPardons .ownPower).applies s := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [presidentPardons, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Reading.noConfusion h.1

/-- Every ban of P that has a case collides with the President's own power. -/
theorem ban_conflict (article : String) (scope : Request → Prop) (s : Request) (h : scope s) :
    GenuineConflict (ban article scope) (presidentPardons .ownPower) :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl h, president_applies s, true, rfl, fun hc => Bool.noConfusion hc⟩,
    unsettled_of_rank_ne (fun hr => Rank.noConfusion hr) (fun hy => hy) (fun hy => hy)⟩

/-- A person sentenced under Krivični zakonik čl. 175, one year of the sentence left. -/
def witness : Request := ⟨.listedAgainstChild, .release, false, 4⟩

/-- The witness in words: a person sentenced by a court in Republika Srpska under Krivični zakonik čl. 175 (child pornography) has fallen gravely ill after four years in prison and asks to be released from the rest. The President wants to grant it.
P čl. 4 st. 1 forbids every pardon for this offence. The Constitution has the President grant pardons and names no case it takes away. -/
theorem conflict : GenuineConflict excludedOffences (presidentPardons .ownPower) :=
  ban_conflict _ _ witness (.inr (.inl rfl))

/-- The same for deleting a conviction for another offence against a child. -/
theorem conflict_deletion : GenuineConflict noDeletion (presidentPardons .ownPower) :=
  ban_conflict _ _ ⟨.otherAgainstChild, .deletion, false, 1⟩ ⟨rfl, .inr (.inr rfl)⟩

/-- The same for a life sentence after ten years. -/
theorem conflict_life : GenuineConflict lifeTooEarly (presidentPardons .ownPower) :=
  ban_conflict _ _ ⟨.other, .milderSentence, true, 10⟩ ⟨rfl, by decide⟩

/-- The same for a protected security measure. -/
theorem conflict_measure : GenuineConflict protectedMeasures (presidentPardons .ownPower) :=
  ban_conflict _ _ ⟨.other, .securityMeasure true, false, 1⟩ rfl

/-- In one legal order the Constitution is the norm to apply (čl. 108 st. 1). -/
theorem constitution_prevails : Prevails (presidentPardons .ownPower) excludedOffences witness :=
  (superior_beats_posterior (a := presidentPardons .ownPower) (b := excludedOffences) rfl (by decide) (fun hy => hy) (fun ho => ho)
    (president_applies _) (Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)))).2

/-! ## Controls -/

/-- If čl. 80 only names the organ and the law draws the limits, none of the four bans collides with it. -/
theorem no_collision_if_office_only (s : Request) :
    ¬ Collide excludedOffences (presidentPardons .officeOnly) s ∧ ¬ Collide protectedMeasures (presidentPardons .officeOnly) s ∧
    ¬ Collide noDeletion (presidentPardons .officeOnly) s ∧ ¬ Collide lifeTooEarly (presidentPardons .officeOnly) s := by
  have key : Excluded s → (presidentPardons .officeOnly).Defeated s := fun h => ⟨_, List.mem_cons_self _ _, rfl, h⟩
  exact ⟨fun hc => not_collide_of_defeated_right (key (.inl hc.1.1)) hc,
    fun hc => not_collide_of_defeated_right (key (.inr (.inl hc.1.1))) hc,
    fun hc => not_collide_of_defeated_right (key (.inr (.inr (.inl hc.1.1)))) hc,
    fun hc => not_collide_of_defeated_right (key (.inr (.inr (.inr hc.1.1)))) hc⟩

/-- Where P excludes nothing, nothing collides. -/
theorem no_ban_outside (s : Request) (h : ¬ Excluded s) : ¬ excludedOffences.applies s ∧ ¬ lifeTooEarly.applies s :=
  ⟨fun ha => h (.inl ha.1), fun ha => h (.inr (.inr (.inr ha.1)))⟩

end BihLaw.Findings.Bih4191
