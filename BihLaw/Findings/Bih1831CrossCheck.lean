import BihLaw.Defeasible

/-!
# BIH-1831, cross-check (MH-1698)

Second, independent formalization, written from the claim and the articles alone.

Zakon o policijskim službenicima Federacije Bosne i Hercegovine (Službene novine Federacije BiH
27/05, 70/08, 44/11, 13/18).

* čl. 31 st. 2: on waterways the officer "ima pravo upotrijebiti vatreno oružje ako se plovilo za
  kojim se vrši potjera ne zaustavi" after a signal that could be received and understood.
* čl. 28 st. 2: "Vatreno i specijalno oružje ne može se koristiti samo iz razloga da bi se
  spriječio bijeg osobe", with two exceptions.

The right is read with everything the act asks of any use of a firearm that does not itself decide
the question: čl. 8 st. 1, čl. 27 st. 1 and 3, čl. 29 st. 1, 3, 4 and 5, čl. 30 st. 1 and 2.

Čl. 29 st. 2 ("može upotrijebiti vatreno oružje ako nema drugog načina da: 1. zaštiti sebe ili
druge … 2. spriječi učinjenje krivičnog djela …, uhapsi osobu koja predstavlja takvu opasnost") is
read as a separate ground, beside čl. 31 st. 2, not as a further condition of it: it says 'može …
ako', not 'samo ako', and čl. 31 st. 2 gives its own right ('ima pravo') on its own conditions.

The blind version is commit 7e8afedff. Changed after the comparison with the first module:
* the limits of čl. 8 st. 1, 27 st. 1 and 29 st. 1 moved from the scope of the permission to its
  exceptions, since other articles write them; `conflict` then no longer assumes that they are met
  in the chase of an unmanned vessel;
* `generalLimit`, `collide_if_general_limit` and `settled_if_general_limit` were added: the reading
  on which čl. 31 st. 2 prevails as the special rule (`docs/method/formalizing.md`, "Priority data",
  a ban on acting only for a certain reason). The act has no words that choose between the readings,
  so the finding stays a candidate.
-/

namespace BihLaw.Findings.Bih1831CrossCheck

/-- A police operation in which the use of a firearm is considered. -/
structure Situation where
  /-- 'policijski službenik' (čl. 2). -/
  policeOfficer : Bool
  /-- 'u toku izvršavanja policijskih zadataka' (čl. 31 st. 2). -/
  policeTask : Bool
  /-- 'na morskim ili kopnenim plovnim putevima' (čl. 31 st. 2). -/
  onWaterway : Bool
  /-- 'plovilo za kojim se vrši potjera' (čl. 31 st. 2). -/
  vesselChased : Bool
  /-- 'upućen vidljiv ili čujan signal da se zaustavi' (čl. 31 st. 2). -/
  stopSignalGiven : Bool
  /-- 'sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal' (čl. 31 st. 2). -/
  signalUnderstandable : Bool
  /-- The vessel stopped after the signal ('ne zaustavi nakon što …', čl. 31 st. 2). -/
  vesselStopped : Bool
  /-- A person is fleeing ('bijeg osobe', čl. 28 st. 2). An unmanned or drifting vessel that is
  chased has none. -/
  personFleeing : Bool
  /-- 'jedini način odbrane od izravnog napada ili opasnosti' (čl. 28 st. 2, čl. 30 st. 1). -/
  onlyDefenceDirectAttackOrDanger : Bool
  /-- 'jedini način odbrane od napada ili opasnosti' (čl. 30 st. 2, without 'izravnog'). -/
  onlyDefenceAttackOrDanger : Bool
  /-- 'bijeg uhapšene osobe' (čl. 28 st. 2). -/
  arrestedPersonFlees : Bool
  /-- 'osuđene osobe koja bježi iz ustanove za izvršavanje krivičnih sankcija' (čl. 28 st. 2). -/
  convictFleesInstitution : Bool
  /-- 'već upotrijebljena sredstva prisile bila neefikasna' (čl. 29 st. 1). -/
  otherMeansFailed : Bool
  /-- 'upotreba drugih sredstava prisile ne garantira uspjeh' (čl. 29 st. 1). -/
  otherMeansNoGuarantee : Bool
  /-- The use would endanger 'živote drugih ljudi' (čl. 30 st. 1). -/
  endangersOthersLives : Bool
  /-- The use would be against a minor ('prema maloljetniku', čl. 30 st. 2). -/
  againstMinor : Bool
  /-- A warning may be left out: danger to the officer or another person, or obviously
  inappropriate or pointless (čl. 27 st. 3), or it would endanger the task (čl. 29 st. 4). -/
  warningExcused : Bool
  /-- Time to obey the warning may be left out (čl. 29 st. 3). -/
  waitingExcused : Bool

/-- What the officer does. -/
structure Conduct where
  /-- Uses a firearm. -/
  usesFirearm : Bool
  /-- The only reason for the use is to prevent a person's flight ('samo iz razloga da bi se
  spriječio bijeg osobe', čl. 28 st. 2). -/
  onlyToPreventFlight : Bool
  /-- Gave a warning before (čl. 27 st. 3). -/
  warned : Bool
  /-- Left enough time to obey it (čl. 29 st. 3). -/
  gaveTime : Bool
  /-- Fired as a warning shot ('hice upozorenja', čl. 29 st. 5). -/
  warningShot : Bool

def act : String := "Zakon o policijskim službenicima Federacije Bosne i Hercegovine"

def src (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := act
  gazette := "Službene novine Federacije BiH 27/05, 70/08, 44/11, 13/18"
  article := article

/-- Čl. 27 st. 1: "Policijski službenik može upotrijebiti silu samo kada je to prijeko potrebno i
isključivo u mjeri potrebnoj radi ostvarenja zakonitog cilja." -/
def necessary : OpenTerm Situation where
  term := "prijeko potrebno i isključivo u mjeri potrebnoj radi ostvarenja zakonitog cilja"
  source := src "čl. 27 st. 1"
  decidedBy := "the police officer; afterwards the Jedinica za profesionalne standarde (čl. 32 st. 4)"
  why := "Necessity and measure depend on an assessment of the whole incident."

/-- Čl. 8 st. 1: "Primjena policijskih ovlasti mora biti prikladna i proporcionalna potrebi radi
koje se poduzima." Čl. 29 st. 1 repeats it for firearms ('Primjenjujući član 8.'). -/
def proportionate : OpenTerm Situation where
  term := "prikladna i proporcionalna potrebi radi koje se poduzima"
  source := src "čl. 8 st. 1"
  decidedBy := "the police officer; afterwards the Jedinica za profesionalne standarde (čl. 32 st. 4)"
  why := "Proportionality weighs the need against the harm in the single case."

/-- Čl. 31 st. 2: "U toku izvršavanja policijskih zadataka na morskim ili kopnenim plovnim putevima,
policijski službenik ima pravo upotrijebiti vatreno oružje ako se plovilo za kojim se vrši potjera
ne zaustavi nakon što mu je upućen vidljiv ili čujan signal da se zaustavi i to sa razdaljine sa
koje je nedvojbeno moguće primiti i razumjeti takav signal."

Exceptions, the limits other articles put on every use: čl. 27 st. 1, čl. 8 st. 1, čl. 29 st. 1 (other
means failed or do not guarantee success), and čl. 30 st. 1 (lives of other people) and st. 2 (a minor),
each of these two unless the use is the only defence. The manner of use (`allows`): after a warning (čl. 27 st. 3) with time to obey it
(čl. 29 st. 3), where these are not excused, and no warning shots (čl. 29 st. 5). The article sets no
limit on the reason for the use. -/
def vesselRight : Norm Situation Conduct where
  source := src "čl. 31 st. 2"
  scope s :=
    s.policeOfficer = true ∧ s.policeTask = true ∧ s.onWaterway = true ∧ s.vesselChased = true ∧
    s.stopSignalGiven = true ∧ s.signalUnderstandable = true ∧ s.vesselStopped = false
  exceptions := [
    { source := src "čl. 27 st. 1", holds := fun s => ¬ necessary.Holds s },
    { source := src "čl. 8 st. 1", holds := fun s => ¬ proportionate.Holds s },
    { source := src "čl. 29 st. 1"
      holds := fun s => s.otherMeansFailed = false ∧ s.otherMeansNoGuarantee = false },
    { source := src "čl. 30 st. 1"
      holds := fun s => s.endangersOthersLives = true ∧ s.onlyDefenceDirectAttackOrDanger = false },
    { source := src "čl. 30 st. 2"
      holds := fun s => s.againstMinor = true ∧ s.onlyDefenceAttackOrDanger = false }]
  deontic := .permission fun s c =>
    c.usesFirearm = true ∧ c.warningShot = false ∧
    (c.warned = true ∨ s.warningExcused = true) ∧
    (c.gaveTime = true ∨ s.warningExcused = true ∨ s.waitingExcused = true)

/-- Čl. 28 st. 2: "Vatreno i specijalno oružje ne može se koristiti samo iz razloga da bi se spriječio
bijeg osobe, osim ukoliko je to jedini način odbrane od izravnog napada ili opasnosti, ili se radi o
bijegu uhapšene osobe ili osuđene osobe koja bježi iz ustanove za izvršavanje krivičnih sankcija."

It governs a police officer facing a person's flight, by any means and in any place. -/
def flightBan : Norm Situation Conduct where
  source := src "čl. 28 st. 2"
  scope s := s.policeOfficer = true ∧ s.personFleeing = true
  exceptions := [
    { source := src "čl. 28 st. 2"
      holds := fun s => s.onlyDefenceDirectAttackOrDanger = true },
    { source := src "čl. 28 st. 2"
      holds := fun s => s.arrestedPersonFlees = true ∨ s.convictFleesInstitution = true }]
  deontic := .duty fun _ c => ¬ (c.usesFirearm = true ∧ c.onlyToPreventFlight = true)

/-- An adult, neither arrested nor convicted and threatening nobody, flees in a motorboat on a river.
The police boat chases it and signals it to stop from close by; the boat does not stop, and other
means do not guarantee that it will. No one else is near. -/
def witness : Situation where
  policeOfficer := true
  policeTask := true
  onWaterway := true
  vesselChased := true
  stopSignalGiven := true
  signalUnderstandable := true
  vesselStopped := false
  personFleeing := true
  onlyDefenceDirectAttackOrDanger := false
  onlyDefenceAttackOrDanger := false
  arrestedPersonFlees := false
  convictFleesInstitution := false
  otherMeansFailed := false
  otherMeansNoGuarantee := true
  endangersOthersLives := false
  againstMinor := false
  warningExcused := false
  waitingExcused := false

/-- The same chase after an unmanned vessel: nobody flees in it. -/
def unmanned : Situation := { witness with personFleeing := false }

/-- After a warning and time to obey it, the officer fires to stop the boat, for no other reason than
to prevent the flight. -/
def shot : Conduct where
  usesFirearm := true
  onlyToPreventFlight := true
  warned := true
  gaveTime := true
  warningShot := false

theorem right_applies (h : Determined [necessary, proportionate] witness) :
    vesselRight.applies witness := by
  have h1 : necessary.Holds witness := h _ (by simp)
  have h2 : proportionate.Holds witness := h _ (by simp)
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [vesselRight, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact fun hn => hn h1
  · exact fun hn => hn h2
  · exact fun hn => Bool.noConfusion hn.2
  · exact fun hn => Bool.noConfusion hn.1
  · exact fun hn => Bool.noConfusion hn.1

theorem ban_applies : flightBan.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [flightBan, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact fun hn => Bool.noConfusion hn
  · exact fun hn => hn.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)

theorem collide (h : Determined [necessary, proportionate] witness) :
    Collide vesselRight flightBan witness :=
  ⟨right_applies h, ban_applies, shot, ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩, fun hn => hn ⟨rfl, rfl⟩⟩

/-- In `witness` čl. 31 st. 2 gives the right to fire at the boat that did not stop, and čl. 28 st. 2
forbids it, since the flight is the only reason and neither exception holds. The norms are of one act,
and neither is the narrower where čl. 28 st. 2 is a rule for cases of flight: čl. 31 st. 2 also covers a
chased vessel in which nobody flees (`unmanned`), čl. 28 st. 2 also covers flight on land. It holds if
the use is judged necessary (čl. 27 st. 1) and proportionate (čl. 8 st. 1). -/
theorem conflict (h : Determined [necessary, proportionate] witness) :
    GenuineConflict vesselRight flightBan :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := unmanned) ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
        (fun hb => Bool.noConfusion hb.2))
      (not_moreSpecific_of (t := { witness with onWaterway := false }) ⟨rfl, rfl⟩
        (fun ha => Bool.noConfusion ha.2.2.1))
      (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-- Čl. 28 st. 2 on the other reading: a limit on every use of a firearm by a police officer, whether or
not anyone flees. The same exceptions and the same forbidden conduct. -/
def generalLimit : Norm Situation Conduct :=
  { flightBan with scope := fun s => s.policeOfficer = true }

/-- That reading collides on the same boat … -/
theorem collide_if_general_limit (h : Determined [necessary, proportionate] witness) :
    Collide vesselRight generalLimit witness :=
  ⟨right_applies h, ⟨rfl, ban_applies.2⟩, shot, ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩,
    fun hn => hn ⟨rfl, rfl⟩⟩

/-- … but čl. 31 st. 2 is then strictly narrower and prevails as *lex specialis*: no defect. -/
theorem settled_if_general_limit : Settled vesselRight generalLimit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ hs => hs.1, { witness with onWaterway := false }, rfl, fun hs => Bool.noConfusion hs.2.2.1⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

end BihLaw.Findings.Bih1831CrossCheck
