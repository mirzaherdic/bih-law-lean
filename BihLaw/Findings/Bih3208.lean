import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3208: a firearm against a vessel that does not stop after a signal: the officer 'ima pravo upotrijebiti vatreno oružje' (Zakon o policijskim službenicima Unsko-sanskog kantona čl. 31 st. 2) vs no firearm only to prevent a person's escape (čl. 28 st. 2)

Zakon o policijskim službenicima Unsko-sanskog kantona, official consolidated text (Službeni glasnik Unsko-sanskog kantona 27/24).
Added and formalized in MH-1814, on the readings of BIH-0914 and BIH-1831 (the same model text).

The texts.
* Čl. 31 st. 2 (the right to fire at a pursued vessel that ignores a signal) and čl. 28 st. 2 (the ban): quoted at `vesselPermission` and
  `escapeBan`.
* The general limits on every use of force or of a firearm, read as limits on čl. 31 st. 2 too: čl. 8 st. 1 ('mora biti
  prikladna i proporcionalna'; the least harmful means of st. 2 are taken as part of it), čl. 27 st. 1 ('samo kada je to
  neophodno potrebno'), čl. 29 st. 1 (other means were ineffective or do not guarantee success), čl. 30 st. 1 (not if it would
  endanger the lives of others) and st. 2 (not against a minor). None of them asks for an attack or a danger, so meeting them
  all does not lift the ban of čl. 28 st. 2.
* Unlike the federal law (BIH-1831), the ban has one exception only: none for an arrested person or an escaping convict.

The reading the result turns on (`docs/method/formalizing.md`, "Priority data"; MH-1483).
* Reading 1 (`conflict`): čl. 28 st. 2 is a rule for the uses whose only reason is to prevent an escape ('samo iz razloga').
  The conditions then cross: čl. 31 st. 2 does not depend on the reason, so it also covers a pursued vessel from which the crew
  shoots; čl. 28 st. 2 covers every escape, on land too. One act, no clause on priority: genuine.
* Reading 2 (`settled_if_general_limit`): čl. 28 st. 2 is a limit on every use of a firearm. Čl. 31 st. 2 is then strictly narrower
  and prevails as the special rule for vessels: no defect. For it: čl. 31 is the act's own article on vehicles and vessels,
  and would add almost nothing to čl. 29 st. 2 if its st. 2 gave way. For reading 1: the words 'samo iz razloga' make the
  reason the condition of the ban, the ban lists its own exception and vessels are not in it, and čl. 31 st. 2 has no words that
  set it aside.
* Čl. 27 to 31 do not say which reading is right, so the proof of `conflict` holds on reading 1 only.
* A further doubt: the grounds of čl. 29 st. 2 ('ako nema drugog načina da' avert a threat of death or serious injury, or
  prevent a crime that seriously threatens life) may be read into čl. 31 st. 2; the witness meets none, so that reading removes the
  collision. Not taken: čl. 31 st. 2 gives its own right with its own condition. Čl. 27 st. 2 lists 'sprečavanje bijega'
  among the purposes of force, but only 'ukoliko nije drugačije određeno ovim Zakonom', and čl. 28 st. 2 provides otherwise.

Modelling choices.
* Situation: a police officer's encounter with persons who flee, with the facts the articles name. Conduct: whether the
  officer uses the firearm to stop them.
* Stopping the pursued vessel is preventing the escape of those aboard.
* The own exception of čl. 28 st. 2 and the general limits written in other articles are `Exception`s. 'neophodno potrebno' and
  'prikladna i proporcionalna' are open terms: the theorem holds if the use is judged to meet them. If a use against
  persons who pose no danger could never meet them, čl. 31 st. 2 would allow nothing that čl. 28 st. 2 forbids.
* The warning (čl. 27 st. 3, 29 st. 3) concerns how the firearm is used, not whether; the witness's officer gives it.
-/

namespace BihLaw.Findings.Bih3208

/-- An encounter of a police officer with fleeing persons. -/
structure Encounter where
  /-- The officer carries out police tasks on a waterway ('na morskim ili kopnenim plovnim putevima') (čl. 31 st. 2). -/
  onWaterway : Bool
  /-- A vessel is being pursued ('plovilo za kojim se vrši potjera'). -/
  vesselPursued : Bool
  /-- It was given a visible or audible signal to stop, from a distance at which the signal can undoubtedly be received
  and understood. -/
  signalled : Bool
  /-- It stopped after the signal. -/
  stopped : Bool
  /-- The only reason for using the firearm is to prevent a person's escape (čl. 28 st. 2). -/
  onlyToPreventEscape : Bool
  /-- The firearm is the only way of defence against a direct attack or danger (čl. 28 st. 2, čl. 30 st. 1, 2). -/
  onlyDefence : Bool
  /-- Other means of force were ineffective or do not guarantee success (čl. 29 st. 1). -/
  otherMeansFail : Bool
  /-- The use would endanger the lives of other people (čl. 30 st. 1). -/
  endangersOthers : Bool
  /-- The use is against a minor (čl. 30 st. 2). -/
  againstMinor : Bool
  deriving Repr

/-- Conduct: the officer uses the firearm. -/
abbrev Fires := Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article }

/-- Čl. 27 st. 1: "Policijski službenik može upotrijebiti silu samo kada je to neophodno potrebno i isključivo u mjeri potrebnoj
radi ostvarenja zakonitog cilja." -/
def necessary : OpenTerm Encounter :=
  { term := "neophodno potrebno", source := src "čl. 27 st. 1"
    decidedBy := "the police officer; the director of the Police Administration on review (čl. 32 st. 4); the courts"
    why := "the law gives no criteria for when force is necessary" }

/-- Čl. 8 st. 1: "Primjena policijskih ovlasti mora biti prikladna i proporcionalna potrebi radi koje se poduzima." -/
def proportionate : OpenTerm Encounter :=
  { term := "prikladna i proporcionalna", source := src "čl. 8 st. 1"
    decidedBy := "the police officer; the director of the Police Administration on review (čl. 32 st. 4); the courts"
    why := "the law gives no measure of proportionality" }

/-- The limits that other articles put on every use of force or of a firearm. -/
def generalLimits : List (Exception Encounter) :=
  [{ source := src "čl. 27 st. 1", holds := fun s => ¬ necessary.Holds s },
   { source := src "čl. 8 st. 1", holds := fun s => ¬ proportionate.Holds s },
   { source := src "čl. 29 st. 1", holds := fun s => s.otherMeansFail = false },
   { source := src "čl. 30 st. 1", holds := fun s => s.endangersOthers = true ∧ s.onlyDefence = false },
   { source := src "čl. 30 st. 2", holds := fun s => s.againstMinor = true ∧ s.onlyDefence = false }]

/-- Čl. 31 st. 2: "U toku izvršavanja policijskih zadataka na morskim ili kopnenim plovnim putevima, policijski službenik ima pravo
upotrijebiti vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je upućen vidljiv ili čujan signal
da se zaustavi i to sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal."

Conditions encoded: police tasks on a waterway; a pursued vessel; the signal from such a distance; the vessel did not
stop. Exceptions: `generalLimits`. Allowed: using the firearm. -/
def vesselPermission : Norm Encounter Fires :=
  { source := src "čl. 31 st. 2"
    scope := fun s => s.onWaterway = true ∧ s.vesselPursued = true ∧ s.signalled = true ∧ s.stopped = false
    exceptions := generalLimits
    deontic := .permission fun _ fires => fires = true }

/-- Čl. 28 st. 2, reading 1: "Vatreno i specijalno oružje ne može se koristiti samo iz razloga da bi se spriječio bijeg osobe, osim
ukoliko je to jedini način odbrane od izravnog napada ili opasnosti."

Condition encoded: the only reason is to prevent a person's escape. Exception: the only way of defence against a direct attack
or danger. Compliant: the firearm is not used. -/
def escapeBan : Norm Encounter Fires :=
  { source := src "čl. 28 st. 2"
    scope := fun s => s.onlyToPreventEscape = true
    exceptions :=
      [{ source := src "čl. 28 st. 2 ('osim ukoliko je to jedini način odbrane')", holds := fun s => s.onlyDefence = true }]
    deontic := .duty fun _ fires => fires = false }

/-- Witness: an unarmed adult crew suspected of a property offence speeds away on a lake after a loudspeaker order to stop
given at 50 metres; the other means have failed, nobody attacks, and a shot at the engine endangers no one. -/
def witness : Encounter :=
  { onWaterway := true, vesselPursued := true, signalled := true, stopped := false, onlyToPreventEscape := true,
    onlyDefence := false, otherMeansFail := true,
    endangersOthers := false, againstMinor := false }

theorem permission_applies (h : Determined [necessary, proportionate] witness) : vesselPermission.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [vesselPermission, generalLimits, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact fun hn => hn (h _ (by simp))
  · exact fun hn => hn (h _ (by simp))
  · exact fun hn => Bool.noConfusion hn
  · exact fun hn => Bool.noConfusion hn.1
  · exact fun hn => Bool.noConfusion hn.1

theorem ban_applies : escapeBan.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [escapeBan, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hn => Bool.noConfusion hn

theorem collide (h : Determined [necessary, proportionate] witness) :
    Collide vesselPermission escapeBan witness :=
  ⟨permission_applies h, ban_applies, true, rfl, fun hn => Bool.noConfusion hn⟩

/-- Under čl. 31 st. 2 only: the pursued crew shoots at the officers, who fire back for that reason. -/
def shootingCrew : Encounter := { witness with onlyToPreventEscape := false, onlyDefence := true }

/-- Under čl. 28 st. 2 only: a suspect runs away on land. -/
def onLand : Encounter := { witness with onWaterway := false, vesselPursued := false, signalled := false }

/-- The conditions of the two paragraphs cross. -/
theorem incomparable : ¬ MoreSpecific vesselPermission escapeBan ∧ ¬ MoreSpecific escapeBan vesselPermission :=
  ⟨not_moreSpecific_of (t := shootingCrew) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h),
    not_moreSpecific_of (t := onLand) rfl (fun h => Bool.noConfusion h.1)⟩

/-- The witness in words: on a lake, a boat with an unarmed adult crew suspected of a property offence is ordered by
loudspeaker at 50 metres to stop and speeds away; other means have failed, and the officer can hit the engine without
endangering anyone. The pursued vessel did not stop after the signal, so čl. 31 st. 2 gives the right to use the firearm. The
only reason for the shot is to prevent the crew's escape and nobody is attacked or in danger, so čl. 28 st. 2 forbids it. If the
use is judged necessary and proportionate (čl. 27 st. 1, čl. 8 st. 1; open terms), the act allows and forbids the same shot. One
act, conditions that cross, no clause on priority: on reading 1 of čl. 28 st. 2 (module header) the conflict is genuine. -/
theorem conflict (h : Determined [necessary, proportionate] witness) :
    GenuineConflict vesselPermission escapeBan :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: where the firearm is the only defence against a direct attack or danger, the ban gives way by its own
exception and nothing collides. -/
theorem no_collision_in_defence (s : Encounter) (h : s.onlyDefence = true) :
    ¬ Collide vesselPermission escapeBan s :=
  not_collide_of_defeated_right ⟨_, (List.mem_cons_self _ _), h⟩

/-- Čl. 28 st. 2, reading 2: a limit on every use of a firearm; it is not used where preventing an escape is the only
reason. The same exception. -/
def generalLimit : Norm Encounter Fires :=
  { escapeBan with
    scope := fun _ => True
    deontic := .duty fun s fires => fires = true → s.onlyToPreventEscape = false }

/-- Reading 2 collides on the same boat … -/
theorem collide_if_general_limit (h : Determined [necessary, proportionate] witness) :
    Collide vesselPermission generalLimit witness :=
  ⟨permission_applies h, ⟨trivial, ban_applies.2⟩, true, rfl, fun hn => Bool.noConfusion (hn rfl)⟩

/-- … but čl. 31 st. 2, with no words added to it, is then strictly narrower and prevails as *lex specialis*: no defect. -/
theorem settled_if_general_limit : Settled vesselPermission generalLimit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨onLand, trivial, fun h => Bool.noConfusion h.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3208
