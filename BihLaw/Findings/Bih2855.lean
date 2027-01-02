import BihLaw.Defeasible

/-!
# BIH-2855 (rejected): a sick animal suspected of an infectious disease sent to a slaughterhouse: carried under prescribed conditions (Zakon o veterinarstvu u BiH čl. 18 st. 1, 5) vs no carriage (Zakon o zaštiti i dobrobiti životinja čl. 19 st. 1 tač. i)

Formalized in MH-2013. State laws: "ZVS" 34/02, "ZDŽ" 25/09, 9/18.

* ZVS čl. 18 st. 1: 'Bolesne i povrijeđene životinje, i životinje, kod kojih su ugrožene osnovne životne funkcije, mogu se prevoziti u klaonicu samo pod propisanim uslovima.' St. 2: a veterinary referral goes with them, 'kojom se potvrđuje
  stanje na koje se sumnja'. St. 5: 'Imalac životinje mora imati propisanu veterinarsku uputu i za životinje koje šalje u klaonicu iz štala s neprovjerenim ili sumnjivim epizootiološkim prilikama.' By čl. 3 tač. 43 that is a stable without
  the prescribed examinations, or of an owner in unlawful or uncontrolled trade; it says nothing of a suspicion about this animal.
* ZDŽ čl. 19 st. 1: 'Zabranjeno je prevoziti životinje ako bi se prijevozom izazvale patnje, bol, mučenja, oboljenja, uginuća životinja kao: … h) prijevoz bolesnih životinja ili u slučaju kada postoji sumnja da su bolesne ako nije osigurana
  veterinarska pomoć; i) prijevoz životinja za koje postoji sumnja da boluju od zaraznih bolesti'. St. 2: 'Obavljanje prijevoza na neki od načina iz stava (1) ovog člana smatra se mučenjem životinja.'

**Why it is settled.** The trip of a sick animal under suspicion falls under both (`collide`), but the conditions cross. ZVS čl. 18 is special by the destination, and covers every sick or injured animal: one with a broken leg, or with a
disease that is not infectious. ZDŽ tač. i is special by the infection, and covers every destination. So *lex specialis* orders neither, and the later law (in force 8 April 2009, ZVS 30 November 2002) prevails. What remains of čl. 18 is its
main field: sick and injured animals without such a suspicion, which ZDŽ tač. h lets be carried with veterinary help. ZDŽ thus treats sick animals and those suspected of infection apart, on purpose. The same holds for what may be read into
st. 5 (`settled_stable`), and whether or not the opening words of čl. 19 st. 1 are a condition of each point (`settled` is for both readings). An inference from the words, no clause.

**The readings not taken.** ZVS names no animal suspected of infection in an item of its own. If čl. 18 were cut down to that animal (`conflict_if_cut_to_the_suspected`), or ZDŽ čl. 19 st. 1 were one rule on all carriage of animals with the
suspicion only in what it demands (`conflict_if_one_rule_for_all_carriage`), čl. 18 would be special and earlier and the conflict genuine. Against the second: each point has its own conditions, and st. 2 counts each way of carriage by itself.

Left out: the measures ZVS itself may order on suspicion (čl. 10 st. 2 tač. c, čl. 13 st. 1), which can forbid the trip under ZVS too.
-/

namespace BihLaw.Findings.Bih2855

open BihLaw

/-- The carriage of an animal. -/
structure Trip where
  toSlaughterhouse : Bool
  /-- sick, injured, or with its vital functions in danger -/
  sickOrInjured : Bool
  /-- suspected of an infectious disease -/
  infectionSuspected : Bool
  /-- from a stable with unchecked or doubtful epizootic conditions -/
  doubtfulStable : Bool
  /-- the conditions prescribed under ZVS čl. 18 are met, the referral among them -/
  prescribedConditions : Bool
  /-- the trip would cause the animals suffering, pain, disease or death -/
  wouldHarm : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | carry
  | leave
  deriving DecidableEq, Repr

/-- The opening words of ZDŽ čl. 19 st. 1, 'ako bi se prijevozom izazvale patnje …'. -/
inductive Opening where
  /-- a condition of each point -/
  | condition
  /-- the reason for the list; each point is such a carriage (st. 2) -/
  | reason
  deriving DecidableEq, Repr

def vetSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini", gazette := "Službeni glasnik BiH 34/02", article }

def welfareSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja", gazette := "Službeni glasnik BiH 25/09, 9/18", article := "čl. 19 st. 1 tač. i" }

/-- ZVS čl. 18 st. 1, 2 (quoted above). Conditions: to a slaughterhouse; sick, injured or in danger of life; the prescribed conditions are met. Allowed: to carry the animal. -/
def sickToSlaughter : Norm Trip Conduct :=
  { source := vetSrc "čl. 18 st. 1", enacted := 20021130
    scope := fun s => s.toSlaughterhouse = true ∧ s.sickOrInjured = true ∧ s.prescribedConditions = true
    deontic := .permission fun _ c => c = .carry }

/-- ZVS čl. 18 st. 5 (quoted above), a duty to have the referral, read at its widest: with the referral the animal may be carried. -/
def stableToSlaughter : Norm Trip Conduct :=
  { source := vetSrc "čl. 18 st. 5", enacted := 20021130
    scope := fun s => s.toSlaughterhouse = true ∧ s.doubtfulStable = true ∧ s.prescribedConditions = true
    deontic := .permission fun _ c => c = .carry }

/-- ZDŽ čl. 19 st. 1 tač. i (quoted above). Condition: a suspicion of infectious disease; on one reading also that the trip would harm. Compliant: no carriage. -/
def noInfectedCarriage (r : Opening) : Norm Trip Conduct :=
  { source := welfareSrc, enacted := 20090408
    scope := fun s => s.infectionSuspected = true ∧ (r = .condition → s.wouldHarm = true)
    deontic := .duty fun _ c => c = .leave }

/-- A sick cow under suspicion of an infectious disease, from such a stable, on its way to the nearest slaughterhouse with a referral; the trip would hurt it. -/
def witness : Trip :=
  { toSlaughterhouse := true, sickOrInjured := true, infectionSuspected := true, doubtfulStable := true, prescribedConditions := true, wouldHarm := true }

/-- Both laws govern the cow's trip, and they say the opposite. -/
theorem collide (r : Opening) : Collide sickToSlaughter (noInfectedCarriage r) witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl⟩, .carry, rfl, fun h => Conduct.noConfusion h⟩

/-- The later law prevails over a norm of ZVS that is not strictly narrower. -/
theorem later_prevails {n : Norm Trip Conduct} (r : Opening) (hs : n.source.jurisdiction = .state ∧ n.source.rank = .law ∧ n.source.act = "Zakon o veterinarstvu u Bosni i Hercegovini")
    (hd : n.enacted = 20021130) (hn : ¬ MoreSpecific n (noInfectedCarriage r)) (hov : ∀ x, ¬ n.overrides x) (hout : ∀ x, ¬ n.outranks x) :
    Settled (noInfectedCarriage r) n := by
  obtain ⟨hj, hr, ha⟩ := hs
  refine ⟨⟨.posterior, rfl, hj.symm, hr.symm, ?_, ?_, ?_⟩, fun β p => ?_⟩
  · rw [ha]; exact (by decide : welfareSrc.act ≠ "Zakon o veterinarstvu u Bosni i Hercegovini")
  · rw [hd]; decide
  · rw [hd]; exact (by decide : 20021130 < 20090408)
  · cases β with
    | specialis => exact hn p.2.2
    | posterior =>
      have h := p.2.2.2.2
      rw [hd] at h
      exact absurd h (by show ¬ (20090408 < 20021130); decide)
    | superior =>
      rcases p.1 with ⟨_, p⟩ | ⟨_, p, _⟩ | p
      · rw [hr] at p; exact absurd p (by show ¬ Rank.Above .law .law; decide)
      · rw [hr] at p; exact Rank.noConfusion p
      · exact hout _ p
    | express =>
      rcases p with p | p
      · exact p
      · exact hov _ p.1

/-- A cow with a broken leg and no suspicion of infection. -/
def brokenLeg : Trip := { witness with infectionSuspected := false }

/-- The conditions cross, on either reading of the opening words, and the later ban prevails. -/
theorem settled (r : Opening) : Settled (noInfectedCarriage r) sickToSlaughter :=
  later_prevails r ⟨rfl, rfl, rfl⟩ rfl (not_moreSpecific_of (t := brokenLeg) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1)) (fun _ h => h) (fun _ h => h)

/-- So too for animals from a doubtful stable. -/
theorem settled_stable (r : Opening) : Settled (noInfectedCarriage r) stableToSlaughter :=
  later_prevails r ⟨rfl, rfl, rfl⟩ rfl (not_moreSpecific_of (t := brokenLeg) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1)) (fun _ h => h) (fun _ h => h)

/-- The ban does not reach the whole of čl. 18, nor čl. 18 the whole of the ban. -/
theorem conditions_cross (r : Opening) : ¬ MoreSpecific sickToSlaughter (noInfectedCarriage r) ∧ ¬ MoreSpecific (noInfectedCarriage r) sickToSlaughter :=
  ⟨not_moreSpecific_of (t := brokenLeg) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1),
    not_moreSpecific_of (t := { witness with toSlaughterhouse := false }) ⟨rfl, fun _ => rfl⟩ (fun h => Bool.noConfusion h.1)⟩

/-- The rejection, for both paragraphs of čl. 18. -/
theorem not_genuine (r : Opening) : ¬ GenuineConflict sickToSlaughter (noInfectedCarriage r) ∧ ¬ GenuineConflict stableToSlaughter (noInfectedCarriage r) :=
  ⟨fun ⟨_, g⟩ => not_genuine_of_settled (Or.inr (settled r)) g, fun ⟨_, g⟩ => not_genuine_of_settled (Or.inr (settled_stable r)) g⟩

/-! ## Controls: the readings not taken -/

/-- Čl. 18 st. 1 cut down to the animal under suspicion. -/
def suspectedToSlaughter : Norm Trip Conduct :=
  { sickToSlaughter with scope := fun s => sickToSlaughter.scope s ∧ s.infectionSuspected = true }

theorem conflict_if_cut_to_the_suspected : GenuineConflict suspectedToSlaughter (noInfectedCarriage .reason) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl⟩, .carry, rfl, fun h => Conduct.noConfusion h⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => ⟨h.2, fun e => Opening.noConfusion e⟩, { witness with toSlaughterhouse := false }, ⟨rfl, fun _ => rfl⟩, fun h => Bool.noConfusion h.1.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- ZDŽ čl. 19 st. 1 as one rule on all carriage of animals, which demands that none under suspicion is carried. -/
def oneRuleForAll : Norm Trip Conduct :=
  { noInfectedCarriage .reason with
    scope := fun _ => True
    deontic := .duty fun s c => s.infectionSuspected = true → c = .leave }

theorem conflict_if_one_rule_for_all_carriage : GenuineConflict sickToSlaughter oneRuleForAll :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, .carry, rfl, fun h => Conduct.noConfusion (h rfl)⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, { witness with toSlaughterhouse := false }, trivial, fun h => Bool.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih2855
