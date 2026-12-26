import BihLaw.Defeasible

/-!
# BIH-1964: asking for the review of a harmful but lawful decision in Unsko-sanski kanton: only with the provisions of a higher act it breaks (USK čl. 34 st. 1, 4) vs for harm alone (FBiH 49/06 čl. 21 st. 1)

Formalized in MH-1753. Federal law: Službene novine Federacije BiH 49/06, in force on 7. 9. 2006. Cantonal law: Službeni glasnik Unsko-sanskog kantona 8/11, in force on 28. 5. 2011.

Modelling choices.
* Situation: a decision of the council (or the mayor), made at most three days ago, that the other organ holds to be harmful to the municipality. Conduct: the
  request for its review.
* The federal law has two reviews: čl. 20 for acts held unconstitutional or unlawful, čl. 21 for acts held harmful. The cantonal law has one, čl. 34, and joins
  the grounds with 'i' ('neustavnim, nezakonitim i štetnim'). Its st. 4 binds every 'osporavatelj odluke' and makes no exception for a request based on harm.
* The higher provisions to be named are those 'kojem su suprotne odredbe osporene odluke'. A decision that breaks no higher act has none, so no request can meet
  st. 4 (`no_request_meets_the_canton`). The federal permission is limited here to requests that state the reason and the contested provisions, so that the
  collision rests on the higher provision alone, not on a formality the canton may add.
* 'nepopravljivu štetu' is an open term, in both articles in the same words.
* The reading not taken: st. 1 lists alternative grounds and st. 4 asks for the higher provisions only where a breach is alleged. Then nothing collides
  (`no_collision_if_only_for_alleged_breach`).
* The cantonal law is later than 49/06, so čl. 58 st. 4 of 49/06 does not reach it. Two legal orders: neither the later nor the special law prevails.
-/

namespace BihLaw.Findings.Bih1964

open BihLaw

/-- A decision or act of one organ and the view the other takes of it. -/
structure Decision where
  /-- days since it was made -/
  daysSince : Nat
  /-- the other organ holds it to be harmful to the municipality ('smatra štetnim') -/
  heldHarmful : Bool
  /-- some provision of it is contrary to a higher legal act -/
  breaksHigherAct : Bool
  deriving Repr

/-- What the request for review contains. -/
structure Request where
  /-- the reason of the challenge -/
  statesReason : Bool
  /-- the contested provisions of the decision -/
  namesContested : Bool
  /-- the challenger alleges a breach of the constitution or the law, not harm alone -/
  allegesBreach : Bool
  /-- provisions of a higher act are named as those the decision is contrary to -/
  namesHigher : Bool
  deriving DecidableEq, Repr

def fbih : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article := "čl. 21 st. 1" }

def canton : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article := "čl. 34 st. 1, 4" }

/-- 49/06 čl. 21 st. 1 (and USK čl. 34 st. 1): "čije izvršenje može proizvesti nepopravljivu štetu po interese ili imovinu jedinice lokalne samouprave". -/
def irreparableHarm : OpenTerm Decision :=
  { term := "nepopravljivu štetu po interese ili imovinu jedinice lokalne samouprave"
    source := fbih
    decidedBy := "the organ that asks for the review, then the organ that made the decision"
    why := "the law does not say which harm is irreparable" }

/-- 49/06 čl. 21 st. 1: "Vijeće, odnosno načelnik/ca može u roku od tri dana nakon donošenja odluke zatražiti da vijeće, odnosno načelnik/ca preispita odluku,
ili akt koji smatra štetnim po jednicu lokalne samouprave, a čije izvršenje može proizvesti nepopravljivu štetu po interese ili imovinu jedinice lokalne
samouprave." Conditions: three days, held harmful, irreparable harm possible. Allowed: a reasoned request for the harm alone. -/
def reviewForHarm : Norm Decision Request :=
  { source := fbih
    enacted := 20060907
    scope := fun d => d.daysSince ≤ 3 ∧ d.heldHarmful = true ∧ irreparableHarm.Holds d
    deontic := .permission fun _ r => r.statesReason = true ∧ r.namesContested = true ∧ r.allegesBreach = false }

/-- USK čl. 34 st. 4: "Osporavatelj odluke mora navesti razlog osporavanja, te precizirati sporne odredbe odluke ili akta, kao i odredbe višeg pravnog akta
kojem su suprotne odredbe osporene odluke ili akta." The situation is that of st. 1 (three days, 'štetnim', irreparable harm); that the decision must also
be held 'neustavnim, nezakonitim' is part of what the canton asks of the request, not a case left out. A provision is rightly named only if the decision is
contrary to it. -/
def nameHigherProvision : Norm Decision Request :=
  { source := canton
    enacted := 20110528
    scope := fun d => d.daysSince ≤ 3 ∧ d.heldHarmful = true ∧ irreparableHarm.Holds d
    deontic := .duty fun d r => r.statesReason = true ∧ r.namesContested = true ∧ r.namesHigher = true ∧ d.breaksHigherAct = true }

/-- No request against a lawful decision meets the cantonal duty. -/
theorem no_request_meets_the_canton {d : Decision} (hl : d.breaksHigherAct = false) (r : Request) :
    ¬ (r.statesReason = true ∧ r.namesContested = true ∧ r.namesHigher = true ∧ d.breaksHigherAct = true) :=
  fun h => Bool.false_ne_true (hl.symm.trans h.2.2.2)

theorem collide {d : Decision} (h3 : d.daysSince ≤ 3) (hh : d.heldHarmful = true) (hi : irreparableHarm.Holds d) (hl : d.breaksHigherAct = false) :
    Collide reviewForHarm nameHigherProvision d :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h3, hh, hi⟩, Norm.applies_of_no_exceptions rfl ⟨h3, hh, hi⟩,
    ⟨true, true, false, false⟩, ⟨rfl, rfl, rfl⟩, no_request_meets_the_canton hl _⟩

def witness : Decision := { daysSince := 2, heldHarmful := true, breaksHigherAct := false }

/-- The witness in words: the council decides, within the law, to sell municipal land on terms the mayor holds to be ruinous. Two days later the mayor asks for
a review, names the contested provisions and gives the harm as the reason. If the harm is irreparable (`h`), the federal law allows the request; the
cantonal law requires it to name the provisions of a higher act the decision breaks, and there are none. -/
theorem conflict (h : Determined [irreparableHarm] witness) : GenuineConflict reviewForHarm nameHigherProvision :=
  ⟨witness, collide (by decide) rfl (h _ (by simp)) rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading not taken: higher provisions are to be named only where a breach is alleged. -/
def onlyForAllegedBreach : Norm Decision Request :=
  { nameHigherProvision with
    deontic := .duty fun d r => r.statesReason = true ∧ r.namesContested = true ∧
      (r.allegesBreach = true → r.namesHigher = true ∧ d.breaksHigherAct = true) }

theorem no_collision_if_only_for_alleged_breach (d : Decision) : ¬ Collide reviewForHarm onlyForAllegedBreach d :=
  fun ⟨_, _, _, ⟨hr, hc, ha⟩, hn⟩ => hn ⟨hr, hc, fun h => absurd (ha.symm.trans h) Bool.false_ne_true⟩

end BihLaw.Findings.Bih1964
