import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0854: a firearm against a vessel that does not stop after a signal: the officer 'ima pravo upotrijebiti vatreno oružje' (Zakon o policijskim službenicima Kantona Sarajevo čl. 31 st. 2) vs no firearm only to prevent a person's escape (čl. 28 st. 2)

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, with 26/19, 39/20 and 18/26
applied in `corpus/`; no official consolidation; no amending law touches čl. 27 to 31). Formalized in MH-824, on the
readings of BIH-0687 (Tuzlanski) and its counterparts in other cantons.

The texts.
* Čl. 31 st. 2: 'U toku izvršavanja policijskih zadataka na plovnim putevima, policijski službenik ima pravo
  upotrijebiti vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je upućen vidljiv ili
  čujan signal da se zaustavi i to sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal.'
* Čl. 28 st. 2: 'Vatreno oružje i specijalne vrste oružja ne mogu se koristiti samo iz razloga da bi se spriječio bijeg
  lica, osim ukoliko je to jedini način odbrane od izravnog napada ili opasnosti ili se radi o bijegu lica lišenog
  slobode ili osuđenog lica koje bježi iz ustanove za izvršavanje krivičnih sankcija.' The last two exceptions are not
  in the other cantons' texts.
* The general limits on every use of force or of a firearm, read as limits on čl. 31 st. 2 too: čl. 8 st. 1 ('mora biti
  prikladna i proporcionalna'), čl. 27 st. 1 ('samo kada je to neophodno potrebno'), čl. 29 st. 1 (other means were
  ineffective or do not guarantee success), čl. 30 st. 1 (not if it would endanger the lives of others) and st. 2 (not
  against a minor). None of them asks for an attack or a danger, so meeting them all does not lift the ban of čl. 28
  st. 2.

Why no priority rule decides.
* One act, so no *lex posterior*, and neither article refers to the other or says which prevails. Čl. 27 st. 3 lists
  'sprečavanje bijega' among the purposes for which any means of force may be used; čl. 28 ('Izuzeće od upotrebe
  određenih sredstava sile') takes firearms out of it, so it does not lift the ban.
* *Lex specialis*: the conditions cross. Čl. 31 st. 2 does not depend on the reason for the use, so it also covers a
  pursued vessel from which the crew shoots. Čl. 28 st. 2 covers every escape, on land too.
* The doubts: (1) čl. 31 st. 2 may be meant as a special rule for fleeing vessels. `settled_if_confined` shows what that
  reading needs: with 'only to prevent escape' added to its conditions it is strictly narrower and prevails. The article
  does not say so, and the ban has its own exceptions, which do not name vessels. (2) The grounds of čl. 29 st. 2 ('ako
  nema drugog načina da' avert a direct threat of death or serious injury, or prevent a crime that seriously threatens
  life or arrest such a person) may be read into čl. 31 st. 2 as well; the witness meets none of them, so that reading
  removes the collision there. It is not taken: čl. 31 st. 2 gives its own right with its own condition, which it would
  not need if a ground of čl. 29 st. 2 had to exist too.

Modelling choices.
* Situation: a police officer's encounter with persons who flee, with the facts the articles name. Conduct: whether the
  officer uses the firearm to stop them.
* 'Samo iz razloga da bi se spriječio bijeg lica': the reason the officer has for the use; stopping the pursued vessel is
  preventing the escape of those aboard.
* The own exceptions of čl. 28 st. 2 ('osim ukoliko …') and the general limits written in other articles are
  `Exception`s. 'Neophodno potrebno' and 'prikladna i proporcionalna' are open terms: the theorem holds if the use is
  judged to meet them. If a use against persons who pose no danger could never meet them, čl. 31 st. 2 would allow
  nothing that čl. 28 st. 2 forbids.
* The warning (čl. 27 st. 4, 29 st. 3) concerns how the firearm is used, not whether; the witness's officer gives it.
-/

namespace BihLaw.Findings.Bih0854

/-- An encounter of a police officer with fleeing persons. -/
structure Encounter where
  /-- The officer carries out police tasks on a waterway ('na plovnim putevima') (čl. 31 st. 2). -/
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
  /-- The firearm is the only way of defence against a direct attack or danger (čl. 28 st. 2, čl. 30). -/
  onlyDefence : Bool
  /-- The person fleeing is deprived of liberty ('lice lišeno slobode', čl. 28 st. 2). -/
  deprivedOfLiberty : Bool
  /-- The person fleeing is a convict escaping from an institution for the execution of criminal sanctions (čl. 28
  st. 2). -/
  escapingConvict : Bool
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
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o policijskim službenicima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article }

/-- Čl. 27 st. 1: "Policijski službenik može upotrijebiti silu samo kada je to neophodno potrebno i isključivo u mjeri
potrebnoj radi ostvarenja zakonitog cilja, u skladu sa stavom (3) ovog člana." -/
def necessary : OpenTerm Encounter :=
  { term := "neophodno potrebno", source := src "čl. 27 st. 1"
    decidedBy := "the police officer; the head of the police body on review (čl. 32 st. 4); the courts"
    why := "the law gives no criteria for when force is necessary" }

/-- Čl. 8 st. 1: "Primjena policijskih ovlaštenja mora biti prikladna i proporcionalna potrebi radi koje se
poduzima." -/
def proportionate : OpenTerm Encounter :=
  { term := "prikladna i proporcionalna", source := src "čl. 8 st. 1"
    decidedBy := "the police officer; the head of the police body on review (čl. 32 st. 4); the courts"
    why := "the law gives no measure of proportionality" }

/-- The limits that other articles put on every use of force or of a firearm. -/
def generalLimits : List (Exception Encounter) :=
  [{ source := src "čl. 27 st. 1", holds := fun s => ¬ necessary.Holds s },
   { source := src "čl. 8 st. 1", holds := fun s => ¬ proportionate.Holds s },
   { source := src "čl. 29 st. 1", holds := fun s => s.otherMeansFail = false },
   { source := src "čl. 30 st. 1", holds := fun s => s.endangersOthers = true ∧ s.onlyDefence = false },
   { source := src "čl. 30 st. 2", holds := fun s => s.againstMinor = true ∧ s.onlyDefence = false }]

/-- Čl. 31 st. 2: "U toku izvršavanja policijskih zadataka na plovnim putevima, policijski službenik ima pravo upotrijebiti
vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je upućen vidljiv ili čujan signal da se
zaustavi i to sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal."

Conditions encoded: police tasks on a waterway; a pursued vessel; the signal from such a distance; the vessel did not
stop. Exceptions: `generalLimits`. Allowed: using the firearm. -/
def vesselPermission : Norm Encounter Fires :=
  { source := src "čl. 31 st. 2"
    scope := fun s => s.onWaterway = true ∧ s.vesselPursued = true ∧ s.signalled = true ∧ s.stopped = false
    exceptions := generalLimits
    deontic := .permission fun _ fires => fires = true }

/-- Čl. 28 st. 2: "Vatreno oružje i specijalne vrste oružja ne mogu se koristiti samo iz razloga da bi se spriječio bijeg
lica, osim ukoliko je to jedini način odbrane od izravnog napada ili opasnosti ili se radi o bijegu lica lišenog slobode
ili osuđenog lica koje bježi iz ustanove za izvršavanje krivičnih sankcija."

Condition encoded: the only reason is to prevent a person's escape. Exceptions: the only way of
defence against a direct attack or danger; the person fleeing is deprived of liberty; a convict escaping from an
institution. Compliant: the firearm is not used. -/
def escapeBan : Norm Encounter Fires :=
  { source := src "čl. 28 st. 2"
    scope := fun s => s.onlyToPreventEscape = true
    exceptions :=
      [{ source := src "čl. 28 st. 2 ('osim ukoliko je to jedini način odbrane')", holds := fun s => s.onlyDefence = true },
       { source := src "čl. 28 st. 2 ('lica lišenog slobode')", holds := fun s => s.deprivedOfLiberty = true },
       { source := src "čl. 28 st. 2 ('osuđenog lica koje bježi')", holds := fun s => s.escapingConvict = true }]
    deontic := .duty fun _ fires => fires = false }

/-- Witness: an unarmed adult crew, free persons suspected of a property offence, speeds away on a lake after a
loudspeaker order to stop given at 50 metres; the other means have failed, nobody attacks, and a shot at the engine
endangers no one. -/
def witness : Encounter :=
  { onWaterway := true, vesselPursued := true, signalled := true, stopped := false, onlyToPreventEscape := true,
    onlyDefence := false, deprivedOfLiberty := false, escapingConvict := false, otherMeansFail := true,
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
  rcases he with rfl | rfl | rfl <;> exact fun hn => Bool.noConfusion hn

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

/-- The witness in words: on a lake, a boat with an unarmed adult crew suspected of a property offence, none of them
deprived of liberty or an escaped convict, is ordered by loudspeaker at 50 metres to stop and speeds away; other means
have failed, and the officer can hit the engine without endangering anyone. The pursued vessel did not stop after the
signal, so čl. 31 st. 2 gives the right to use the firearm. The only reason for the shot is to prevent the crew's escape
and none of the exceptions of čl. 28 st. 2 is met, so that paragraph forbids it. If the use is judged necessary and
proportionate (čl. 27 st. 1, 8 st. 1; open terms), the act allows and forbids the same shot. One act, conditions that
cross, no clause on priority: the conflict is genuine. -/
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

/-- Control: against a person deprived of liberty or an escaping convict the ban gives way too, so on the water nothing
collides. -/
theorem no_collision_for_detainees (s : Encounter) (h : s.deprivedOfLiberty = true ∨ s.escapingConvict = true) :
    ¬ Collide vesselPermission escapeBan s := by
  rcases h with h | h
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self _ _)), h⟩

/-- Čl. 31 st. 2 read as a rule for uses that only prevent escape. The article does not say this. -/
def confinedPermission : Norm Encounter Fires :=
  { vesselPermission with scope := fun s => vesselPermission.scope s ∧ s.onlyToPreventEscape = true }

/-- The finding's doubt, made exact: on that reading čl. 31 st. 2 is strictly narrower than čl. 28 st. 2 and prevails as
*lex specialis*. -/
theorem settled_if_confined : Settled confinedPermission escapeBan :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ⟨onLand, rfl, fun h => Bool.noConfusion h.1.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0854
