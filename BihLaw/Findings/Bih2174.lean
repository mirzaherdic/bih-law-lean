import BihLaw.Findings.Bih1792

/-!
# BIH-2174: a person convicted of a listed offence may not teach in a primary school, without a limit of time (Kanton 10, Zakon o osnovnom školstvu čl. 65) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1595, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117,
118, 119, 120, 121 and 125, quoted there), the general theorems, the three common questions (legal consequence, deletion, reach of the general part), the
priority question and the readings not taken. This module adds what the bars after **listed offences** share (BIH-2175, 2176, 2185, 2186 use it): the
offence of the conviction beside the person (`Conviction`), the shape of such a bar (`listedBar`) and its two general theorems.

**The cantonal law.** Zakon o osnovnom školstvu, Narodne novine Hercegbosanske županije 12/04 (31. 12. 2004), 12/08, in force on the day of publication
(čl. 100).
* čl. 65: 'Osobama koje su pravomoćno osuđene za kazneno djelo protiv ustavnog ustrojstva, kazneno djelo protiv života i tijela, kazneno djelo protiv
  spolne slobode i ćudoređa, kazneno djelo protiv braka, obitelji i mladeži, ili neko drugo kazneno djelo koje ih čini nedostojnim za obavljanje
  nastavničkog poziva, zabranjuje se stoga da obavljaju nastavničke poslove, bilo u svojstvu nastavnika ili stručnog suradnika.'
No other article of the law speaks of convictions, and čl. 65 names no sentence, no time and no rehabilitation.

**What the list changes, and what it does not.** KZ čl. 117 st. 1 expects legal consequences for 'određena krivična djela', so choosing offences is in order.
The limits of čl. 117 st. 2 and 119 st. 2 are the same for every offence; the list only narrows who is barred. Closing the teaching profession is a
consequence of the kind čl. 118 st. 2 tač. b names: 'zabrana sticanja određenih zvanja, poziva ili zanimanja'.

Modelling choices.
* Both witnesses are convicted of an offence against life and body (KZ, chapter XVI), named by the list. After prison: serious bodily injury, čl. 172 st. 2,
  'kaznom zatvora od jedne do osam godina'. After a fine: light bodily injury, čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'.
* 'ili neko drugo kazneno djelo koje ih čini nedostojnim' is an open term somebody must judge. It adds persons to the bar and takes none out, so it is left
  out: the bar is modelled for the named groups only (`offence_outside_list`).
* Convictions that are never deleted (čl. 125 st. 4: sexual abuse of a child, trafficking in children) are `deletionBlocked`; no witness is one of them.
* Only taking a person on is modelled. Čl. 65 also stops a person already teaching; that would be an end of a right (čl. 118 st. 1), not claimed.
-/

namespace BihLaw.Findings.Bih2174

open BihLaw Bih1792

/-! ## Bars after listed offences: the shared shape -/

/-- The groups of offences the cantonal education laws list, in their words. -/
inductive OffenceGroup where
  /-- 'protiv života i tijela'. -/
  | lifeAndBody
  /-- 'protiv ustavnog ustrojstva', 'protiv Ustavom utvrđenog ustroja'. -/
  | constitutionalOrder
  /-- 'protiv spolne slobode i ćudoređa'. -/
  | sexualFreedom
  /-- 'protiv braka, obitelji i mladeži', 'protiv braka i obitelji'. -/
  | marriageAndFamily
  /-- 'protiv dostojanstva osobe (ličnosti) i morala'. -/
  | dignityAndMorals
  /-- 'zapuštanja i zlostavljanja djeteta ili maloljetne osobe', 'protiv tjelesne zlouporabe djeteta ili maloljetne osobe'. -/
  | abuseOfChild
  /-- 'protiv slobode i prava čovjeka i građanina' (BIH-4418). -/
  | freedomsAndRights
  /-- 'protiv imovine' (BIH-4418). -/
  | property
  /-- 'protiv Županije' (BIH-4418). -/
  | againstCanton
  /-- Any other offence. -/
  | other
  deriving Repr, DecidableEq

/-- A convicted person with the offence of the conviction. -/
structure Conviction where
  person : Case
  offence : OffenceGroup
  deriving Repr

/-- A norm on convicted persons, read on convictions: the offence plays no part in it. The two federal norms are used so. -/
def onConviction (n : Norm Case Decision) : Norm Conviction Decision :=
  { source := n.source
    enacted := n.enacted
    scope := fun a => n.scope a.person
    exceptions := n.exceptions.map fun e => { source := e.source, holds := fun a => e.holds a.person }
    overrides := n.overrides
    yields := n.yields
    outranks := n.outranks
    deontic := match n.deontic with
      | .duty f => .duty fun a d => f a.person d
      | .permission f => .permission fun a d => f a.person d }

/-- A bar without a limit of time after listed offences. Conditions: one of the posts `ps`; a final conviction, whatever the sanction, for an offence of
`groups`; the conviction not deleted (KZ čl. 125 st. 7); and `further`, what else the provision asks for. Compliant: not taking the person on. -/
def listedBar (src : Source) (inForce : Nat) (ps : List Post) (groups : List OffenceGroup)
    (further : Conviction → Prop := fun _ => True) : Norm Conviction Decision :=
  { source := src
    enacted := inForce
    scope := fun a => (a.person.post ∈ ps ∧ Convicted a.person.sanction ∧ ¬ a.person.Deleted) ∧ a.offence ∈ groups ∧ further a
    deontic := .duty fun _ d => d = .shutOut }

/-- Sentenced to six years for serious bodily injury (KZ čl. 172 st. 2), served eleven years ago, no later offence, no security measure left. -/
def injuryPrison (p : Post) : Conviction := ⟨afterPrison p, .lifeAndBody⟩

/-- Fined for light bodily injury (KZ čl. 173 st. 1), the fine paid a year ago. -/
def injuryFine (p : Post) : Conviction := ⟨afterFine p, .lifeAndBody⟩

/-- After prison, such a bar is in genuine conflict with KZ čl. 121 st. 1, whether or not the bar is a legal consequence of the conviction. -/
theorem listed_after_prison_on_either_reading (isConsequence : Bool) {src : Source} {inForce : Nat} {ps : List Post}
    {groups : List OffenceGroup} {further : Conviction → Prop} (canton : String) (hj : src.jurisdiction = .canton canton)
    (p : Post) (hp : p ∈ ps) (hg : .lifeAndBody ∈ groups) (hf : further (injuryPrison p)) :
    GenuineConflict (onConviction (rehabilitationUnder ⟨isConsequence, true⟩)) (listedBar src inForce ps groups further) := by
  refine ⟨injuryPrison p, ⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨hp, by simp [Convicted, injuryPrison, afterPrison], afterPrison_not_deleted p⟩, hg, hf⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onConviction, rehabilitationUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- The same on the reading taken. -/
theorem listed_after_prison {src : Source} {inForce : Nat} {ps : List Post} {groups : List OffenceGroup} {further : Conviction → Prop}
    (canton : String) (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (hg : .lifeAndBody ∈ groups)
    (hf : further (injuryPrison p)) : GenuineConflict (onConviction rehabilitation) (listedBar src inForce ps groups further) :=
  listed_after_prison_on_either_reading true canton hj p hp hg hf

/-- After a fine, such a bar is in genuine conflict with KZ čl. 117 st. 2. -/
theorem listed_after_fine {src : Source} {inForce : Nat} {ps : List Post} {groups : List OffenceGroup} {further : Conviction → Prop}
    (canton : String) (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (hg : .lifeAndBody ∈ groups)
    (hf : further (injuryFine p)) : GenuineConflict (onConviction noConsequence) (listedBar src inForce ps groups further) := by
  refine ⟨injuryFine p, ⟨⟨⟨rfl, rfl, trivial, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨hp, by simp [Convicted, injuryFine, afterFine], afterFine_not_deleted p⟩, hg, hf⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onConviction, noConsequence, noConsequenceUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.false_ne_true

/-- Once the conviction is deleted the bar no longer applies. -/
theorem listed_no_bar_after_deletion {src : Source} {inForce : Nat} {ps : List Post} {groups : List OffenceGroup}
    {further : Conviction → Prop} {a : Conviction} (h : a.person.Deleted) : ¬ (listedBar src inForce ps groups further).applies a :=
  fun ha => ha.1.1.2.2 h

/-- An offence outside the list brings no bar. -/
theorem offence_outside_list {src : Source} {inForce : Nat} {ps : List Post} {groups : List OffenceGroup}
    {further : Conviction → Prop} {a : Conviction} (h : a.offence ∉ groups) : ¬ (listedBar src inForce ps groups further).applies a :=
  fun ha => h ha.1.2.1

/-! ## Kanton 10: primary schools -/

/-- Kanton 10 čl. 65 (quoted above). Conditions: teacher or professional associate of a primary school; a final conviction for an offence of one of the
four named groups. -/
def cl65 : Norm Conviction Decision :=
  listedBar
    { jurisdiction := .canton "10", rank := .law, act := "Zakon o osnovnom školstvu",
      gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article := "čl. 65" }
    20041231 [.primaryTeaching] [.constitutionalOrder, .lifeAndBody, .sexualFreedom, .marriageAndFamily]

/-- The witness in words: a teacher sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction, meets every other condition and applies to a primary school. The conviction is deleted only after 15 years, so čl. 65 forbids them to teach;
under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onConviction rehabilitation) cl65 :=
  listed_after_prison "10" rfl .primaryTeaching (by decide) (by decide) trivial

/-- The commoner case: a teacher fined for light bodily injury paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine;
čl. 65 forbids them to teach. -/
theorem conflict_after_fine : GenuineConflict (onConviction noConsequence) cl65 :=
  listed_after_fine "10" rfl .primaryTeaching (by decide) (by decide) trivial

end BihLaw.Findings.Bih2174
