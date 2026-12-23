import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0743: a firearm against a vessel that does not stop after a signal: the officer 'ima pravo upotrijebiti vatreno oružje' (Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde čl. 32 st. 2) vs no firearm only to prevent a person's escape (čl. 31 st. 2)

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde
(Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21;
the corrections and 11/21 applied in `corpus/`, not an official consolidation; none of them touches čl. 9 or 28 to 32).
Formalized in MH-769; the counterpart of BIH-0687 (Tuzlanski), with a ban that has a second exception.

The texts.
* Čl. 32 st. 2: 'U toku izvršavanja policijskih zadataka na unutrašnjim plovnim putevima, policijski službenik ima pravo
  upotrijebiti vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je upućen vidljiv ili
  čujan signal da se zaustavi i to sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal.'
* Čl. 31 st. 2: 'Vatreno oružje ne može se koristiti samo iz razloga da bi se spriječio bijeg osobe, osim ako je to
  jedini način odbrane od direktnog napada ili opasnosti za život policjskog službenika ili druge osobe i u slučajevima
  bijega osoba iz člana 30. stav (2) tačke c) i d) ovog Zakona.'
* Čl. 30 st. 2 tač. c, d: persons caught in, wanted for, suspected or accused of an offence 'za koje se može izreći kazna
  zatvora od najmanje deset godina', or escaped from a prison sentence for such an offence.
* The general limits on every use of force or of a firearm, read as limits on čl. 32 st. 2 too: čl. 28 st. 1 ('samo kada
  je to neophodno potrebno'), čl. 9 st. 1 ('prikladna i proporcionalna'), čl. 29 st. 1 (not against children, the
  elderly, the incapacitated, the visibly ill or pregnant), čl. 30 st. 1 (other means were ineffective or probably do not
  guarantee success), čl. 31 st. 1 (not if it would endanger the lives of others, nor against a minor). None of them asks
  for an attack, a danger or a serious offence, so meeting them all does not lift the ban of čl. 31 st. 2.

Why no priority rule decides.
* One act, so no *lex posterior*, and neither article refers to the other or says which prevails. (Čl. 28 st. 2, which
  lists 'sprečavanje bijega' among the grounds for force, yields to both: 'Ukoliko nije drugačije određeno ovim
  Zakonom'.)
* *Lex specialis*: the conditions cross. Čl. 32 st. 2 does not depend on the reason for the use, so it also covers a
  pursued vessel from which the crew shoots. Čl. 31 st. 2 covers every escape, on land too.
* The doubt: čl. 32 st. 2 may be meant as a special rule for fleeing vessels. `settled_if_confined` shows what that
  reading needs: with 'only to prevent escape' added to its conditions it is strictly narrower and prevails. The article
  does not say so, and the ban lists its own exceptions, none of which names vessels.

Modelling choices.
* Situation: a police officer's encounter with persons who flee, with the facts the articles name. Conduct: whether the
  officer uses the firearm to stop them.
* 'Samo iz razloga da bi se spriječio bijeg osobe': the reason the officer has for the use; stopping the pursued boat is
  preventing the escape of those aboard.
* The two cases after 'osim ako' in čl. 31 st. 2 are read as two exceptions, each enough alone ('i u slučajevima' opens a
  second case). Read as one joint exception the ban would only be wider, and the witness is in neither case.
* The ban's own exceptions and the general limits written in other articles are `Exception`s. 'Neophodno potrebno' and
  'prikladna i proporcionalna' are open terms: the theorem holds if the use is judged to meet them. If a use against
  persons who pose no danger could never meet them, čl. 32 st. 2 would allow nothing that čl. 31 st. 2 forbids.
* Čl. 9 st. 2 (the means with the least harmful consequences) is met where the other means fail (`otherMeansFail`).
* The warning (čl. 28 st. 3, 30 st. 3) concerns how the firearm is used, not whether; the witness's officer gives it.
-/

namespace BihLaw.Findings.Bih0743

/-- An encounter of a police officer with fleeing persons. -/
structure Encounter where
  /-- The officer carries out police tasks on an inland waterway (čl. 32 st. 2). -/
  onWaterway : Bool
  /-- A vessel is being pursued ('plovilo za kojim se vrši potjera'). -/
  vesselPursued : Bool
  /-- It was given a visible or audible signal to stop, from a distance at which the signal can undoubtedly be received
  and understood. -/
  signalled : Bool
  /-- It stopped after the signal. -/
  stopped : Bool
  /-- The only reason for using the firearm is to prevent a person's escape (čl. 31 st. 2). -/
  onlyToPreventEscape : Bool
  /-- The firearm is the only way of defence against a direct attack or a danger to the life of the officer or another
  person (čl. 31 st. 1, st. 2). -/
  onlyDefence : Bool
  /-- The person who flees is one of čl. 30 st. 2 tač. c or d (an offence punishable by at least ten years in prison). -/
  seriousOffender : Bool
  /-- Other means of force were ineffective or probably do not guarantee success (čl. 30 st. 1). -/
  otherMeansFail : Bool
  /-- The use would endanger the lives of other people (čl. 31 st. 1). -/
  endangersOthers : Bool
  /-- The use is against a minor (čl. 31 st. 1). -/
  againstMinor : Bool
  /-- The use is against a child, an elderly, incapacitated, visibly ill or visibly pregnant person (čl. 29 st. 1). -/
  againstProtected : Bool
  /-- That person directly endangers a life, or is in a group against which the means is allowed (čl. 29 st. 1, 'osim
  ako'). -/
  protectionLifted : Bool
  deriving Repr

/-- Conduct: the officer uses the firearm. -/
abbrev Fires := Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- Čl. 28 st. 1: "Policijski službenik može upotrijebiti sredstva prisile samo kada je to neophodno potrebno i
isključivo u mjeri potrebnoj radi ostvarenja zakonitog cilja." -/
def necessary : OpenTerm Encounter :=
  { term := "neophodno potrebno", source := src "čl. 28 st. 1"
    decidedBy := "the police officer; the police commissioner on review (čl. 33 st. 3); the courts"
    why := "the law gives no criteria for when force is necessary" }

/-- Čl. 9 st. 1: "Primjena policijskih ovlasti mora biti prikladna i proporcionalna potrebi radi koje se poduzima." -/
def proportionate : OpenTerm Encounter :=
  { term := "prikladna i proporcionalna", source := src "čl. 9 st. 1"
    decidedBy := "the police officer; the police commissioner on review (čl. 33 st. 3); the courts"
    why := "the law gives no measure of proportionality" }

/-- The limits that other articles put on every use of force or of a firearm. -/
def generalLimits : List (Exception Encounter) :=
  [{ source := src "čl. 28 st. 1", holds := fun s => ¬ necessary.Holds s },
   { source := src "čl. 9 st. 1", holds := fun s => ¬ proportionate.Holds s },
   { source := src "čl. 29 st. 1", holds := fun s => s.againstProtected = true ∧ s.protectionLifted = false },
   { source := src "čl. 30 st. 1", holds := fun s => s.otherMeansFail = false },
   { source := src "čl. 31 st. 1", holds := fun s =>
      (s.endangersOthers = true ∨ s.againstMinor = true) ∧ s.onlyDefence = false }]

/-- Čl. 32 st. 2: "U toku izvršavanja policijskih zadataka na unutrašnjim plovnim putevima, policijski službenik ima pravo
upotrijebiti vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je upućen vidljiv ili čujan
signal da se zaustavi i to sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal."

Conditions encoded: police tasks on an inland waterway; a pursued vessel; the signal from such a distance; the vessel did
not stop. Exceptions: `generalLimits`. Allowed: using the firearm. -/
def vesselPermission : Norm Encounter Fires :=
  { source := src "čl. 32 st. 2"
    scope := fun s => s.onWaterway = true ∧ s.vesselPursued = true ∧ s.signalled = true ∧ s.stopped = false
    exceptions := generalLimits
    deontic := .permission fun _ fires => fires = true }

/-- Čl. 31 st. 2: "Vatreno oružje ne može se koristiti samo iz razloga da bi se spriječio bijeg osobe, osim ako je to
jedini način odbrane od direktnog napada ili opasnosti za život policjskog službenika ili druge osobe i u slučajevima
bijega osoba iz člana 30. stav (2) tačke c) i d) ovog Zakona."

Condition encoded: the only reason is to prevent a person's escape. Exceptions: the only way of defence against a direct
attack or danger to life; the escape of a person of čl. 30 st. 2 tač. c or d. Compliant: the firearm is not used. -/
def escapeBan : Norm Encounter Fires :=
  { source := src "čl. 31 st. 2"
    scope := fun s => s.onlyToPreventEscape = true
    exceptions := [{ source := src "čl. 31 st. 2 ('osim ako')", holds := fun s => s.onlyDefence = true },
      { source := src "čl. 31 st. 2 ('i u slučajevima bijega')", holds := fun s => s.seriousOffender = true }]
    deontic := .duty fun _ fires => fires = false }

/-- Witness: an unarmed, healthy adult crew suspected of a property offence punishable by less than ten years speeds away
on a river after a loudspeaker order to stop given at 50 metres; the other means have failed, nobody attacks, and a shot
at the engine endangers no one. -/
def witness : Encounter :=
  { onWaterway := true, vesselPursued := true, signalled := true, stopped := false, onlyToPreventEscape := true,
    onlyDefence := false, seriousOffender := false, otherMeansFail := true, endangersOthers := false,
    againstMinor := false, againstProtected := false, protectionLifted := false }

theorem permission_applies (h : Determined [necessary, proportionate] witness) : vesselPermission.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [vesselPermission, generalLimits, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact fun hn => hn (h _ (by simp))
  · exact fun hn => hn (h _ (by simp))
  · exact fun hn => Bool.noConfusion hn.1
  · exact fun hn => Bool.noConfusion hn
  · exact fun hn => hn.1.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)

theorem ban_applies : escapeBan.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [escapeBan, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact fun hn => Bool.noConfusion hn

theorem collide (h : Determined [necessary, proportionate] witness) :
    Collide vesselPermission escapeBan witness :=
  ⟨permission_applies h, ban_applies, true, rfl, fun hn => Bool.noConfusion hn⟩

/-- Under čl. 32 st. 2 only: the pursued crew shoots at the officers, who fire back for that reason. -/
def shootingCrew : Encounter := { witness with onlyToPreventEscape := false, onlyDefence := true }

/-- Under čl. 31 st. 2 only: a suspect runs away on land. -/
def onLand : Encounter := { witness with onWaterway := false, vesselPursued := false, signalled := false }

/-- The conditions of the two paragraphs cross. -/
theorem incomparable : ¬ MoreSpecific vesselPermission escapeBan ∧ ¬ MoreSpecific escapeBan vesselPermission :=
  ⟨not_moreSpecific_of (t := shootingCrew) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h),
    not_moreSpecific_of (t := onLand) rfl (fun h => Bool.noConfusion h.1)⟩

/-- The witness in words: on a river, a boat with an unarmed adult crew suspected of a property offence punishable by less
than ten years is ordered by loudspeaker at 50 metres to stop and speeds away; other means have failed, and the officer
can hit the engine without endangering anyone. The pursued vessel did not stop after the signal, so čl. 32 st. 2 gives the
right to use the firearm. The only reason for the shot is to prevent the crew's escape, there is no attack or danger and
the crew are not persons of čl. 30 st. 2 tač. c or d, so čl. 31 st. 2 forbids it. If the use is judged necessary and
proportionate (čl. 28 st. 1, 9 st. 1; open terms), the act allows and forbids the same shot. One act, conditions that
cross, no clause on priority: the conflict is genuine. -/
theorem conflict (h : Determined [necessary, proportionate] witness) :
    GenuineConflict vesselPermission escapeBan :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: where the firearm is the only defence, or the person fleeing is one of čl. 30 st. 2 tač. c or d, the ban
gives way by its own exceptions and nothing collides. -/
theorem no_collision_in_excepted_cases (s : Encounter) (h : s.onlyDefence = true ∨ s.seriousOffender = true) :
    ¬ Collide vesselPermission escapeBan s :=
  h.elim (fun h => not_collide_of_defeated_right ⟨_, List.mem_cons_self .., h⟩)
    (fun h => not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl), h⟩)

/-- Čl. 32 st. 2 read as a rule for uses that only prevent escape. The article does not say this. -/
def confinedPermission : Norm Encounter Fires :=
  { vesselPermission with scope := fun s => vesselPermission.scope s ∧ s.onlyToPreventEscape = true }

/-- The finding's doubt, made exact: on that reading čl. 32 st. 2 is strictly narrower than čl. 31 st. 2 and prevails as
*lex specialis*. -/
theorem settled_if_confined : Settled confinedPermission escapeBan :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ⟨onLand, rfl, fun h => Bool.noConfusion h.1.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0743
